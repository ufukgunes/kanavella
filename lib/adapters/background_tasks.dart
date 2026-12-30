import 'package:flutter/foundation.dart';

import '../domain/inventory.dart';
import '../domain/project.dart';
import '../storage/backup.dart';
import '../storage/backup_set.dart';
import 'pdf_export.dart';

/// Ağır dışa/içe aktarma işleri arayüz iş parçacığı dışında çalışır (web'de aynı iş
/// parçacığında; [compute] orada ayrı isolate açamaz). Hatalar özgün türleriyle döner.

typedef PdfJob = ({
  String title,
  PatternRevision revision,
  Uint8List regularFont,
  Uint8List boldFont,
  PdfStrings strings,
  PdfOptions options,
  bool demoCatalog,
});

Future<PdfBuildResult> buildPatternPdfInBackground(PdfJob job) => compute(_pdf, job);

Future<PdfBuildResult> _pdf(PdfJob j) => buildPatternPdf(
  title: j.title,
  revision: j.revision,
  regularFont: j.regularFont,
  boldFont: j.boldFont,
  strings: j.strings,
  options: j.options,
  demoCatalog: j.demoCatalog,
);

typedef BackupJob = ({Project project, List<PatternRevision> revisions, ViewState view, Uint8List? source});

/// Yedeği üretir ve geri yükleme yolundan bir kez geçirir: açılamayacak bir dosya
/// kullanıcıya "kaydedildi" diye verilmez.
Future<(Uint8List, BackupSummary)> exportVerifiedBackup(BackupJob job) => compute(_backup, job);

(Uint8List, BackupSummary) _backup(BackupJob j) {
  final out = exportBackup(project: j.project, revisions: j.revisions, view: j.view, source: j.source);
  importBackup(out.$1);
  return out;
}

Future<BackupContents> importBackupInBackground(Uint8List bytes, {bool keepOriginal = false}) => compute(_import, (bytes, keepOriginal));

BackupContents _import((Uint8List, bool) j) => importBackup(j.$1, keepOriginal: j.$2);

typedef BackupSetJob = ({List<BackupSetItem> items, List<InventoryEntry> threads, String appVersion});

/// Toplu dosyayı kurar ve geri okuyarak bütün parçaların sağlam çıktığını doğrular.
Future<Uint8List> buildVerifiedBackupSet(BackupSetJob job) => compute(_backupSet, job);

Uint8List _backupSet(BackupSetJob j) {
  final bytes = buildBackupSet(items: j.items, threads: j.threads, appVersion: j.appVersion);
  final back = readBackupSet(bytes);
  if (back == null || back.items.length != j.items.length || back.items.any((i) => i.damaged) || back.threadsDamaged) {
    throw const BackupException(BackupError.integrity);
  }
  return bytes;
}

/// Toplu yedekse içeriği, değilse null (tek proje yedeği olarak okunur).
Future<BackupSetContents?> readBackupSetInBackground(Uint8List bytes) => compute(readBackupSet, bytes);
