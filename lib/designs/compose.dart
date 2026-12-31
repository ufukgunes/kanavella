import 'dart:math' as math;

import '../domain/grid.dart';
import '../domain/thread.dart';
import '../pattern_engine/color_science.dart';
import '../pattern_engine/pixel_font.dart';
import '../pattern_engine/text_pattern.dart' show wrapLines;
import '../pattern_engine/thread_match.dart';
import 'design.dart';

/// Yazı en çok bu kadar ilmek genişliğine yayılır; uzun yazı kelimelerden bölünür.
const int kDesignTextWidth = 60;

const _lineGap = 2, _textGap = 3;

/// Tasarımın altına (çelenklerde ortasına) [lines] satırlarını tasarımın en koyu rengiyle ekler. Renk listesi
/// değişmez. Tek kelime bile sığmıyorsa veya desteklenmeyen karakter varsa null.
PatternGrid? composeDesign(Design d, List<String> lines) {
  final text = [
    for (final l in lines)
      if (l.trim().isNotEmpty) l.trim(),
  ];
  if (text.isEmpty) return d.grid;
  if (text.any((l) => unsupportedChars(l).isNotEmpty)) return null;
  final ink = _darkest(d);
  if (d.open) {
    for (var w = d.grid.width; w >= 12; w--) {
      final block = _block(text, w);
      final at = block == null ? null : _opening(d.grid, block);
      if (at != null) return _stamp(d.grid.copy(), block!, at.$1, at.$2, ink);
    }
  }
  final block = _block(text, kDesignTextWidth);
  if (block == null) return null;
  final g = d.grid, w = math.max(g.width, block.width), out = PatternGrid(w, g.height + _textGap + block.height);
  final x0 = (w - g.width) ~/ 2;
  for (var y = 0; y < g.height; y++) {
    for (var x = 0; x < g.width; x++) {
      out.set(x0 + x, y, g.at(x, y));
    }
  }
  return _stamp(out, block, (w - block.width) ~/ 2, g.height + _textGap, ink);
}

/// Ortalanmış satırlar tek parça hâlinde; [maxWidth] içine sığmıyorsa null.
TextBitmap? _block(List<String> text, int maxWidth) {
  final wrapped = wrapLines(text, maxWidth);
  if (wrapped == null) return null;
  final lines = [for (final l in wrapped) renderLine(l)];
  final w = lines.map((l) => l.width).reduce(math.max);
  final h = lines.fold(0, (s, l) => s + l.height) + _lineGap * (lines.length - 1);
  final bits = List<bool>.filled(w * h, false);
  var y0 = 0;
  for (final l in lines) {
    final x0 = (w - l.width) ~/ 2;
    for (var y = 0; y < l.height; y++) {
      for (var x = 0; x < l.width; x++) {
        if (l.at(x, y)) bits[(y0 + y) * w + x0 + x] = true;
      }
    }
    y0 += l.height + _lineGap;
  }
  return TextBitmap(w, h, bits);
}

/// Yazının çevresinde birer ilmek boşlukla sığdığı, ortaya en yakın yer.
(int, int)? _opening(PatternGrid g, TextBitmap b) {
  final x0 = (g.width - b.width) ~/ 2, mid = (g.height - b.height) ~/ 2;
  bool free(int y0) {
    if (x0 < 1 || y0 < 1 || x0 + b.width >= g.width || y0 + b.height >= g.height) return false;
    for (var y = -1; y <= b.height; y++) {
      for (var x = -1; x <= b.width; x++) {
        if (g.at(x0 + x, y0 + y) != kEmptyCell && _near(b, x, y)) return false;
      }
    }
    return true;
  }

  for (var k = 0; k <= g.height ~/ 4; k++) {
    if (free(mid - k)) return (x0, mid - k);
    if (free(mid + k)) return (x0, mid + k);
  }
  return null;
}

/// (x, y) bir harf ilmeği mi veya birine komşu mu? Alt satır kısaysa kalbin daralan ucuna da sığar.
bool _near(TextBitmap b, int x, int y) {
  for (var dy = -1; dy <= 1; dy++) {
    for (var dx = -1; dx <= 1; dx++) {
      final cx = x + dx, cy = y + dy;
      if (cx >= 0 && cy >= 0 && cx < b.width && cy < b.height && b.at(cx, cy)) return true;
    }
  }
  return false;
}

PatternGrid _stamp(PatternGrid g, TextBitmap b, int x0, int y0, int color) {
  for (var y = 0; y < b.height; y++) {
    for (var x = 0; x < b.width; x++) {
      if (b.at(x, y)) g.set(x0 + x, y0 + y, color);
    }
  }
  return g;
}

int _darkest(Design d) {
  final counts = d.grid.countsPerColor(d.colors.length);
  var best = -1;
  for (var i = 0; i < d.colors.length; i++) {
    if (counts[i] > 0 && (best < 0 || rgbIntToLab(d.colors[i]).l < rgbIntToLab(d.colors[best]).l)) best = i;
  }
  return best;
}

/// Tasarımın ipliklere çevrilmiş hâli. [merged]: yeterince yakın ayrı iplik bulunamadığı için başka bir
/// renkle birleşen renk sayısı.
typedef DesignThreads = ({PatternGrid grid, List<ThreadColor> palette, int merged});

/// En yakın ipliğe göre bu kadar (ΔE00) daha uzak olan boş iplik, renkleri ayırmak için kabul edilir.
const double _spread = 12;

/// Her rengi [threads] içindeki ayrı bir ipliğe çevirir; iki rengin en yakını aynıysa ikincisi sıradakini alır.
DesignThreads threadsForDesign(PatternGrid grid, List<int> colors, List<ThreadColor> threads) {
  final set = ThreadSet(threads);
  final counts = grid.countsPerColor(colors.length);
  final ranked = [
    for (var c = 0; c < colors.length; c++)
      if (counts[c] > 0) (color: c, near: _ranked(set, colors[c])),
  ]..sort((a, b) => a.near.first.$2.compareTo(b.near.first.$2));
  final threadOf = <int, int>{}, used = <int>{};
  for (final r in ranked) {
    final limit = r.near.first.$2 + _spread;
    final free = r.near.where((n) => n.$2 <= limit && !used.contains(n.$1)).firstOrNull;
    final t = (free ?? r.near.first).$1;
    threadOf[r.color] = t;
    used.add(t);
  }
  final order = <int>[for (var c = 0; c < colors.length; c++) ?threadOf[c]];
  final unique = order.toSet().toList();
  final out = PatternGrid(grid.width, grid.height);
  for (var i = 0; i < grid.length; i++) {
    final c = grid.cells[i];
    if (c != kEmptyCell) out.cells[i] = unique.indexOf(threadOf[c]!);
  }
  return (grid: out, palette: [for (final t in unique) set.threads[t]], merged: order.length - unique.length);
}

/// İplik sıraları, renge yakınlık (ΔE00) sırasıyla.
List<(int, double)> _ranked(ThreadSet set, int rgb) {
  final lab = rgbIntToLab(rgb);
  return [for (var i = 0; i < set.length; i++) (i, set.deltaTo(i, lab.l, lab.a, lab.b))]..sort((a, b) {
    final c = a.$2.compareTo(b.$2);
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
}
