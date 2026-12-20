import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/pdf_export.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/domain/symbols.dart';
import 'package:kanavella/pattern_engine/demo_images.dart';
import 'package:kanavella/pattern_engine/engine.dart';
import 'package:kanavella/storage/backup.dart';
import 'package:pdf/pdf.dart';

Uint8List _font(String name) => File('assets/fonts/$name').readAsBytesSync();

PatternRevision _revision({int cols = 84, int rows = 56}) {
  final res = generatePatterns(
    PatternRequest(image: buildDemoParrot(width: 300, height: 200), cols: cols, rows: rows, maxColors: 12, catalog: demoCatalog.threads),
  )[PaletteMode.detailed]!;
  final symbols = assignSymbols(res.palette.length);
  return PatternRevision(
    id: 'rev-1',
    projectId: 'p-1',
    createdAt: DateTime.utc(2026, 12, 17),
    settings: GenerationSettings(cols: cols, rows: rows),
    grid: res.grid,
    baseGrid: res.grid.copy(),
    palette: [for (var i = 0; i < res.palette.length; i++) PaletteEntry(thread: res.palette[i], symbol: symbols[i])],
    sourceRgb8: res.sourceRgb8,
  );
}

void main() {
  group('K11 PDF bölümleme', () {
    test('84 × 56, 40 × 40 → 6 şema sayfası, her ana hücre bir kez', () {
      final plan = planChart(84, 56, 40);
      expect(plan.blocks.length, 6);
      expect(plan.pageCols, 3);
      expect(plan.pageRows, 2);
      final seen = List<int>.filled(84 * 56, 0);
      for (final b in plan.blocks) {
        for (var y = b.y0; y < b.y1; y++) {
          for (var x = b.x0; x < b.x1; x++) {
            seen[y * 84 + x]++;
          }
        }
      }
      expect(seen.every((v) => v == 1), isTrue);
      expect(seen.fold<int>(0, (a, b) => a + b), 4704);
    });

    test('PDF üretilir: kapak + anahtar + 6 şema sayfası', () async {
      final rev = _revision();
      final r = await buildPatternPdf(
        title: 'İpek Gümüş · Papağan',
        revision: rev,
        regularFont: _font('NotoSans-Regular.ttf'),
        boldFont: _font('NotoSans-Bold.ttf'),
        strings: PdfStrings.english(),
      );
      expect(r.chartPages, 6);
      expect(r.totalPages, 1 + r.keyPages + 6);
      expect(r.bytes.length, greaterThan(10000));
      expect(String.fromCharCodes(r.bytes.sublist(0, 5)), '%PDF-');
      // Letter biçimi ve vurgulu çıktı da üretilebilir.
      final r2 = await buildPatternPdf(
        title: 'x',
        revision: rev,
        regularFont: _font('NotoSans-Regular.ttf'),
        boldFont: _font('NotoSans-Bold.ttf'),
        strings: PdfStrings.english(),
        options: const PdfOptions(format: PdfPageFormat.letter, highlightColor: 0, cellsPerPage: 25),
      );
      expect(r2.chartPages, 4 * 3);
    });

    test('tüm semboller ve ok işaretleri fontta var; mükerrer sembolde durur', () {
      final f = _font('NotoSans-Bold.ttf');
      validateSymbolsForFont(kSingleSymbols, f);
      validateSymbolsForFont(assignSymbols(120), f);
      validateSymbolsForFont(['·', 'İ', 'ş', 'ğ', 'ß', 'ñ', 'ã', '–'], f);
      expect(() => validateSymbolsForFont(['A', 'A'], f), throwsA(isA<PdfExportException>().having((e) => e.error, 'e', PdfExportError.duplicateSymbol)));
      expect(() => validateSymbolsForFont(['\u{1F600}'], f), throwsA(isA<PdfExportException>().having((e) => e.error, 'e', PdfExportError.missingGlyph)));
    });
  });

  group('K13 yedek', () {
    Project project(PatternRevision rev) => Project(
      id: 'p-1',
      name: 'Papağan',
      kind: ProjectKind.photo,
      createdAt: DateTime.utc(2026, 12, 17),
      updatedAt: DateTime.utc(2026, 12, 17),
      activeRevisionId: rev.id,
      revisionIds: [rev.id],
    );

    test('gidiş-dönüş: yeni kimlik, aynı grid ve işaretler', () {
      final rev = _revision(cols: 60, rows: 40);
      rev.progress[100] = true;
      rev.progress[101] = true;
      final (bytes, summary) = exportBackup(project: project(rev), revisions: [rev], view: const ViewState(scale: 2));
      expect(summary.includesPhoto, isFalse);
      final c = importBackup(bytes);
      expect(c.project.id, isNot('p-1'));
      expect(c.revisions.single.id, isNot(rev.id));
      expect(c.revisions.single.grid.cells, equals(rev.grid.cells));
      expect(c.revisions.single.progress.bytes, equals(rev.progress.bytes));
      expect(c.revisions.single.palette.map((p) => p.symbol).toList(), rev.palette.map((p) => p.symbol).toList());
      expect(c.project.activeRevisionId, c.revisions.single.id);
      expect(c.source, isNull);
      expect(c.view.scale, 2);
    });

    test('bozuk veri, geçersiz grid ve yeni sürüm reddedilir', () {
      final rev = _revision(cols: 20, rows: 10);
      final (bytes, _) = exportBackup(project: project(rev), revisions: [rev], view: const ViewState());

      // Bozuk arşiv.
      expect(() => importBackup(Uint8List.fromList([1, 2, 3, 4, 5])), throwsA(isA<BackupException>().having((e) => e.error, 'e', BackupError.notArchive)));

      Uint8List mutate(void Function(Map<String, Uint8List> files) f) {
        final a = ZipDecoder().decodeBytes(bytes);
        final files = <String, Uint8List>{for (final x in a) x.name: x.readBytes()!};
        f(files);
        final out = Archive();
        files.forEach((k, v) => out.addFile(ArchiveFile.bytes(k, v)));
        return ZipEncoder().encodeBytes(out);
      }

      // Bütünlük özeti tutmuyor.
      final tampered = mutate((f) {
        final k = f.keys.firstWhere((k) => k.endsWith('grid.u16'));
        final b = Uint8List.fromList(f[k]!);
        b[0] ^= 0xFF;
        f[k] = b;
      });
      expect(() => importBackup(tampered), throwsA(isA<BackupException>().having((e) => e.error, 'e', BackupError.integrity)));

      // Yeni şema sürümü.
      final future = mutate((f) {
        final m = String.fromCharCodes(f['manifest.json']!).replaceFirst('"formatVersion": 1', '"formatVersion": 99');
        f['manifest.json'] = Uint8List.fromList(m.codeUnits);
      });
      expect(() => importBackup(future), throwsA(isA<BackupException>().having((e) => e.error, 'e', BackupError.unsupportedVersion)));

      // Geçersiz yol.
      final evil = mutate((f) => f['../evil.txt'] = Uint8List.fromList([1]));
      expect(() => importBackup(evil), throwsA(isA<BackupException>()));

      // Geçersiz hücre indeksi (özetler yeniden hesaplanmış olsa bile).
      final badRev = _revision(cols: 20, rows: 10);
      badRev.grid.cells[0] = 999;
      expect(
        () => importBackup(exportBackup(project: project(badRev), revisions: [badRev], view: const ViewState()).$1),
        throwsA(isA<BackupException>().having((e) => e.error, 'e', BackupError.invalidGrid)),
      );
      expect(kEmptyCell, 0xFFFF);
    });
  });
}
