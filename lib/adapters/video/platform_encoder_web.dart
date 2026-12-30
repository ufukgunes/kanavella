import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'mp4_muxer.dart';
import 'video_encoder.dart';

/// Tarayıcının kodlayıcısı (WebCodecs). H.264 vermeyen tarayıcıda video yalnız ekranda izlenir.
Future<bool> videoEncoderAvailable() async => await _codecFor(720, 720, 30, 2000000) != null;

Future<VideoEncoder> openVideoEncoder({required int width, required int height, required int fps, required int bitRate}) async {
  final codec = await _codecFor(width, height, fps, bitRate);
  if (codec == null) throw UnsupportedError('H.264 $width × $height');
  return _WebEncoder(_config(codec, width, height, fps, bitRate), fps);
}

/// Önce daha iyi sıkıştıran profil (High, Main, Baseline); düzey 4.0, 1080 × 1920 ve saniyede 30 kareye yeter.
Future<String?> _codecFor(int width, int height, int fps, int bitRate) async {
  if (!(web.window as JSObject).has('VideoEncoder')) return null;
  for (final codec in const ['avc1.640028', 'avc1.4d0028', 'avc1.420028']) {
    try {
      if ((await web.VideoEncoder.isConfigSupported(_config(codec, width, height, fps, bitRate)).toDart).supported) return codec;
    } catch (_) {
      // Tarayıcı bu ayarı tanımıyor; sıradaki denenir.
    }
  }
  return null;
}

web.VideoEncoderConfig _config(String codec, int width, int height, int fps, int bitRate) => web.VideoEncoderConfig(
  codec: codec,
  width: width,
  height: height,
  bitrate: bitRate,
  framerate: fps,
  // Ayar birimleri akıştan okunur: hazır verilen "avcC" kaydı bazı tarayıcılarda bozuk çıkıyor.
  avc: web.AvcEncoderConfig(format: 'annexb'),
);

class _WebEncoder implements VideoEncoder {
  _WebEncoder(this._config, this._fps) : _muxer = Mp4Muxer(width: _config.width, height: _config.height, fps: _fps) {
    _encoder = web.VideoEncoder(web.VideoEncoderInit(output: _onChunk.toJS, error: _onError.toJS))..configure(_config);
  }

  final web.VideoEncoderConfig _config;
  final int _fps;
  final Mp4Muxer _muxer;
  late final web.VideoEncoder _encoder;
  Object? _error;
  int _frame = 0;

  void _onChunk(web.EncodedVideoChunk chunk, [JSAny? metadata]) {
    final data = JSUint8Array.withLength(chunk.byteLength);
    chunk.copyTo(data);
    _muxer.add(data.toDart, key: chunk.type == 'key');
  }

  void _onError(web.DOMException e) => _error ??= StateError('${e.name}: ${e.message}');

  void _check() {
    final e = _error;
    if (e != null) throw e;
  }

  @override
  Future<void> add(Uint8List i420) async {
    _check();
    final frame = web.VideoFrame(
      i420.toJS,
      web.VideoFrameBufferInit(
        format: 'I420',
        codedWidth: _config.width,
        codedHeight: _config.height,
        timestamp: _frame * 1000000 ~/ _fps,
        duration: 1000000 ~/ _fps,
        colorSpace: web.VideoColorSpaceInit(primaries: 'bt709', transfer: 'bt709', matrix: 'bt709', fullRange: false),
      ),
    );
    _encoder.encode(frame, web.VideoEncoderEncodeOptions(keyFrame: _frame % (2 * _fps) == 0));
    frame.close();
    _frame++;
    // Kodlayıcı geride kalırsa beklenir; yoksa bütün kareler bellekte birikir.
    while (_encoder.encodeQueueSize > 4 && _error == null) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
  }

  @override
  Future<Uint8List> finish() async {
    _check();
    await _encoder.flush().toDart;
    _check();
    _encoder.close();
    return _muxer.finish();
  }

  @override
  Future<void> cancel() async {
    if (_encoder.state != 'closed') _encoder.close();
  }
}
