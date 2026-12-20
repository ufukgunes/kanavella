import 'dart:math' as math;
import 'dart:typed_data';

import 'sampler.dart';

/// Basit kenar yumuşatmalı çizici. Demo ve test görsellerini harici dosya olmadan üretir.
class _Canvas {
  _Canvas(this.w, this.h) : px = Uint8List(w * h * 4);
  final int w, h;
  final Uint8List px;

  void fill(int rgb, [int alpha = 255]) {
    for (var i = 0; i < w * h; i++) {
      px[i * 4] = (rgb >> 16) & 0xFF;
      px[i * 4 + 1] = (rgb >> 8) & 0xFF;
      px[i * 4 + 2] = rgb & 0xFF;
      px[i * 4 + 3] = alpha;
    }
  }

  void verticalGradient(int top, int bottom) {
    for (var y = 0; y < h; y++) {
      final t = y / (h - 1);
      final c = _lerpRgb(top, bottom, t);
      for (var x = 0; x < w; x++) {
        _put(x, y, c, 1);
      }
    }
  }

  void _put(int x, int y, int rgb, double a) {
    if (x < 0 || y < 0 || x >= w || y >= h || a <= 0) return;
    final i = (y * w + x) * 4;
    final r = (rgb >> 16) & 0xFF, g = (rgb >> 8) & 0xFF, b = rgb & 0xFF;
    final da = px[i + 3] / 255.0;
    final oa = a + da * (1 - a);
    if (oa <= 0) return;
    px[i] = ((r * a + px[i] * da * (1 - a)) / oa).round();
    px[i + 1] = ((g * a + px[i + 1] * da * (1 - a)) / oa).round();
    px[i + 2] = ((b * a + px[i + 2] * da * (1 - a)) / oa).round();
    px[i + 3] = (oa * 255).round();
  }

  /// [inside] noktanın şekil içinde olup olmadığını söyler; 4×4 alt örnekle kapsama hesaplanır.
  void shape(double x0, double y0, double x1, double y1, int rgb, bool Function(double x, double y) inside, {double opacity = 1}) {
    final xa = math.max(0, x0.floor()), xb = math.min(w - 1, x1.ceil());
    final ya = math.max(0, y0.floor()), yb = math.min(h - 1, y1.ceil());
    for (var y = ya; y <= yb; y++) {
      for (var x = xa; x <= xb; x++) {
        var hit = 0;
        for (var sy = 0; sy < 4; sy++) {
          for (var sx = 0; sx < 4; sx++) {
            if (inside(x + (sx + 0.5) / 4, y + (sy + 0.5) / 4)) hit++;
          }
        }
        if (hit > 0) _put(x, y, rgb, hit / 16 * opacity);
      }
    }
  }

  void ellipse(double cx, double cy, double rx, double ry, int rgb, {double rotDeg = 0, double opacity = 1}) {
    final t = rotDeg * math.pi / 180;
    final c = math.cos(t), s = math.sin(t);
    final r = math.max(rx, ry);
    shape(cx - r, cy - r, cx + r, cy + r, rgb, (x, y) {
      final dx = x - cx, dy = y - cy;
      final u = dx * c + dy * s;
      final v = -dx * s + dy * c;
      return (u * u) / (rx * rx) + (v * v) / (ry * ry) <= 1;
    }, opacity: opacity);
  }

