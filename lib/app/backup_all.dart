import 'dart:typed_data';

import '../adapters/background_tasks.dart';
import '../domain/project.dart';
import '../storage/backup.dart';
import '../storage/backup_set.dart';
import 'app_controller.dart';
import 'app_info.dart';

/// Kaydedilmeye hazır toplu yedek ve kullanıcıya bildirilecek eksikler.
class BackupAllResult {
  const BackupAllResult({
    required this.bytes,
    required this.projects,
    required this.threads,
    required this.failed,
    required this.omittedPhotos,
    required this.omittedRevisions,
  });
  final Uint8List bytes;

  /// Dosyaya giren projeler ve o anda işlenmiş ilmek sayıları.
  final List<({String id, int done})> projects;
  final int threads;

  /// Okunamayan projelerin adları.
  final List<String> failed;
  final int omittedPhotos;
  final int omittedRevisions;
}

class RestoreAllResult {
  const RestoreAllResult({
    required this.restored,
    required this.archived,
    required this.failed,
    required this.threadsAdded,
    required this.threadsSkipped,
    required this.threadsFailed,
  });
  final int restored;

  /// Yalnız ücretsiz sınır nedeniyle arşive eklenenler.
  final int archived;
  final List<String> failed;
  final int threadsAdded;
  final int threadsSkipped;
  final bool threadsFailed;
}

class _Part {
  _Part(this.project, this.item, this.done, this.omittedRevisions, this.revisions);
  final Project project;
  final BackupSetItem item;
  final int done;
  final int omittedRevisions;

  /// Dosyadaki revizyon sayısı.
  final int revisions;
  int get size => item.bytes!.length + kBackupSetItemOverhead;
}

/// Bütün projelerin tek dosyada yedeği ve geri yüklenmesi (şartname §13 E15).
extension BackupAll on AppController {
  /// Hiç dokunulmamış örnek projeler alınmaz; onlar her cihazda yeniden üretilir.
  List<Project> get backupCandidates => [
    for (final p in projects)
      if (!p.isSample || p.doneStitches > 0 || p.revisionIds.length > 1) p,
  ];

  /// Yedekteki projenin cihazdaki karşılığı; birden çok kopya varsa en çok işlenmiş olan.
  Project? onDevice(BackupSetItem item) {
    Project? best;
    for (final p in projects) {
      if (p.lineageId == item.lineageId && (best == null || p.doneStitches > best.doneStitches)) best = p;
    }
    return best;
  }

  /// Toplu yedeği hazırlar; [cancelled] true dönerse null. Okunamayan proje ötekileri engellemez, adı bildirilir.
  /// Dosya [maxBytes] sınırına sığmazsa sırayla en eski projelerin fotoğrafları ve en büyük projelerin eski
  /// revizyonları bırakılır; etkin desen ve işaretler hiçbir zaman sessizce atlanmaz.
  Future<BackupAllResult?> exportAllProjects({
    required bool includePhotos,
    void Function(int done, int total)? onProgress,
    bool Function()? cancelled,
    int maxBytes = kMaxBackupSetBytes,
  }) async {
    await refreshProjects();
    final list = backupCandidates;
    final parts = <_Part>[];
    final failed = <String>[];
    var omittedPhotos = 0;
    var used = 64 * 1024 + 512 * inventory.length;
    for (final (i, p) in list.indexed) {
      onProgress?.call(i, list.length);
      if (cancelled?.call() ?? false) return null;
      try {
        var source = includePhotos && p.hasSource ? await repo.getSource(p.id) : null;
        if (source != null && used + source.length + kBackupSetItemOverhead > maxBytes) {
          source = null;
          omittedPhotos++;
        }
        final part = await _export(p, source: source);
        parts.add(part);
        used += part.size;
      } catch (_) {
        failed.add(p.name);
      }
    }
    while (used > maxBytes) {
      if (cancelled?.call() ?? false) return null;
      var i = parts.lastIndexWhere((p) => p.item.includesPhoto);
      final photo = i >= 0;
      if (!photo) {
        for (final (k, p) in parts.indexed) {
          if (p.revisions > 1 && (i < 0 || p.size > parts[i].size)) i = k;
        }
      }
      if (i < 0) throw const BackupException(BackupError.tooLarge);
      if (photo) omittedPhotos++;
      final next = await _export(parts[i].project, onlyActive: !photo);
      used += next.size - parts[i].size;
      parts[i] = next;
    }
    onProgress?.call(list.length, list.length);
    if (parts.isEmpty && inventory.isEmpty) throw StateError(failed.join(', '));
    final bytes = await buildVerifiedBackupSet((items: [for (final p in parts) p.item], threads: inventory, appVersion: kAppVersion));
    if (cancelled?.call() ?? false) return null;
    return BackupAllResult(
      bytes: bytes,
      projects: [for (final p in parts) (id: p.project.id, done: p.done)],
      threads: inventory.length,
      failed: failed,
      omittedPhotos: omittedPhotos,
      omittedRevisions: parts.fold(0, (n, p) => n + p.omittedRevisions),
    );
  }

