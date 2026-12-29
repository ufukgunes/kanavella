import 'dart:typed_data';

import 'color_science.dart';

/// Ham RGBA8 görüntü (satır öncelikli). Motorun tek görüntü girdisi.
class RgbaImage {
  RgbaImage(this.width, this.height, this.pixels) {
    if (pixels.length != width * height * 4) {
      throw ArgumentError('RGBA uzunluğu uyuşmuyor');
    }
  }

  final int width;
  final int height;
  final Uint8List pixels;

  bool get hasTransparency {
    for (var i = 3; i < pixels.length; i += 4) {
      if (pixels[i] != 255) return true;
    }
    return false;
  }
}

enum TransparentMode {
  /// Yarıdan fazlası saydam hücre boş kalır.
  empty,

  /// Saydam kısım seçilen arka plan rengiyle birleştirilir.
  fill,
}

/// Hücre başına alan ortalaması sonucu (doğrusal RGB, alfa ağırlıklı) ve alfa kapsamı.
class SampledCells {
  SampledCells(this.cols, this.rows, this.linear, this.coverage);
  final int cols;
  final int rows;

  /// 3 × hücre, doğrusal RGB (alfa ile ağırlıklandırılmış ortalama, premultiply çözülmüş).
  final Float64List linear;

  /// Hücredeki ortalama alfa [0,1].
  final Float64List coverage;
}

class _Span {
  _Span(this.start, this.weights);
  final int start;
  final Float64List weights;
}

List<_Span> _spans(int src, int dst) {
  final out = <_Span>[];
  final scale = src / dst;
  for (var i = 0; i < dst; i++) {
    final a = i * scale;
    final b = (i + 1) * scale;
    final s = a.floor();
    var e = b.ceil();
    if (e > src) e = src;
    final w = Float64List(e - s);
    for (var k = s; k < e; k++) {
      final lo = k > a ? k.toDouble() : a;
      final hi = (k + 1) < b ? (k + 1).toDouble() : b;
      w[k - s] = hi - lo;
    }
    out.add(_Span(s, w));
  }
  return out;
}

/// Doğrusal RGB'de alan ortalaması. Saydam pikseller siyaha çevrilmez: renkler alfa ile ağırlıklanır.
/// [checkCancel] uzun döngülerde çağrılır.
SampledCells sampleCells(RgbaImage img, int cols, int rows, {void Function()? checkCancel}) {
  final w = img.width, h = img.height;
  final px = img.pixels;
  final lut = kSrgbToLinear;
  final xs = _spans(w, cols);
  final ys = _spans(h, rows);

  // Yatay geçiş: cols × h × 4 (premultiplied r,g,b ve alfa toplamları, alan ağırlıklı).
  final mid = Float64List(cols * h * 4);
  for (var y = 0; y < h; y++) {
    if ((y & 63) == 0) checkCancel?.call();
    final rowBase = y * w * 4;
    final midBase = y * cols * 4;
    for (var cx = 0; cx < cols; cx++) {
      final span = xs[cx];
      var sr = 0.0, sg = 0.0, sb = 0.0, sa = 0.0;
      final ww = span.weights;
      var p = rowBase + span.start * 4;
      for (var k = 0; k < ww.length; k++, p += 4) {
        final a = px[p + 3] / 255.0 * ww[k];
        if (a > 0) {
          sr += lut[px[p]] * a;
          sg += lut[px[p + 1]] * a;
          sb += lut[px[p + 2]] * a;
          sa += a;
        }
      }
      final m = midBase + cx * 4;
      mid[m] = sr;
      mid[m + 1] = sg;
      mid[m + 2] = sb;
      mid[m + 3] = sa;
    }
  }

  final n = cols * rows;
  final linear = Float64List(n * 3);
  final coverage = Float64List(n);
  for (var cy = 0; cy < rows; cy++) {
    checkCancel?.call();
    final span = ys[cy];
    final ww = span.weights;
    var spanH = 0.0;
    for (final v in ww) {
      spanH += v;
    }
    for (var cx = 0; cx < cols; cx++) {
      var sr = 0.0, sg = 0.0, sb = 0.0, sa = 0.0;
      for (var k = 0; k < ww.length; k++) {
        final m = ((span.start + k) * cols + cx) * 4;
        final wk = ww[k];
        sr += mid[m] * wk;
        sg += mid[m + 1] * wk;
        sb += mid[m + 2] * wk;
        sa += mid[m + 3] * wk;
      }
      final xw = xs[cx].weights;
      var spanW = 0.0;
      for (final v in xw) {
        spanW += v;
      }
      final area = spanW * spanH;
      final i = cy * cols + cx;
      coverage[i] = area > 0 ? sa / area : 0;
      if (sa > 0) {
        linear[i * 3] = sr / sa;
        linear[i * 3 + 1] = sg / sa;
        linear[i * 3 + 2] = sb / sa;
      }
    }
  }
  return SampledCells(cols, rows, linear, coverage);
}

