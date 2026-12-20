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