  Future<_Part> _export(Project p, {Uint8List? source, bool onlyActive = false}) async {
    final revisions = <PatternRevision>[];
    for (final id in p.revisionIds) {
      if (onlyActive && id != p.activeRevisionId) continue;
      final r = await repo.getRevision(id);
      if (r != null) revisions.add(r);
    }
    final active = revisions.firstWhere((r) => r.id == p.activeRevisionId);
    final (bytes, summary) = await exportVerifiedBackup((project: p, revisions: revisions, view: await repo.getView(p.id), source: source));
    final done = AppController.doneCount(active);
    return _Part(
      p,
      BackupSetItem(
        lineageId: p.lineageId,
        name: p.name,
        status: p.status,
        isSample: p.isSample,
        updatedAt: p.updatedAt,
        totalStitches: active.grid.stitchCount,
        doneStitches: done,
        colorCount: active.palette.length,
        includesPhoto: source != null,
        bytes: bytes,
      ),
      done,
      p.revisionIds.length - summary.revisionCount,
      summary.revisionCount,
    );
  }

  /// Dosya kaydedildikten sonra çağrılır.
  Future<void> markAllBackedUp(BackupAllResult r) async {
    final now = DateTime.now().toUtc();
    for (final b in r.projects) {
      final p = await repo.getProject(b.id);
      if (p == null) continue;
      p.lastBackupAt = now;
      p.doneAtBackup = b.done;
      await repo.saveProject(p);
    }
    await refreshProjects();
  }

  /// Seçilen projeleri yeni kopyalar olarak, durum ve tarihleriyle ekler; cihazdakilere dokunmaz.
  /// Ücretsiz sürümde aktif hak en son çalışılan projeye verilir, kalanlar arşive eklenir.
  Future<RestoreAllResult> restoreFromSet(
    BackupSetContents set, {
    required List<BackupSetItem> items,
    required bool threads,
    void Function(int done, int total)? onProgress,
  }) async {
    await refreshProjects();
    final order = [...items]..sort((a, b) => a.isSample != b.isSample ? (a.isSample ? 1 : -1) : b.updatedAt.compareTo(a.updatedAt));
    final now = DateTime.now().toUtc();
    final failed = <String>[];
    var restored = 0, archived = 0, active = activeCount;
    var writable = true;
    for (final (i, item) in order.indexed) {
      onProgress?.call(i, order.length);
      final BackupContents c;
      try {
        c = await importBackupInBackground(item.bytes!, keepOriginal: true);
      } catch (_) {
        failed.add(item.name); // bu projenin içeriği geçersiz; kalanlar etkilenmez
        continue;
      }
      final max = limits.maxActiveProjects;
      final overLimit = c.project.countsAsActive && max != null && active >= max;
      if (overLimit) c.project.status = ProjectStatus.archived;
      c.project.lastBackupAt = set.createdAt.isAfter(now) ? now : set.createdAt;
      try {
        await addImported(c);
      } catch (_) {
        // Yazılamıyor (ör. depolama dolu): sonraki kayıtlar yarım kalan satıra yapışmasın diye durulur.
        failed.addAll([for (final r in order.skip(i)) r.name]);
        writable = false;
        try {
          await repo.repairAfterWriteError();
        } catch (_) {}
        break;
      }
      restored++;
      if (overLimit) archived++;
      if (c.project.countsAsActive) active++;
    }
    onProgress?.call(order.length, order.length);
    var added = 0, skipped = 0;
    if (threads && writable) {
      try {
        (added, skipped) = await addMissingInventory(set.threads);
      } catch (_) {
        writable = false;
      }
    }
    await refreshProjects();
    return RestoreAllResult(
      restored: restored,
      archived: archived,
      failed: failed,
      threadsAdded: added,
      threadsSkipped: skipped,
      threadsFailed: threads && !writable,
    );
  }
}
