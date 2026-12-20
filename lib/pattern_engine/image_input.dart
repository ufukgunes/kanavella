import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'sampler.dart';

enum ImageInputError { unsupportedFormat, tooLarge, corrupt }

class ImageInputException implements Exception {
  const ImageInputException(this.error, [this.detail]);
  final ImageInputError error;
  final String? detail;
  @override
  String toString() => 'ImageInputException($error${detail == null ? '' : ': $detail'})';
}

/// Tam çözmeden önce okunan başlık bilgisi.
class ImageProbe {
  const ImageProbe(this.format, this.width, this.height);
  final String format;
  final int width;
  final int height;
  int get pixels => width * height;

  /// RGBA8 çözme için kabaca gereken bellek (bayt).
  int get estimatedDecodeBytes => pixels * 4;
}

/// Kabul edilen en büyük kaynak (≈ 80 MP, ~320 MB RGBA). Daha büyüğü çözülmeden reddedilir.
const int kMaxSourcePixels = 80 * 1000 * 1000;

/// Çalışma görüntüsünün uzun kenar sınırı (kırpma ekranı ve normalize kaynak).
const int kWorkingMaxEdge = 2048;

/// Saklanan normalize kadrajın uzun kenar sınırı.
const int kNormalizedMaxEdge = 1200;

img.Decoder? _decoderFor(Uint8List bytes) {
  final jpg = img.JpegDecoder();
  if (jpg.isValidFile(bytes)) return jpg;
  final png = img.PngDecoder();
  if (png.isValidFile(bytes)) return png;
  final webp = img.WebPDecoder();
  if (webp.isValidFile(bytes)) return webp;
  return null;
}

String _formatName(img.Decoder d) => switch (d) {
  img.JpegDecoder() => 'jpeg',
  img.PngDecoder() => 'png',
  img.WebPDecoder() => 'webp',
  _ => 'unknown',
};

ImageProbe probeImage(Uint8List bytes) {
  final d = _decoderFor(bytes);
  if (d == null) throw const ImageInputException(ImageInputError.unsupportedFormat);
  final info = d.startDecode(bytes);
  if (info == null) throw const ImageInputException(ImageInputError.corrupt);
  return ImageProbe(_formatName(d), info.width, info.height);
}

class WorkingImage {
  WorkingImage({required this.image, required this.sourceWidth, required this.sourceHeight, required this.assumedSrgb, required this.format});

  /// Yönü uygulanmış, en fazla [kWorkingMaxEdge] uzun kenarlı RGBA görüntü.
  final RgbaImage image;
  final int sourceWidth;
  final int sourceHeight;

  /// Görselde renk profili vardı ama dönüştürülemedi: sRGB varsayıldı.
  final bool assumedSrgb;
  final String format;
}

/// Görseli çözer, EXIF yönünü uygular, büyük görseli aşamalı küçültür. Metadata taşınmaz.
WorkingImage decodeWorkingImage(Uint8List bytes, {int maxEdge = kWorkingMaxEdge}) {
  final probe = probeImage(bytes);
  if (probe.pixels > kMaxSourcePixels) {
    throw ImageInputException(ImageInputError.tooLarge, '${probe.width}x${probe.height}');
  }
  final d = _decoderFor(bytes)!;
  img.Image? decoded;
  try {
    decoded = d.decode(bytes, frame: 0);
  } catch (e) {
    throw ImageInputException(ImageInputError.corrupt, e.toString());
  }
  if (decoded == null) throw const ImageInputException(ImageInputError.corrupt);
  final hadIcc = decoded.iccProfile != null;
  var oriented = img.bakeOrientation(decoded);
  oriented = _progressiveDownscale(oriented, maxEdge);
  final rgba = _toRgba(oriented);
  return WorkingImage(image: rgba, sourceWidth: probe.width, sourceHeight: probe.height, assumedSrgb: hadIcc, format: probe.format);
}

img.Image _progressiveDownscale(img.Image src, int maxEdge) {
  var cur = src;
  int longEdge(img.Image i) => i.width > i.height ? i.width : i.height;
  // Önce yarıya indirerek (alan ortalaması), sonra tam hedefe.
  while (longEdge(cur) > maxEdge * 2) {
    cur = img.copyResize(cur, width: (cur.width / 2).round(), height: (cur.height / 2).round(), interpolation: img.Interpolation.average);
  }
  if (longEdge(cur) > maxEdge) {
    final s = maxEdge / longEdge(cur);
    cur = img.copyResize(
      cur,
      width: (cur.width * s).round().clamp(1, maxEdge),
      height: (cur.height * s).round().clamp(1, maxEdge),
      interpolation: img.Interpolation.average,
    );
  }
  return cur;
}

