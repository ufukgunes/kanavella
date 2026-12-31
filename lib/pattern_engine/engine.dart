import 'dart:typed_data';

import '../domain/focus_region.dart';
import '../domain/grid.dart';
import '../domain/portrait.dart';
import '../domain/thread.dart';
import 'adjust.dart';
import 'cleanup.dart';
import 'color_science.dart';
import 'palette_builder.dart';
import 'portrait.dart';
import 'quantize.dart';
import 'sampler.dart';
import 'stats.dart';
import 'thread_match.dart';

export 'adjust.dart' show PhotoAdjust;
export 'cleanup.dart' show CleanupLevel;
export 'palette_builder.dart' show PaletteMode, PaletteError;
export 'sampler.dart' show RgbaImage, TransparentMode;

/// İşlem sürümü: aynı girdi + katalog sürümü + tohum + işlem sürümü = aynı çıktı.
const int kEngineVersion = 1;

class CancelledException implements Exception {
  const CancelledException();
  @override
  String toString() => 'İşlem iptal edildi';
}

enum EngineStage { decoding, sampling, quantizing, matching, cleaning, done }

typedef ProgressFn = void Function(EngineStage stage, double fraction);

class PatternRequest {
  const PatternRequest({
    required this.image,
    required this.cols,
    required this.rows,
    required this.maxColors,
    required this.catalog,
    this.modes = const [PaletteMode.detailed],
    this.ownedKeys = const {},
    this.extraOwned = const [],
    this.economicNewLimit = 5,
    this.cleanup = CleanupLevel.balanced,
    this.transparentMode = TransparentMode.empty,
    this.backgroundRgb = 0xFFFFFF,
    this.seed = 20261217,
    this.focus,
    this.adjust = PhotoAdjust.none,
    this.portrait,
  });

  final RgbaImage image;
  final int cols;
  final int rows;
  final int maxColors;
  final List<ThreadColor> catalog;
  final List<PaletteMode> modes;
  final Set<String> ownedKeys;
  final List<ThreadColor> extraOwned;
  final int economicNewLimit;
  final CleanupLevel cleanup;
  final TransparentMode transparentMode;
  final int backgroundRgb;
  final int seed;

  /// Temizlemenin değiştirmeyeceği odak bölgesi (kadraja göre 0–1).
  final FocusRegion? focus;

  /// Parlaklık, karşıtlık ve doygunluk; hücre örneklerine renk seçiminden önce uygulanır.
  final PhotoAdjust adjust;

  /// Portre şablonu: biçimin dışı kesilir; yazı, süs ve çizgi ilmek olarak eklenir.
  final PortraitTemplate? portrait;
}

class PatternResult {
  PatternResult({
    required this.mode,
    required this.cols,
    required this.rows,
    required this.grid,
    required this.palette,
    required this.sourceRgb8,
    required this.cleanupChanged,
    required this.stats,
    required this.meanDeltaE,
    required this.p95DeltaE,
    required this.newKeys,
    required this.uniqueSourceColors,
    required this.requestedColors,
    this.protect,
    this.error,
  });

  factory PatternResult.failed(PaletteMode mode, int cols, int rows, PaletteError error, int requested) => PatternResult(
    mode: mode,
    cols: cols,
    rows: rows,
    grid: PatternGrid(cols, rows),
    palette: const [],
    sourceRgb8: Uint8List(0),
    cleanupChanged: const [],
    stats: const PatternStats(stitches: 0, isolated: 0, colors: 0, rowColorChanges: 0),
    meanDeltaE: 0,
    p95DeltaE: 0,
    newKeys: const {},
    uniqueSourceColors: 0,
    requestedColors: requested,
    error: error,
  );

  final PaletteMode mode;
  final int cols;
  final int rows;
  final PatternGrid grid;

  /// Sıra: ilmek sayısı azalan, eşitlikte marka + kod. Semboller bu sıraya göre verilir.
  final List<ThreadColor> palette;

  /// Hücre başına kaynak örnek (sRGB 8-bit, 3 × hücre).
  final Uint8List sourceRgb8;

