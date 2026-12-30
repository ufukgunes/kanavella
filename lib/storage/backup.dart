import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';

import '../domain/grid.dart';
import '../domain/ids.dart';
import '../domain/project.dart';
import '../domain/stitch_order.dart';

/// `.kanavella` yedek biçimi. ZIP içinde sürümlü manifest, proje, revizyonlar
/// (grid, işaretler, palet kopyası, ayarlar) ve isteğe bağlı fotoğraf.
const String kBackupFormat = 'kanavella-backup';
const int kBackupFormatVersion = 1;
const int kMaxBackupBytes = 64 * 1024 * 1024;

/// Açılmış içerik ve dosya sayısı üst sınırları. Dışa aktarma da bunlara uyar:
/// uygulamanın ürettiği her yedek geri yüklenebilir olmalıdır.
const int kMaxBackupRawBytes = 2 * kMaxBackupBytes;
const int kMaxBackupFiles = 4096;
const int kMaxGridAxis = 500;

enum BackupError { tooLarge, notArchive, missingManifest, unsupportedVersion, invalidPath, integrity, invalidGrid, invalidData }

class BackupException implements Exception {
  const BackupException(this.error, [this.detail]);
  final BackupError error;
  final String? detail;
  @override
  String toString() => 'BackupException($error${detail == null ? '' : ': $detail'})';
}

class BackupContents {
  BackupContents({required this.project, required this.revisions, required this.view, this.source});
  final Project project;
  final List<PatternRevision> revisions;
  final ViewState view;
  final Uint8List? source;
}

/// İçerik özeti: paylaşım öncesi kullanıcıya gösterilir.
class BackupSummary {
  BackupSummary({required this.revisionCount, required this.includesPhoto, required this.bytes, required this.files, this.omittedRevisions = 0});
  final int revisionCount;

  /// Boyut sınırına sığmadığı için alınmayan en eski revizyonlar.
  final int omittedRevisions;
  final bool includesPhoto;
  final int bytes;
  final List<String> files;
}

Uint8List _u16Bytes(Uint16List v) {
  final bd = ByteData(v.length * 2);
  for (var i = 0; i < v.length; i++) {
    bd.setUint16(i * 2, v[i], Endian.little);
  }
  return bd.buffer.asUint8List();
}

Uint16List _bytesU16(Uint8List b) {
  final bd = ByteData.sublistView(b);
  final out = Uint16List(b.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    out[i] = bd.getUint16(i * 2, Endian.little);
  }
  return out;
}

Uint8List _json(Object v) => Uint8List.fromList(utf8.encode(const JsonEncoder.withIndent(' ').convert(v)));

/// Yedeğe girecek revizyonlar: etkin revizyon her zaman, sonra en yeniden eskiye
/// [maxRawBytes] ve [maxFiles] dolana kadar.
List<PatternRevision> revisionsForBackup(
  List<PatternRevision> revisions,
  String activeId, {
  int maxRawBytes = kMaxBackupRawBytes - 8 * 1024 * 1024,
  int maxFiles = kMaxBackupFiles - 16,
}) {
  final order = [...revisions]
    ..sort((a, b) {
      if (a.id == activeId) return -1;
      if (b.id == activeId) return 1;
      return b.createdAt.compareTo(a.createdAt);
    });
  final keep = <String>{};
  var raw = 0, files = 0;
  for (final r in order) {
    final stitches = r.order.encode(r.progress).length;
    // grid + temel grid (2 × 2 bayt), üç maske, kaynak örneği, işleme sırası ve meta için pay.
    final size =
        r.grid.length * 4 +
        3 * r.progress.bytes.length +
        (r.sourceRgb8?.length ?? 0) +
        stitches +
        4096 +
        400 * (r.palette.length + (r.basePalette?.length ?? 0));
    final count = stitches > 0 ? 8 : 7;
    if (keep.isNotEmpty && (raw + size > maxRawBytes || files + count > maxFiles)) break;
    keep.add(r.id);
    raw += size;
    files += count;
  }
  return [
    for (final r in revisions)
      if (keep.contains(r.id)) r,
  ];
}

