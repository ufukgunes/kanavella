import 'dart:math' as math;

import '../domain/thread.dart';

/// Özgün demo kataloğu. Gerçek iplik numarası içermez; satın alınabilir kod değildir.
/// Renkler sabit parametrelerden deterministik olarak üretilir. demo-2, demo-1'in kodlarını
/// aynen korur; mat, pastel ve ara tonları sona ekler.
const String kDemoBrand = 'Kanavella Demo';

const CatalogInfo kDemoCatalogInfo = CatalogInfo(
  id: 'kanavella-demo',
  brand: kDemoBrand,
  version: 'demo-2',
  source: 'Güneş Labs tarafından üretilmiş özgün demo renkleri',
  license: 'Özgün içerik, Kanavella ile dağıtım izni',
  sourceDate: '2026-12-20',
  isDemo: true,
);

final ThreadCatalog demoCatalog = ThreadCatalog(kDemoCatalogInfo, _buildDemoThreads());

int _hsl(double h, double s, double l) {
  final c = (1 - (2 * l - 1).abs()) * s;
  final hp = (h % 360) / 60;
  final x = c * (1 - (hp % 2 - 1).abs());
  double r = 0, g = 0, b = 0;
  if (hp < 1) {
    r = c;
    g = x;
  } else if (hp < 2) {
    r = x;
    g = c;
  } else if (hp < 3) {
    g = c;
    b = x;
  } else if (hp < 4) {
    g = x;
    b = c;
  } else if (hp < 5) {
    r = x;
    b = c;
  } else {
    r = c;
    b = x;
  }
  final m = l - c / 2;
  int ch(double v) => ((v + m) * 255).round().clamp(0, 255);
  return (ch(r) << 16) | (ch(g) << 8) | ch(b);
}

const _families = <(double, String)>[
  (0, 'Red'),
  (15, 'Coral'),
  (30, 'Orange'),
  (45, 'Amber'),
  (55, 'Yellow'),
  (75, 'Lime'),
  (100, 'Leaf'),
  (130, 'Green'),
  (155, 'Jade'),
  (175, 'Teal'),
  (190, 'Aqua'),
  (205, 'Sky'),
  (220, 'Blue'),
  (235, 'Cobalt'),
  (255, 'Indigo'),
  (275, 'Violet'),
  (295, 'Purple'),
  (315, 'Orchid'),
  (330, 'Magenta'),
  (345, 'Rose'),
];

// (doygunluk, açıklık) tonları: pastel, açık, orta, canlı, koyu, çok koyu.
const _tones = <(double, double)>[(0.55, 0.88), (0.60, 0.74), (0.62, 0.58), (0.80, 0.47), (0.62, 0.33), (0.55, 0.20)];

List<ThreadColor> _buildDemoThreads() {
  final colors = <(String, int)>[];
  // Nötrler: beyazdan siyaha.
  const greys = [1.0, 0.95, 0.88, 0.78, 0.66, 0.54, 0.43, 0.33, 0.24, 0.16, 0.09, 0.03];
  for (var i = 0; i < greys.length; i++) {
    final v = (greys[i] * 255).round();
    colors.add(('Neutral ${i + 1}', (v << 16) | (v << 8) | v));
  }
  // Krem ve ten tonları.
  const skins = <(double, double, double)>[
    (40, 0.60, 0.94),
    (35, 0.55, 0.88),
    (30, 0.50, 0.80),
    (28, 0.45, 0.72),
    (25, 0.42, 0.63),
    (22, 0.40, 0.54),
    (20, 0.38, 0.45),
    (18, 0.36, 0.36),
    (15, 0.34, 0.28),
    (12, 0.30, 0.20),
  ];
  for (var i = 0; i < skins.length; i++) {
    final s = skins[i];
    colors.add(('Skin ${i + 1}', _hsl(s.$1, s.$2, s.$3)));
  }
  // Kahveler.
  const browns = <(double, double, double)>[
    (30, 0.35, 0.62),
    (28, 0.40, 0.50),
    (25, 0.45, 0.40),
    (22, 0.45, 0.31),
    (20, 0.40, 0.23),
    (18, 0.35, 0.16),
    (35, 0.25, 0.45),
    (40, 0.30, 0.35),
  ];
  for (var i = 0; i < browns.length; i++) {
    final s = browns[i];
    colors.add(('Brown ${i + 1}', _hsl(s.$1, s.$2, s.$3)));
  }
  for (final f in _families) {
    for (var t = 0; t < _tones.length; t++) {
      // Sarı ve limon tonları açıkta daha doygun görünmeli.
      final sat = math.min(1.0, _tones[t].$1 + ((f.$1 >= 40 && f.$1 <= 80) ? 0.15 : 0));
      colors.add(('${f.$2} ${t + 1}', _hsl(f.$1, sat, _tones[t].$2)));
    }
  }
  // Grimsi (desatüre) tonlar.
  const muted = [0, 30, 60, 120, 200, 260, 320];
  for (var i = 0; i < muted.length; i++) {
    colors.add(('Muted ${i * 2 + 1}', _hsl(muted[i].toDouble(), 0.18, 0.70)));
    colors.add(('Muted ${i * 2 + 2}', _hsl(muted[i].toDouble(), 0.20, 0.42)));
  }
  // demo-2: fotoğraflardaki zemin, deri, kumaş ve gölge tonları çoğunlukla mattır.
  const soft = <(double, double)>[(0.34, 0.91), (0.30, 0.80), (0.28, 0.68), (0.27, 0.55), (0.28, 0.42), (0.30, 0.28), (0.32, 0.17)];
  const extra = <(double, double)>[(0.72, 0.66), (0.58, 0.41)];
  for (final f in _families) {
    for (var t = 0; t < soft.length; t++) {
      colors.add(('Soft ${f.$2} ${t + 1}', _hsl(f.$1, soft[t].$1, soft[t].$2)));
    }
    for (var t = 0; t < extra.length; t++) {
      colors.add(('${f.$2} ${_tones.length + t + 1}', _hsl(f.$1, extra[t].$1, extra[t].$2)));
    }
  }
  for (final (name, hue) in const [('Warm gray', 32.0), ('Cool gray', 212.0)]) {
    const levels = [0.93, 0.84, 0.72, 0.60, 0.48, 0.36, 0.25, 0.14];
    for (var i = 0; i < levels.length; i++) {
      colors.add(('$name ${i + 1}', _hsl(hue, 0.08, levels[i])));
    }
  }
  const blush = <(double, double, double)>[
    (14, 0.70, 0.92),
    (14, 0.62, 0.85),
    (13, 0.55, 0.77),
    (12, 0.48, 0.68),
    (11, 0.42, 0.58),
    (10, 0.38, 0.48),
    (9, 0.36, 0.38),
  ];
  for (var i = 0; i < blush.length; i++) {
    colors.add(('Blush ${i + 1}', _hsl(blush[i].$1, blush[i].$2, blush[i].$3)));
  }

  final seen = <int>{};
  final out = <ThreadColor>[];
  var n = 1;
  for (final c in colors) {
    if (!seen.add(c.$2)) continue;
    out.add(ThreadColor(brand: kDemoBrand, code: 'K${n.toString().padLeft(3, '0')}', name: c.$1, rgb: c.$2, isDemo: true));
    n++;
  }
  return out;
}
