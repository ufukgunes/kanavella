import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/background_tasks.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/pdf_export.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/app/project_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/l10n/gen/app_localizations.dart';
import 'package:kanavella/pattern_engine/cleanup.dart';
import 'package:kanavella/pattern_engine/demo_images.dart';
import 'package:kanavella/pattern_engine/image_input.dart';
import 'package:kanavella/pattern_engine/sampler.dart';
import 'package:kanavella/pattern_engine/text_pattern.dart';
import 'package:kanavella/presentation/screens/project_screen.dart';
import 'package:kanavella/presentation/screens/setup_screen.dart';
import 'package:kanavella/presentation/screens/share_tab.dart';
import 'package:kanavella/renderer/pattern_view.dart';
import 'package:kanavella/storage/backup.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

/// Kod denetiminde (2026-12-19) bulunan hataların regresyon testleri.
var _n = 0;

Future<AppController> _app() async {
  final db = await databaseFactoryMemory.openDatabase('audit-${_n++}');
  final app = AppController(
    repo: Repository(db),
    engine: EngineRunner(),
    purchases: FakePurchaseGateway(delay: Duration.zero),
  );
  await app.init();
  await app.setLocale(const Locale('en'));
  return app;
}

/// 12 × 9 ızgara; üç dikey renk şeridi.
Future<Project> _project(AppController app) {
  final g = PatternGrid(12, 9);
  for (var i = 0; i < g.length; i++) {
    g.cells[i] = (i % 12) ~/ 4;
  }
  final t = demoCatalog.threads;
  return app.createProject(
    name: 'Audit',
    kind: ProjectKind.text,
    grid: g,
    palette: [t[3], t[40], t[80]],
    settings: const GenerationSettings(cols: 12, rows: 9),
  );
}

Future<void> _settle(WidgetTester tester, [int rounds = 6]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await tester.pump(const Duration(milliseconds: 400));
  }
}

