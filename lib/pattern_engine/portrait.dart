import 'dart:math' as math;

import '../domain/fabric.dart' show otherAxis;
import '../domain/grid.dart';
import '../domain/portrait.dart';
import 'pixel_font.dart';

/// Süslerin özgün piksel çizimleri; büyük harflerle aynı yükseklikte (7 ilmek).
const Map<PortraitMotif, List<String>> _motifs = {
  PortraitMotif.heart: ['.##.##.', '#######', '#######', '#######', '.#####.', '..###..', '...#...'],
  PortraitMotif.paw: ['..##.##..', '..##.##..', '##.....##', '##.###.##', '..#####..', '.#######.', '.###.###.'],
  PortraitMotif.flower: ['.#.#.#.', '.#####.', '.#####.', '..###..', '#..#..#', '.#.#.#.', '..###..'],
  PortraitMotif.star: ['...#...', '...#...', '#######', '.#####.', '..###..', '.##.##.', '#.....#'],
};

const _motifGap = 2;

TextBitmap _motifBitmap(PortraitMotif m, int scale) {
  final rows = _motifs[m]!;
  final w = rows.first.length;
  return TextBitmap(w * scale, rows.length * scale, [
    for (var y = 0; y < rows.length * scale; y++)
      for (var x = 0; x < w * scale; x++) rows[y ~/ scale][x ~/ scale] == '#',
  ]);
}

/// Yazı şeridine yerleştirilmiş tek renkli parça (satır veya süs).
typedef _Placed = ({int x, int y, TextBitmap art});

/// Şablonun belli bir ızgaradaki yerleşimi.
class PortraitLayout {
  PortraitLayout._(this.cols, this.rows, this.bandTop, this.photo, this.ink);

  final int cols;
  final int rows;

  /// Yazı şeridinin ilk satırı; şerit yoksa [rows].
  final int bandTop;

  /// Fotoğrafın işleneceği hücreler (biçimin içi).
  final BitMask photo;

  /// Yazı, süs ve çizgi hücreleri; fotoğrafın üstüne gelir.
  final BitMask ink;
}

int _bandTop(PortraitTemplate t, int rows) => rows - (rows * t.band).round();

/// Şeride sığan en büyük tam kat harf boyu ([scale]), satır aralığı ve süsün konup konmadığı.
typedef _Fit = ({int scale, int lineGap, bool motif});

/// Yazının bir ızgaraya sığıp sığmadığını çizmeden hesaplar; her boyut için yeniden ölçmez.
class PortraitText {
  PortraitText(this.template)
    : _supported = template.lines.every((l) => unsupportedChars(l).isEmpty),
      _lines = [
        for (final l in template.lines)
          if (unsupportedChars(l).isEmpty) renderLine(l),
      ];

  final PortraitTemplate template;
  final bool _supported;
  final List<TextBitmap> _lines;

  bool get _wantsMotif => template.motif != PortraitMotif.none;
  int get _motifWidth => _motifs[template.motif]!.first.length;

  bool _fits(_Fit f, int cols, int height) {
    var w = 0, h = 0;
    for (var i = 0; i < _lines.length; i++) {
      final lw = _lines[i].width + (i == 0 && f.motif ? 2 * (_motifWidth + _motifGap) : 0);
      w = math.max(w, lw);
      h += _lines[i].height + (i > 0 ? f.lineGap : 0);
    }
    if (_lines.isEmpty) {
      w = 3 * _motifWidth + 2 * _motifGap;
      h = _motifs[template.motif]!.length;
    }
    // Fotoğrafla yazı arasında en az bir harf çizgisi kadar boşluk kalır.
    return w * f.scale <= cols && (h + 1) * f.scale <= height;
  }

  _Fit? _choose(int cols, int rows) {
    if (!_supported) return null;
    final height = rows - _bandTop(template, rows);
    for (final motif in _wantsMotif ? const [true, false] : const [false]) {
      if (!motif && _lines.isEmpty) break;
      for (var s = height ~/ 7; s >= 1; s--) {
        for (final gap in _lines.length > 1 ? const [2, 1] : const [2]) {
          final f = (scale: s, lineGap: gap, motif: motif);
          if (_fits(f, cols, height)) return f;
        }
      }
    }
    return null;
  }

  /// Yazı bu boyuta sığıyor mu? Sığmıyorsa şerit boş kalır; eksik yazıyla kayıt yapılmamalıdır.
  bool fits(int cols, int rows) => !template.hasBandContent || _choose(cols, rows) != null;

  /// Süs istenmiş ama yazıdan yer kalmamış.
  bool motifDropped(int cols, int rows) => _wantsMotif && _choose(cols, rows)?.motif == false;

