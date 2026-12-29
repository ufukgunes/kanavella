import 'dart:typed_data';

import '../domain/grid.dart';
import 'color_science.dart';

enum CleanupLevel {
  /// 0 geçiş.
  detailed(0, 0),

  /// 1 geçiş, en fazla +2 ΔE00.
  balanced(1, 2),

  /// 2 geçiş, en fazla +4 ΔE00.
  easy(2, 4);

  const CleanupLevel(this.passes, this.maxExtraCost);
  final int passes;
  final double maxExtraCost;
}

/// Temizleme değişiklikleri. Tek işlemle geri alınabilir.
class CleanupResult {
  CleanupResult(this.grid, this.changedIndices, this.oldValues);
  final PatternGrid grid;
  final List<int> changedIndices;
  final List<int> oldValues;
  int get changedCount => changedIndices.length;
}

const _n4 = [
  [0, -1],
  [-1, 0],
  [1, 0],
  [0, 1],
];
const _diag = [
  [-1, -1],
  [1, -1],
  [-1, 1],
  [1, 1],
];
const _n8 = [
  [-1, -1],
  [0, -1],
  [1, -1],
  [-1, 0],
  [1, 0],
  [-1, 1],
  [0, 1],
  [1, 1],
];

/// Dört ana komşusundan hiçbiri aynı renkte olmayan dolu hücre.
bool isIsolated(PatternGrid g, int x, int y) {
  final c = g.at(x, y);
  if (c == kEmptyCell) return false;
  for (final d in _n4) {
    final nx = x + d[0], ny = y + d[1];
    if (g.inBounds(nx, ny) && g.at(nx, ny) == c) return false;
  }
  return true;
}

/// Temizleme adayı mı? Çaprazda devam eden ince çizgiler, boş sınırlar,
/// korunan ve elle düzenlenen hücreler aday değildir.
bool _isCandidate(PatternGrid g, int x, int y, BitMask? protect, BitMask? edited) {
  if (!isIsolated(g, x, y)) return false;
  final i = g.index(x, y);
  if (protect != null && protect[i]) return false;
  if (edited != null && edited[i]) return false;
  final c = g.at(x, y);
  for (final d in _diag) {
    final nx = x + d[0], ny = y + d[1];
    if (g.inBounds(nx, ny) && g.at(nx, ny) == c) return false; // çapraz çizgi
  }
  for (final d in _n4) {
    final nx = x + d[0], ny = y + d[1];
    if (!g.inBounds(nx, ny)) continue; // desen kenarı boş sınır sayılmaz
    if (g.at(nx, ny) == kEmptyCell) return false; // boş sınır
  }
  return true;
}

/// Tek ilmek temizliği. Her geçiş önceki grid'in sabit kopyasından üretilir; renkler topluca güncellenir.
/// [sourceLab]: hücre başına kaynak örnek (3 × hücre); yoksa ek maliyet iki iplik rengi arasındaki farktır. [paletteLab]: 3 × palet.
CleanupResult cleanupIsolated({
  required PatternGrid grid,
  required CleanupLevel level,
  required Float64List? sourceLab,
  required Float64List paletteLab,
  BitMask? protect,
  BitMask? edited,
}) {
  final original = grid.copy();
  var current = grid.copy();
  for (var pass = 0; pass < level.passes; pass++) {
    final snapshot = current.copy();
    final next = current.copy();
    var changes = 0;
    for (var y = 0; y < snapshot.height; y++) {
      for (var x = 0; x < snapshot.width; x++) {
        if (!_isCandidate(snapshot, x, y, protect, edited)) continue;
        final cur = snapshot.at(x, y);
        // Sekiz komşunun en az dördünde ortak alternatif renk.
        final counts = <int, int>{};
        for (final d in _n8) {
          final nx = x + d[0], ny = y + d[1];
          if (!snapshot.inBounds(nx, ny)) continue;
          final v = snapshot.at(nx, ny);
          if (v == kEmptyCell || v == cur) continue;
          counts[v] = (counts[v] ?? 0) + 1;
        }
        final alts = [
          for (final e in counts.entries)
            if (e.value >= 4) e.key,
        ]..sort();
        if (alts.isEmpty) continue;
        final i = snapshot.index(x, y);
        int? bestAlt;
        var bestCost = double.infinity;
        for (final alt in alts) {
          double cost;
          if (sourceLab == null) {
            // Kaynak örnek yok (isim/tarih deseni, fotoğrafsız yedek): hücrenin kendi rengi kaynak sayılır.
            // Böylece harf noktası gibi zeminden belirgin farklı tek ilmekler eşiği aşar ve silinmez.
            cost = deltaE00(
              paletteLab[cur * 3],
              paletteLab[cur * 3 + 1],
              paletteLab[cur * 3 + 2],
              paletteLab[alt * 3],
              paletteLab[alt * 3 + 1],
              paletteLab[alt * 3 + 2],
            );
          } else {
            final sl = sourceLab[i * 3], sa = sourceLab[i * 3 + 1], sb = sourceLab[i * 3 + 2];
            final dCur = deltaE00(sl, sa, sb, paletteLab[cur * 3], paletteLab[cur * 3 + 1], paletteLab[cur * 3 + 2]);
            final dAlt = deltaE00(sl, sa, sb, paletteLab[alt * 3], paletteLab[alt * 3 + 1], paletteLab[alt * 3 + 2]);
            cost = dAlt - dCur;
          }
          if (cost < bestCost) {
            bestCost = cost;
            bestAlt = alt;
          }
        }
        if (bestAlt != null && bestCost <= level.maxExtraCost) {
          next.cells[i] = bestAlt;
          changes++;
        }
      }
    }
    current = next;
    if (changes == 0) break;
  }
  final idx = <int>[];
  final old = <int>[];
  for (var i = 0; i < original.length; i++) {
    if (original.cells[i] != current.cells[i]) {
      idx.add(i);
      old.add(original.cells[i]);
    }
  }
  return CleanupResult(current, idx, old);
}
