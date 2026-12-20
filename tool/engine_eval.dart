// Motor değerlendirmesi: harici fotoğraf kullanmadan 31 özgün, kodla çizilen örnek (şartname §11:
// yüz, tüy, çiçek, yazı, ince çizgi, soluk renkler, yüksek kontrast).
//
//   dart run tool/engine_eval.dart
//
// Çıktı: docs/ENGINE_EVAL.md (ölçümler) ve docs/engine_eval.png (kaynak | ayrıntılı | dengeli | kolay).
// Örnekler gerçek fotoğrafın yerini tutmaz; motor değişince sonuçları karşılaştırmak içindir.
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:image/image.dart' as img;
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/pattern_engine/color_science.dart';
import 'package:kanavella/pattern_engine/engine.dart';
import 'package:kanavella/pattern_engine/rng.dart';

const _w = 480, _h = 360;

class Scene {
  Scene(this.group, this.name, this.draw, {this.noise = 5, this.blur = 1});
  final String group, name;
  final void Function(Painter p) draw;

  /// Fotoğraf greni ve hafif bulanıklık: düz çizimden zor bir girdi.
  final int noise, blur;
}

class Painter {
  Painter(int seed) : rng = XorShift32(seed), im = img.Image(width: _w, height: _h);
  final XorShift32 rng;
  final img.Image im;

  double r(double a, double b) => a + (b - a) * rng.nextDouble();
  img.Color c(int rgb) => img.ColorRgb8(rgb >> 16 & 255, rgb >> 8 & 255, rgb & 255);

  void gradient(int top, int bottom, {bool horizontal = false}) {
    for (final p in im) {
      p.setRgb(0, 0, 0);
      final t = horizontal ? p.x / (_w - 1) : p.y / (_h - 1);
      int m(int s) => ((top >> s & 255) * (1 - t) + (bottom >> s & 255) * t).round();
      p.setRgb(m(16), m(8), m(0));
    }
  }

  /// Yumuşak ışıklı elips: merkezden kenara [inner] → [outer].
  void ball(double cx, double cy, double rx, double ry, int inner, int outer, {double lx = -.3, double ly = -.4}) {
    for (var y = (cy - ry).floor(); y <= cy + ry; y++) {
      for (var x = (cx - rx).floor(); x <= cx + rx; x++) {
        if (x < 0 || y < 0 || x >= _w || y >= _h) continue;
        final dx = (x - cx) / rx, dy = (y - cy) / ry;
        if (dx * dx + dy * dy > 1) continue;
        final t = (math.sqrt((dx - lx) * (dx - lx) + (dy - ly) * (dy - ly)) / 1.5).clamp(0.0, 1.0);
        int m(int s) => ((inner >> s & 255) * (1 - t) + (outer >> s & 255) * t).round();
        im.setPixelRgb(x, y, m(16), m(8), m(0));
      }
    }
  }

  void line(double x1, double y1, double x2, double y2, int rgb, double t) =>
      img.drawLine(im, x1: x1.round(), y1: y1.round(), x2: x2.round(), y2: y2.round(), color: c(rgb), thickness: t, antialias: true);

  void poly(List<(double, double)> pts, int rgb) => img.fillPolygon(im, vertices: [for (final (x, y) in pts) img.Point(x, y)], color: c(rgb));

  void text(String s, int x, int y, int rgb, {int scale = 1}) {
    final t = img.Image(width: 30 * s.length + 8, height: 60, numChannels: 4);
    img.drawString(t, s, font: img.arial48, x: 2, y: 2, color: c(rgb));
    final b = img.trim(t, mode: img.TrimMode.transparent);
    img.compositeImage(
      im,
      img.copyResize(b, width: b.width * scale, interpolation: img.Interpolation.linear),
      dstX: x,
      dstY: y,
    );
  }

  void face(int skin, int shade, int hair, int eye, {bool beard = false, bool glasses = false}) {
    ball(240, 330, 150, 90, 0x4C6A8A, 0x24364C);
    ball(240, 150, 118, 135, hair, 0x141010);
    ball(240, 185, 88, 112, skin, shade);
    if (beard) ball(240, 250, 70, 48, hair, hair);
    for (final s in [-1, 1]) {
      ball(240 + s * 35.0, 170, 17, 10, 0xFFFFFF, 0xE4DEDA);
      ball(240 + s * 35.0, 170, 8, 9, eye, 0x101010);
      line(240 + s * 16.0, 150, 240 + s * 54.0, 148, hair, 5);
      if (glasses) img.drawCircle(im, x: 240 + s * 35, y: 170, radius: 25, color: c(0x202020), antialias: true);
    }
    ball(240, 205, 11, 18, skin, shade);
    ball(240, 243, 28, 9, 0xC4666A, 0x8E3B44);
    line(214, 243, 266, 243, 0x6E2A32, 2);
  }

