import 'dart:io';

import 'package:flutter/services.dart';

import 'video_encoder.dart';

/// Android MediaCodec, iOS AVAssetWriter (VideoWriter.kt, VideoWriter.swift). Kareler arka plan kuyruğunda işlenir.
const MethodChannel kVideoChannel = MethodChannel('kanavella/video');

/// Masaüstünde ve testte kodlayıcı yoktur.
Future<bool> videoEncoderAvailable() async => Platform.isAndroid || Platform.isIOS;

Future<VideoEncoder> openVideoEncoder({required int width, required int height, required int fps, required int bitRate}) async {
  await kVideoChannel.invokeMethod<void>('open', {'width': width, 'height': height, 'fps': fps, 'bitRate': bitRate});
  return const _DeviceEncoder();
}

class _DeviceEncoder implements VideoEncoder {
  const _DeviceEncoder();

  @override
  Future<void> add(Uint8List i420) => kVideoChannel.invokeMethod<void>('add', i420);

  @override
  Future<Uint8List> finish() async => (await kVideoChannel.invokeMethod<Uint8List>('finish'))!;

  @override
  Future<void> cancel() => kVideoChannel.invokeMethod<void>('cancel');
}
