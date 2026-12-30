import 'dart:math' as math;

import 'grid.dart';

/// İlerleme özeti. Payda yalnız dolu hücrelerdir; boş hücre hiçbir zaman tamamlanmış sayılmaz.
class ProgressSummary {
  const ProgressSummary({required this.total, required this.done});
  final int total;
  final int done;
  int get remaining => total - done;

  /// İşlenecek ilmek yoksa null ("İşlenecek ilmek yok").
  double? get fraction => total == 0 ? null : done / total;
  bool get hasWork => total > 0;
  bool get complete => total > 0 && done == total;
}

ProgressSummary summarizeProgress(PatternGrid grid, BitMask marks, {int? colorIndex}) {
  var total = 0, done = 0;
  for (var i = 0; i < grid.length; i++) {
    final c = grid.cells[i];
    if (c == kEmptyCell) continue;
    if (colorIndex != null && c != colorIndex) continue;
    total++;
    if (marks[i]) done++;
  }
  return ProgressSummary(total: total, done: done);
}

/// Tek bir sürükleme/dokunma hareketi. İlk dokunulan hücre hedef durumu belirler;
/// aynı hücre hareket içinde ikinci kez tersine dönmez. Renk odağı varsa diğer renkler değişmez.
class MarkStroke {
  MarkStroke({required this.grid, required this.marks, this.focusColor});

  final PatternGrid grid;
  final BitMask marks;
  final int? focusColor;
  bool? _target;
  final Set<int> _touched = {};
  final List<int> _changed = [];

  bool? get target => _target;
  List<int> get changed => List.unmodifiable(_changed);
  Set<int> get touched => _touched;

  bool canMark(int index) {
    final c = grid.cells[index];
    if (c == kEmptyCell) return false;
    if (focusColor != null && c != focusColor) return false;
    return true;
  }

  /// Hücreyi harekete ekler. Değişiklik olduysa true.
  bool touch(int index) {
    if (!_touched.add(index)) return false;
    if (!canMark(index)) return false;
    _target ??= !marks[index];
    if (marks[index] == _target) return false;
    marks[index] = _target!;
    _changed.add(index);
    return true;
  }

  /// Hareketi geri alır (ör. iki parmak yakınlaştırma başladığında).
  void cancel() {
    final t = _target;
    if (t == null) return;
    for (final i in _changed) {
      marks[i] = !t;
    }
    _changed.clear();
  }
}

/// Satırdaki işaretlenebilir hücreler (renk odağına uyarak).
List<int> rowIndices(PatternGrid grid, int y, {int? focusColor}) => [
  for (var x = 0; x < grid.width; x++)
    if (grid.at(x, y) != kEmptyCell && (focusColor == null || grid.at(x, y) == focusColor)) grid.index(x, y),
];

/// [a] ve [b] köşeleri arasındaki dikdörtgenin işaretlenebilir hücreleri (köşe sırası önemsiz, renk odağına uyarak).
List<int> rectIndices(PatternGrid grid, int a, int b, {int? focusColor}) {
  final w = grid.width;
  final ax = a % w, bx = b % w, ay = a ~/ w, by = b ~/ w;
  final x0 = math.min(ax, bx), x1 = math.max(ax, bx), y0 = math.min(ay, by), y1 = math.max(ay, by);
  return [
    for (var y = y0; y <= y1; y++)
      for (var x = x0; x <= x1; x++)
        if (grid.at(x, y) != kEmptyCell && (focusColor == null || grid.at(x, y) == focusColor)) grid.index(x, y),
  ];
}

/// Aynı renkten, birbirine (çapraz dahil) değen işlenmemiş ilmekler.
class RemainingCluster {
  const RemainingCluster({
    required this.first,
    required this.color,
    required this.size,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  /// Satır sırasında ilk hücre (üst sıranın en solundaki).
  final int first;
  final int color;
  final int size;

  /// Kapsayan dikdörtgen (uçlar dahil).
  final int left;
  final int top;
  final int right;
  final int bottom;
}

/// [from] konumundan sonraki işlenmemiş öbek. Öbekler ilk hücrelerinin satır sırasıyla gezilir ve sonda
/// başa döner; [from] bir öbeğin içindeyse ondan sonraki gelir. İşlenecek ilmek kalmadıysa null.
RemainingCluster? nextRemaining(PatternGrid grid, BitMask marks, {int? from, int? focusColor}) {
  final w = grid.width, h = grid.height;
  final seen = BitMask(grid.length);
  bool open(int i) => !seen[i] && !marks[i] && grid.cells[i] != kEmptyCell && (focusColor == null || grid.cells[i] == focusColor);

  RemainingCluster? firstOfAll;
  RemainingCluster? after; // ilk hücresi [from]'dan sonra gelen ilk öbek
  RemainingCluster? afterOwn; // [from]'u içeren öbekten sonraki
  var ownFound = false;
  final stack = <int>[];
  for (var i = 0; i < grid.length; i++) {
    if (!open(i)) continue;
    final color = grid.cells[i];
    var size = 0, left = w, right = 0, top = h, bottom = 0;
    var own = false;
    stack.add(i);
    seen[i] = true;
    while (stack.isNotEmpty) {
      final k = stack.removeLast();
      final x = k % w, y = k ~/ w;
      size++;
      if (k == from) own = true;
      left = math.min(left, x);
      right = math.max(right, x);
      top = math.min(top, y);
      bottom = math.max(bottom, y);
      for (var ny = math.max(0, y - 1); ny <= math.min(h - 1, y + 1); ny++) {
        for (var nx = math.max(0, x - 1); nx <= math.min(w - 1, x + 1); nx++) {
          final n = ny * w + nx;
          if (grid.cells[n] != color || !open(n)) continue;
          seen[n] = true;
          stack.add(n);
        }
      }
    }
    final c = RemainingCluster(first: i, color: color, size: size, left: left, top: top, right: right, bottom: bottom);
    firstOfAll ??= c;
    if (ownFound) afterOwn ??= c;
    if (own) ownFound = true;
    if (from == null || i > from) after ??= c;
    if (afterOwn != null) break;
  }
  if (ownFound) return afterOwn ?? firstOfAll;
  return after ?? firstOfAll;
}
