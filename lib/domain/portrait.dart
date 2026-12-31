import 'dart:math' as math;

/// Portre şablonunun biçimi: fotoğrafın yalnız bu biçimin içinde kalan yeri işlenir.
enum PortraitShape { full, oval, circle, heart, arch }

/// Yazının iki yanına konan küçük süs.
enum PortraitMotif { none, heart, paw, flower, star }

/// Kadraja göre (0–1) dikdörtgen.
typedef PortraitBox = ({double left, double top, double width, double height});

/// Portre şablonu (şartname §13 E24): biçim, altına iki satır yazı, süs ve biçimin çevresine çizgi.
///
/// Ölçüler kadraja göre orandır; aynı şablon her desen boyutunda aynı yere düşer. Yazı, süs ve çizgi
/// desenin gerçek ilmekleridir ve tek renktir ([ink]).
class PortraitTemplate {
  const PortraitTemplate({
    this.shape = PortraitShape.oval,
    this.name = '',
    this.date = '',
    this.motif = PortraitMotif.none,
    this.outline = false,
    this.ink = defaultInk,
    this.bandLines,
  });

  static const defaultInk = 0x493B3B;
  static const maxTextLength = 24;

  final PortraitShape shape;
  final String name;
  final String date;
  final PortraitMotif motif;
  final bool outline;

  /// Yazı, süs ve çizginin istenen rengi (sRGB). Palete en yakın izinli iplik girer.
  final int ink;

  /// Yazı şeridinin kaç satıra göre ayrıldığı. Null ise yazıdan hesaplanır; kadraj belli olduktan sonra
  /// yalnız yazı değişirse eski değer korunur, böylece fotoğraf biçimin içinde kaymaz.
  final int? bandLines;

  List<String> get lines => [
    for (final s in [name.trim(), date.trim()])
      if (s.isNotEmpty) s,
  ];

  bool get hasBandContent => lines.isNotEmpty || motif != PortraitMotif.none;
  bool get usesInk => hasBandContent || outline;

  /// Fotoğrafı olduğu gibi bırakan şablon; uygulanmaz.
  bool get isPlain => shape == PortraitShape.full && !usesInk && effectiveBandLines == 0;

  int get effectiveBandLines => bandLines ?? (hasBandContent ? math.max(1, lines.length) : 0);

  /// Yazı şeridinin kadraj yüksekliğine oranı.
  double get band => switch (effectiveBandLines) {
    0 => 0,
    1 => 0.2,
    _ => 0.34,
  };

  /// Biçimin en/boy oranı; null ise alanı doldurur. Oval, yatay kadrajda yan yatar.
  double? _ratio(double frameAspect) => switch (shape) {
    PortraitShape.full => null,
    PortraitShape.oval => frameAspect > 1.2 ? 1.25 : 0.8,
    PortraitShape.circle => 1,
    PortraitShape.heart => 1.1,
    PortraitShape.arch => archRatio,
  };
  static const archRatio = 0.8;

  /// Biçimi çevreleyen kutu. [aspect] kadrajın en/boy oranı, [area] fotoğrafa kalan yükseklik oranıdır.
  PortraitBox box(double aspect, {double? area}) {
    final h = area ?? 1 - band;
    final r = _ratio(aspect);
    if (r == null) return (left: 0, top: 0, width: 1, height: h);
    final bh = math.min(h, aspect / r);
    final bw = bh * r / aspect;
    return (left: (1 - bw) / 2, top: (h - bh) / 2, width: bw, height: bh);
  }

  /// Oranı seçilmemiş fotoğrafta şablona yakışan kadraj oranı.
  double get suggestedAspect => !hasBandContent && (shape == PortraitShape.oval || shape == PortraitShape.arch) ? 4 / 5 : 1;

  PortraitTemplate copyWith({PortraitShape? shape, String? name, String? date, PortraitMotif? motif, bool? outline, int? ink, int? bandLines}) =>
      PortraitTemplate(
        shape: shape ?? this.shape,
        name: name ?? this.name,
        date: date ?? this.date,
        motif: motif ?? this.motif,
        outline: outline ?? this.outline,
        ink: ink ?? this.ink,
        bandLines: bandLines ?? this.bandLines,
      );

  Map<String, Object?> toJson() => {
    'shape': shape.name,
    if (name.isNotEmpty) 'name': name,
    if (date.isNotEmpty) 'date': date,
    if (motif != PortraitMotif.none) 'motif': motif.name,
    if (outline) 'outline': true,
    'ink': ink,
    if (bandLines != null) 'bandLines': bandLines,
  };

  /// Tanınmayan biçim veya bozuk değer null döner: şablon isteğe bağlıdır, deseni etkilemez.
  static PortraitTemplate? fromJson(Object? j) {
    if (j is! Map) return null;
    final shape = PortraitShape.values.where((s) => s.name == j['shape']).firstOrNull;
    if (shape == null) return null;
    String text(String key) {
      final v = j[key];
      if (v is! String) return '';
      return v.runes.length <= maxTextLength ? v : String.fromCharCodes(v.runes.take(maxTextLength));
    }

    final ink = j['ink'], bandLines = j['bandLines'];
    final t = PortraitTemplate(
      shape: shape,
      name: text('name'),
      date: text('date'),
      motif: PortraitMotif.values.where((m) => m.name == j['motif']).firstOrNull ?? PortraitMotif.none,
      outline: j['outline'] == true,
      ink: ink is int && ink >= 0 && ink <= 0xFFFFFF ? ink : defaultInk,
      bandLines: bandLines is int && bandLines >= 0 && bandLines <= 2 ? bandLines : null,
    );
    return t.isPlain ? null : t;
  }

  @override
  bool operator ==(Object other) =>
      other is PortraitTemplate &&
      other.shape == shape &&
      other.name == name &&
      other.date == date &&
      other.motif == motif &&
      other.outline == outline &&
      other.ink == ink &&
      other.bandLines == bandLines;

  @override
  int get hashCode => Object.hash(shape, name, date, motif, outline, ink, bandLines);
}

/// Biçimin kenar noktaları, kendi kutusuna göre (0–1). Ekrandaki çizim ve desen maskesi aynı noktaları kullanır.
final Map<PortraitShape, List<(double, double)>> portraitOutlines = {for (final s in PortraitShape.values) s: _outline(s)};

List<(double, double)> _outline(PortraitShape shape) {
  const n = 128;
  switch (shape) {
    case PortraitShape.full:
      return const [(0, 0), (1, 0), (1, 1), (0, 1)];
    case PortraitShape.oval:
    case PortraitShape.circle:
      return [for (var i = 0; i < n; i++) (0.5 + 0.5 * math.sin(2 * math.pi * i / n), 0.5 - 0.5 * math.cos(2 * math.pi * i / n))];
    case PortraitShape.arch:
      // Üstü yarım daire, altı düz.
      const top = PortraitTemplate.archRatio / 2;
      return [for (var i = 0; i <= n ~/ 2; i++) (0.5 - 0.5 * math.cos(2 * math.pi * i / n), top - top * math.sin(2 * math.pi * i / n)), (1, 1), (0, 1)];
    case PortraitShape.heart:
      final p = [
        for (var i = 0; i < n; i++)
          () {
            final t = 2 * math.pi * i / n;
            return (16 * math.pow(math.sin(t), 3).toDouble(), -(13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)));
          }(),
      ];
      final top = p.map((e) => e.$2).reduce(math.min), bottom = p.map((e) => e.$2).reduce(math.max);
      return [for (final (x, y) in p) (x / 32 + 0.5, (y - top) / (bottom - top))];
  }
}