  void fur(double cx, double cy, double rx, double ry, List<int> tones, int n) {
    for (var i = 0; i < n; i++) {
      final a = r(0, 2 * math.pi), q = math.sqrt(r(0, 1));
      final x = cx + math.cos(a) * q * rx, y = cy + math.sin(a) * q * ry;
      line(x, y, x + math.cos(a) * r(6, 18), y + math.sin(a) * r(6, 18) + 5, tones[(r(0, 1) * tones.length).floor().clamp(0, tones.length - 1)], 2);
    }
  }

  void pet(int base, int dark, List<int> tones, int eye, {bool pointy = true}) {
    for (final s in [-1, 1]) {
      if (pointy) {
        poly([(240 + s * 40.0, 90), (240 + s * 110.0, 25), (240 + s * 112.0, 150)], dark);
        poly([(240 + s * 60.0, 90), (240 + s * 98.0, 50), (240 + s * 98.0, 130)], 0xD79A94);
      } else {
        ball(240 + s * 112.0, 190, 34, 82, base, dark);
      }
    }
    ball(240, 190, 118, 115, base, dark);
    fur(240, 190, 115, 112, tones, 1500);
    for (final s in [-1, 1]) {
      ball(240 + s * 45.0, 165, 20, 20, eye, dark);
      ball(240 + s * 45.0, 165, 9, 13, 0x0A0A0A, 0x000000);
      ball(240 + s * 45.0 - 5, 158, 4, 4, 0xFFFFFF, 0xFFFFFF);
      for (var k = 0; k < 3; k++) {
        line(240 + s * 25.0, 222 + k * 7, 240 + s * 130.0, 208 + k * 18, 0xF4F0EA, 1.5);
      }
    }
    ball(240, 212, 15, 10, 0x6B3A3A, 0x2A1616);
  }

  void flower(double cx, double cy, double size, int petals, int inner, int outer, int core) {
    for (var i = 0; i < petals; i++) {
      final a = i * 2 * math.pi / petals;
      ball(cx + math.cos(a) * size * .62, cy + math.sin(a) * size * .62, size * .42, size * .42, inner, outer, lx: -math.cos(a), ly: -math.sin(a));
    }
    ball(cx, cy, size * .3, size * .3, core, 0x7A4A10);
  }
}