/// Yedek üretir. Fotoğraf yalnız [source] verilirse eklenir (varsayılan hariç).
(Uint8List, BackupSummary) exportBackup({
  required Project project,
  required List<PatternRevision> revisions,
  required ViewState view,
  Uint8List? source,
  String appVersion = '0.1.0',
}) {
  final total = revisions.length;
  revisions = revisionsForBackup(revisions, project.activeRevisionId, maxRawBytes: kMaxBackupRawBytes - 8 * 1024 * 1024 - (source?.length ?? 0));
  final files = <String, Uint8List>{};
  final projectJson = project.toJson()
    ..remove('lastBackupAt')
    ..remove('doneAtBackup')
    ..remove('thumb');
  projectJson['revisionIds'] = [for (final r in revisions) r.id];
  files['project.json'] = _json(projectJson);
  files['view.json'] = _json(view.toJson());
  for (final r in revisions) {
    final base = 'revisions/${r.id}';
    files['$base/meta.json'] = _json({
      'id': r.id,
      'projectId': r.projectId,
      'createdAt': r.createdAt.toIso8601String(),
      'parentId': r.parentId,
      'reason': r.reason,
      'width': r.grid.width,
      'height': r.grid.height,
      'settings': r.settings.toJson(),
      'palette': [for (final p in r.palette) p.toJson()],
      if (r.basePalette != null) 'basePalette': [for (final p in r.basePalette!) p.toJson()],
      'progressSeq': 0,
      if (r.parked.isNotEmpty) 'parked': parkedToJson(r.parked),
    });
    files['$base/grid.u16'] = _u16Bytes(r.grid.cells);
    files['$base/base.u16'] = _u16Bytes(r.baseGrid.cells);
    files['$base/progress.bits'] = Uint8List.fromList(r.progress.bytes);
    files['$base/protect.bits'] = Uint8List.fromList(r.protect.bytes);
    files['$base/edited.bits'] = Uint8List.fromList(r.edited.bytes);
    if (r.sourceRgb8 != null) files['$base/cells.rgb'] = Uint8List.fromList(r.sourceRgb8!);
    final order = r.order.encode(r.progress);
    if (order.isNotEmpty) files['$base/order.bin'] = order;
  }
  if (source != null) files['photo/source.bin'] = source;

  final manifest = {
    'format': kBackupFormat,
    'formatVersion': kBackupFormatVersion,
    'appVersion': appVersion,
    'createdAt': DateTime.now().toUtc().toIso8601String(),
    'projectName': project.name,
    'activeRevisionId': project.activeRevisionId,
    'includesPhoto': source != null,
    'files': [
      for (final e in files.entries) {'path': e.key, 'length': e.value.length, 'sha256': sha256.convert(e.value).toString()},
    ],
  };
  final archive = Archive();
  archive.addFile(ArchiveFile.bytes('manifest.json', _json(manifest)));
  for (final e in files.entries) {
    archive.addFile(ArchiveFile.bytes(e.key, e.value));
  }
  final bytes = ZipEncoder().encodeBytes(archive);
  return (
    bytes,
    BackupSummary(
      revisionCount: revisions.length,
      includesPhoto: source != null,
      bytes: bytes.length,
      files: files.keys.toList(),
      omittedRevisions: total - revisions.length,
    ),
  );
}

final RegExp _safePath = RegExp(r'^[A-Za-z0-9_\-]+(/[A-Za-z0-9_\-]+)*\.[a-z0-9]+$');

bool _isSafePath(String p) => _safePath.hasMatch(p) && !p.contains('..') && !p.startsWith('/') && !p.contains('\\');

