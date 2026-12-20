import '../domain/grid.dart';
import 'cleanup.dart';

class PatternStats {
  const PatternStats({required this.stitches, required this.isolated, required this.colors, required this.rowColorChanges});

  final int stitches;
  final int isolated;
  final int colors;

  /// Satırlar boyunca bitişik dolu hücreler arasındaki renk geçişleri.
  final int rowColorChanges;
}

PatternStats computeStats(PatternGrid g) {
  var stitches = 0, isolated = 0, changes = 0;
  final used = <int>{};
  for (var y = 0; y < g.height; y++) {
    var prev = kEmptyCell;
    for (var x = 0; x < g.width; x++) {
      final c = g.at(x, y);
      if (c != kEmptyCell) {
        stitches++;
        used.add(c);
        if (isIsolated(g, x, y)) isolated++;
        if (prev != kEmptyCell && prev != c) changes++;
      }
      prev = c;
    }
  }
  return PatternStats(stitches: stitches, isolated: isolated, colors: used.length, rowColorChanges: changes);
}

/// Kullanıcının kendi ilmek/saat değeriyle süre. Değer yoksa null (hız varsayılmaz).
Duration? estimateDuration(int stitchesRemaining, double? stitchesPerHour) {
  if (stitchesPerHour == null || stitchesPerHour <= 0) return null;
  return Duration(minutes: (stitchesRemaining / stitchesPerHour * 60).round());
}
