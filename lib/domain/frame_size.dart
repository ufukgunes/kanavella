import 'dart:math' as math;

/// Kullanıcının çerçevesi: desenin görüneceği iç ölçü (cm). Kırpma ekranında kadrajın oranını,
/// kurulumda desenin aşmayacağı boyutu belirler.
class FrameSize {
  const FrameSize(this.widthCm, this.heightCm);

  final double widthCm;
  final double heightCm;

  static const minCm = 1.0;
  static const maxCm = 250.0;

  /// Bir kenar öbürünün en çok bu kadar katı olabilir; daha ince kadraj ekranda kullanılamaz.
  static const maxRatio = 10.0;

  double get aspect => widthCm / heightCm;

  /// Öbür kenar [otherCm] iken bir kenarın alabileceği en küçük ve en büyük değer.
  static (double, double) range([double? otherCm]) =>
      otherCm == null ? (minCm, maxCm) : (math.max(minCm, otherCm / maxRatio), math.min(maxCm, otherCm * maxRatio));

  /// Birim çevirmenin yuvarlama payı (inçten cm'ye) sınırdaki değeri dışarıda bırakmasın.
  static bool within(double cm, (double, double) range) => cm >= range.$1 - 1e-6 && cm <= range.$2 + 1e-6;

  bool get valid => within(widthCm, range()) && within(heightCm, range(widthCm));

  Map<String, Object?> toJson() => {'w': widthCm, 'h': heightCm};

  /// Bozuk veya sınır dışı kayıt yok sayılır; kadraj yine de açılır.
  static FrameSize? fromJson(Object? j) {
    if (j is! Map) return null;
    final w = j['w'], h = j['h'];
    if (w is! num || h is! num) return null;
    final f = FrameSize(w.toDouble(), h.toDouble());
    return f.valid ? f : null;
  }

  @override
  bool operator ==(Object other) => other is FrameSize && other.widthCm == widthCm && other.heightCm == heightCm;

  @override
  int get hashCode => Object.hash(widthCm, heightCm);
}
