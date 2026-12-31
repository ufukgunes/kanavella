import 'dart:typed_data';

import 'color_science.dart';
import 'rng.dart';

/// Hücre renklerinin ağırlıklı Lab histogramı (5 bit/kanal kutular).
class ColorPoints {
  ColorPoints(this.lab, this.weight, this.uniqueColors);

  /// 3 × nokta, kutudaki hücrelerin ortalama Lab değeri.
  final Float64List lab;
  final Float64List weight;

  /// Kaynakta görülen benzersiz 24-bit renk sayısı.
  final int uniqueColors;

  int get length => weight.length;
}

/// 24-bit renk → Lab önbelleği.
class LabCache {
  final Map<int, Lab> _m = {};
  Lab of(int rgb) => _m.putIfAbsent(rgb, () => rgbIntToLab(rgb));
  int get size => _m.length;
}

ColorPoints buildHistogram(Uint8List rgb8, List<bool> empty, LabCache cache, {void Function()? checkCancel}) {
  final n = empty.length;
  final bins = <int, List<double>>{}; // key -> [sumL, sumA, sumB, count]
  final unique = <int>{};
  for (var i = 0; i < n; i++) {
    if ((i & 4095) == 0) checkCancel?.call();
    if (empty[i]) continue;
    final r = rgb8[i * 3], g = rgb8[i * 3 + 1], b = rgb8[i * 3 + 2];
    final rgb = (r << 16) | (g << 8) | b;
    unique.add(rgb);
    final key = ((r >> 3) << 10) | ((g >> 3) << 5) | (b >> 3);
    final lab = cache.of(rgb);
    final acc = bins.putIfAbsent(key, () => [0, 0, 0, 0]);
    acc[0] += lab.l;
    acc[1] += lab.a;
    acc[2] += lab.b;
    acc[3] += 1;
  }
  final keys = bins.keys.toList()..sort();
  final lab = Float64List(keys.length * 3);
  final w = Float64List(keys.length);
  for (var i = 0; i < keys.length; i++) {
    final acc = bins[keys[i]]!;
    lab[i * 3] = acc[0] / acc[3];
    lab[i * 3 + 1] = acc[1] / acc[3];
    lab[i * 3 + 2] = acc[2] / acc[3];
    w[i] = acc[3];
  }
  return ColorPoints(lab, w, unique.length);
}

class KMeansResult {
  KMeansResult(this.centers, this.weights);

  /// 3 × merkez, Lab.
  final Float64List centers;

  /// Her merkeze düşen toplam hücre ağırlığı.
  final Float64List weights;

  int get k => weights.length;
  Lab center(int i) => Lab(centers[i * 3], centers[i * 3 + 1], centers[i * 3 + 2]);

  /// Belli bir rengi paletin seçimine katar (şablonun yazı rengi).
  KMeansResult withCenter(Lab lab, double weight) =>
      KMeansResult(Float64List.fromList([...centers, lab.l, lab.a, lab.b]), Float64List.fromList([...weights, weight]));
}

/// Sabit tohumlu, ağırlıklı k-means++ (Lab, ΔE76²). Tek renkli girdiye zorla renk eklemez.
KMeansResult kMeans(ColorPoints pts, int k, {int seed = 1, int maxIter = 30, void Function()? checkCancel}) {
  final n = pts.length;
  if (n == 0) return KMeansResult(Float64List(0), Float64List(0));
  if (k > n) k = n;
  final p = pts.lab;
  final w = pts.weight;
  final rng = XorShift32(seed);
  final centers = Float64List(k * 3);
  final chosen = <int>{};

  // İlk merkez: ağırlıkla orantılı seçim.
  var total = 0.0;
  for (var i = 0; i < n; i++) {
    total += w[i];
  }
  var first = _pickWeighted(w, total, rng.nextDouble());
  chosen.add(first);
  _setCenter(centers, 0, p, first);

  final d2 = Float64List(n);
  for (var i = 0; i < n; i++) {
    d2[i] = _dist2(p, i, centers, 0);
  }
  for (var c = 1; c < k; c++) {
    checkCancel?.call();
    var sum = 0.0;
    final score = Float64List(n);
    for (var i = 0; i < n; i++) {
      score[i] = chosen.contains(i) ? 0 : d2[i] * w[i];
      sum += score[i];
    }
    int pick;
    if (sum <= 0) {
      // Kalan tüm noktalar mevcut merkezlerle aynı: yeni renk uydurma, k'yı küçült.
      return _finish(p, w, Float64List.sublistView(centers, 0, c * 3), c, maxIter, checkCancel);
    }
    pick = _pickWeighted(score, sum, rng.nextDouble());
    chosen.add(pick);
    _setCenter(centers, c, p, pick);
    for (var i = 0; i < n; i++) {
      final d = _dist2(p, i, centers, c);
      if (d < d2[i]) d2[i] = d;
    }
  }
  return _finish(p, w, centers, k, maxIter, checkCancel);
}