/// Saydamlık kuralını uygular. Dönen dizide boş hücreler için `empty[i] == true`.
/// [rgb8] 3 × hücre sRGB 8-bit hücre örnekleri (önizleme ve ΔE istatistiği için saklanır).
class ResolvedCells {
  ResolvedCells(this.cols, this.rows, this.rgb8, this.empty);
  final int cols;
  final int rows;
  final Uint8List rgb8;
  final List<bool> empty;
}

ResolvedCells resolveTransparency(SampledCells s, TransparentMode mode, int bgRgb) {
  final n = s.cols * s.rows;
  final rgb8 = Uint8List(n * 3);
  final empty = List<bool>.filled(n, false);
  final bgR = kSrgbToLinear[(bgRgb >> 16) & 0xFF];
  final bgG = kSrgbToLinear[(bgRgb >> 8) & 0xFF];
  final bgB = kSrgbToLinear[bgRgb & 0xFF];
  for (var i = 0; i < n; i++) {
    final cov = s.coverage[i];
    var r = s.linear[i * 3], g = s.linear[i * 3 + 1], b = s.linear[i * 3 + 2];
    if (mode == TransparentMode.empty) {
      if (cov < 0.5) {
        empty[i] = true;
        continue;
      }
    } else if (cov < 0.999) {
      r = r * cov + bgR * (1 - cov);
      g = g * cov + bgG * (1 - cov);
      b = b * cov + bgB * (1 - cov);
    }
    rgb8[i * 3] = linearToSrgb8(r);
    rgb8[i * 3 + 1] = linearToSrgb8(g);
    rgb8[i * 3 + 2] = linearToSrgb8(b);
  }
  return ResolvedCells(s.cols, s.rows, rgb8, empty);
}

/// Büyük görseli [dstW] × [dstH] boyutuna indirger: doğrusal RGB'de alan ortalaması, renkler alfa ile ağırlıklı.
///
/// [src] satır öncelikli 8 bit veridir; [channels] 3 (RGB) veya 4 (RGBA). Saydam piksellerin rengi
/// ortalamaya katılmaz, bu yüzden saydam kenarlarda koyu hale oluşmaz. Ara bellek tek hedef satırı kadardır.
RgbaImage downscaleArea(Uint8List src, int width, int height, int channels, int dstW, int dstH) {
  if (channels != 3 && channels != 4) throw ArgumentError('channels 3 veya 4 olmalı');
  if (src.length < width * height * channels) throw ArgumentError('Görüntü uzunluğu uyuşmuyor');
  final lut = kSrgbToLinear;
  final xs = _spans(width, dstW);
  final ys = _spans(height, dstH);
  final out = Uint8List(dstW * dstH * 4);
  final acc = Float64List(dstW * 4);
  final hasAlpha = channels == 4;
  for (var cy = 0; cy < dstH; cy++) {
    acc.fillRange(0, acc.length, 0);
    final ySpan = ys[cy];
    var spanH = 0.0;
    for (var k = 0; k < ySpan.weights.length; k++) {
      final wy = ySpan.weights[k];
      spanH += wy;
      final rowBase = (ySpan.start + k) * width * channels;
      for (var cx = 0; cx < dstW; cx++) {
        final xSpan = xs[cx];
        final ww = xSpan.weights;
        var sr = 0.0, sg = 0.0, sb = 0.0, sa = 0.0;
        var p = rowBase + xSpan.start * channels;
        for (var j = 0; j < ww.length; j++, p += channels) {
          final a = hasAlpha ? src[p + 3] / 255.0 * ww[j] : ww[j];
          if (a > 0) {
            sr += lut[src[p]] * a;
            sg += lut[src[p + 1]] * a;
            sb += lut[src[p + 2]] * a;
            sa += a;
          }
        }
        final m = cx * 4;
        acc[m] += sr * wy;
        acc[m + 1] += sg * wy;
        acc[m + 2] += sb * wy;
        acc[m + 3] += sa * wy;
      }
    }
    for (var cx = 0; cx < dstW; cx++) {
      final m = cx * 4;
      final sa = acc[m + 3];
      final o = (cy * dstW + cx) * 4;
      if (sa <= 0) continue; // tümü saydam: (0,0,0,0)
      var spanW = 0.0;
      for (final v in xs[cx].weights) {
        spanW += v;
      }
      out[o] = linearToSrgb8(acc[m] / sa);
      out[o + 1] = linearToSrgb8(acc[m + 1] / sa);
      out[o + 2] = linearToSrgb8(acc[m + 2] / sa);
      out[o + 3] = (sa / (spanW * spanH) * 255 + 0.5).floor().clamp(0, 255);
    }
  }
  return RgbaImage(dstW, dstH, out);
}
