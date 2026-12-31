import '../domain/grid.dart';
import '../domain/thread.dart';
import 'pixel_font.dart';

class TextPatternSpec {
  const TextPatternSpec({
    required this.lines,
    required this.textThread,
    this.backgroundThread,
    this.borderThread,
    this.scale = 1,
    this.padding = 3,
    this.lineGap = 2,
    this.border = false,
  });

  final List<String> lines;
  final ThreadColor textThread;

  /// Null = arka plan boş bırakılır (işlenmez).
  final ThreadColor? backgroundThread;
  final ThreadColor? borderThread;
  final int scale;
  final int padding;
  final int lineGap;
  final bool border;
}

/// Yazıyı her eksende [maxAxis] içine sığdırır: önce küçük yazı, sonra dar kenar boşluğu,
/// sonra kelimelerden satıra bölme, en son çerçevesiz. Hiçbir harf düşürülmez veya kısaltılmaz;
/// sığmıyorsa null (tek kelime bile taşıyor).
TextPatternSpec? fitTextToAxis(TextPatternSpec spec, int maxAxis) {
  TextPatternSpec variant({required bool border, required int padding, required List<String> lines}) => TextPatternSpec(
    lines: lines,
    textThread: spec.textThread,
    backgroundThread: spec.backgroundThread,
    borderThread: spec.borderThread,
    padding: padding,
    lineGap: spec.lineGap,
    border: border,
  );
  final base = spec.lines.map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
  for (final border in {spec.border, false}) {
    for (final wrap in [false, true]) {
      for (final padding in {spec.padding, 1}) {
        final lines = wrap ? wrapLines(base, maxAxis - 2 * (padding + (border ? 2 : 0))) : base;
        if (lines == null) continue;
        final v = variant(border: border, padding: padding, lines: lines);
        final g = buildTextPattern(v).grid;
        if (g != null && g.width <= maxAxis && g.height <= maxAxis) return v;
      }
    }
  }
  return null;
}

/// Satırları kelimelerden bölerek [maxWidth] ilmeğe sığdırır; tek kelime bile taşıyorsa null.
List<String>? wrapLines(List<String> lines, int maxWidth) {
  if (lines.any((l) => unsupportedChars(l).isNotEmpty)) return null;
  final out = <String>[];
  for (final line in lines) {
    var cur = '';
    for (final word in line.split(RegExp(r'\s+'))) {
      final next = cur.isEmpty ? word : '$cur $word';
      if (renderLine(next).width <= maxWidth) {
        cur = next;
        continue;
      }
      if (cur.isEmpty || renderLine(word).width > maxWidth) return null;
      out.add(cur);
      cur = word;
    }
    if (cur.isNotEmpty) out.add(cur);
  }
  return out;
}

class TextPatternResult {
  TextPatternResult({required this.grid, required this.palette, required this.unsupported});
  final PatternGrid? grid;
  final List<ThreadColor> palette;
  final List<String> unsupported;
  bool get ok => grid != null;
}

TextPatternResult buildTextPattern(TextPatternSpec spec) {
  final lines = spec.lines.map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
  final bad = <String>{};
  for (final l in lines) {
    bad.addAll(unsupportedChars(l));
  }
  if (bad.isNotEmpty || lines.isEmpty) {
    return TextPatternResult(grid: null, palette: const [], unsupported: bad.toList());
  }
  final bitmaps = [for (final l in lines) renderLine(l, scale: spec.scale)];
  var contentW = 0, contentH = 0;
  for (var i = 0; i < bitmaps.length; i++) {
    if (bitmaps[i].width > contentW) contentW = bitmaps[i].width;
    contentH += bitmaps[i].height;
    if (i < bitmaps.length - 1) contentH += spec.lineGap * spec.scale;
  }
  final borderCells = spec.border ? 2 : 0; // çizgi + boşluk
  final pad = spec.padding;
  final w = contentW + 2 * (pad + borderCells);
  final h = contentH + 2 * (pad + borderCells);

  final palette = <ThreadColor>[spec.textThread];
  int? bgIndex;
  int? borderIndex;
  if (spec.backgroundThread != null && spec.backgroundThread!.key != spec.textThread.key) {
    palette.add(spec.backgroundThread!);
    bgIndex = palette.length - 1;
  }
  if (spec.border) {
    final bt = spec.borderThread ?? spec.textThread;
    final existing = palette.indexWhere((t) => t.key == bt.key);
    if (existing >= 0) {
      borderIndex = existing;
    } else {
      palette.add(bt);
      borderIndex = palette.length - 1;
    }
  }
  final grid = PatternGrid(w, h);
  if (bgIndex != null) grid.cells.fillRange(0, grid.length, bgIndex);
  if (borderIndex != null) {
    for (var x = 0; x < w; x++) {
      grid.set(x, 0, borderIndex);
      grid.set(x, h - 1, borderIndex);
    }
    for (var y = 0; y < h; y++) {
      grid.set(0, y, borderIndex);
      grid.set(w - 1, y, borderIndex);
    }
  }
  var y0 = pad + borderCells;
  for (final bm in bitmaps) {
    final x0 = pad + borderCells + (contentW - bm.width) ~/ 2;
    for (var y = 0; y < bm.height; y++) {
      for (var x = 0; x < bm.width; x++) {
        if (bm.at(x, y)) grid.set(x0 + x, y0 + y, 0);
      }
    }
    y0 += bm.height + spec.lineGap * spec.scale;
  }
  return TextPatternResult(grid: grid, palette: palette, unsupported: const []);
}