RgbaImage _toRgba(img.Image i) {
  final conv = (i.numChannels == 4 && i.format == img.Format.uint8 && !i.hasPalette) ? i : i.convert(numChannels: 4, format: img.Format.uint8, alpha: 255);
  final bytes = conv.getBytes(order: img.ChannelOrder.rgba);
  return RgbaImage(conv.width, conv.height, Uint8List.fromList(bytes));
}

/// Kullanıcının kırpma ve döndürme seçimi. [left]..[height] döndürülmüş görüntüye göre 0–1.
class CropSpec {
  const CropSpec({this.quarterTurns = 0, this.left = 0, this.top = 0, this.width = 1, this.height = 1});
  final int quarterTurns;
  final double left;
  final double top;
  final double width;
  final double height;

  Map<String, Object?> toJson() => {'q': quarterTurns, 'l': left, 't': top, 'w': width, 'h': height};
  static CropSpec fromJson(Map<String, Object?> j) => CropSpec(
    quarterTurns: (j['q'] as num).toInt(),
    left: (j['l'] as num).toDouble(),
    top: (j['t'] as num).toDouble(),
    width: (j['w'] as num).toDouble(),
    height: (j['h'] as num).toDouble(),
  );
}

/// RGBA görüntüyü 90° katlarıyla saat yönünde döndürür.
RgbaImage rotateQuarter(RgbaImage src, int turns) {
  final t = ((turns % 4) + 4) % 4;
  if (t == 0) return src;
  final w = src.width, h = src.height;
  final nw = t == 2 ? w : h;
  final nh = t == 2 ? h : w;
  final out = Uint8List(nw * nh * 4);
  final p = src.pixels;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      int nx, ny;
      switch (t) {
        case 1:
          nx = h - 1 - y;
          ny = x;
        case 2:
          nx = w - 1 - x;
          ny = h - 1 - y;
        default:
          nx = y;
          ny = w - 1 - x;
      }
      final si = (y * w + x) * 4, di = (ny * nw + nx) * 4;
      out[di] = p[si];
      out[di + 1] = p[si + 1];
      out[di + 2] = p[si + 2];
      out[di + 3] = p[si + 3];
    }
  }
  return RgbaImage(nw, nh, out);
}

RgbaImage cropRgba(RgbaImage src, int x, int y, int w, int h) {
  final out = Uint8List(w * h * 4);
  for (var row = 0; row < h; row++) {
    final s = ((y + row) * src.width + x) * 4;
    out.setRange(row * w * 4, (row + 1) * w * 4, src.pixels, s);
  }
  return RgbaImage(w, h, out);
}

/// Döndürme + kırpma uygular ve normalize kadrajı üretir (en fazla [maxEdge]).
RgbaImage applyCrop(RgbaImage working, CropSpec crop, {int maxEdge = kNormalizedMaxEdge}) {
  final rotated = rotateQuarter(working, crop.quarterTurns);
  var x = (crop.left * rotated.width).round().clamp(0, rotated.width - 1);
  var y = (crop.top * rotated.height).round().clamp(0, rotated.height - 1);
  var w = (crop.width * rotated.width).round().clamp(1, rotated.width - x);
  var h = (crop.height * rotated.height).round().clamp(1, rotated.height - y);
  var out = cropRgba(rotated, x, y, w, h);
  final longEdge = w > h ? w : h;
  if (longEdge > maxEdge) {
    final s = maxEdge / longEdge;
    final im = img.Image.fromBytes(width: w, height: h, bytes: out.pixels.buffer, numChannels: 4);
    final resized = img.copyResize(
      im,
      width: (w * s).round().clamp(1, maxEdge),
      height: (h * s).round().clamp(1, maxEdge),
      interpolation: img.Interpolation.average,
    );
    out = _toRgba(resized);
  }
  return out;
}

/// Normalize kadrajı metadata'sız kodlar. Saydamlık varsa PNG, yoksa JPEG.
Uint8List encodeNormalized(RgbaImage image) {
  final im = img.Image.fromBytes(width: image.width, height: image.height, bytes: image.pixels.buffer, numChannels: 4);
  if (image.hasTransparency) return img.encodePng(im);
  return img.encodeJpg(im, quality: 92);
}

/// Saklanan normalize kadrajı geri çözer (yön zaten uygulanmış, metadata yok).
RgbaImage decodeNormalized(Uint8List bytes) {
  final d = _decoderFor(bytes);
  if (d == null) throw const ImageInputException(ImageInputError.unsupportedFormat);
  final im = d.decode(bytes);
  if (im == null) throw const ImageInputException(ImageInputError.corrupt);
  return _toRgba(im);
}

/// RGBA görüntüyü PNG olarak kodlar (önizleme ve test için).
Uint8List encodePngRgba(RgbaImage image) =>
    img.encodePng(img.Image.fromBytes(width: image.width, height: image.height, bytes: image.pixels.buffer, numChannels: 4));
