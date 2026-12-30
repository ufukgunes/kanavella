import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';

import '../domain/inventory.dart';
import '../domain/project.dart';
import 'backup.dart';

/// Bütün projelerin tek dosyası: içinde her proje için ayrı bir `.kanavella` yedeği ([exportBackup])
/// ve iplik listesi olan ZIP. Projeler ayrı ayrı doğrulandığı için biri bozulursa kalanlar kurtarılır.
const String kBackupSetFormat = 'kanavella-backup-set';
const int kBackupSetVersion = 1;
const int kMaxBackupSetBytes = 128 * 1024 * 1024;
const int kMaxBackupSetProjects = 2000;

/// Manifest ve ZIP başlıkları için proje başına ve dosya başına ayrılan pay.
const int kBackupSetItemOverhead = 2048;

class BackupSetItem {
  const BackupSetItem({
    required this.lineageId,
    required this.name,
    required this.status,
    required this.isSample,
    required this.updatedAt,
    required this.totalStitches,
    required this.doneStitches,
    required this.colorCount,
    required this.includesPhoto,
    required this.bytes,
  });

  /// [Project.lineageId]: aynı projenin cihazda zaten bulunup bulunmadığını anlamak için.
  final String lineageId;
  final String name;
  final ProjectStatus status;
  final bool isSample;
  final DateTime updatedAt;
  final int totalStitches;
  final int doneStitches;
  final int colorCount;
  final bool includesPhoto;

  /// Tek proje yedeği; dosyadaki parça eksik veya bozuksa null.
  final Uint8List? bytes;

  bool get damaged => bytes == null;
  double? get fraction => totalStitches == 0 ? null : doneStitches / totalStitches;
}

class BackupSetContents {
  const BackupSetContents({required this.createdAt, required this.items, required this.threads, this.threadsDamaged = false});
  final DateTime createdAt;
  final List<BackupSetItem> items;
  final List<InventoryEntry> threads;
  final bool threadsDamaged;
}

Uint8List _json(Object v) => Uint8List.fromList(utf8.encode(jsonEncode(v)));

/// Doğrulanmış tek proje yedeklerini ve iplik listesini tek dosyada toplar. Parçalar zaten sıkıştırılmış
/// olduğundan yeniden sıkıştırılmaz.
Uint8List buildBackupSet({required List<BackupSetItem> items, required List<InventoryEntry> threads, required String appVersion, DateTime? now}) {
  final archive = Archive();
  final projects = <Map<String, Object?>>[];
  final parts = <(String, Uint8List)>[];
  Map<String, Object?> part(String path, Uint8List data) {
    parts.add((path, data));
    return {'path': path, 'length': data.length, 'sha256': sha256.convert(data).toString()};
  }

  for (final (i, p) in items.indexed) {
    projects.add({
      ...part('projects/${'${i + 1}'.padLeft(4, '0')}.kanavella', p.bytes!),
      'lineageId': p.lineageId,
      'name': p.name,
      'status': p.status.name,
      'isSample': p.isSample,
      'updatedAt': p.updatedAt.toUtc().toIso8601String(),
      'totalStitches': p.totalStitches,
      'doneStitches': p.doneStitches,
      'colorCount': p.colorCount,
      'includesPhoto': p.includesPhoto,
    });
  }
  final manifest = {
    'format': kBackupSetFormat,
    'formatVersion': kBackupSetVersion,
    'appVersion': appVersion,
    'createdAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
    'projects': projects,
    if (threads.isNotEmpty) 'threads': part('threads.json', _json([for (final e in threads) e.toJson()])),
  };
  archive.addFile(ArchiveFile.bytes('manifest.json', _json(manifest)));
  for (final (path, data) in parts) {
    archive.addFile(ArchiveFile.noCompress(path, data.length, data));
  }
  return ZipEncoder().encodeBytes(archive);
}