  /// Temizlemenin değiştirdiği hücre indeksleri.
  final List<int> cleanupChanged;
  final PatternStats stats;
  final double meanDeltaE;
  final double p95DeltaE;
  final Set<String> newKeys;
  final int uniqueSourceColors;
  final int requestedColors;

  /// Odak bölgesinden türetilen koruma maskesi (yoksa null). Revizyona kopyalanır.
  final BitMask? protect;
  final PaletteError? error;

  bool get ok => error == null;
}

/// Örneklenmiş hücreler: saydamlık, fotoğraf ayarı ve şablon uygulanmış.
class _Cells {
  _Cells(this.resolved, this.ink);
  final ResolvedCells resolved;

  /// Şablonun yazı, süs ve çizgi hücreleri.
  final BitMask? ink;
}

_Cells _sample(PatternRequest req, void Function() check) {
  final sampled = sampleCells(req.image, req.cols, req.rows, checkCancel: check);
  final p = req.portrait;
  final layout = p == null ? null : layoutPortrait(p, req.cols, req.rows);
  if (layout != null) {
    for (var i = 0; i < sampled.coverage.length; i++) {
      if (!layout.photo[i]) sampled.coverage[i] = 0;
    }
  }
  final resolved = resolveTransparency(sampled, req.transparentMode, req.backgroundRgb);
  req.adjust.applyTo(resolved.rgb8);
  final ink = layout == null || layout.ink.isEmpty ? null : layout.ink;
  if (ink != null) {
    for (var i = 0; i < ink.length; i++) {
      if (!ink[i]) continue;
      resolved.empty[i] = false;
      resolved.rgb8[i * 3] = (p!.ink >> 16) & 0xFF;
      resolved.rgb8[i * 3 + 1] = (p.ink >> 8) & 0xFF;
      resolved.rgb8[i * 3 + 2] = p.ink & 0xFF;
    }
  }
  return _Cells(resolved, ink);
}

/// Yazı hücreleri fotoğrafın renklerine karışmaz; rengi, sınırın içinde kalan ayrı bir merkezdir.
ColorPoints _histogram(_Cells cells, LabCache labCache, void Function() check) {
  final ink = cells.ink, empty = cells.resolved.empty;
  final skip = ink == null ? empty : [for (var i = 0; i < empty.length; i++) empty[i] || ink[i]];
  return buildHistogram(cells.resolved.rgb8, skip, labCache, checkCancel: check);
}

KMeansResult _centers(PatternRequest req, _Cells cells, ColorPoints points, LabCache labCache, void Function() check) {
  final ink = cells.ink;
  final km = kMeans(points, ink == null || req.maxColors < 2 ? req.maxColors : req.maxColors - 1, seed: req.seed, checkCancel: check);
  return ink == null ? km : km.withCenter(labCache.of(req.portrait!.ink), ink.countSet.toDouble());
}

/// Görüntüden desen seçeneklerini üretir. Aynı kadraj ve merkezler tüm modlarda paylaşılır.
Map<PaletteMode, PatternResult> generatePatterns(PatternRequest req, {ProgressFn? onProgress, bool Function()? isCancelled}) {
  void check() {
    if (isCancelled != null && isCancelled()) throw const CancelledException();
  }

  onProgress?.call(EngineStage.sampling, 0);
  final cells = _sample(req, check);
  final resolved = cells.resolved;
  onProgress?.call(EngineStage.quantizing, 0.3);
  final labCache = LabCache();
  final points = _histogram(cells, labCache, check);
  final km = _centers(req, cells, points, labCache, check);
  onProgress?.call(EngineStage.matching, 0.55);

  final n = req.cols * req.rows;
  final sourceLab = Float64List(n * 3);
  for (var i = 0; i < n; i++) {
    if (resolved.empty[i]) continue;
    final lab = labCache.of(_rgbAt(resolved.rgb8, i));
    sourceLab[i * 3] = lab.l;
    sourceLab[i * 3 + 1] = lab.a;
    sourceLab[i * 3 + 2] = lab.b;
  }

  final out = <PaletteMode, PatternResult>{};
  var done = 0;
  for (final mode in req.modes) {
    check();
    final pb = buildPalette(
      mode: mode,
      centers: km,
      catalog: req.catalog,
      ownedKeys: req.ownedKeys,
      economicNewLimit: req.economicNewLimit,
      extraOwned: req.extraOwned,
    );
    if (pb.error != null) {
      out[mode] = PatternResult.failed(mode, req.cols, req.rows, pb.error!, req.maxColors);
      continue;
    }
    out[mode] = _assignAndClean(req, mode, pb, cells, sourceLab, labCache, points.uniqueColors + (cells.ink == null ? 0 : 1), check);
    done++;
    onProgress?.call(EngineStage.cleaning, 0.55 + 0.45 * done / req.modes.length);
  }
  onProgress?.call(EngineStage.done, 1);
  return out;
}