KMeansResult _finish(Float64List p, Float64List w, Float64List initCenters, int k, int maxIter, void Function()? checkCancel) {
  final n = w.length;
  final centers = Float64List.fromList(initCenters);
  final assign = Int32List(n)..fillRange(0, n, -1);
  final sums = Float64List(k * 3);
  final cw = Float64List(k);
  for (var iter = 0; iter < maxIter; iter++) {
    checkCancel?.call();
    var changed = 0;
    for (var i = 0; i < n; i++) {
      var best = 0;
      var bestD = double.infinity;
      for (var c = 0; c < k; c++) {
        final d = _dist2(p, i, centers, c);
        if (d < bestD) {
          bestD = d;
          best = c;
        }
      }
      if (assign[i] != best) {
        assign[i] = best;
        changed++;
      }
    }
    sums.fillRange(0, sums.length, 0);
    cw.fillRange(0, k, 0);
    for (var i = 0; i < n; i++) {
      final c = assign[i];
      sums[c * 3] += p[i * 3] * w[i];
      sums[c * 3 + 1] += p[i * 3 + 1] * w[i];
      sums[c * 3 + 2] += p[i * 3 + 2] * w[i];
      cw[c] += w[i];
    }
    for (var c = 0; c < k; c++) {
      if (cw[c] > 0) {
        centers[c * 3] = sums[c * 3] / cw[c];
        centers[c * 3 + 1] = sums[c * 3 + 1] / cw[c];
        centers[c * 3 + 2] = sums[c * 3 + 2] / cw[c];
      } else {
        // Boş küme: merkezine en uzak ağırlıklı noktayı al (deterministik, eşitlikte küçük indeks).
        var far = -1;
        var farD = -1.0;
        for (var i = 0; i < n; i++) {
          final d = _dist2(p, i, centers, assign[i]) * w[i];
          if (d > farD) {
            farD = d;
            far = i;
          }
        }
        if (far >= 0 && farD > 0) {
          _setCenter(centers, c, p, far);
          assign[far] = c;
          changed++;
        }
      }
    }
    if (changed == 0 && iter > 0) break;
  }
  // Son ağırlıklar.
  cw.fillRange(0, k, 0);
  for (var i = 0; i < n; i++) {
    final c = assign[i];
    if (c >= 0) cw[c] += w[i];
  }
  // Ağırlığı sıfır kalan merkezleri at.
  final keep = <int>[
    for (var c = 0; c < k; c++)
      if (cw[c] > 0) c,
  ];
  final outC = Float64List(keep.length * 3);
  final outW = Float64List(keep.length);
  for (var j = 0; j < keep.length; j++) {
    final c = keep[j];
    outC[j * 3] = centers[c * 3];
    outC[j * 3 + 1] = centers[c * 3 + 1];
    outC[j * 3 + 2] = centers[c * 3 + 2];
    outW[j] = cw[c];
  }
  return KMeansResult(outC, outW);
}

int _pickWeighted(Float64List w, double total, double r) {
  var target = r * total;
  for (var i = 0; i < w.length; i++) {
    target -= w[i];
    if (target < 0 && w[i] > 0) return i;
  }
  for (var i = w.length - 1; i >= 0; i--) {
    if (w[i] > 0) return i;
  }
  return 0;
}

void _setCenter(Float64List centers, int c, Float64List p, int i) {
  centers[c * 3] = p[i * 3];
  centers[c * 3 + 1] = p[i * 3 + 1];
  centers[c * 3 + 2] = p[i * 3 + 2];
}

double _dist2(Float64List p, int i, Float64List centers, int c) {
  final dl = p[i * 3] - centers[c * 3];
  final da = p[i * 3 + 1] - centers[c * 3 + 1];
  final db = p[i * 3 + 2] - centers[c * 3 + 2];
  return dl * dl + da * da + db * db;
}
