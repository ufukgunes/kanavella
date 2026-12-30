package com.guneslabs.kanavella

import android.media.Image
import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaCodecList
import android.media.MediaFormat
import android.media.MediaMuxer
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

/** İlerleme videosunun kanalı. Çağrılar tek bir arka plan kuyruğundan, sırayla gelir. */
internal class VideoChannel(private val cacheDir: File) : MethodChannel.MethodCallHandler {
    private var writer: VideoWriter? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "open" -> {
                    drop()
                    // Uygulama kodlarken kapatıldıysa yarım dosya kalmış olabilir.
                    cacheDir.listFiles { f -> f.name.startsWith(PREFIX) }?.forEach { it.delete() }
                    writer = VideoWriter(
                        width = call.argument<Int>("width")!!,
                        height = call.argument<Int>("height")!!,
                        fps = call.argument<Int>("fps")!!,
                        bitRate = call.argument<Int>("bitRate")!!,
                        file = File.createTempFile(PREFIX, ".mp4", cacheDir),
                    )
                    result.success(null)
                }
                "add" -> {
                    writer!!.add(call.arguments as ByteArray)
                    result.success(null)
                }
                "finish" -> {
                    val bytes = writer!!.finish()
                    writer = null
                    result.success(bytes)
                }
                "cancel" -> {
                    drop()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (e: Throwable) { // bellek yetmemesi de uygulamayı kapatmasın
            drop()
            result.error("video", e.message ?: e.javaClass.simpleName, null)
        }
    }

    private fun drop() {
        writer?.cancel()
        writer = null
    }

    private companion object {
        const val PREFIX = "kanavella-film"
    }
}

/** Cihazın H.264 kodlayıcısı: kareler (I420, BT.709) sırayla gelir, sonuç MP4 dosyasıdır. */
private class VideoWriter(private val width: Int, private val height: Int, private val fps: Int, bitRate: Int, private val file: File) {
    private val format = MediaFormat.createVideoFormat(MediaFormat.MIMETYPE_VIDEO_AVC, width, height).apply {
        setInteger(MediaFormat.KEY_COLOR_FORMAT, MediaCodecInfo.CodecCapabilities.COLOR_FormatYUV420Flexible)
        setInteger(MediaFormat.KEY_BIT_RATE, bitRate)
        setInteger(MediaFormat.KEY_FRAME_RATE, fps)
        setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, 2)
        setInteger(MediaFormat.KEY_COLOR_STANDARD, MediaFormat.COLOR_STANDARD_BT709)
        setInteger(MediaFormat.KEY_COLOR_TRANSFER, MediaFormat.COLOR_TRANSFER_SDR_VIDEO)
        setInteger(MediaFormat.KEY_COLOR_RANGE, MediaFormat.COLOR_RANGE_LIMITED)
    }

    // Cihazın ilk kodlayıcısı dikey 1080 × 1920'yi kabul etmeyebilir; bu ayarı desteklediğini bildiren seçilir.
    private val codec = MediaCodecList(MediaCodecList.REGULAR_CODECS).findEncoderForFormat(format)
        ?.let { MediaCodec.createByCodecName(it) }
        ?: MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_VIDEO_AVC)
    private val muxer = MediaMuxer(file.path, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
    private val info = MediaCodec.BufferInfo()
    private var track = -1
    private var frames = 0L

    init {
        try {
            codec.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
            codec.start()
        } catch (e: Throwable) {
            cancel()
            throw e
        }
    }

    fun add(i420: ByteArray) {
        require(i420.size == width * height * 3 / 2) { "Kare boyutu yanlış: ${i420.size}" }
        val index = nextInput()
        val size = codec.getInputBuffer(index)!!.capacity()
        // Satır ve piksel aralıkları cihazdan cihaza değişir; yerleşimi görüntünün kendisi bildirir.
        val planes = codec.getInputImage(index)!!.planes
        val luma = width * height
        copy(i420, 0, width, height, planes[0])
        copy(i420, luma, width / 2, height / 2, planes[1])
        copy(i420, luma + luma / 4, width / 2, height / 2, planes[2])
        codec.queueInputBuffer(index, 0, size, timeUs(), 0)
        frames++
        drain(last = false)
    }

    fun finish(): ByteArray {
        codec.queueInputBuffer(nextInput(), 0, 0, timeUs(), MediaCodec.BUFFER_FLAG_END_OF_STREAM)
        drain(last = true)
        muxer.stop()
        val bytes = file.readBytes()
        cancel()
        return bytes
    }

    /** Kodlayıcıyı bırakır ve dosyayı siler. */
    fun cancel() {
        runCatching { codec.stop() }
        runCatching { codec.release() }
        runCatching { muxer.release() }
        file.delete()
    }

    private fun timeUs() = frames * 1_000_000 / fps

    private fun copy(from: ByteArray, start: Int, w: Int, h: Int, plane: Image.Plane) {
        val to = plane.buffer
        val step = plane.pixelStride
        var at = start
        for (y in 0 until h) {
            val row = y * plane.rowStride
            if (step == 1) {
                to.position(row)
                to.put(from, at, w)
                at += w
            } else {
                for (x in 0 until w) to.put(row + x * step, from[at++])
            }
        }
    }

    /** Boş giriş tamponu; kodlayıcı doluysa çıkışı boşaltılarak beklenir. */
    private fun nextInput(): Int {
        val end = System.nanoTime() + TIMEOUT_NS
        while (true) {
            val index = codec.dequeueInputBuffer(WAIT_US)
            if (index >= 0) return index
            drain(last = false)
            check(System.nanoTime() < end) { "Kodlayıcı yanıt vermiyor" }
        }
    }

    private fun drain(last: Boolean) {
        val end = System.nanoTime() + TIMEOUT_NS
        while (true) {
            val index = codec.dequeueOutputBuffer(info, if (last) WAIT_US else 0)
            if (index == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
                track = muxer.addTrack(codec.outputFormat)
                muxer.start()
            } else if (index >= 0) {
                // Ayar birimleri iz biçimiyle birlikte zaten yazıldı.
                val config = info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG != 0
                if (!config && info.size > 0) muxer.writeSampleData(track, codec.getOutputBuffer(index)!!, info)
                codec.releaseOutputBuffer(index, false)
                if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) return
            } else if (index == MediaCodec.INFO_TRY_AGAIN_LATER) {
                if (!last) return
                check(System.nanoTime() < end) { "Kodlayıcı yanıt vermiyor" }
            }
        }
    }

    private companion object {
        const val WAIT_US = 10_000L
        const val TIMEOUT_NS = 10_000_000_000L
    }
}