/// Aynı işlem, aşamalar arasında [yieldFn] ile kontrolü bırakarak (web: bölünmüş görev).
Future<Map<PaletteMode, PatternResult>> generatePatternsStaged(
  PatternRequest req, {
  required Future<void> Function() yieldFn,
  ProgressFn? onProgress,
  bool Function()? isCancelled,
}) async {
  void check() {
    if (isCancelled != null && isCancelled()) throw const CancelledException();
  }

  onProgress?.call(EngineStage.sampling, 0);
  await yieldFn();
  final cells = _sample(req, check);
  final resolved = cells.resolved;
  onProgress?.call(EngineStage.quantizing, 0.3);
  await yieldFn();
  check();
  final labCache = LabCache();
  final points = _histogram(cells, labCache, check);
  await yieldFn();
  check();
  final km = _centers(req, cells, points, labCache, check);
  onProgress?.call(EngineStage.matching, 0.55);
  await yieldFn();
  check();
  final n = req.cols * req.rows;
  final sourceLab = Float64List(n * 3);
  for (var i = 0; i < n; i++) {
    if (resolved.empty[i]) continue;
    final lab = labCache.of(_rgbAt(resolved.rgb8, i));
    sourceLab[i * 3] = lab.l;
    sourceLab[i * 3 + 1] = lab.a;
    sourceLab[i * 3 + 2] = lab.b;
  }
  final out = <PaletteMode, PatternResult>{};
  var done = 0;
  for (final mode in req.modes) {
    await yieldFn();
    check();
    final pb = buildPalette(
      mode: mode,
      centers: km,
      catalog: req.catalog,
      ownedKeys: req.ownedKeys,
      economicNewLimit: req.economicNewLimit,
      extraOwned: req.extraOwned,
    );
    if (pb.error != null) {
      out[mode] = PatternResult.failed(mode, req.cols, req.rows, pb.error!, req.maxColors);
      continue;
    }
    out[mode] = _assignAndClean(req, mode, pb, cells, sourceLab, labCache, points.uniqueColors + (cells.ink == null ? 0 : 1), check);
    done++;
    onProgress?.call(EngineStage.cleaning, 0.55 + 0.45 * done / req.modes.length);
  }
  onProgress?.call(EngineStage.done, 1);
  return out;
}

int _rgbAt(Uint8List rgb8, int i) => (rgb8[i * 3] << 16) | (rgb8[i * 3 + 1] << 8) | rgb8[i * 3 + 2];