final scenes = <Scene>[
  for (final (i, a) in const [
    (0xF2CBB0, 0xC98F74, 0x5A3A22, 0x4A7A9C),
    (0x9A6444, 0x5E3824, 0x1A1412, 0x2E1C12),
    (0xE8B890, 0xB07C58, 0x20181A, 0x3A2414),
    (0xFBE0D0, 0xE0A890, 0xC87838, 0x4C8A58),
    (0x6A4230, 0x3A2218, 0x0E0C0C, 0x201008),
  ].indexed)
    Scene('Yüz', 'Yüz ${i + 1}', (p) {
      p.gradient([0xB9D3DF, 0xE6DCC8, 0x9FB59A, 0xD9C7DE, 0xF0E4D0][i], [0x7E9EB0, 0xB8A888, 0x5E7A5C, 0xA68CB0, 0xC4AC88][i]);
      p.face(a.$1, a.$2, a.$3, a.$4, beard: i == 2, glasses: i == 4);
    }),
  for (final (i, a) in const [
    (0xE0954A, 0x8A4A1C, [0xF6C58A, 0xC8742E, 0x9A5420, 0xFBE6C8], 0x7FB04A, true),
    (0x6E6A68, 0x2C2A2A, [0x9A9694, 0x4A4644, 0x2A2828, 0xC8C4C0], 0xD8B040, true),
    (0xF2E6D2, 0xBFA888, [0xFFF8EC, 0xE0CFB0, 0xC8B08C, 0xF8ECD8], 0x5A3A20, false),
    (0x5A3A26, 0x22140C, [0x8A5C3C, 0x3A2416, 0x1C100A, 0xA87850], 0x8A5A20, false),
    (0xF8F6F4, 0xC4C0C0, [0xFFFFFF, 0xDCD8D8, 0xB8B4B4, 0xEEEAEA], 0x58A0C8, true),
  ].indexed)
    Scene('Tüy', 'Hayvan ${i + 1}', (p) {
      p.gradient([0x8CB0A0, 0xC8B8A0, 0x7A94B4, 0xB8C890, 0x6A5A70][i], [0x4A6A5C, 0x8A7860, 0x46608A, 0x788A50, 0x3A3044][i]);
      p.pet(a.$1, a.$2, a.$3, a.$4, pointy: a.$5);
    }),
  Scene('Çiçek', 'Papatya', (p) {
    p.gradient(0x9CC070, 0x4A7030);
    for (final (x, y, s) in const [(130.0, 120.0, 85.0), (330.0, 90.0, 70.0), (250.0, 255.0, 95.0), (420.0, 260.0, 60.0)]) {
      p.line(x, y, x + 10, 360, 0x3A6A28, 6);
      p.flower(x, y, s, 14, 0xFFFFFF, 0xD8DCE4, 0xF4C430);
    }
  }),
  Scene('Çiçek', 'Gül', (p) {
    p.gradient(0x31482E, 0x14200F);
    for (var i = 0; i < 9; i++) {
      final a = i * 2.4, d = 120.0 - i * 13;
      p.ball(240 + math.cos(a) * d * .45, 180 + math.sin(a) * d * .45, d, d * .85, 0xE8445A, 0x7A1024, lx: math.cos(a) * .6, ly: math.sin(a) * .6);
    }
  }),
  Scene('Çiçek', 'Lavanta', (p) {
    p.gradient(0xF6E2C4, 0xA8BC88);
    for (var k = 0; k < 9; k++) {
      final x = 40.0 + k * 50;
      p.line(x, 340, x + 8, 120, 0x5C7A48, 3);
      for (var j = 0; j < 12; j++) {
        p.ball(x + 8 + (j.isEven ? -7 : 7), 70.0 + j * 13, 10, 9, 0xB49AE0, 0x5A3E9A);
      }
    }
  }),
  Scene('Çiçek', 'Ayçiçeği', (p) {
    p.gradient(0x7CB8E8, 0xD8ECF8);
    p.line(240, 180, 250, 360, 0x3E7A2C, 12);
    p.flower(240, 165, 165, 18, 0xFFD83A, 0xE08A10, 0x6A3A14);
    p.ball(240, 165, 62, 62, 0x7A4A20, 0x2E1808);
  }),
  Scene('Çiçek', 'Lale tarlası', (p) {
    p.gradient(0xBFDDF0, 0x3F6E2E);
    for (var i = 0; i < 70; i++) {
      final y = 130 + i * 3.1, s = 8 + i * .35;
      p.ball(p.r(0, 480), y, s, s * 1.3, [0xF05A5A, 0xF8C840, 0xF09AC0, 0xFFFFFF][i % 4], [0x9A1C28, 0xC08010, 0xB04A80, 0xC8C8D0][i % 4]);
    }
  }),
  Scene('Yazı', 'Koyu yazı', (p) {
    p.gradient(0xFDFBF5, 0xF2EADA);
    p.text('ELIF', 60, 60, 0x2A2A2A, scale: 3);
    p.text('2026', 110, 220, 0xA64D69, scale: 2);
  }, noise: 2),
  Scene('Yazı', 'Açık yazı', (p) {
    p.gradient(0x24364C, 0x101820);
    p.text('Anna', 60, 60, 0xF6E6B0, scale: 3);
    p.text('& Tom', 110, 220, 0xFFFFFF, scale: 2);
  }, noise: 2),
  Scene('Yazı', 'Çiçekli yazı', (p) {
    p.gradient(0xF4ECF4, 0xE8DCEC);
    for (final (x, y) in const [(60.0, 60.0), (420.0, 60.0), (60.0, 300.0), (420.0, 300.0)]) {
      p.flower(x, y, 55, 6, 0xF4A8B8, 0xB84A6C, 0xF8D860);
    }
    p.text('HOME', 95, 135, 0x3A5A48, scale: 2);
  }),
  Scene('Yazı', 'Küçük yazı', (p) {
    p.gradient(0xFFFFFF, 0xF4F4F4);
    p.text('Sweet home', 70, 70, 0x305080);
    p.text('est. 2014', 130, 160, 0x305080);
    p.text('Anna + Leo', 100, 250, 0xB03040);
  }, noise: 2),
  Scene('İnce çizgi', 'Tekne', (p) {
    p.gradient(0xCFE8F4, 0x3A78A8);
    p.poly([(120, 260), (370, 260), (330, 310), (160, 310)], 0xB0452E);
    p.line(240, 60, 240, 260, 0x3A2A1C, 3);
    p.poly([(250, 70), (250, 240), (360, 240)], 0xFBF8F0);
    for (var i = 0; i < 6; i++) {
      p.line(240, 60, 120.0 + i * 50, 260, 0x55483C, 1.2);
    }
  }),
  Scene('İnce çizgi', 'Dallar', (p) {
    p.gradient(0xFFE2C0, 0xF09A78);
    void branch(double x, double y, double a, double len, double t) {
      if (len < 8) return;
      final x2 = x + math.cos(a) * len, y2 = y + math.sin(a) * len;
      p.line(x, y, x2, y2, 0x2C1C1C, t);
      branch(x2, y2, a - p.r(.25, .6), len * .74, t * .7);
      branch(x2, y2, a + p.r(.25, .6), len * .74, t * .7);
    }

    branch(240, 350, -math.pi / 2, 85, 10);
  }),
  Scene('İnce çizgi', 'Bisiklet', (p) {
    p.gradient(0xF4F0E6, 0xDCD2BE);
    for (final x in [140, 340]) {
      for (var k = 0; k < 3; k++) {
        img.drawCircle(p.im, x: x, y: 240, radius: 78 - k, color: p.c(0x2A2A2E), antialias: true);
      }
      for (var k = 0; k < 8; k++) {
        p.line(x.toDouble(), 240, x + 76 * math.cos(k * math.pi / 4), 240 + 76 * math.sin(k * math.pi / 4), 0x8A8A90, 1);
      }
    }
    for (final (a, b, c, d) in const [
      (140.0, 240.0, 200.0, 140.0),
      (200.0, 140.0, 310.0, 140.0),
      (310.0, 140.0, 235.0, 240.0),
      (235.0, 240.0, 140.0, 240.0),
      (200.0, 140.0, 235.0, 240.0),
      (300.0, 100.0, 340.0, 240.0),
    ]) {
      p.line(a, b, c, d, 0xC03A3A, 5);
    }
  }),
  Scene('İnce çizgi', 'Geometrik', (p) {
    p.gradient(0xFFFFFF, 0xFFFFFF);
    for (var i = 0; i < 9; i++) {
      p.line(0, i * 45.0, 480, 360 - i * 45.0, [0x1E6A8A, 0xC84A3A, 0x3A8A4A][i % 3], 2);
      p.line(i * 60.0, 0, 480 - i * 60.0, 360, 0x303030, 1);
    }
  }, noise: 0),
  Scene('Soluk', 'Sisli tepeler', (p) {
    p.gradient(0xF4F2EE, 0xE2E6E6);
    for (var k = 0; k < 4; k++) {
      p.poly([
        (0, 360),
        for (var x = 0; x <= 480; x += 20) (x.toDouble(), 150 + k * 50 + 26 * math.sin(x / (55 + k * 14) + k * 2)),
        (480, 360),
      ], [0xD8DEDE, 0xCAD4D2, 0xBAC8C4, 0xA8BAB2][k]);
    }
  }),
  Scene('Soluk', 'Bebek pastel', (p) {
    p.gradient(0xFBF1EE, 0xF3E6EA);
    p.ball(240, 190, 95, 105, 0xF8E0D4, 0xEBC6B8);
    p.ball(240, 110, 100, 50, 0xEFF4F8, 0xD2E0EA);
    for (final s in [-1, 1]) {
      p.line(240 + s * 22.0, 195, 240 + s * 52.0, 195, 0xB89A90, 3);
      p.ball(240 + s * 58.0, 225, 17, 12, 0xF4C6C4, 0xEFC4BC);
    }
    p.ball(240, 240, 15, 6, 0xE6A8A4, 0xD89490);
  }),
  Scene('Soluk', 'Kumsal', (p) {
    p.gradient(0xEAF4F8, 0xF4ECDC);
    p.poly(const [(0, 190), (480, 170), (480, 250), (0, 240)], 0xD0E6EA);
    p.poly(const [(0, 238), (480, 248), (480, 360), (0, 360)], 0xF0E4CC);
    for (var i = 0; i < 30; i++) {
      p.ball(p.r(0, 480), p.r(265, 355), 5, 3, 0xE2D2B4, 0xD4C2A2);
    }
  }),
  Scene('Soluk', 'Beyaz güller', (p) {
    p.gradient(0xEDEFE8, 0xDDE2D6);
    for (final (x, y, s) in const [(150.0, 150.0, 85.0), (320.0, 130.0, 75.0), (240.0, 265.0, 85.0)]) {
      for (var i = 0; i < 7; i++) {
        final d = s - i * 10;
        p.ball(
          x + math.cos(i * 2.4) * d * .3,
          y + math.sin(i * 2.4) * d * .3,
          d,
          d * .85,
          0xFFFFFF,
          0xD6D2CC,
          lx: math.cos(i * 2.4) * .6,
          ly: math.sin(i * 2.4) * .6,
        );
      }
    }
  }),
  Scene('Kontrast', 'Siluet', (p) {
    p.gradient(0xFFB040, 0xC82850);
    p.ball(330, 190, 60, 60, 0xFFF4C8, 0xFFE080);
    p.poly(const [(0, 300), (90, 240), (180, 290), (260, 230), (350, 295), (480, 250), (480, 360), (0, 360)], 0x0C0810);
    p.poly(const [(90, 250), (120, 90), (150, 250)], 0x0C0810);
  }),
  Scene('Kontrast', 'Satranç', (p) {
    p.gradient(0xFFFFFF, 0xFFFFFF);
    for (var y = 0; y < 6; y++) {
      for (var x = 0; x < 8; x++) {
        if ((x + y).isOdd) p.poly([(x * 60.0, y * 60.0), (x * 60.0 + 59, y * 60.0), (x * 60.0 + 59, y * 60.0 + 59), (x * 60.0, y * 60.0 + 59)], 0x000000);
      }
    }
    p.ball(240, 180, 90, 90, 0xF03030, 0x701010);
  }, noise: 0),
  Scene('Kontrast', 'Gece şehri', (p) {
    p.gradient(0x0A1030, 0x402050);
    for (var i = 0; i < 12; i++) {
      final x = i * 40.0, h = p.r(90, 260);
      p.poly([(x, 360), (x, 360 - h), (x + 36, 360 - h), (x + 36, 360)], 0x0A0A14);
      for (var y = 360 - h + 10; y < 350; y += 18) {
        for (var k = 0; k < 3; k++) {
          if (p.r(0, 1) > .45) p.poly([(x + 5 + k * 11, y), (x + 11 + k * 11, y), (x + 11 + k * 11, y + 9), (x + 5 + k * 11, y + 9)], 0xFFD870);
        }
      }
    }
  }),
  Scene('Kontrast', 'Canlı balonlar', (p) {
    p.gradient(0x3AA0F0, 0xC8ECFF);
    for (final (i, a) in const [(110.0, 110.0), (230.0, 80.0), (350.0, 120.0), (170.0, 200.0), (300.0, 205.0)].indexed) {
      p.line(a.$1, a.$2, 240, 350, 0xF8F8F8, 1.5);
      p.ball(a.$1, a.$2, 50, 60, [0xFF5040, 0xFFE030, 0x40E070, 0xC050F0, 0xFF90C0][i], [0x901010, 0xC08000, 0x087030, 0x501080, 0xB02868][i]);
    }
  }),
];

