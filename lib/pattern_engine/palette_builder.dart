import '../domain/thread.dart';
import 'quantize.dart';
import 'thread_match.dart';

enum PaletteMode {
  /// İzinli tam katalogdan, renk üst sınırına uyarak.
  detailed,

  /// Eldeki kodlardan başla, en fazla [economicNewLimit] yeni kod ekle.
  economic,

  /// Yalnız elimde var olarak işaretlenenler.
  owned,
}

class PaletteBuildResult {
  PaletteBuildResult({required this.threads, required this.newKeys, this.error});

  /// Kullanılan iplikler (sırasız; nihai sıra atama sonrası belirlenir).
  final List<ThreadColor> threads;

  /// Eldeki envanterde olmayan anahtarlar.
  final Set<String> newKeys;

  /// Palet kurulamadıysa nedeni (ör. envanter boş).
  final PaletteError? error;
}

enum PaletteError { inventoryEmpty, catalogEmpty }

/// Merkezleri iplik adaylarına eşler; aynı koda düşen merkezler birleşir.
PaletteBuildResult buildPalette({
  required PaletteMode mode,
  required KMeansResult centers,
  required List<ThreadColor> catalog,
  required Set<String> ownedKeys,
  int economicNewLimit = 5,
  List<ThreadColor> extraOwned = const [],
}) {
  // Elde olup katalogda bulunmayan (CSV ile gelen) iplikler de aday olabilir.
  final byKey = <String, ThreadColor>{for (final t in catalog) t.key: t};
  for (final t in extraOwned) {
    byKey.putIfAbsent(t.key, () => t);
  }
  final owned = [
    for (final k in ownedKeys)
      if (byKey[k] != null) byKey[k]!,
  ];

  switch (mode) {
    case PaletteMode.detailed:
      if (catalog.isEmpty) return PaletteBuildResult(threads: const [], newKeys: const {}, error: PaletteError.catalogEmpty);
      final set = ThreadSet(catalog);
      return _mapCenters(centers, set, ownedKeys);
    case PaletteMode.owned:
      if (owned.isEmpty) {
        // Tam kataloğa habersiz dönme.
        return PaletteBuildResult(threads: const [], newKeys: const {}, error: PaletteError.inventoryEmpty);
      }
      return _mapCenters(centers, ThreadSet(owned), ownedKeys);
    case PaletteMode.economic:
      if (catalog.isEmpty && owned.isEmpty) {
        return PaletteBuildResult(threads: const [], newKeys: const {}, error: PaletteError.catalogEmpty);
      }
      final full = ThreadSet([...byKey.values]);
      final chosen = <int>{
        for (var i = 0; i < full.length; i++)
          if (ownedKeys.contains(full.threads[i].key)) i,
      };
      final k = centers.k;
      // Her merkezin mevcut en iyi farkı.
      final best = List<double>.filled(k, 100.0);
      final dist = List<List<double>>.generate(k, (c) {
        final lab = centers.center(c);
        return List<double>.generate(full.length, (i) => full.deltaTo(i, lab.l, lab.a, lab.b));
      });
      for (var c = 0; c < k; c++) {
        for (final i in chosen) {
          if (dist[c][i] < best[c]) best[c] = dist[c][i];
        }
      }
      for (var step = 0; step < economicNewLimit; step++) {
        var bestGain = 1e-6;
        var bestIdx = -1;
        for (var i = 0; i < full.length; i++) {
          if (chosen.contains(i)) continue;
          var gain = 0.0;
          for (var c = 0; c < k; c++) {
            final d = dist[c][i];
            if (d < best[c]) gain += (best[c] - d) * centers.weights[c];
          }
          if (gain > bestGain) {
            bestGain = gain;
            bestIdx = i;
          }
        }
        if (bestIdx < 0) break;
        chosen.add(bestIdx);
        for (var c = 0; c < k; c++) {
          if (dist[c][bestIdx] < best[c]) best[c] = dist[c][bestIdx];
        }
      }
      if (chosen.isEmpty) {
        // Elde iplik yok, yeni kod izni de yok: tam kataloğa habersiz dönme, eksikliği bildir.
        return PaletteBuildResult(threads: const [], newKeys: const {}, error: PaletteError.inventoryEmpty);
      }
      final sub = ThreadSet([for (final i in chosen.toList()..sort()) full.threads[i]]);
      return _mapCenters(centers, sub, ownedKeys);
  }
}

PaletteBuildResult _mapCenters(KMeansResult centers, ThreadSet set, Set<String> ownedKeys) {
  final used = <int>{};
  for (var c = 0; c < centers.k; c++) {
    final lab = centers.center(c);
    used.add(set.nearest(lab.l, lab.a, lab.b));
  }
  final threads = [for (final i in used.toList()..sort()) set.threads[i]];
  return PaletteBuildResult(
    threads: threads,
    newKeys: {
      for (final t in threads)
        if (!ownedKeys.contains(t.key)) t.key,
    },
  );
}
