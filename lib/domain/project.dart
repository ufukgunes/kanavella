import 'dart:convert';
import 'dart:typed_data';

import '../pattern_engine/adjust.dart';
import '../pattern_engine/cleanup.dart';
import '../pattern_engine/image_input.dart';
import '../pattern_engine/palette_builder.dart';
import '../pattern_engine/sampler.dart';
import 'fabric.dart';
import 'focus_region.dart';
import 'frame_size.dart';
import 'grid.dart';
import 'ids.dart';
import 'portrait.dart';
import 'stitch_order.dart';
import 'thread.dart';
import 'work_log.dart';

enum ProjectKind { photo, text, sample, design }

enum ProjectStatus { active, completed, archived }

/// Desenin üretim ayarları. Aynı ayar + kaynak + katalog sürümü = aynı desen.
class GenerationSettings {
  const GenerationSettings({
    required this.cols,
    required this.rows,
    this.count = 14,
    this.marginCm = 5,
    this.maxColors = 12,
    this.mode = PaletteMode.detailed,
    this.cleanup = CleanupLevel.balanced,
    this.economicNewLimit = 5,
    this.seed = 20261217,
    this.transparentMode = TransparentMode.empty,
    this.backgroundRgb = 0xFFFFFF,
    this.catalogId = 'kanavella-demo',
    this.catalogVersion = 'demo-2',
    this.engineVersion = 1,
    this.crop,
    this.focus,
    this.frame,
    this.adjust = PhotoAdjust.none,
    this.portrait,
  });

  final int cols;
  final int rows;
  final double count;
  final double marginCm;
  final int maxColors;
  final PaletteMode mode;
  final CleanupLevel cleanup;
  final int economicNewLimit;
  final int seed;
  final TransparentMode transparentMode;
  final int backgroundRgb;
  final String catalogId;
  final String catalogVersion;
  final int engineVersion;
  final CropSpec? crop;

  /// Temizlemeden korunan odak bölgesi (kadraja göre); yeniden üretimde aynı yere düşer.
  final FocusRegion? focus;

  /// Kırpma ekranında yazılan çerçeve ölçüsü; kadrajın oranı hazır listedense null.
  final FrameSize? frame;

  /// Fotoğraf ayarı (parlaklık, karşıtlık, doygunluk); yeniden üretimde aynen uygulanır.
  final PhotoAdjust adjust;

  /// Portre şablonu; yeniden üretimde yazısı ve biçimiyle aynen uygulanır.
  final PortraitTemplate? portrait;

  FabricCalc fabric() => FabricCalc(columns: cols, rows: rows, count: count, marginCm: marginCm);

  GenerationSettings copyWith({
    int? cols,
    int? rows,
    double? count,
    double? marginCm,
    int? maxColors,
    PaletteMode? mode,
    CleanupLevel? cleanup,
    int? economicNewLimit,
    int? seed,
    TransparentMode? transparentMode,
    int? backgroundRgb,
    String? catalogId,
    String? catalogVersion,
    int? engineVersion,
    CropSpec? crop,
    FocusRegion? focus,
    FrameSize? frame,
    PhotoAdjust? adjust,
    PortraitTemplate? portrait,
  }) => GenerationSettings(
    cols: cols ?? this.cols,
    rows: rows ?? this.rows,
    count: count ?? this.count,
    marginCm: marginCm ?? this.marginCm,
    maxColors: maxColors ?? this.maxColors,
    mode: mode ?? this.mode,
    cleanup: cleanup ?? this.cleanup,
    economicNewLimit: economicNewLimit ?? this.economicNewLimit,
    seed: seed ?? this.seed,
    transparentMode: transparentMode ?? this.transparentMode,
    backgroundRgb: backgroundRgb ?? this.backgroundRgb,
    catalogId: catalogId ?? this.catalogId,
    catalogVersion: catalogVersion ?? this.catalogVersion,
    engineVersion: engineVersion ?? this.engineVersion,
    crop: crop ?? this.crop,
    focus: focus ?? this.focus,
    frame: frame ?? this.frame,
    adjust: adjust ?? this.adjust,
    portrait: portrait ?? this.portrait,
  );

