import 'dart:typed_data';

/// Cihazın kendi H.264 kodlayıcısı: kareler (I420, BT.709) sırayla gelir, sonuç MP4 dosyasıdır. Uygulama kendi
/// kodlayıcısını taşımaz (D85).
abstract interface class VideoEncoder {
  Future<void> add(Uint8List i420);

  Future<Uint8List> finish();

  /// Yarım kalan işi bırakır; geride dosya kalmaz.
  Future<void> cancel();
}