/// Hücre renklerinden küçük resim (hücre başına [s] piksel).
img.Image _render(PatternResult r, int s) {
  final o = img.Image(width: r.cols * s, height: r.rows * s);
  for (var y = 0; y < r.rows * s; y++) {
    for (var x = 0; x < r.cols * s; x++) {
      final c = r.grid.at(x ~/ s, y ~/ s);
      final rgb = c == kEmptyCell ? 0xFFFFFF : r.palette[c].rgb;
      o.setPixelRgb(x, y, rgb >> 16 & 255, rgb >> 8 & 255, rgb & 255);
    }
  }
  return o;
}

/// Kaynak (ızgaraya indirgenmiş) ile desenin yerel yapısı ne kadar örtüşüyor: komşu hücreler
/// arası belirgin açıklık değişimlerinin (ΔL > 12) desende de kalan oranı.
double _edgeKept(PatternResult r) {
  double l(int i) => rgbIntToLab(r.sourceRgb8[i * 3] << 16 | r.sourceRgb8[i * 3 + 1] << 8 | r.sourceRgb8[i * 3 + 2]).l;
  double p(int i) => rgbIntToLab(r.palette[r.grid.cells[i]].rgb).l;
  var all = 0, kept = 0;
  for (var y = 0; y < r.rows; y++) {
    for (var x = 0; x + 1 < r.cols; x++) {
      final i = y * r.cols + x;
      final d = l(i + 1) - l(i);
      if (d.abs() < 12) continue;
      all++;
      final e = p(i + 1) - p(i);
      if (e * d > 0 && e.abs() >= d.abs() * .5) kept++;
    }
  }
  return all == 0 ? 1 : kept / all;
}