  /// Yazının sığdığı en küçük genişlik; [from]–[max] arasında yoksa null.
  int? widthFor({required double aspect, required int from, required int max}) {
    for (var w = from; w <= max; w++) {
      if (fits(w, otherAxis(w, aspect))) return w;
    }
    return null;
  }

  List<_Placed> _place(int cols, int rows) {
    final f = template.hasBandContent ? _choose(cols, rows) : null;
    if (f == null) return const [];
    final s = f.scale, gap = _motifGap * s;
    final art = f.motif ? _motifBitmap(template.motif, s) : null;
    final lines = [for (final l in template.lines) renderLine(l, scale: s)];
    final block = lines.isEmpty ? art!.height : lines.fold(0, (h, b) => h + b.height) + (lines.length - 1) * f.lineGap * s;
    final top = _bandTop(template, rows);
    var y = top + s + (rows - top - s - block) ~/ 2;
    if (lines.isEmpty) {
      final x = (cols - 3 * art!.width - 2 * gap) ~/ 2;
      return [for (var k = 0; k < 3; k++) (x: x + k * (art.width + gap), y: y, art: art)];
    }
    final out = <_Placed>[];
    for (var i = 0; i < lines.length; i++) {
      final b = lines[i];
      final x = (cols - b.width) ~/ 2;
      out.add((x: x, y: y, art: b));
      if (i == 0 && art != null) {
        // Süs büyük harflerin hizasındadır: "İ" gibi harflerin üstteki noktası hizayı kaydırmaz.
        final cap = y + _accentRows(template.lines[0]) * s;
        out.add((x: x - gap - art.width, y: cap, art: art));
        out.add((x: x + b.width + gap, y: cap, art: art));
      }
      y += b.height + f.lineGap * s;
    }
    return out;
  }
}

/// Satırın büyük harf hizasının üstünde kalan aksan satırları.
int _accentRows(String line) {
  for (var r = 0; r < kAccentRows; r++) {
    for (final rune in line.runes) {
      if (glyphFor(String.fromCharCode(rune))!.rows[r].any((v) => v)) return kAccentRows - r;
    }
  }
  return 0;
}

/// Şablonu ızgaraya yerleştirir. Biçim her zaman soldan sağa simetriktir.
PortraitLayout layoutPortrait(PortraitTemplate t, int cols, int rows) {
  final n = cols * rows;
  final photo = BitMask(n), ink = BitMask(n);
  final b = t.box(cols / rows, area: _bandTop(t, rows) / rows);
  final outline = portraitOutlines[t.shape]!;
  const eps = 1e-9;
  for (var y = 0; y < rows; y++) {
    final v = ((y + 0.5) / rows - b.top) / b.height;
    if (v < 0 || v > 1) continue;
    final xs = <double>[];
    for (var i = 0; i < outline.length; i++) {
      final (x0, y0) = outline[i];
      final (x1, y1) = outline[(i + 1) % outline.length];
      if ((y0 <= v) == (y1 <= v)) continue;
      xs.add(x0 + (v - y0) * (x1 - x0) / (y1 - y0));
    }
    xs.sort();
    for (var x = 0; x < (cols + 1) ~/ 2; x++) {
      final u = ((x + 0.5) / cols - b.left) / b.width;
      for (var k = 0; k + 1 < xs.length; k += 2) {
        if (u >= xs[k] - eps && u <= xs[k + 1] + eps) {
          photo[y * cols + x] = photo[y * cols + cols - 1 - x] = true;
          break;
        }
      }
    }
  }
  if (t.outline) _addOutline(photo, ink, cols, rows, math.max(1, (math.min(b.width * cols, b.height * rows) / 90).round()));

  for (final (:x, :y, :art) in PortraitText(t)._place(cols, rows)) {
    for (var dy = 0; dy < art.height; dy++) {
      for (var dx = 0; dx < art.width; dx++) {
        if (art.at(dx, dy)) ink[(y + dy) * cols + x + dx] = true;
      }
    }
  }
  return PortraitLayout._(cols, rows, _bandTop(t, rows), photo, ink);
}

/// Biçimin kenarına, içeriden [thickness] ilmek kalınlığında çizgi.
void _addOutline(BitMask photo, BitMask ink, int cols, int rows, int thickness) {
  bool inside(int x, int y) => x >= 0 && y >= 0 && x < cols && y < rows && photo[y * cols + x] && !ink[y * cols + x];
  for (var pass = 0; pass < thickness; pass++) {
    final edge = [
      for (var y = 0; y < rows; y++)
        for (var x = 0; x < cols; x++)
          if (inside(x, y) && !(inside(x - 1, y) && inside(x + 1, y) && inside(x, y - 1) && inside(x, y + 1))) y * cols + x,
    ];
    for (final i in edge) {
      ink[i] = true;
    }
  }
}