  Map<String, Object?> toJson() => {
    'cols': cols,
    'rows': rows,
    'count': count,
    'marginCm': marginCm,
    'maxColors': maxColors,
    'mode': mode.name,
    'cleanup': cleanup.name,
    'economicNewLimit': economicNewLimit,
    'seed': seed,
    'transparentMode': transparentMode.name,
    'backgroundRgb': backgroundRgb,
    'catalogId': catalogId,
    'catalogVersion': catalogVersion,
    'engineVersion': engineVersion,
    if (crop != null) 'crop': crop!.toJson(),
    if (focus != null) 'focus': focus!.toJson(),
    if (frame != null) 'frame': frame!.toJson(),
    if (!adjust.isNeutral) 'adjust': adjust.toJson(),
    if (portrait != null) 'portrait': portrait!.toJson(),
  };

  static GenerationSettings fromJson(Map<String, Object?> j) => GenerationSettings(
    cols: (j['cols'] as num).toInt(),
    rows: (j['rows'] as num).toInt(),
    count: (j['count'] as num?)?.toDouble() ?? 14,
    marginCm: (j['marginCm'] as num?)?.toDouble() ?? 5,
    maxColors: (j['maxColors'] as num?)?.toInt() ?? 12,
    mode: _enumByName(PaletteMode.values, j['mode'], PaletteMode.detailed),
    cleanup: _enumByName(CleanupLevel.values, j['cleanup'], CleanupLevel.balanced),
    economicNewLimit: (j['economicNewLimit'] as num?)?.toInt() ?? 5,
    seed: (j['seed'] as num?)?.toInt() ?? 20261217,
    transparentMode: _enumByName(TransparentMode.values, j['transparentMode'], TransparentMode.empty),
    backgroundRgb: (j['backgroundRgb'] as num?)?.toInt() ?? 0xFFFFFF,
    catalogId: (j['catalogId'] as String?) ?? 'kanavella-demo',
    catalogVersion: (j['catalogVersion'] as String?) ?? 'demo-1',
    engineVersion: (j['engineVersion'] as num?)?.toInt() ?? 1,
    crop: j['crop'] == null ? null : CropSpec.fromJson((j['crop'] as Map).cast<String, Object?>()),
    focus: FocusRegion.fromJson(j['focus']),
    frame: FrameSize.fromJson(j['frame']),
    adjust: PhotoAdjust.fromJson(j['adjust']),
    portrait: PortraitTemplate.fromJson(j['portrait']),
  );
}

T _enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

/// Revizyona kopyalanmış palet girdisi. Katalog güncellemesi eski şemanın renk ve sembollerini değiştirmez.
class PaletteEntry {
  const PaletteEntry({required this.thread, required this.symbol});
  final ThreadColor thread;
  final String symbol;

  Map<String, Object?> toJson() => {'thread': thread.toJson(), 'symbol': symbol};
  static PaletteEntry fromJson(Map<String, Object?> j) =>
      PaletteEntry(thread: ThreadColor.fromJson((j['thread'] as Map).cast<String, Object?>()), symbol: j['symbol'] as String);

  PaletteEntry withThread(ThreadColor t) => PaletteEntry(thread: t, symbol: symbol);
}

/// Bir desen sürümü. Grid, palet, maskeler ve ilerleme birlikte taşınır.
class PatternRevision {
  PatternRevision({
    required this.id,
    required this.projectId,
    required this.createdAt,
    required this.settings,
    required this.grid,
    required this.baseGrid,
    required this.palette,
    this.basePalette,
    this.parentId,
    this.reason = 'create',
    this.sourceRgb8,
    BitMask? protect,
    BitMask? edited,
    BitMask? progress,
    this.progressSeq = 0,
    Map<int, String>? parked,
    StitchOrder? order,
  }) : protect = protect ?? BitMask(grid.length),
       edited = edited ?? BitMask(grid.length),
       progress = progress ?? BitMask(grid.length),
       parked = parked ?? {},
       order = order ?? StitchOrder(grid.length);

