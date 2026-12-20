import 'dart:math' as math;
import 'dart:typed_data';

/// sRGB 8-bit → doğrusal [0,1] tablosu.
final Float64List kSrgbToLinear = () {
  final t = Float64List(256);
  for (var i = 0; i < 256; i++) {
    final c = i / 255.0;
    t[i] = c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }
  return t;
}();

double linearToSrgbUnit(double l) {
  if (l <= 0) return 0;
  if (l >= 1) return 1;
  return l <= 0.0031308 ? 12.92 * l : 1.055 * math.pow(l, 1 / 2.4) - 0.055;
}

int linearToSrgb8(double l) => (linearToSrgbUnit(l) * 255 + 0.5).floor().clamp(0, 255);

// D65 referans beyazı.
const double _xn = 0.95047;
const double _yn = 1.0;
const double _zn = 1.08883;
const double _eps = 216 / 24389; // (6/29)^3
const double _kappa = 24389 / 27;

double _f(double t) => t > _eps ? _cbrt(t) : (_kappa * t + 16) / 116;

double _cbrt(double x) => x < 0 ? -math.pow(-x, 1 / 3).toDouble() : math.pow(x, 1 / 3).toDouble();

/// CIELAB değeri.
class Lab {
  const Lab(this.l, this.a, this.b);
  final double l;
  final double a;
  final double b;

  @override
  String toString() => 'Lab(${l.toStringAsFixed(3)}, ${a.toStringAsFixed(3)}, ${b.toStringAsFixed(3)})';
}

/// Doğrusal RGB → CIELAB (D65).
Lab linearRgbToLab(double r, double g, double b) {
  final x = 0.4124564 * r + 0.3575761 * g + 0.1804375 * b;
  final y = 0.2126729 * r + 0.7151522 * g + 0.0721750 * b;
  final z = 0.0193339 * r + 0.1191920 * g + 0.9503041 * b;
  final fx = _f(x / _xn);
  final fy = _f(y / _yn);
  final fz = _f(z / _zn);
  return Lab(116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz));
}

Lab srgb8ToLab(int r, int g, int b) => linearRgbToLab(kSrgbToLinear[r], kSrgbToLinear[g], kSrgbToLinear[b]);

Lab rgbIntToLab(int rgb) => srgb8ToLab((rgb >> 16) & 0xFF, (rgb >> 8) & 0xFF, rgb & 0xFF);

double deltaE76Sq(double l1, double a1, double b1, double l2, double a2, double b2) {
  final dl = l1 - l2, da = a1 - a2, db = b1 - b2;
  return dl * dl + da * da + db * db;
}

const double _deg = math.pi / 180;
final double _pow25_7 = math.pow(25, 7).toDouble();

/// CIEDE2000 renk farkı (kL = kC = kH = 1). Sharma, Wu, Dalal (2005).
double deltaE00(double l1, double a1, double b1, double l2, double a2, double b2) {
  final c1 = math.sqrt(a1 * a1 + b1 * b1);
  final c2 = math.sqrt(a2 * a2 + b2 * b2);
  final cBar = (c1 + c2) / 2;
  final cBar7 = math.pow(cBar, 7).toDouble();
  final g = 0.5 * (1 - math.sqrt(cBar7 / (cBar7 + _pow25_7)));
  final a1p = (1 + g) * a1;
  final a2p = (1 + g) * a2;
  final c1p = math.sqrt(a1p * a1p + b1 * b1);
  final c2p = math.sqrt(a2p * a2p + b2 * b2);

  double hp(double bb, double ap) {
    if (bb == 0 && ap == 0) return 0;
    var h = math.atan2(bb, ap) / _deg;
    if (h < 0) h += 360;
    return h;
  }

  final h1p = hp(b1, a1p);
  final h2p = hp(b2, a2p);

  final dLp = l2 - l1;
  final dCp = c2p - c1p;

  double dhp;
  if (c1p * c2p == 0) {
    dhp = 0;
  } else {
    dhp = h2p - h1p;
    if (dhp > 180) {
      dhp -= 360;
    } else if (dhp < -180) {
      dhp += 360;
    }
  }
  final dHp = 2 * math.sqrt(c1p * c2p) * math.sin(dhp * _deg / 2);

  final lBarP = (l1 + l2) / 2;
  final cBarP = (c1p + c2p) / 2;

  double hBarP;
  if (c1p * c2p == 0) {
    hBarP = h1p + h2p;
  } else if ((h1p - h2p).abs() <= 180) {
    hBarP = (h1p + h2p) / 2;
  } else if (h1p + h2p < 360) {
    hBarP = (h1p + h2p + 360) / 2;
  } else {
    hBarP = (h1p + h2p - 360) / 2;
  }

  final t =
      1 -
      0.17 * math.cos((hBarP - 30) * _deg) +
      0.24 * math.cos((2 * hBarP) * _deg) +
      0.32 * math.cos((3 * hBarP + 6) * _deg) -
      0.20 * math.cos((4 * hBarP - 63) * _deg);

  final dTheta = 30 * math.exp(-math.pow((hBarP - 275) / 25, 2));
  final cBarP7 = math.pow(cBarP, 7).toDouble();
  final rc = 2 * math.sqrt(cBarP7 / (cBarP7 + _pow25_7));
  final lm50 = (lBarP - 50) * (lBarP - 50);
  final sl = 1 + (0.015 * lm50) / math.sqrt(20 + lm50);
  final sc = 1 + 0.045 * cBarP;
  final sh = 1 + 0.015 * cBarP * t;
  final rt = -math.sin(2 * dTheta * _deg) * rc;

  final lt = dLp / sl;
  final ct = dCp / sc;
  final ht = dHp / sh;
  return math.sqrt(lt * lt + ct * ct + ht * ht + rt * ct * ht);
}

double deltaE00Lab(Lab x, Lab y) => deltaE00(x.l, x.a, x.b, y.l, y.a, y.b);

/// WCAG göreli parlaklık ve kontrast oranı (arayüz renk kontrolü için).
double relativeLuminance(int rgb) {
  final r = kSrgbToLinear[(rgb >> 16) & 0xFF];
  final g = kSrgbToLinear[(rgb >> 8) & 0xFF];
  final b = kSrgbToLinear[rgb & 0xFF];
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double contrastRatio(int rgb1, int rgb2) {
  final l1 = relativeLuminance(rgb1);
  final l2 = relativeLuminance(rgb2);
  final hi = math.max(l1, l2), lo = math.min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}
