import 'platform_encoder.dart' as platform;
import 'video_encoder.dart';

/// Cihazda video dosyası üretme. Kodlayıcı yoksa (H.264 vermeyen tarayıcı, masaüstü) yalnız önizleme kalır.
class VideoAdapter {
  const VideoAdapter();

  Future<bool> available() => platform.videoEncoderAvailable();

  Future<VideoEncoder> open({required int width, required int height, required int fps}) =>
      platform.openVideoEncoder(width: width, height: height, fps: fps, bitRate: bitRateFor(width, height, fps));

  /// Kareler birbirine çok benzer; piksel başına 0,12 bit çarpıların keskin kalmasına yeter.
  static int bitRateFor(int width, int height, int fps) => (width * height * fps * 0.12).round();
}