  final String id;
  final String projectId;
  final DateTime createdAt;
  final String? parentId;
  final String reason;
  GenerationSettings settings;
  PatternGrid grid;

  /// Üretimden çıkan (elle düzenleme öncesi) grid: önce/sonra karşılaştırması için.
  PatternGrid baseGrid;
  List<PaletteEntry> palette;

  /// [baseGrid] indekslerinin paleti. Null = [palette] ile aynı; renk birleştirme veya iplik
  /// değişimi paleti değiştirirken ilk palet burada kalır, böylece "önce" görünümü bozulmaz.
  List<PaletteEntry>? basePalette;

  /// Hücre başına kaynak örnek (sRGB 8-bit, 3 × hücre). Yazı modunda yok.
  Uint8List? sourceRgb8;
  BitMask protect;
  BitMask edited;
  BitMask progress;

  /// Anlık görüntüye işlenmiş son günlük sırası.
  int progressSeq;

  /// İpliği bırakılan hücreler: hücre → iplik anahtarı. Hücre işlenince veya ipliği değişince kayıt
  /// silinmez, yalnız geçersiz olur ([parkedCells]); geri alınca işaret yeniden görünür.
  final Map<int, String> parked;

  /// İşaretlerin hangi sırayla ve hangi gün konduğu.
  final StitchOrder order;

  /// Hücredeki ipliğin anahtarı; boş hücrede null.
  String? threadKeyAt(int i) {
    final c = grid.cells[i];
    return c == kEmptyCell || c >= palette.length ? null : palette[c].thread.key;
  }

  /// Hâlâ işlenmemiş ve ipliği aynı olan bırakma yerleri, satır sırasıyla.
  List<int> get parkedCells => [
    for (final MapEntry(key: i, value: thread) in parked.entries)
      if (i < grid.length && !progress[i] && threadKeyAt(i) == thread) i,
  ]..sort();

  bool get hasProgress => !progress.isEmpty;

  List<PaletteEntry> get effectiveBasePalette => basePalette ?? palette;

  PatternRevision copyAsNew({required String reason}) => PatternRevision(
    id: newId(),
    projectId: projectId,
    createdAt: DateTime.now().toUtc(),
    parentId: id,
    reason: reason,
    settings: settings,
    grid: grid.copy(),
    baseGrid: baseGrid.copy(),
    palette: [...palette],
    basePalette: basePalette == null ? null : [...basePalette!],
    sourceRgb8: sourceRgb8 == null ? null : Uint8List.fromList(sourceRgb8!),
    protect: protect.copy(),
    edited: edited.copy(),
    progress: progress.copy(),
    parked: {...parked},
    order: order.copy(),
  );

  Map<String, Object?> toJson() {
    final stitchOrder = order.encode(progress);
    return {
      'id': id,
      'projectId': projectId,
      'createdAt': createdAt.toIso8601String(),
      'parentId': parentId,
      'reason': reason,
      'settings': settings.toJson(),
      'width': grid.width,
      'height': grid.height,
      'grid': encodeU16(grid.cells),
      'baseGrid': encodeU16(baseGrid.cells),
      'palette': [for (final p in palette) p.toJson()],
      if (basePalette != null) 'basePalette': [for (final p in basePalette!) p.toJson()],
      'source': sourceRgb8 == null ? null : base64Encode(sourceRgb8!),
      'protect': base64Encode(protect.bytes),
      'edited': base64Encode(edited.bytes),
      'progress': base64Encode(progress.bytes),
      'progressSeq': progressSeq,
      if (parked.isNotEmpty) 'parked': parkedToJson(parked),
      if (stitchOrder.isNotEmpty) 'order': base64Encode(stitchOrder),
    };
  }