void _phone(WidgetTester tester, {double height = 2200}) {
  tester.view.physicalSize = Size(1080, height);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('Proje ekranından silinen proje, ekran kapanırken yeniden yazılmaz', (tester) async {
    _phone(tester);
    final app = (await tester.runAsync(_app))!;
    final p = (await tester.runAsync(() => _project(app)))!;
    await tester.pumpWidget(KanavellaApp(controller: app));
    await tester.pump();
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(MaterialPageRoute<void>(builder: (_) => ProjectScreen(projectId: p.id)));
    await _settle(tester);
    await tester.tap(find.byType(PopupMenuButton<String>));
    await _settle(tester, 3);
    await tester.tap(find.text('Delete project'));
    await _settle(tester, 3);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await _settle(tester, 10);
    expect(find.byType(ProjectScreen), findsNothing);
    final left = (await tester.runAsync(() async => (await app.repo.listProjects(), await app.repo.getRevision(p.activeRevisionId))))!;
    expect(left.$1, isEmpty, reason: 'silinen proje geri gelmemeli');
    expect(left.$2, isNull, reason: 'silinen revizyon geri gelmemeli');
  });

  test('Renk birleştirme geri alınınca önce/sonra karşılaştırması da eski haline döner', () async {
    final app = await _app();
    final c = await ProjectController.open(app, (await _project(app)).id);
    final base = List.of(c.rev.baseGrid.cells);
    await c.mergeColor(0, 2);
    expect(c.changedFromBase, 36, reason: 'birleştirilen 4 sütun değişmiş görünür');
    await c.undo();
    expect(c.rev.baseGrid.cells, base);
    expect(c.changedFromBase, 0);
    await c.flush();
    c.dispose();
  });

  test('Çok revizyonlu yedek dışa aktarılıp geri yüklenebilir', () async {
    final app = await _app();
    final p = await _project(app);
    final c = await ProjectController.open(app, p.id);
    final revs = <PatternRevision>[c.rev];
    for (var i = 0; i < 89; i++) {
      revs.add(revs.last.copyAsNew(reason: 'edit'));
    }
    c.project.activeRevisionId = revs.last.id;
    final (bytes, _) = exportBackup(project: c.project, revisions: revs, view: c.view);
    final back = importBackup(bytes);
    expect(back.revisions.length, 90);
    c.dispose();
  });

  test('Yedek boyut sınırında etkin ve en yeni revizyonlar alınır, gerisi bildirilir', () async {
    final app = await _app();
    final p = await _project(app);
    final c = await ProjectController.open(app, p.id);
    final revs = [
      for (var i = 0; i < 10; i++)
        PatternRevision(
          id: 'r$i',
          projectId: p.id,
          createdAt: DateTime.utc(2026, 1, 1 + i),
          settings: c.rev.settings,
          grid: c.rev.grid.copy(),
          baseGrid: c.rev.baseGrid.copy(),
          palette: c.rev.palette,
        ),
    ];
    final kept = revisionsForBackup(revs, 'r0', maxFiles: 7 * 4);
    expect(kept.map((r) => r.id), ['r0', 'r7', 'r8', 'r9']);
    expect(revisionsForBackup(revs, 'r0', maxRawBytes: 1).map((r) => r.id), ['r0'], reason: 'etkin revizyon her durumda alınır');
    c.dispose();
  });

  test('Renk birleştirme ve iplik değişimi sonrası "önce" paleti kayıt ve yedekte korunur', () async {
    final app = await _app();
    final c = await ProjectController.open(app, (await _project(app)).id);
    await c.mergeColor(0, 2);
    await c.changeThread(0, demoCatalog.threads[100]);
    expect(c.changedFromBase, 72, reason: '4 sütun birleşti, 4 sütunun ipliği değişti');
    final rev = (await app.repo.getRevision(c.rev.id))!;
    expect(rev.effectiveBasePalette.length, 3);
    expect(rev.palette.length, 2);
    final (bytes, _) = exportBackup(project: c.project, revisions: [rev], view: c.view);
    final back = importBackup(bytes).revisions.single;
    expect(back.effectiveBasePalette.map((e) => e.thread.key), rev.effectiveBasePalette.map((e) => e.thread.key));
    expect(back.baseGrid.cells, rev.baseGrid.cells);
    await c.flush();
    c.dispose();
  });

  test('Hızlı art arda geri alma sırayı bozmaz; hızlı iki dokunuş kaybolmaz', () async {
    final app = await _app();
    final c = await ProjectController.open(app, (await _project(app)).id);
    final start = List.of(c.rev.grid.cells);
    c.selectedColor = 2;
    // Beklemeden iki dokunuş: ilki hazırlık sürerken tamamlanır.
    final a = c.editTap(0), b = c.editTap(1);
    await Future.wait([a, b]);
    expect(c.rev.grid.cells.take(2), [2, 2]);
    await c.mergeColor(1, 0);
    await c.markRow(0);
    await Future.wait([c.undo(), c.undo(), c.undo()]);
    expect(c.rev.grid.cells, start);
    expect(c.canUndo, isFalse);
    await Future.wait([c.redo(), c.redo(), c.redo()]);
    expect(c.rev.palette.length, 2);
    expect(c.progress.done, 12);
    await c.flush();
    c.dispose();
  });

  test('PDF ve yedek arka planda üretilir; özgün hata türü korunur', () async {
    Uint8List font(String n) => File('assets/fonts/$n').readAsBytesSync();
    final app = await _app();
    final p = await _project(app);
    final rev = (await app.repo.getRevision(p.activeRevisionId))!;
    PdfJob job(PatternRevision r) => (
      title: 'Şeritler',
      revision: r,
      regularFont: font('NotoSans-Regular.ttf'),
      boldFont: font('NotoSans-Bold.ttf'),
      strings: pdfStringsFor(lookupAppLocalizations(const Locale('tr')), 'cm'),
      options: const PdfOptions(),
      demoCatalog: true,
    );
    final res = await buildPatternPdfInBackground(job(rev));
    expect(res.chartPages, 1);
    rev.grid.cells.fillRange(0, rev.grid.length, kEmptyCell);
    await expectLater(buildPatternPdfInBackground(job(rev)), throwsA(isA<PdfExportException>()));
    final (bytes, sum) = await exportVerifiedBackup((project: p, revisions: [rev], view: const ViewState(), source: null));
    expect(sum.omittedRevisions, 0);
    expect((await importBackupInBackground(bytes)).revisions, hasLength(1));
    await expectLater(importBackupInBackground(Uint8List(10)), throwsA(isA<BackupException>()));
  });

  test('Kapaktaki sayfa haritası en büyük desende de sayfaya sığar', () {
    for (final (c, r, per) in const [(500, 500, 25), (500, 500, 40), (500, 10, 25), (10, 500, 25), (84, 56, 40)]) {
      final plan = planChart(c, r, per);
      final (w, h) = pageMapBox(plan);
      expect(w * plan.pageCols, lessThanOrEqualTo(500.01));
      expect(h * plan.pageRows, lessThanOrEqualTo(150.01));
    }
  });

  test('Uzun ad ücretsiz sınıra harf kaybı olmadan sığdırılır', () {
    final t = demoCatalog.threads;
    TextPatternSpec spec(List<String> lines, {int scale = 2}) => TextPatternSpec(lines: lines, textThread: t[3], scale: scale, border: true);
    for (final lines in const [
      ['İpek Gümüş', '15.06.2025'],
      ['Ayşe Çağla Yılmaz', '15.06.2025'],
      ['Fußgängerübergänge', ''],
    ]) {
      final f = fitTextToAxis(spec(lines), 60);
      if (f == null) {
        expect(lines.first.contains(' '), isFalse, reason: 'yalnız bölünemeyen uzun kelime sığmayabilir');
        continue;
      }
      final g = buildTextPattern(f).grid!;
      expect(g.width <= 60 && g.height <= 60, isTrue, reason: '$lines → ${g.width}×${g.height}');
      expect(f.lines.join(' '), lines.where((s) => s.isNotEmpty).join(' '), reason: 'hiçbir harf düşmez');
    }
    expect(fitTextToAxis(spec(const ['İpek Gümüş', '15.06.2025']), 60), isNotNull);
  });

  testWidgets('Desen ekranın dışına kaydırılınca çizim hata vermez ve desen kaybolmaz', (tester) async {
    _phone(tester);
    final grid = PatternGrid(60, 40)..cells.fillRange(0, 2400, 0);
    for (final mode in PatternViewMode.values) {
      final vp = PatternViewport();
      await tester.pumpWidget(
        MaterialApp(
          home: PatternView(
            key: ValueKey(mode),
            data: PatternPaintData(grid: grid, colors: const [0xFF8899CC], symbols: const ['A'], gridVersion: 1),
            viewport: vp,
            mode: mode,
          ),
        ),
      );
      await _settle(tester, 2);
      vp.zoomAt(Offset.zero, 6);
      for (final d in const [Offset(9000, 0), Offset(-20000, 0), Offset(0, 9000), Offset(0, -20000)]) {
        vp.panBy(d);
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$mode $d');
        final r = Rect.fromLTWH(vp.offset.dx, vp.offset.dy, 60 * vp.scale, 40 * vp.scale);
        expect(r.overlaps(Offset.zero & vp.size), isTrue, reason: 'desen görünür alanda kalmalı: $mode $d');
      }
    }
  });

  testWidgets('Üretim iptal edilince eski sonuç yeni ayarlarla kaydedilemez', (tester) async {
    _phone(tester, height: 9000); // tüm ayarlar aynı anda kurulsun
    final app = (await tester.runAsync(_app))!;
    final RgbaImage image = buildDemoParrot(width: 300, height: 200);
    await tester.pumpWidget(
      KanavellaApp(
        controller: app,
        home: SetupScreen(
          source: image,
          encodedSource: encodePngRgba(image),
          crop: null,
          transparentMode: TransparentMode.empty,
          backgroundRgb: 0xFFFFFF,
          suggestedName: 'Parrot',
          initial: const GenerationSettings(cols: 60, rows: 40, maxColors: 12),
        ),
      ),
    );
    final use = find.widgetWithText(FilledButton, 'Use this option');
    bool enabled() => tester.widget<FilledButton>(use).onPressed != null;
    for (var i = 0; i < 400 && !enabled(); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(enabled(), isTrue);
    // Temizleme ayarı değişir, yeni üretim başlar ve iptal edilir: ekrandaki desen eski ayarın sonucu.
    final detailed = find.descendant(of: find.byType(SegmentedButton<CleanupLevel>), matching: find.text('Detailed'));
    await tester.ensureVisible(detailed);
    await tester.pump();
    await tester.tap(detailed);
    await tester.pump(const Duration(milliseconds: 10));
    expect(enabled(), isFalse, reason: 'ayar değişti, sonuç henüz güncellenmedi');
    await tester.pump(const Duration(milliseconds: 400));
    final cancel = find.byTooltip('Cancel');
    expect(cancel, findsOneWidget, reason: 'üretim sürüyor olmalı');
    await tester.tap(cancel);
    await tester.pump();
    expect(enabled(), isFalse, reason: 'iptalden sonra eski sonuç kaydedilemez');
    // Çıkış yolu: önizlemeyi güncelle → yeni sonuç kaydedilebilir.
    await tester.tap(find.text('Update preview'));
    for (var i = 0; i < 400 && !enabled(); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(enabled(), isTrue);
    expect(find.text('Update preview'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await _settle(tester, 3);
  });

  testWidgets('Dikey fotoğrafta kumaş sayısı değişince hiçbir kenar 500 ilmeği aşmaz; panorama açılır', (tester) async {
    _phone(tester, height: 9000);
    final app = (await tester.runAsync(_app))!;
    for (final size in const [(40, 120), (4, 400), (400, 4)]) {
      final px = Uint8List(size.$1 * size.$2 * 4)..fillRange(0, size.$1 * size.$2 * 4, 200);
      final image = RgbaImage(size.$1, size.$2, px);
      await tester.pumpWidget(
        KanavellaApp(
          key: ValueKey(size),
          controller: app,
          home: SetupScreen(
            source: image,
            encodedSource: Uint8List(0),
            crop: null,
            transparentMode: TransparentMode.empty,
            backgroundRgb: 0xFFFFFF,
            suggestedName: 'P',
          ),
        ),
      );
      await _settle(tester, 2);
      expect(tester.takeException(), isNull, reason: '$size');
      final phys = find.text('Finished width').evaluate().isNotEmpty ? find.text('Finished width') : find.textContaining('width');
      await tester.ensureVisible(phys.first);
      await tester.pump();
      await tester.tap(phys.first);
      await tester.pump();
      final field = find.byType(TextField).last;
      await tester.enterText(field, '400');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump(const Duration(milliseconds: 20));
      final ct = find.text('18 ct');
      await tester.ensureVisible(ct);
      await tester.pump();
      await tester.tap(ct);
      await tester.pump(const Duration(milliseconds: 20));
      expect(tester.takeException(), isNull, reason: '$size');
      final labels = find.byType(Text).evaluate().map((e) => (e.widget as Text).data ?? '').join('\n');
      for (final m in RegExp(r'(\d+) × (\d+) stitches').allMatches(labels)) {
        expect(int.parse(m[1]!), lessThanOrEqualTo(500), reason: labels);
        expect(int.parse(m[2]!), lessThanOrEqualTo(500), reason: labels);
      }
      await tester.pumpWidget(const SizedBox());
      await _settle(tester, 2);
    }
  });
}