typedef Row = ({String group, String name, List<List<num>> m, int ms, List<int> png});

Row _evaluate(int i) {
  final s = scenes[i];
  final p = Painter(1000 + i * 77);
  s.draw(p);
  var im = p.im;
  if (s.blur > 0) im = img.gaussianBlur(im, radius: s.blur);
  final rgba = im.convert(numChannels: 4);
  if (s.noise > 0) {
    for (final px in rgba) {
      final n = p.r(-1.0 * s.noise, 1.0 * s.noise);
      px.setRgb((px.r + n).clamp(0, 255), (px.g + n).clamp(0, 255), (px.b + n).clamp(0, 255));
    }
  }
  final src = RgbaImage(_w, _h, rgba.getBytes(order: img.ChannelOrder.rgba));
  final m = <List<num>>[];
  final strip = img.Image(width: 4 * 244, height: 182)..clear(img.ColorRgb8(255, 255, 255));
  img.compositeImage(strip, img.copyResize(im, width: 240, interpolation: img.Interpolation.average), dstX: 2, dstY: 1);
  final sw = Stopwatch()..start();
  for (final level in CleanupLevel.values) {
    final r = generatePatterns(
      PatternRequest(image: src, cols: 80, rows: 60, maxColors: 20, catalog: demoCatalog.threads, cleanup: level),
    )[PaletteMode.detailed]!;
    m.add([r.palette.length, r.meanDeltaE, r.p95DeltaE, r.stats.isolated, _edgeKept(r) * 100]);
    img.compositeImage(strip, _render(r, 3), dstX: 2 + 244 * m.length, dstY: 1);
  }
  return (group: s.group, name: s.name, m: m, ms: sw.elapsedMilliseconds, png: img.encodePng(strip));
}

