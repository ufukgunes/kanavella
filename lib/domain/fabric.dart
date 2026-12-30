import 'dart:math' as math;

enum LengthUnit { cm, inch }

const double kCmPerInch = 2.54;

/// Hazır kumaş sıklıkları (inç başına tam çarpı).
const List<double> kStandardCounts = [11, 14, 16, 18];

/// Kumaş ve ölçü hesapları. İçeride tamsayı ilmek; dışarıda cm veya inç.
class FabricCalc {
  const FabricCalc({required this.columns, required this.rows, required this.count, required this.marginCm});

  final int columns;
  final int rows;
  final double count;

  /// Her kenardaki kumaş payı (cm).
  final double marginCm;

  /// Bitmiş desen genişliği = sütun / count × 2,54 cm.
  double get patternWidthCm => finishedCm(columns, count);
  double get patternHeightCm => finishedCm(rows, count);

  /// Kesilecek kumaş = desen + 2 × pay. Çerçeve ölçüsüyle karıştırılmaz.
  double get fabricWidthCm => patternWidthCm + 2 * marginCm;
  double get fabricHeightCm => patternHeightCm + 2 * marginCm;

  /// Alışveriş için tam cm'ye yukarı yuvarlanmış öneri.
  int get shoppingWidthCm => roundUpCm(fabricWidthCm);
  int get shoppingHeightCm => roundUpCm(fabricHeightCm);

  /// Alışveriş önerisi seçili birimde: tam cm veya tam inç, hep yukarı yuvarlanır.
  int shoppingWidth(LengthUnit unit) => unit == LengthUnit.cm ? shoppingWidthCm : roundUpCm(fabricWidthCm / kCmPerInch);
  int shoppingHeight(LengthUnit unit) => unit == LengthUnit.cm ? shoppingHeightCm : roundUpCm(fabricHeightCm / kCmPerInch);

  static double finishedCm(int stitches, double count) => stitches / count * kCmPerInch;

  /// Kayan nokta gürültüsünü (25.240000000000002 gibi) yukarı yuvarlamaya taşımamak için tolerans.
  static int roundUpCm(double cm) => (cm - 1e-9).ceil();

  /// Fiziksel ölçüden ilmeğe: en yakın tam sayı; "bu çerçeveyi aşma" modunda aşağı yuvarla.
  static int stitchesForLength(double length, LengthUnit unit, double count, {bool noExceed = false}) {
    final inches = unit == LengthUnit.cm ? length / kCmPerInch : length;
    final exact = inches * count;
    final v = noExceed ? (exact + 1e-9).floor() : exact.round();
    return math.max(1, v);
  }

  /// "Bu ölçüyü aşma" iki eksende: oran korunurken [maxCols] ve [maxRows] sınırlarının ikisine de sığan en geniş desen.
  static int widthWithin({required int maxCols, required int maxRows, required double aspect}) {
    var w = math.max(1, math.min(maxCols, ((maxRows + 1) * aspect).floor()));
    while (w > 1 && otherAxis(w, aspect) > maxRows) {
      w--;
    }
    return w;
  }

  static double toUnit(double cm, LengthUnit unit) => unit == LengthUnit.cm ? cm : cm / kCmPerInch;
}

/// Oranı koruyarak diğer ekseni hesaplar.
int otherAxis(int stitches, double aspect) => math.max(1, (stitches / aspect).round());
