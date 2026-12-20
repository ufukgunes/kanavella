import 'dart:math' as math;

import 'inventory.dart';

/// İplik tüketim tahmini ayarları. Kalibrasyon yoksa sonuç kaba tahmindir.
class UsageCalibration {
  const UsageCalibration({this.metersPer100Stitches, this.strandsUsed = 2, this.wastePct = 10, this.backTravelFactor = 1.0, this.startEndAllowanceM = 0.3});

  /// Kullanıcının 100 çarpıda harcadığı demet uzunluğu (m). Null = kalibre değil.
  final double? metersPer100Stitches;

  /// İşlemede kullanılan kat sayısı.
  final int strandsUsed;

  /// Kayıp payı (yüzde).
  final double wastePct;

  /// Geometrik modelde arka geçişin ön çaprazlara oranı (kullanıcı düzenler).
  final double backTravelFactor;

  /// Geometrik modelde her renk için başlangıç + bitiş payı (m, demet).
  final double startEndAllowanceM;

  bool get isCalibrated => metersPer100Stitches != null && metersPer100Stitches! > 0;

  Map<String, Object?> toJson() => {
    'metersPer100Stitches': metersPer100Stitches,
    'strandsUsed': strandsUsed,
    'wastePct': wastePct,
    'backTravelFactor': backTravelFactor,
    'startEndAllowanceM': startEndAllowanceM,
  };

  static UsageCalibration fromJson(Map<String, Object?>? j) {
    if (j == null) return const UsageCalibration();
    return UsageCalibration(
      metersPer100Stitches: (j['metersPer100Stitches'] as num?)?.toDouble(),
      strandsUsed: (j['strandsUsed'] as num?)?.toInt() ?? 2,
      wastePct: (j['wastePct'] as num?)?.toDouble() ?? 10,
      backTravelFactor: (j['backTravelFactor'] as num?)?.toDouble() ?? 1.0,
      startEndAllowanceM: (j['startEndAllowanceM'] as num?)?.toDouble() ?? 0.3,
    );
  }

  UsageCalibration copyWith({
    double? metersPer100Stitches,
    bool clearCalibration = false,
    int? strandsUsed,
    double? wastePct,
    double? backTravelFactor,
    double? startEndAllowanceM,
  }) => UsageCalibration(
    metersPer100Stitches: clearCalibration ? null : (metersPer100Stitches ?? this.metersPer100Stitches),
    strandsUsed: strandsUsed ?? this.strandsUsed,
    wastePct: wastePct ?? this.wastePct,
    backTravelFactor: backTravelFactor ?? this.backTravelFactor,
    startEndAllowanceM: startEndAllowanceM ?? this.startEndAllowanceM,
  );
}

/// Önde iki çapraz için geometrik uzunluk (mm): 2 × √2 × 25,4 / count.
double frontCrossLengthMm(double count) => 2 * math.sqrt2 * 25.4 / count;

enum EstimateKind { calibrated, geometric }

/// Bir renk için ihtiyaç (tek kat eşdeğer metre).
class ThreadNeed {
  const ThreadNeed({required this.stitches, required this.singleStrandMeters, required this.kind});
  final int stitches;
  final double singleStrandMeters;
  final EstimateKind kind;
}

ThreadNeed estimateNeed({required int stitches, required double count, required UsageCalibration cal}) {
  final waste = 1 + cal.wastePct / 100;
  if (cal.isCalibrated) {
    // Demet uzunluğu × (çarpı / 100) × kat × (1 + pay). Kat ve pay bir kez uygulanır.
    final m = cal.metersPer100Stitches! * (stitches / 100) * cal.strandsUsed * waste;
    return ThreadNeed(stitches: stitches, singleStrandMeters: m, kind: EstimateKind.calibrated);
  }
  final frontM = frontCrossLengthMm(count) / 1000 * stitches;
  final backM = frontM * cal.backTravelFactor;
  final bundle = frontM + backM + (stitches > 0 ? cal.startEndAllowanceM : 0);
  final m = bundle * cal.strandsUsed * waste;
  return ThreadNeed(stitches: stitches, singleStrandMeters: m, kind: EstimateKind.geometric);
}