/// Yedeği geçici bellekte doğrular ve yeni kimliklerle bir kopya döndürür.
/// Mevcut veriye dokunmaz; satın alma hakkı taşımaz. Tek kopya "aktif" ve "şimdi" olarak gelir;
/// [keepOriginal] (toplu geri yükleme) dosyadaki durumu ve tarihleri korur.
BackupContents importBackup(Uint8List bytes, {bool keepOriginal = false}) {
  if (bytes.length > kMaxBackupBytes) throw const BackupException(BackupError.tooLarge);
  Archive archive;
  try {
    // Bütünlük manifestteki SHA-256 ile doğrulanır; burada açmadan önce boyutlara bakılır.
    archive = ZipDecoder().decodeBytes(bytes);
  } catch (e) {
    throw BackupException(BackupError.notArchive, e.toString());
  }
  if (archive.isEmpty) throw const BackupException(BackupError.notArchive);
  if (archive.length > kMaxBackupFiles) throw const BackupException(BackupError.tooLarge);
  final entries = <String, Uint8List>{};
  var total = 0;
  for (final f in archive) {
    if (!f.isFile) continue;
    if (!_isSafePath(f.name)) throw BackupException(BackupError.invalidPath, f.name);
    if (f.size < 0 || f.size > kMaxBackupBytes) throw const BackupException(BackupError.tooLarge);
    total += f.size;
    if (total > kMaxBackupRawBytes) throw const BackupException(BackupError.tooLarge);
  }
  for (final f in archive) {
    if (!f.isFile) continue;
    Uint8List? data;
    try {
      data = f.readBytes();
    } catch (_) {
      data = null;
    }
    if (data == null || data.length != f.size) throw BackupException(BackupError.integrity, f.name);
    entries[f.name] = data;
  }
  final manifestBytes = entries.remove('manifest.json');
  if (manifestBytes == null) throw const BackupException(BackupError.missingManifest);
  Map<String, Object?> manifest;
  try {
    manifest = (jsonDecode(utf8.decode(manifestBytes)) as Map).cast<String, Object?>();
  } catch (_) {
    throw const BackupException(BackupError.missingManifest);
  }
  if (manifest['format'] != kBackupFormat) throw const BackupException(BackupError.missingManifest);
  final ver = manifest['formatVersion'];
  if (ver is! int || ver < 1 || ver > kBackupFormatVersion) {
    throw BackupException(BackupError.unsupportedVersion, '$ver');
  }
  final listed = <String>{};
  for (final f in (manifest['files'] as List? ?? const [])) {
    final m = (f as Map).cast<String, Object?>();
    final path = m['path'] as String?;
    if (path == null || !_isSafePath(path)) throw BackupException(BackupError.invalidPath, '$path');
    final data = entries[path];
    if (data == null) throw BackupException(BackupError.integrity, 'eksik: $path');
    if (m['length'] != data.length) throw BackupException(BackupError.integrity, 'uzunluk: $path');
    if (m['sha256'] != sha256.convert(data).toString()) throw BackupException(BackupError.integrity, 'özet: $path');
    listed.add(path);
  }
  for (final k in entries.keys) {
    if (!listed.contains(k)) throw BackupException(BackupError.integrity, 'listede yok: $k');
  }

  Map<String, Object?> readJson(String path) {
    final b = entries[path];
    if (b == null) throw BackupException(BackupError.invalidData, path);
    try {
      return (jsonDecode(utf8.decode(b)) as Map).cast<String, Object?>();
    } catch (_) {
      throw BackupException(BackupError.invalidData, path);
    }
  }

  final pj = readJson('project.json');
  final oldActive = manifest['activeRevisionId'] as String?;
  final newProjectId = newId();
  final idMap = <String, String>{};
  final revisions = <PatternRevision>[];
  final revIds = <String>{
    for (final k in entries.keys)
      if (k.startsWith('revisions/') && k.endsWith('/meta.json')) k.split('/')[1],
  };
  if (revIds.isEmpty) throw const BackupException(BackupError.invalidData, 'revizyon yok');
  for (final rid in revIds) {
    idMap[rid] = newId();
  }
  for (final rid in revIds) {
    final base = 'revisions/$rid';
    final meta = readJson('$base/meta.json');
    try {
      final w = (meta['width'] as num).toInt();
      final h = (meta['height'] as num).toInt();
      if (w < 1 || h < 1 || w > kMaxGridAxis || h > kMaxGridAxis) {
        throw BackupException(BackupError.invalidGrid, '${w}x$h');
      }
      final n = w * h;
      Uint16List u16(String name) {
        final b = entries['$base/$name'];
        if (b == null || b.length != n * 2) throw BackupException(BackupError.invalidGrid, name);
        return _bytesU16(b);
      }

      BitMask bits(String name) {
        final b = entries['$base/$name'];
        if (b == null) return BitMask(n);
        if (b.length != (n + 7) >> 3) throw BackupException(BackupError.invalidGrid, name);
        return BitMask(n, Uint8List.fromList(b));
      }

      final palette = [for (final p in (meta['palette'] as List)) PaletteEntry.fromJson((p as Map).cast<String, Object?>())];
      if (palette.length > kMaxPaletteSize) throw const BackupException(BackupError.invalidGrid, 'palet');
      final grid = PatternGrid(w, h, u16('grid.u16'));
      final baseGrid = PatternGrid(w, h, u16('base.u16'));
      final basePalette = palettesFromJson(meta['basePalette']);
      if (!grid.isValidFor(palette.length) || !baseGrid.isValidFor((basePalette ?? palette).length)) {
        throw const BackupException(BackupError.invalidGrid, 'hücre indeksi');
      }
      final cells = entries['$base/cells.rgb'];
      if (cells != null && cells.length != n * 3) throw const BackupException(BackupError.invalidGrid, 'cells.rgb');
      final progress = bits('progress.bits');
      // Boş hücre işaretli olamaz.
      for (var i = 0; i < n; i++) {
        if (grid.cells[i] == kEmptyCell && progress[i]) progress[i] = false;
      }
      final parent = meta['parentId'] as String?;
      revisions.add(
        PatternRevision(
          id: idMap[rid]!,
          projectId: newProjectId,
          createdAt: DateTime.parse(meta['createdAt'] as String),
          parentId: parent == null ? null : idMap[parent],
          reason: (meta['reason'] as String?) ?? 'import',
          settings: GenerationSettings.fromJson((meta['settings'] as Map).cast<String, Object?>()),
          grid: grid,
          baseGrid: baseGrid,
          palette: palette,
          basePalette: basePalette,
          sourceRgb8: cells == null ? null : Uint8List.fromList(cells),
          protect: bits('protect.bits'),
          edited: bits('edited.bits'),
          progress: progress,
          parked: parkedFromJson(meta['parked'], n),
          order: StitchOrder.decode(entries['$base/order.bin'] ?? Uint8List(0), n),
        ),
      );
    } on BackupException {
      rethrow;
    } catch (e) {
      throw BackupException(BackupError.invalidData, e.toString());
    }
  }
  revisions.sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final activeId = (oldActive != null && idMap.containsKey(oldActive)) ? idMap[oldActive]! : revisions.last.id;
  final now = DateTime.now().toUtc();
  // Dosyadaki tarih cihaz saatinden ilerideyse (yanlış ayarlı saat) proje hep en üstte kalmasın.
  String date(String key) {
    final d = keepOriginal ? DateTime.parse(pj[key] as String) : now;
    return (d.isAfter(now) ? now : d).toIso8601String();
  }

  Project project;
  try {
    project = Project.fromJson({
      ...pj,
      'id': newProjectId,
      'originId': pj['originId'] ?? pj['id'],
      'isSample': false,
      if (!keepOriginal) 'status': 'active',
      'createdAt': date('createdAt'),
      'updatedAt': date('updatedAt'),
      'activeRevisionId': activeId,
      'revisionIds': [for (final r in revisions) r.id],
      'hasSource': entries.containsKey('photo/source.bin'),
      'keepFullSource': false, // yedekte yalnız kırpılmış kadraj bulunabilir
      'lastBackupAt': null,
      'doneAtBackup': null,
      'thumb': null,
    });
    project.workLog = project.workLog.withoutTimer();
  } catch (e) {
    throw BackupException(BackupError.invalidData, 'project.json');
  }
  ViewState view;
  try {
    view = ViewState.fromJson(readJson('view.json'));
  } catch (_) {
    view = const ViewState();
  }
  return BackupContents(project: project, revisions: revisions, view: view, source: entries['photo/source.bin']);
}
