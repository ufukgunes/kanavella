import 'thread.dart';

/// Kullanıcının elindeki bir iplik kaydı.
///
/// "Elimde var" ([owned]) ile "bu desene yetecek kadar var" ayrı durumlardır.
/// [stockMeters] tek kat eşdeğer metredir; null = miktar bilinmiyor (sıfır değildir).
class InventoryEntry {
  const InventoryEntry({
    required this.brand,
    required this.code,
    this.name = '',
    this.rgb,
    this.owned = true,
    this.stockMeters,
    this.skeinLengthM,
    this.skeinStrands,
    this.separable = true,
    this.unitPrice,
    this.currency,
  });

  final String brand;
  final String code;
  final String name;

  /// Kullanıcı CSV'sinden gelen renk (katalogda yoksa).
  final int? rgb;
  final bool owned;
  final double? stockMeters;

  /// Bir çilenin uzunluğu (m) ve ayrılabilir kat sayısı.
  final double? skeinLengthM;
  final int? skeinStrands;
  final bool separable;
  final double? unitPrice;
  final String? currency;

  String get key => threadKey(brand, code);

  /// Bir çilenin tek kat eşdeğer kapasitesi. Ayrılamayan ipte kat ile çarpılmaz.
  double? get skeinCapacityM {
    final len = skeinLengthM;
    if (len == null || len <= 0) return null;
    if (!separable) return len;
    final s = skeinStrands;
    if (s == null || s <= 0) return null;
    return len * s;
  }

  InventoryEntry copyWith({
    String? name,
    int? rgb,
    bool? owned,
    double? stockMeters,
    bool clearStock = false,
    double? skeinLengthM,
    int? skeinStrands,
    bool? separable,
    double? unitPrice,
    bool clearPrice = false,
    String? currency,
  }) => InventoryEntry(
    brand: brand,
    code: code,
    name: name ?? this.name,
    rgb: rgb ?? this.rgb,
    owned: owned ?? this.owned,
    stockMeters: clearStock ? null : (stockMeters ?? this.stockMeters),
    skeinLengthM: skeinLengthM ?? this.skeinLengthM,
    skeinStrands: skeinStrands ?? this.skeinStrands,
    separable: separable ?? this.separable,
    unitPrice: clearPrice ? null : (unitPrice ?? this.unitPrice),
    currency: currency ?? this.currency,
  );

  Map<String, Object?> toJson() => {
    'brand': brand,
    'code': code,
    'name': name,
    'rgb': rgb,
    'owned': owned,
    'stockMeters': stockMeters,
    'skeinLengthM': skeinLengthM,
    'skeinStrands': skeinStrands,
    'separable': separable,
    'unitPrice': unitPrice,
    'currency': currency,
  };

  static InventoryEntry fromJson(Map<String, Object?> j) => InventoryEntry(
    brand: j['brand'] as String,
    code: j['code'] as String,
    name: (j['name'] as String?) ?? '',
    rgb: (j['rgb'] as num?)?.toInt(),
    owned: j['owned'] != false,
    stockMeters: (j['stockMeters'] as num?)?.toDouble(),
    skeinLengthM: (j['skeinLengthM'] as num?)?.toDouble(),
    skeinStrands: (j['skeinStrands'] as num?)?.toInt(),
    separable: j['separable'] != false,
    unitPrice: (j['unitPrice'] as num?)?.toDouble(),
    currency: j['currency'] as String?,
  );
}
