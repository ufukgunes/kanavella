import 'package:flutter/foundation.dart';

import '../domain/project.dart';
import '../storage/backup.dart';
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

Future<BackupContents> importBackupInBackground(Uint8List bytes) => compute(importBackup, bytes);