  void polygon(List<(double, double)> pts, int rgb) {
    var x0 = double.infinity, y0 = double.infinity, x1 = -double.infinity, y1 = -double.infinity;
    for (final p in pts) {
      x0 = math.min(x0, p.$1);
      y0 = math.min(y0, p.$2);
      x1 = math.max(x1, p.$1);
      y1 = math.max(y1, p.$2);
    }
    shape(x0, y0, x1, y1, rgb, (x, y) {
      var inside = false;
      for (var i = 0, j = pts.length - 1; i < pts.length; j = i++) {
        final xi = pts[i].$1, yi = pts[i].$2, xj = pts[j].$1, yj = pts[j].$2;
        if ((yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) inside = !inside;
      }
      return inside;
    });
  }

  void flower(double cx, double cy, double r, int petal, int center) {
    for (var k = 0; k < 5; k++) {
      final a = k * 2 * math.pi / 5 - math.pi / 2;
      ellipse(cx + math.cos(a) * r * 0.6, cy + math.sin(a) * r * 0.6, r * 0.55, r * 0.38, petal, rotDeg: a * 180 / math.pi);
    }
    ellipse(cx, cy, r * 0.32, r * 0.32, center);
  }

  RgbaImage toImage() => RgbaImage(w, h, px);
}

int _lerpRgb(int a, int b, double t) {
  int ch(int s) {
    final x = (a >> s) & 0xFF, y = (b >> s) & 0xFF;
    return (x + (y - x) * t).round();
  }

  return (ch(16) << 16) | (ch(8) << 8) | ch(0);
}

/// Özgün demo: dalda papağan ve pudra çiçekler (3:2). Harici fotoğraf gerektirmez.
RgbaImage buildDemoParrot({int width = 600, int height = 400}) {
  final c = _Canvas(width, height);
  final sx = width / 600, sy = height / 400;
  double x(double v) => v * sx;
  double y(double v) => v * sy;
  double r(double v) => v * math.min(sx, sy);

  c.verticalGradient(0xF3EBDD, 0xD9E6D3);
  // Arka plan yaprakları.
  c.ellipse(x(80), y(70), r(70), r(28), 0x7FAF7A, rotDeg: -25);
  c.ellipse(x(520), y(330), r(80), r(30), 0x6E9E6A, rotDeg: 20);
  c.ellipse(x(500), y(60), r(60), r(22), 0x8DBA86, rotDeg: 35);
  // Dal.
  c.polygon([(x(0), y(318)), (x(600), y(272)), (x(600), y(296)), (x(0), y(344))], 0x7A5233);
  c.polygon([(x(0), y(330)), (x(600), y(284)), (x(600), y(290)), (x(0), y(336))], 0x5C3B22);
  // Kuyruk.
  c.polygon([(x(262), y(250)), (x(300), y(258)), (x(258), y(398)), (x(232), y(396))], 0x2F6FD0);
  c.polygon([(x(268), y(252)), (x(288), y(256)), (x(252), y(398)), (x(242), y(397))], 0xD63A2F);
  // Gövde.
  c.ellipse(x(300), y(200), r(68), r(100), 0x3FA34D, rotDeg: -12);
  c.ellipse(x(318), y(215), r(40), r(70), 0xB9D65A, rotDeg: -12);
  // Kanat.
  c.ellipse(x(268), y(210), r(36), r(80), 0x2F6FD0, rotDeg: 10);
  c.ellipse(x(262), y(230), r(22), r(55), 0x1E4FA0, rotDeg: 12);
  // Baş.
  c.ellipse(x(330), y(118), r(56), r(52), 0xD63A2F);
  c.ellipse(x(350), y(128), r(30), r(26), 0xF2C14E);
  // Gaga.
  c.polygon([(x(370), y(112)), (x(412), y(126)), (x(396), y(160)), (x(372), y(146))], 0xF4E9D0);
  c.polygon([(x(372), y(140)), (x(396), y(160)), (x(380), y(158))], 0x4A3A30);
  // Göz.
  c.ellipse(x(345), y(104), r(12), r(12), 0xFFFFFF);
  c.ellipse(x(347), y(104), r(6), r(6), 0x111111);
  // Ayaklar.
  c.ellipse(x(290), y(298), r(14), r(8), 0x8A8A8A);
  c.ellipse(x(325), y(294), r(14), r(8), 0x8A8A8A);
  // Çiçekler.
  c.flower(x(110), y(250), r(42), 0xEAA5B5, 0xF2C14E);
  c.flower(x(175), y(300), r(30), 0xD97A93, 0xF2C14E);
  c.flower(x(480), y(160), r(38), 0xEAA5B5, 0xF7DD7A);
  c.flower(x(540), y(220), r(26), 0xA64D69, 0xF7DD7A);
  return c.toImage();
}

/// İkinci test görseli: renk blokları, saydam kenar, tekil noktalar, ince çapraz çizgi ve "göz".
/// 1 piksel = 1 hücre olacak şekilde [cols] × [rows] üretilir.
RgbaImage buildTestPattern({int cols = 40, int rows = 30, int border = 3}) {
  final c = _Canvas(cols, rows);
  c.fill(0x000000, 0); // tamamen saydam
  void px(int x, int y, int rgb) {
    final i = (y * cols + x) * 4;
    c.px[i] = (rgb >> 16) & 0xFF;
    c.px[i + 1] = (rgb >> 8) & 0xFF;
    c.px[i + 2] = rgb & 0xFF;
    c.px[i + 3] = 255;
  }

  final mx = cols ~/ 2, my = rows ~/ 2;
  for (var y = border; y < rows - border; y++) {
    for (var x = border; x < cols - border; x++) {
      int rgb;
      if (x < mx && y < my) {
        rgb = 0xC0392B; // kırmızı
      } else if (x >= mx && y < my) {
        rgb = 0x2E86C1; // mavi
      } else if (x < mx) {
        rgb = 0xF1C40F; // sarı
      } else {
        rgb = 0x27AE60; // yeşil
      }
      px(x, y, rgb);
    }
  }
  // Tekil noktalar (izole ilmek adayı).
  px(border + 4, border + 4, 0x2E86C1);
  px(cols - border - 5, rows - border - 5, 0xF1C40F);
  // İnce çapraz çizgi (koyu).
  for (var k = 0; k < 6; k++) {
    px(border + 6 + k, my + 2 + k, 0x1B1B1B);
  }
  // "Göz": mavi blokta tek siyah nokta (korunacak).
  px(mx + 5, border + 3, 0x1B1B1B);
  return c.toImage();
}
