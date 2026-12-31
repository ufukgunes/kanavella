import 'dart:typed_data';

import '../domain/thread.dart';
import 'color_science.dart';

/// Lab değerleri önceden hesaplanmış iplik listesi. Sıra: marka + kod (eşitlikte karar sırası).
class ThreadSet {
  ThreadSet(List<ThreadColor> threads) : threads = [...threads]..sort(compareThreads) {
    lab = Float64List(this.threads.length * 3);
    for (var i = 0; i < this.threads.length; i++) {
      final l = rgbIntToLab(this.threads[i].rgb);
      lab[i * 3] = l.l;
      lab[i * 3 + 1] = l.a;
      lab[i * 3 + 2] = l.b;
    }
  }

  final List<ThreadColor> threads;
  late final Float64List lab;

  int get length => threads.length;
  bool get isEmpty => threads.isEmpty;

  double deltaTo(int i, double l, double a, double b) => deltaE00(l, a, b, lab[i * 3], lab[i * 3 + 1], lab[i * 3 + 2]);

  /// CIEDE2000 ile en yakın iplik. Eşit farkta düşük indeks (marka, kod) kazanır.
  int nearest(double l, double a, double b) {
    var best = -1;
    var bestD = double.infinity;
    for (var i = 0; i < threads.length; i++) {
      final d = deltaTo(i, l, a, b);
      if (d < bestD) {
        bestD = d;
        best = i;
      }
    }
    return best;
  }
}

/// [threads] içinde [rgb] rengine en yakın iplik (ΔE00).
ThreadColor nearestThread(List<ThreadColor> threads, int rgb) {
  final set = ThreadSet(threads);
  final lab = rgbIntToLab(rgb);
  return set.threads[set.nearest(lab.l, lab.a, lab.b)];
}

/// Hücreleri nihai palete atar. Tekrarlanan renkler önbellekten gelir; ΔE76 ile en yakın
/// [candidates] aday seçilir, son karar ΔE00 ile verilir.
class CellAssigner {
  CellAssigner(this.palette, {this.candidates = 16});

  final ThreadSet palette;
  final int candidates;
  final Map<int, int> _cache = {};
  final Map<int, double> _deCache = {};

  /// (palet indeksi, ΔE00) döner.
  int assign(int rgb, Lab lab) {
    final hit = _cache[rgb];
    if (hit != null) return hit;
    final n = palette.length;
    final pl = palette.lab;
    int best;
    double bestD;
    if (n <= candidates) {
      best = -1;
      bestD = double.infinity;
      for (var i = 0; i < n; i++) {
        final d = palette.deltaTo(i, lab.l, lab.a, lab.b);
        if (d < bestD) {
          bestD = d;
          best = i;
        }
      }
    } else {
      // Aday daraltma: ΔE76² ile en yakın [candidates] indeks.
      final idx = List<int>.generate(n, (i) => i);
      final d76 = Float64List(n);
      for (var i = 0; i < n; i++) {
        d76[i] = deltaE76Sq(lab.l, lab.a, lab.b, pl[i * 3], pl[i * 3 + 1], pl[i * 3 + 2]);
      }
      idx.sort((x, y) {
        final c = d76[x].compareTo(d76[y]);
        return c != 0 ? c : x.compareTo(y);
      });
      best = -1;
      bestD = double.infinity;
      final cand = idx.sublist(0, candidates)..sort();
      for (final i in cand) {
        final d = palette.deltaTo(i, lab.l, lab.a, lab.b);
        if (d < bestD) {
          bestD = d;
          best = i;
        }
      }
    }
    _cache[rgb] = best;
    _deCache[rgb] = bestD;
    return best;
  }

  double deltaFor(int rgb) => _deCache[rgb] ?? 0;
}