/// Toplu yedeği açar. Dosya toplu yedek değilse null döner: çağıran onu tek proje yedeği olarak okur ve
/// hatayı oradan bildirir. Proje içerikleri burada değil, geri yüklenirken [importBackup] ile doğrulanır.
BackupSetContents? readBackupSet(Uint8List bytes) {
  Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(bytes);
  } catch (_) {
    return null;
  }
  final files = <String, ArchiveFile>{
    for (final f in archive)
      if (f.isFile) f.name: f,
  };
  // Bildirilen boyut, açılmadan önce sınırlanır (sıkıştırma bombası).
  Uint8List? read(String path, int max) {
    final f = files[path];
    if (f == null || f.size < 0 || f.size > max) return null;
    try {
      final data = f.readBytes();
      return data == null || data.length != f.size ? null : data;
    } catch (_) {
      return null;
    }
  }

  Map<String, Object?> manifest;
  try {
    manifest = (jsonDecode(utf8.decode(read('manifest.json', 16 * 1024 * 1024)!)) as Map).cast<String, Object?>();
  } catch (_) {
    return null;
  }
  if (manifest['format'] != kBackupSetFormat) return null;
  if (bytes.length > kMaxBackupSetBytes) throw const BackupException(BackupError.tooLarge);
  final ver = manifest['formatVersion'];
  if (ver is! int || ver < 1 || ver > kBackupSetVersion) throw BackupException(BackupError.unsupportedVersion, '$ver');

  var total = 0;
  Uint8List? verified(Map<String, Object?> m) {
    final path = m['path'];
    if (path is! String) return null;
    final data = read(path, kMaxBackupBytes);
    if (data == null || data.length != m['length'] || sha256.convert(data).toString() != m['sha256']) return null;
    total += data.length;
    if (total > kMaxBackupSetBytes) throw const BackupException(BackupError.tooLarge);
    return data;
  }

  try {
    final list = manifest['projects'] as List;
    if (list.length > kMaxBackupSetProjects) throw const BackupException(BackupError.tooLarge);
    final items = <BackupSetItem>[];
    for (final raw in list) {
      final m = (raw as Map).cast<String, Object?>();
      int count(String k) => ((m[k] as num?)?.toInt() ?? 0).clamp(0, kMaxGridAxis * kMaxGridAxis);
      final totalStitches = count('totalStitches');
      items.add(
        BackupSetItem(
          lineageId: m['lineageId'] as String,
          name: m['name'] as String,
          status: ProjectStatus.values.firstWhere((s) => s.name == m['status'], orElse: () => ProjectStatus.active),
          isSample: m['isSample'] == true,
          updatedAt: DateTime.parse(m['updatedAt'] as String),
          totalStitches: totalStitches,
          doneStitches: count('doneStitches').clamp(0, totalStitches),
          colorCount: count('colorCount'),
          includesPhoto: m['includesPhoto'] == true,
          bytes: verified(m),
        ),
      );
    }
    final t = manifest['threads'];
    final threadBytes = t is Map ? verified(t.cast<String, Object?>()) : null;
    final threads = threadBytes == null ? null : _threads(threadBytes);
    return BackupSetContents(
      createdAt: DateTime.parse(manifest['createdAt'] as String),
      items: items,
      threads: threads ?? const [],
      threadsDamaged: t != null && threads == null,
    );
  } on BackupException {
    rethrow;
  } catch (_) {
    throw const BackupException(BackupError.missingManifest);
  }
}

/// Bozuk satır listenin kalanını düşürmez; geçersiz sayı ve boş anahtar alınmaz.
List<InventoryEntry>? _threads(Uint8List bytes) {
  final List<Object?> raw;
  try {
    raw = jsonDecode(utf8.decode(bytes)) as List;
  } catch (_) {
    return null;
  }
  bool ok(num? v) => v == null || (v.isFinite && v >= 0);
  final byKey = <String, InventoryEntry>{};
  for (final r in raw) {
    try {
      final e = InventoryEntry.fromJson((r as Map).cast<String, Object?>());
      if (e.brand.trim().isEmpty || e.code.trim().isEmpty) continue;
      if (e.rgb != null && (e.rgb! < 0 || e.rgb! > 0xFFFFFF)) continue;
      if (!ok(e.stockMeters) || !ok(e.skeinLengthM) || !ok(e.skeinStrands) || !ok(e.unitPrice)) continue;
      byKey.putIfAbsent(e.key, () => e);
    } catch (_) {
      continue;
    }
  }
  return byKey.values.toList();
}