enum StockState { enough, short, unknownStock, notOwned }

/// Alışveriş satırı. Bilinmeyen stok sıfırdan ayrı tutulur; bilinmeyen fiyat bedava sayılmaz.
class ShoppingLine {
  const ShoppingLine({required this.need, required this.state, this.haveMeters, this.shortfallMeters, this.skeinsToBuy, this.unitPrice, this.currency});

  final ThreadNeed need;
  final StockState state;
  final double? haveMeters;
  final double? shortfallMeters;

  /// Null = kapasite tanımsız; kesin adet verilemez.
  final int? skeinsToBuy;
  final double? unitPrice;
  final String? currency;

  bool get priceKnown => unitPrice != null;
  double? get cost => (skeinsToBuy != null && unitPrice != null) ? skeinsToBuy! * unitPrice! : null;
}

ShoppingLine shoppingFor(ThreadNeed need, InventoryEntry? inv, {double? defaultCapacityM}) {
  if (inv == null || !inv.owned) {
    final cap = inv?.skeinCapacityM ?? defaultCapacityM;
    return ShoppingLine(
      need: need,
      state: StockState.notOwned,
      haveMeters: 0,
      shortfallMeters: need.singleStrandMeters,
      skeinsToBuy: cap == null ? null : skeinsToBuy(need.singleStrandMeters, 0, cap),
      unitPrice: inv?.unitPrice,
      currency: inv?.currency,
    );
  }
  final have = inv.stockMeters;
  final cap = inv.skeinCapacityM ?? defaultCapacityM;
  if (have == null) {
    return ShoppingLine(need: need, state: StockState.unknownStock, unitPrice: inv.unitPrice, currency: inv.currency);
  }
  final short = math.max(0.0, need.singleStrandMeters - have);
  return ShoppingLine(
    need: need,
    state: short > 1e-9 ? StockState.short : StockState.enough,
    haveMeters: have,
    shortfallMeters: short,
    skeinsToBuy: cap == null ? null : skeinsToBuy(need.singleStrandMeters, have, cap),
    unitPrice: inv.unitPrice,
    currency: inv.currency,
  );
}

/// Bir paletin alışveriş özeti. Bilinmeyen miktar ve fiyat ayrı sayılır; hiçbiri sıfır kabul edilmez.
class ShoppingSummary {
  ShoppingSummary._(this.missing, this.short, this.unknownStock, this.enough, this.totals, this.unknownPrice);

  factory ShoppingSummary.of(Iterable<ShoppingLine> lines) {
    var missing = 0, short = 0, unknown = 0, enough = 0, unknownPrice = 0;
    final totals = <String, double>{};
    for (final s in lines) {
      switch (s.state) {
        case StockState.notOwned:
          missing++;
        case StockState.short:
          short++;
        case StockState.unknownStock:
          unknown++;
          continue;
        case StockState.enough:
          enough++;
          continue;
      }
      final cost = s.cost;
      if (cost == null) {
        unknownPrice++;
      } else {
        totals[s.currency ?? ''] = (totals[s.currency ?? ''] ?? 0) + cost;
      }
    }
    return ShoppingSummary._(missing, short, unknown, enough, totals, unknownPrice);
  }

  final int missing;
  final int short;
  final int unknownStock;
  final int enough;

  /// Para birimine göre, yalnız adedi ve fiyatı bilinen kalemler.
  final Map<String, double> totals;

  /// Alınacak ama fiyatı veya adedi bilinmeyen kalem sayısı.
  final int unknownPrice;

  bool get anyToBuy => missing + short > 0;
}

/// Alınacak adet = ceil(max(0, ihtiyaç − mevcut) / çile kapasitesi).
int skeinsToBuy(double needM, double haveM, double capacityM) {
  final short = math.max(0.0, needM - haveM);
  if (short <= 1e-9) return 0;
  return (short / capacityM - 1e-9).ceil();
}