Future<void> main() async {
  final rows = List<Row?>.filled(scenes.length, null);
  var next = 0;
  Future<void> worker() async {
    while (next < scenes.length) {
      final i = next++;
      rows[i] = await Isolate.run(() => _evaluate(i));
    }
  }

  await Future.wait([for (var k = 0; k < 4; k++) worker()]);
  const perCol = 16;
  final sheet = img.Image(width: 976 * 2 + 12, height: 182 * perCol)..clear(img.ColorRgb8(255, 255, 255));
  final md = StringBuffer('''
# Motor değerlendirmesi

`dart run tool/engine_eval.dart` çıktısı. ${scenes.length} özgün örnek kodla çizilir (grenli ve hafif bulanık), 80 × 60 ilmek ve en çok 20 renkle demo kataloğa eşlenir. Harici fotoğraf veya rakip görseli kullanılmaz.

- **ΔE ort. / %95:** kaynak hücre ile iplik rengi arasındaki CIEDE2000 farkı (dengeli temizleme).
- **İzole:** dört yanında aynı renk bulunmayan tek ilmek sayısı, ayrıntılı → dengeli → kolay.
- **Kenar:** kaynakta belirgin açıklık değişimlerinin desende kalan yüzdesi, aynı sırayla.

![Kaynak, ayrıntılı, dengeli, kolay](engine_eval.png)

| Grup | Örnek | Renk | ΔE ort. | ΔE %95 | İzole | Kenar % |
| --- | --- | --- | --- | --- | --- | --- |
''');
  String f(num v, [int d = 1]) => v.toStringAsFixed(d).replaceAll('.', ',');
  for (final (i, r) in rows.indexed) {
    img.compositeImage(sheet, img.decodePng(r!.png as dynamic)!, dstX: i ~/ perCol * 988, dstY: i % perCol * 182);
    final m = r.m;
    md.writeln(
      '| ${r.group} | ${r.name} | ${m[1][0]} | ${f(m[1][1])} | ${f(m[1][2])} | ${m.map((x) => x[3]).join(' → ')} | ${m.map((x) => f(x[4], 0)).join(' → ')} |',
    );
  }
  File('docs/engine_eval.png').writeAsBytesSync(img.encodePng(sheet));
  File('docs/ENGINE_EVAL.md').writeAsStringSync(md.toString());
  stdout.write(md);
  stdout.writeln('toplam ${rows.fold<int>(0, (a, r) => a + r!.ms)} ms motor süresi');
}
