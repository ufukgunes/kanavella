/// Bir iplik rengi. Anahtar: marka + kod. Kod metindir; baştaki sıfırlar korunur.
class ThreadColor {
  const ThreadColor({required this.brand, required this.code, required this.name, required this.rgb, this.isDemo = false});

  final String brand;
  final String code;
  final String name;

  /// 0xRRGGBB, sRGB.
  final int rgb;

  /// Demo renkleri satın alınabilir kod gibi listelenmez.
  final bool isDemo;

  String get key => threadKey(brand, code);

  int get r => (rgb >> 16) & 0xFF;
  int get g => (rgb >> 8) & 0xFF;
  int get b => rgb & 0xFF;

  String get hex => '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';

  Map<String, Object?> toJson() => {'brand': brand, 'code': code, 'name': name, 'rgb': rgb, if (isDemo) 'demo': true};

  static ThreadColor fromJson(Map<String, Object?> j) => ThreadColor(
    brand: j['brand'] as String,
    code: j['code'] as String,
    name: (j['name'] as String?) ?? '',
    rgb: (j['rgb'] as num).toInt() & 0xFFFFFF,
    isDemo: j['demo'] == true,
  );

  @override
  bool operator ==(Object other) => other is ThreadColor && other.brand == brand && other.code == code && other.rgb == rgb;

  @override
  int get hashCode => Object.hash(brand, code, rgb);

  @override
  String toString() => '$brand $code';
}

String threadKey(String brand, String code) => '$brand|$code';

/// Eşit renk farkında karar sırası: önce marka, sonra kod (metin karşılaştırması).
int compareThreads(ThreadColor a, ThreadColor b) {
  final c = a.brand.compareTo(b.brand);
  if (c != 0) return c;
  return a.code.compareTo(b.code);
}

/// Katalog sürüm bilgisi. Her sürümde kaynak, lisans, marka ve tarih bulunur.
class CatalogInfo {
  const CatalogInfo({
    required this.id,
    required this.brand,
    required this.version,
    required this.source,
    required this.license,
    required this.sourceDate,
    required this.isDemo,
  });

  final String id;
  final String brand;
  final String version;
  final String source;
  final String license;
  final String sourceDate;
  final bool isDemo;

  Map<String, Object?> toJson() => {
    'id': id,
    'brand': brand,
    'version': version,
    'source': source,
    'license': license,
    'sourceDate': sourceDate,
    'isDemo': isDemo,
  };

  static CatalogInfo fromJson(Map<String, Object?> j) => CatalogInfo(
    id: j['id'] as String,
    brand: j['brand'] as String,
    version: j['version'] as String,
    source: j['source'] as String,
    license: j['license'] as String,
    sourceDate: j['sourceDate'] as String,
    isDemo: j['isDemo'] == true,
  );
}

class ThreadCatalog {
  ThreadCatalog(this.info, List<ThreadColor> threads) : threads = List<ThreadColor>.unmodifiable(<ThreadColor>[...threads]..sort(compareThreads));

  final CatalogInfo info;
  final List<ThreadColor> threads;

  late final Map<String, ThreadColor> _byKey = {for (final t in threads) t.key: t};

  ThreadColor? byKey(String key) => _byKey[key];
}
