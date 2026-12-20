import 'grid.dart';

/// Kırpılmış kadraja göre (0–1) odak bölgesi: göz, yüz veya yazı gibi temizlemenin
/// değiştirmemesi gereken alan (şartname §3 "odak bölgesini koru"). Desen ızgarasıyla
/// aynı kadrajı kullandığı için her boyutta aynı yere düşer.
class FocusRegion {
  const FocusRegion(this.left, this.top, this.width, this.height);

  static const initial = FocusRegion(0.3, 0.25, 0.4, 0.4);
  static const minSide = 0.05;

  final double left;
  final double top;
  final double width;
  final double height;

  double get right => left + width;
  double get bottom => top + height;

  /// Merkezi bölgenin içinde kalan hücreler. Bölge tek hücreden küçükse merkezindeki
  /// hücre işaretlenir; korunan alan hiçbir zaman sessizce kaybolmaz.
  BitMask toMask(int cols, int rows) {
    final m = BitMask(cols * rows);
    var any = false;
    for (var y = 0; y < rows; y++) {
      final cy = (y + 0.5) / rows;
      if (cy < top || cy >= bottom) continue;
      for (var x = 0; x < cols; x++) {
        final cx = (x + 0.5) / cols;
        if (cx < left || cx >= right) continue;
        m[y * cols + x] = true;
        any = true;
      }
    }
    if (!any && cols > 0 && rows > 0) {
      final x = ((left + width / 2) * cols).floor().clamp(0, cols - 1);
      final y = ((top + height / 2) * rows).floor().clamp(0, rows - 1);
      m[y * cols + x] = true;
    }
    return m;
  }

  /// Kenarları kadraj içinde ve en az [minSide] tutar.
  FocusRegion clamped() {
    final w = width.clamp(minSide, 1.0);
    final h = height.clamp(minSide, 1.0);
    return FocusRegion(left.clamp(0.0, 1.0 - w), top.clamp(0.0, 1.0 - h), w, h);
  }

  /// Kaydırma (kadraj oranında) ve merkez çevresinde ölçekleme.
  FocusRegion moved(double dx, double dy) => FocusRegion(left + dx, top + dy, width, height).clamped();

  FocusRegion scaled(double k) {
    final cx = left + width / 2, cy = top + height / 2;
    final w = (width * k).clamp(minSide, 1.0), h = (height * k).clamp(minSide, 1.0);
    return FocusRegion(cx - w / 2, cy - h / 2, w, h).clamped();
  }

  Map<String, Object?> toJson() => {'l': left, 't': top, 'w': width, 'h': height};

  /// Geçersiz veya eksik değer null döner (bölge isteğe bağlıdır; yedekte bozuk değer
  /// desen verisini etkilemez).
  static FocusRegion? fromJson(Object? j) {
    if (j is! Map) return null;
    final v = [j['l'], j['t'], j['w'], j['h']];
    if (v.any((e) => e is! num || !e.toDouble().isFinite)) return null;
    final l = (v[0] as num).toDouble(), t = (v[1] as num).toDouble();
    final w = (v[2] as num).toDouble(), h = (v[3] as num).toDouble();
    if (l < 0 || t < 0 || w <= 0 || h <= 0 || l + w > 1 + 1e-9 || t + h > 1 + 1e-9) return null;
    return FocusRegion(l, t, w, h);
  }

  @override
  bool operator ==(Object other) => other is FocusRegion && other.left == left && other.top == top && other.width == width && other.height == height;

  @override
  int get hashCode => Object.hash(left, top, width, height);
}