  static PatternRevision fromJson(Map<String, Object?> j) {
    final w = (j['width'] as num).toInt();
    final h = (j['height'] as num).toInt();
    final n = w * h;
    final grid = PatternGrid(w, h, decodeU16(j['grid'] as String, n));
    final base = j['baseGrid'] == null ? grid.copy() : PatternGrid(w, h, decodeU16(j['baseGrid'] as String, n));
    final palette = [for (final p in (j['palette'] as List)) PaletteEntry.fromJson((p as Map).cast<String, Object?>())];
    final basePalette = palettesFromJson(j['basePalette']);
    if (!grid.isValidFor(palette.length) || !base.isValidFor((basePalette ?? palette).length)) {
      throw const FormatException('Geçersiz hücre indeksi');
    }
    BitMask mask(String key) {
      final s = j[key] as String?;
      if (s == null) return BitMask(n);
      return BitMask(n, Uint8List.fromList(base64Decode(s)));
    }

    final src = j['source'] as String?;
    final sourceBytes = src == null ? null : Uint8List.fromList(base64Decode(src));
    if (sourceBytes != null && sourceBytes.length != n * 3) {
      throw const FormatException('Kaynak örnek uzunluğu uyuşmuyor');
    }
    return PatternRevision(
      id: j['id'] as String,
      projectId: j['projectId'] as String,
      createdAt: DateTime.parse(j['createdAt'] as String),
      parentId: j['parentId'] as String?,
      reason: (j['reason'] as String?) ?? 'create',
      settings: GenerationSettings.fromJson((j['settings'] as Map).cast<String, Object?>()),
      grid: grid,
      baseGrid: base,
      palette: palette,
      basePalette: basePalette,
      sourceRgb8: sourceBytes,
      protect: mask('protect'),
      edited: mask('edited'),
      progress: mask('progress'),
      progressSeq: (j['progressSeq'] as num?)?.toInt() ?? 0,
      parked: parkedFromJson(j['parked'], n),
      order: StitchOrder.fromJson(j['order'], n),
    );
  }
}

Map<String, String> parkedToJson(Map<int, String> parked) => {for (final e in parked.entries) '${e.key}': e.value};

/// Bozuk veya desenin dışında kalan kayıt atlanır; işaretin kaybı deseni açılmaz yapmaz.
Map<int, String> parkedFromJson(Object? j, int cells) {
  final out = <int, String>{};
  if (j is! Map) return out;
  for (final e in j.entries) {
    final i = int.tryParse('${e.key}'), thread = e.value;
    if (i != null && i >= 0 && i < cells && thread is String) out[i] = thread;
  }
  return out;
}

/// İsteğe bağlı palet listesi (yoksa null).
List<PaletteEntry>? palettesFromJson(Object? j) => j is List ? [for (final p in j) PaletteEntry.fromJson((p as Map).cast<String, Object?>())] : null;

String encodeU16(Uint16List v) {
  final bytes = ByteData(v.length * 2);
  for (var i = 0; i < v.length; i++) {
    bytes.setUint16(i * 2, v[i], Endian.little);
  }
  return base64Encode(bytes.buffer.asUint8List());
}

Uint16List decodeU16(String s, int expectedLength) {
  final raw = base64Decode(s);
  if (raw.length != expectedLength * 2) throw const FormatException('Grid uzunluğu uyuşmuyor');
  final bd = ByteData.sublistView(raw);
  final out = Uint16List(expectedLength);
  for (var i = 0; i < expectedLength; i++) {
    out[i] = bd.getUint16(i * 2, Endian.little);
  }
  return out;
}

/// Son konum, yakınlaştırma ve seçili renk. Projeden ayrı kaydedilir.
class ViewState {
  const ViewState({this.scale, this.dx, this.dy, this.focusColor, this.lastX, this.lastY, this.viewMode = 'symbol'});
  final double? scale;
  final double? dx;
  final double? dy;
  final int? focusColor;
  final int? lastX;
  final int? lastY;
  final String viewMode;

