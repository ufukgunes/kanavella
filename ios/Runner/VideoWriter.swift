import AVFoundation
import Flutter

/// İlerleme videosunun kanalı. Çağrılar tek bir arka plan kuyruğundan, sırayla gelir.
final class VideoChannel {
  private var writer: VideoWriter?

  func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    do {
      switch call.method {
      case "open":
        drop()
        guard let a = call.arguments as? [String: Int], let width = a["width"], let height = a["height"],
          let fps = a["fps"], let bitRate = a["bitRate"]
        else { throw VideoError("Eksik ayar") }
        writer = try VideoWriter(width: width, height: height, fps: fps, bitRate: bitRate)
        result(nil)
      case "add":
        guard let writer, let frame = call.arguments as? FlutterStandardTypedData else { throw VideoError("Kare yok") }
        try writer.add(frame.data)
        result(nil)
      case "finish":
        guard let writer else { throw VideoError("Kodlayıcı açık değil") }
        let data = try writer.finish()
        drop()
        result(FlutterStandardTypedData(bytes: data))
      case "cancel":
        drop()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    } catch {
      drop()
      result(FlutterError(code: "video", message: error.localizedDescription, details: nil))
    }
  }

  private func drop() {
    writer?.cancel()
    writer = nil
  }
}

private struct VideoError: LocalizedError {
  let errorDescription: String?
  init(_ text: String) { errorDescription = text }
}

/// Cihazın H.264 kodlayıcısı: kareler (I420, BT.709) sırayla gelir, sonuç MP4 dosyasıdır.
private final class VideoWriter {
  private let width: Int
  private let height: Int
  private let fps: Int
  private let url = FileManager.default.temporaryDirectory.appendingPathComponent("kanavella-film-\(UUID().uuidString).mp4")
  private let writer: AVAssetWriter
  private let input: AVAssetWriterInput
  private let adaptor: AVAssetWriterInputPixelBufferAdaptor
  private var frames: Int64 = 0

  init(width: Int, height: Int, fps: Int, bitRate: Int) throws {
    self.width = width
    self.height = height
    self.fps = fps
    writer = try AVAssetWriter(outputURL: url, fileType: .mp4)
    writer.shouldOptimizeForNetworkUse = true
    input = AVAssetWriterInput(
      mediaType: .video,
      outputSettings: [
        AVVideoCodecKey: AVVideoCodecType.h264,
        AVVideoWidthKey: width,
        AVVideoHeightKey: height,
        AVVideoColorPropertiesKey: [
          AVVideoColorPrimariesKey: AVVideoColorPrimaries_ITU_R_709_2,
          AVVideoTransferFunctionKey: AVVideoTransferFunction_ITU_R_709_2,
          AVVideoYCbCrMatrixKey: AVVideoYCbCrMatrix_ITU_R_709_2,
        ],
        AVVideoCompressionPropertiesKey: [
          AVVideoAverageBitRateKey: bitRate,
          AVVideoExpectedSourceFrameRateKey: fps,
          AVVideoMaxKeyFrameIntervalKey: 2 * fps,
          AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
        ],
      ])
    input.expectsMediaDataInRealTime = false
    adaptor = AVAssetWriterInputPixelBufferAdaptor(
      assetWriterInput: input,
      sourcePixelBufferAttributes: [
        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
        kCVPixelBufferWidthKey as String: width,
        kCVPixelBufferHeightKey as String: height,
      ])
    writer.add(input)
    guard writer.startWriting() else { throw failure }
    writer.startSession(atSourceTime: .zero)
  }

  func add(_ i420: Data) throws {
    guard i420.count == width * height * 3 / 2 else { throw VideoError("Kare boyutu yanlış: \(i420.count)") }
    let end = Date().addingTimeInterval(10)
    while !input.isReadyForMoreMediaData {
      guard writer.status == .writing, Date() < end else { throw failure }
      Thread.sleep(forTimeInterval: 0.002)
    }
    guard let pool = adaptor.pixelBufferPool else { throw failure }
    var made: CVPixelBuffer?
    CVPixelBufferPoolCreatePixelBuffer(nil, pool, &made)
    guard let buffer = made else { throw failure }
    // Renk düzeni açıkça yazılır; yoksa sistem kareyi yeniden dönüştürebilir.
    CVBufferSetAttachment(buffer, kCVImageBufferColorPrimariesKey, kCVImageBufferColorPrimaries_ITU_R_709_2, .shouldPropagate)
    CVBufferSetAttachment(buffer, kCVImageBufferTransferFunctionKey, kCVImageBufferTransferFunction_ITU_R_709_2, .shouldPropagate)
    CVBufferSetAttachment(buffer, kCVImageBufferYCbCrMatrixKey, kCVImageBufferYCbCrMatrix_ITU_R_709_2, .shouldPropagate)
    try fill(buffer, from: i420)
    guard adaptor.append(buffer, withPresentationTime: CMTime(value: frames, timescale: CMTimeScale(fps))) else { throw failure }
    frames += 1
  }

  /// Parlaklık aynen, iki renk düzlemi iç içe (NV12) yazılır.
  private func fill(_ buffer: CVPixelBuffer, from i420: Data) throws {
    CVPixelBufferLockBaseAddress(buffer, [])
    defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
    guard let luma = CVPixelBufferGetBaseAddressOfPlane(buffer, 0)?.assumingMemoryBound(to: UInt8.self),
      let chroma = CVPixelBufferGetBaseAddressOfPlane(buffer, 1)?.assumingMemoryBound(to: UInt8.self)
    else { throw failure }
    let lumaRow = CVPixelBufferGetBytesPerRowOfPlane(buffer, 0), chromaRow = CVPixelBufferGetBytesPerRowOfPlane(buffer, 1)
    i420.withUnsafeBytes { raw in
      guard let y = raw.bindMemory(to: UInt8.self).baseAddress else { return }
      let u = y + width * height, v = u + width * height / 4, half = width / 2
      for row in 0..<height {
        memcpy(luma + row * lumaRow, y + row * width, width)
      }
      for row in 0..<height / 2 {
        let to = chroma + row * chromaRow, from = row * half
        for x in 0..<half {
          to[2 * x] = u[from + x]
          to[2 * x + 1] = v[from + x]
        }
      }
    }
  }

  func finish() throws -> Data {
    input.markAsFinished()
    writer.endSession(atSourceTime: CMTime(value: frames, timescale: CMTimeScale(fps)))
    let done = DispatchSemaphore(value: 0)
    writer.finishWriting { done.signal() }
    done.wait()
    guard writer.status == .completed else { throw failure }
    return try Data(contentsOf: url)
  }

  /// Kodlayıcıyı bırakır ve dosyayı siler.
  func cancel() {
    if writer.status == .writing { writer.cancelWriting() }
    try? FileManager.default.removeItem(at: url)
  }

  private var failure: Error { writer.error ?? VideoError("Kodlayıcı yanıt vermiyor") }
}
