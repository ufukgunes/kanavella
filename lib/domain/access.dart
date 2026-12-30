import 'fabric.dart';

/// Ücretsiz / Pro sınırları (şartname §10).
class AccessLimits {
  const AccessLimits({
    required this.maxActiveProjects,
    required this.maxAxis,
    required this.maxColors,
    required this.maxInventory,
    required this.canSaveAlternativePalettes,
    required this.advancedCleanup,
    required this.protectMask,
    required this.largePrintPdf,
    required this.shoppingCsv,
    required this.fullVideo,
  });

  /// null = sabit kota yok.
  final int? maxActiveProjects;
  final int maxAxis;
  final int maxColors;
  final int? maxInventory;
  final bool canSaveAlternativePalettes;
  final bool advancedCleanup;
  final bool protectMask;
  final bool largePrintPdf;
  final bool shoppingCsv;

  /// İlerleme videosu her uzunlukta ve yüksek çözünürlükte dosyaya çevrilir; ücretsizde kısa örnek.
  final bool fullVideo;

  static const free = AccessLimits(
    maxActiveProjects: 1,
    maxAxis: 60,
    maxColors: 15,
    maxInventory: 15,
    canSaveAlternativePalettes: false,
    advancedCleanup: false,
    protectMask: false,
    largePrintPdf: false,
    shoppingCsv: false,
    fullVideo: false,
  );

  static const pro = AccessLimits(
    maxActiveProjects: null,
    maxAxis: 500,
    maxColors: 120,
    maxInventory: null,
    canSaveAlternativePalettes: true,
    advancedCleanup: true,
    protectMask: true,
    largePrintPdf: true,
    shoppingCsv: true,
    fullVideo: true,
  );

  static AccessLimits forPro(bool isPro) => isPro ? pro : free;
}

/// Pro gerektiren nedenler.
enum ProReason { size, colors, activeProjects, inventory, alternativePalette, advancedCleanup, protectMask, pdfExtras, shoppingCsv, video }

/// Bir desen ayarının ücretsiz sınırlara uyup uymadığını kontrol eder.
List<ProReason> proReasonsFor({
  required AccessLimits limits,
  required int width,
  required int height,
  required int colors,
  bool alternativePalette = false,
  bool advancedCleanup = false,
  bool usesProtectMask = false,
}) {
  final r = <ProReason>[];
  if (width > limits.maxAxis || height > limits.maxAxis) r.add(ProReason.size);
  if (colors > limits.maxColors) r.add(ProReason.colors);
  if (alternativePalette && !limits.canSaveAlternativePalettes) r.add(ProReason.alternativePalette);
  if (advancedCleanup && !limits.advancedCleanup) r.add(ProReason.advancedCleanup);
  if (usesProtectMask && !limits.protectMask) r.add(ProReason.protectMask);
  return r;
}

/// Oranı koruyarak ücretsiz sınıra indirilmiş boyut.
(int, int) fitToAxisLimit(int width, int height, int maxAxis) {
  if (width <= maxAxis && height <= maxAxis) return (width, height);
  final scale = maxAxis / (width > height ? width : height);
  int w = (width * scale).floor();
  int h = (height * scale).floor();
  if (w < 1) w = 1;
  if (h < 1) h = 1;
  if (w > maxAxis) w = maxAxis;
  if (h > maxAxis) h = maxAxis;
  return (w, h);
}

/// "Ücretsiz sınıra indir" (şartname §10, K02): kadraj oranı korunur, genişlik
/// ve orandan hesaplanan yükseklik her eksende [limits.maxAxis] içine, renk
/// sayısı [limits.maxColors] içine iner. Kaynak fotoğraf ve kadraj değişmez;
/// desen bu değerlerle yeniden üretilir.
({int width, int height, int colors}) fitSettingsToLimits({required int width, required double aspect, required int colors, required AccessLimits limits}) {
  var (w, _) = fitToAxisLimit(width, otherAxis(width, aspect), limits.maxAxis);
  while (w > 1 && otherAxis(w, aspect) > limits.maxAxis) {
    w--;
  }
  return (width: w, height: otherAxis(w, aspect), colors: colors > limits.maxColors ? limits.maxColors : colors);
}