  Map<String, Object?> toJson() => {'scale': scale, 'dx': dx, 'dy': dy, 'focusColor': focusColor, 'lastX': lastX, 'lastY': lastY, 'viewMode': viewMode};

  static ViewState fromJson(Map<String, Object?>? j) {
    if (j == null) return const ViewState();
    return ViewState(
      scale: (j['scale'] as num?)?.toDouble(),
      dx: (j['dx'] as num?)?.toDouble(),
      dy: (j['dy'] as num?)?.toDouble(),
      focusColor: (j['focusColor'] as num?)?.toInt(),
      lastX: (j['lastX'] as num?)?.toInt(),
      lastY: (j['lastY'] as num?)?.toInt(),
      viewMode: (j['viewMode'] as String?) ?? 'symbol',
    );
  }
}

class Project {
  Project({
    required this.id,
    required this.name,
    required this.kind,
    required this.createdAt,
    required this.updatedAt,
    required this.activeRevisionId,
    required this.revisionIds,
    this.status = ProjectStatus.active,
    this.isSample = false,
    this.lastBackupAt,
    this.stitchesPerHour,
    this.keepFullSource = false,
    this.hasSource = false,
    this.totalStitches = 0,
    this.doneStitches = 0,
    this.colorCount = 0,
    this.workLog = const WorkLog(),
    this.doneAtBackup,
    this.thumb,
    this.originId,
  });

  final String id;
  String name;
  final ProjectKind kind;
  ProjectStatus status;
  final bool isSample;
  final DateTime createdAt;
  DateTime updatedAt;
  String activeRevisionId;
  List<String> revisionIds;
  DateTime? lastBackupAt;
  double? stitchesPerHour;
  bool keepFullSource;
  bool hasSource;

  // Ana sayfa özeti için önbellek.
  int totalStitches;
  int doneStitches;
  int colorCount;

  /// Desenin küçük resmi (base64 PNG); yedeğe girmez, içe aktarırken yeniden üretilir.
  String? thumb;

  /// Günlük ilmek sayıları ve süre tutma; projeyle ve yedekle taşınır.
  WorkLog workLog;

  /// Yedekten gelen projede, yedeklenen ilk projenin kimliği. Aynı yedek ikinci kez açılınca projenin
  /// cihazda zaten bulunduğu buradan anlaşılır.
  final String? originId;
  String get lineageId => originId ?? id;

  /// Son yedek alındığında işlenmiş ilmek sayısı.
  int? doneAtBackup;

  /// Bu kadar yeni ilmek birikince ve son yedek bir haftadan eskiyse yedek önerilir (şartname §8).
  static const int kBackupAfterStitches = 300;
  static const Duration kBackupAfter = Duration(days: 7);

  bool needsBackup(DateTime now) {
    if (isSample || status != ProjectStatus.active) return false;
    if (doneStitches - (doneAtBackup ?? 0) < kBackupAfterStitches) return false;
    final last = lastBackupAt;
    return last == null || now.difference(last) > kBackupAfter;
  }

  /// Ücretsiz aktif proje hakkını tüketir mi?
  bool get countsAsActive => !isSample && status == ProjectStatus.active;

