import 'dart:math' as math;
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

/// Görseli çözer, EXIF yönünü uygular, büyük görseli küçültür. Metadata taşınmaz.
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
  final rgba = _downscaleToRgba(img.bakeOrientation(decoded), maxEdge);
  return WorkingImage(image: rgba, sourceWidth: probe.width, sourceHeight: probe.height, assumedSrgb: hadIcc, format: probe.format);
}

/// En fazla [maxEdge] uzun kenara indirir. Küçültme doğrusal RGB'de, alfa ağırlıklı alan ortalamasıdır
/// (bkz. [downscaleArea]); hedef satır satır üretilir, kaynağın ikinci bir tam kopyası oluşmaz.
RgbaImage _downscaleToRgba(img.Image src, int maxEdge) {
  final longEdge = src.width > src.height ? src.width : src.height;
  if (longEdge <= maxEdge) return _toRgba(src);
  final s = maxEdge / longEdge;
  final direct = src.format == img.Format.uint8 && !src.hasPalette && (src.numChannels == 3 || src.numChannels == 4);
  final im = direct ? src : src.convert(numChannels: 4, format: img.Format.uint8, alpha: 255);
  return downscaleArea(
    im.toUint8List(),
    im.width,
    im.height,
    im.numChannels,
    (im.width * s).round().clamp(1, maxEdge),
    (im.height * s).round().clamp(1, maxEdge),
  );
}

RgbaImage _toRgba(img.Image i) {
  final conv = (i.numChannels == 4 && i.format == img.Format.uint8 && !i.hasPalette) ? i : i.convert(numChannels: 4, format: img.Format.uint8, alpha: 255);
  final bytes = conv.getBytes(order: img.ChannelOrder.rgba);
  return RgbaImage(conv.width, conv.height, Uint8List.fromList(bytes));
}

/// Kullanıcının kırpma ve döndürme seçimi. [left]..[height] döndürülmüş görüntüye göre oranlardır:
/// kırpmada 0–1 arasında kalır, boşluk eklenince çerçeve görüntünün dışına taşar ([padded]).
class CropSpec {
  const CropSpec({this.quarterTurns = 0, this.left = 0, this.top = 0, this.width = 1, this.height = 1});
  final int quarterTurns;
  final double left;
  final double top;
  final double width;
  final double height;

  /// Çerçeve fotoğrafın dışına taşıyor: taşan yer saydam boşluk olur. Kayan nokta payı bir pikselin çok altındadır.
  bool get padded => left < -_tolerance || top < -_tolerance || left + width > 1 + _tolerance || top + height > 1 + _tolerance;
  static const _tolerance = 1e-4;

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
  if (crop.padded) return _padCrop(rotated, crop, maxEdge);
  var x = (crop.left * rotated.width).round().clamp(0, rotated.width - 1);
  var y = (crop.top * rotated.height).round().clamp(0, rotated.height - 1);
  var w = (crop.width * rotated.width).round().clamp(1, rotated.width - x);
  var h = (crop.height * rotated.height).round().clamp(1, rotated.height - y);
  var out = cropRgba(rotated, x, y, w, h);
  final longEdge = w > h ? w : h;
  if (longEdge > maxEdge) {
    final s = maxEdge / longEdge;
    out = downscaleArea(out.pixels, w, h, 4, (w * s).round().clamp(1, maxEdge), (h * s).round().clamp(1, maxEdge));
  }
  return out;
}

/// Fotoğrafın dışına taşan çerçeve: taşan yer saydam kalır. Fotoğraf önce küçültülür, sonra yerleştirilir;
/// böylece ara bellek çerçevenin büyüklüğüne bağlı değildir ve kenar pikselleri saydamla karışmaz.
RgbaImage _padCrop(RgbaImage src, CropSpec crop, int maxEdge) {
  final fw = math.max(1.0, crop.width * src.width), fh = math.max(1.0, crop.height * src.height);
  final fx = crop.left * src.width, fy = crop.top * src.height;
  final s = math.min(1.0, maxEdge / math.max(fw, fh));
  final ow = (fw * s).round().clamp(1, maxEdge), oh = (fh * s).round().clamp(1, maxEdge);
  final out = Uint8List(ow * oh * 4);
  final x0 = fx.round().clamp(0, src.width), x1 = (fx + fw).round().clamp(0, src.width);
  final y0 = fy.round().clamp(0, src.height), y1 = (fy + fh).round().clamp(0, src.height);
  if (x1 <= x0 || y1 <= y0) return RgbaImage(ow, oh, out);
  var part = cropRgba(src, x0, y0, x1 - x0, y1 - y0);
  final pw = (part.width * s).round().clamp(1, ow), ph = (part.height * s).round().clamp(1, oh);
  if (pw != part.width || ph != part.height) part = downscaleArea(part.pixels, part.width, part.height, 4, pw, ph);
  final dx = ((x0 - fx) * s).round().clamp(0, ow - pw), dy = ((y0 - fy) * s).round().clamp(0, oh - ph);
  for (var y = 0; y < ph; y++) {
    out.setRange(((dy + y) * ow + dx) * 4, ((dy + y) * ow + dx + pw) * 4, part.pixels, y * pw * 4);
  }
  return RgbaImage(ow, oh, out);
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