PatternResult _assignAndClean(
  PatternRequest req,
  PaletteMode mode,
  PaletteBuildResult pb,
  _Cells source,
  Float64List sourceLab,
  LabCache labCache,
  int uniqueColors,
  void Function() check,
) {
  final n = req.cols * req.rows;
  final resolved = source.resolved, ink = source.ink;
  final set = ThreadSet(pb.threads);
  final assigner = CellAssigner(set);
  final raw = Uint16List(n);
  for (var i = 0; i < n; i++) {
    if ((i & 4095) == 0) check();
    if (resolved.empty[i]) {
      raw[i] = kEmptyCell;
      continue;
    }
    final rgb = _rgbAt(resolved.rgb8, i);
    raw[i] = assigner.assign(rgb, labCache.of(rgb));
  }
  // Kullanılan renkleri say, sırala: ilmek sayısı azalan, eşitlikte marka + kod.
  final counts = List<int>.filled(set.length, 0);
  for (final c in raw) {
    if (c != kEmptyCell) counts[c]++;
  }
  final order =
      [
        for (var i = 0; i < set.length; i++)
          if (counts[i] > 0) i,
      ]..sort((a, b) {
        final c = counts[b].compareTo(counts[a]);
        return c != 0 ? c : compareThreads(set.threads[a], set.threads[b]);
      });
  final remap = List<int>.filled(set.length, kEmptyCell);
  for (var j = 0; j < order.length; j++) {
    remap[order[j]] = j;
  }
  final palette = [for (final i in order) set.threads[i]];
  final cells = Uint16List(n);
  for (var i = 0; i < n; i++) {
    cells[i] = raw[i] == kEmptyCell ? kEmptyCell : remap[raw[i]];
  }
  var grid = PatternGrid(req.cols, req.rows, cells);
  final paletteLab = Float64List(palette.length * 3);
  for (var j = 0; j < palette.length; j++) {
    final l = rgbIntToLab(palette[j].rgb);
    paletteLab[j * 3] = l.l;
    paletteLab[j * 3 + 1] = l.a;
    paletteLab[j * 3 + 2] = l.b;
  }
  check();
  final protect = req.focus?.toMask(req.cols, req.rows);
  // Temizleme şablonun yazısına ve çizgisine dokunmaz.
  final guarded = ink == null || protect == null ? (protect ?? ink) : (protect.copy()..addAll(ink));
  final cleaned = cleanupIsolated(grid: grid, level: req.cleanup, sourceLab: sourceLab, paletteLab: paletteLab, protect: guarded);
  grid = cleaned.grid;

  // Temizleme bir rengi tamamen ortadan kaldırmış olabilir: paleti sıkıştır.
  final finalCounts = grid.countsPerColor(palette.length);
  var finalPalette = palette;
  if (finalCounts.any((c) => c == 0)) {
    final keep = [
      for (var j = 0; j < palette.length; j++)
        if (finalCounts[j] > 0) j,
    ];
    final m = List<int>.filled(palette.length, kEmptyCell);
    for (var k = 0; k < keep.length; k++) {
      m[keep[k]] = k;
    }
    for (var i = 0; i < n; i++) {
      final c = grid.cells[i];
      if (c != kEmptyCell) grid.cells[i] = m[c];
    }
    finalPalette = [for (final j in keep) palette[j]];
    final pl = Float64List(keep.length * 3);
    for (var k = 0; k < keep.length; k++) {
      pl.setRange(k * 3, k * 3 + 3, paletteLab, keep[k] * 3);
    }
    paletteLab.setAll(0, pl);
  }

  // ΔE00 istatistikleri (boş hücreler ve şablonun yazısı hariç: ikisinin de fotoğrafta karşılığı yok).
  final des = <double>[];
  final deCache = <int, double>{};
  for (var i = 0; i < n; i++) {
    final c = grid.cells[i];
    if (c == kEmptyCell || (ink != null && ink[i])) continue;
    final key = _rgbAt(resolved.rgb8, i) * kMaxPaletteSize + c;
    final d = deCache.putIfAbsent(
      key,
      () => deltaE00(sourceLab[i * 3], sourceLab[i * 3 + 1], sourceLab[i * 3 + 2], paletteLab[c * 3], paletteLab[c * 3 + 1], paletteLab[c * 3 + 2]),
    );
    des.add(d);
  }
  var mean = 0.0, p95 = 0.0;
  if (des.isNotEmpty) {
    for (final d in des) {
      mean += d;
    }
    mean /= des.length;
    des.sort();
    p95 = des[((des.length - 1) * 0.95).round()];
  }

  return PatternResult(
    mode: mode,
    cols: req.cols,
    rows: req.rows,
    grid: grid,
    palette: finalPalette,
    sourceRgb8: resolved.rgb8,
    cleanupChanged: cleaned.changedIndices,
    stats: computeStats(grid),
    meanDeltaE: mean,
    p95DeltaE: p95,
    newKeys: {
      for (final t in finalPalette)
        if (!req.ownedKeys.contains(t.key)) t.key,
    },
    uniqueSourceColors: uniqueColors,
    requestedColors: req.maxColors,
    protect: protect,
  );
}