  double? get fraction => totalStitches == 0 ? null : doneStitches / totalStitches;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'kind': kind.name,
    'status': status.name,
    'isSample': isSample,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'activeRevisionId': activeRevisionId,
    'revisionIds': revisionIds,
    'lastBackupAt': lastBackupAt?.toIso8601String(),
    'stitchesPerHour': stitchesPerHour,
    'keepFullSource': keepFullSource,
    'hasSource': hasSource,
    'totalStitches': totalStitches,
    'doneStitches': doneStitches,
    'colorCount': colorCount,
    if (!workLog.isEmpty) 'workLog': workLog.toJson(),
    if (doneAtBackup != null) 'doneAtBackup': doneAtBackup,
    if (thumb != null) 'thumb': thumb,
    if (originId != null) 'originId': originId,
  };

  static Project fromJson(Map<String, Object?> j) => Project(
    id: j['id'] as String,
    name: j['name'] as String,
    kind: _enumByName(ProjectKind.values, j['kind'], ProjectKind.photo),
    status: _enumByName(ProjectStatus.values, j['status'], ProjectStatus.active),
    isSample: j['isSample'] == true,
    createdAt: DateTime.parse(j['createdAt'] as String),
    updatedAt: DateTime.parse(j['updatedAt'] as String),
    activeRevisionId: j['activeRevisionId'] as String,
    revisionIds: [for (final r in (j['revisionIds'] as List)) r as String],
    lastBackupAt: j['lastBackupAt'] == null ? null : DateTime.parse(j['lastBackupAt'] as String),
    stitchesPerHour: (j['stitchesPerHour'] as num?)?.toDouble(),
    keepFullSource: j['keepFullSource'] == true,
    hasSource: j['hasSource'] == true,
    totalStitches: (j['totalStitches'] as num?)?.toInt() ?? 0,
    doneStitches: (j['doneStitches'] as num?)?.toInt() ?? 0,
    colorCount: (j['colorCount'] as num?)?.toInt() ?? 0,
    workLog: WorkLog.fromJson(j['workLog']),
    // İlk sürüm yedekteki ilmek sayısını yazmıyordu: bilinmeyen sayı sıfır değil, eldeki sayı kabul edilir.
    doneAtBackup: ((j['doneAtBackup'] ?? (j['lastBackupAt'] == null ? null : j['doneStitches'])) as num?)?.toInt(),
    thumb: j['thumb'] is String ? j['thumb'] as String : null,
    originId: j['originId'] is String ? j['originId'] as String : null,
  );
}

/// Otomatik kontrol noktası (revizyonun tam kopyası).
class Checkpoint {
  Checkpoint({required this.id, required this.projectId, required this.createdAt, required this.reason, required this.revision});
  final String id;
  final String projectId;
  final DateTime createdAt;
  final String reason;
  final PatternRevision revision;

  Map<String, Object?> toJson() => {
    'id': id,
    'projectId': projectId,
    'createdAt': createdAt.toIso8601String(),
    'reason': reason,
    'revision': revision.toJson(),
  };

  static Checkpoint fromJson(Map<String, Object?> j) => Checkpoint(
    id: j['id'] as String,
    projectId: j['projectId'] as String,
    createdAt: DateTime.parse(j['createdAt'] as String),
    reason: j['reason'] as String,
    revision: PatternRevision.fromJson((j['revision'] as Map).cast<String, Object?>()),
  );
}

/// İlerleme günlüğü kaydı. Değeri açıkça taşır; aynı kimlik iki kez uygulanmaz.
class ProgressEvent {
  const ProgressEvent({required this.id, required this.revisionId, required this.value, required this.indices, required this.at, this.keepsOrder = false});
  final String id;
  final String revisionId;
  final bool value;
  final List<int> indices;
  final DateTime at;

  /// Geri alma veya yineleme: işaret döner ama ilmek yeni işlenmiş sayılmaz ([StitchOrder]).
  final bool keepsOrder;

  Map<String, Object?> toJson() => {'id': id, 'rev': revisionId, 'v': value, 'i': indices, 'at': at.toIso8601String(), if (keepsOrder) 'u': true};

  static ProgressEvent fromJson(Map<String, Object?> j) => ProgressEvent(
    id: j['id'] as String,
    revisionId: j['rev'] as String,
    value: j['v'] == true,
    indices: [for (final i in (j['i'] as List)) (i as num).toInt()],
    at: DateTime.parse(j['at'] as String),
    keepsOrder: j['u'] == true,
  );
}
