import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/app/project_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/presentation/screens/project_screen.dart';
import 'package:kanavella/renderer/pattern_view.dart';
import 'package:kanavella/storage/backup.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' hide Finder;

/// İpliğin bırakıldığı yeri işaretleme (şartname §13 E16: K30).
var _n = 0;

/// 20 × 12, sütunlar sırayla renk 0 ve 1; (19, 11) boş.
PatternGrid _grid() {
  final g = PatternGrid(20, 12);
  for (var i = 0; i < g.length; i++) {
    g.cells[i] = (i % 20) % 2;
  }
  return g..cells[239] = kEmptyCell;
}

Future<(AppController, Project)> _setup({String lang = 'de', String? db}) async {
  final a = AppController(
    repo: Repository(await databaseFactoryMemory.openDatabase(db ?? 'park-${_n++}')),
    engine: EngineRunner(),
    purchases: FakePurchaseGateway(delay: Duration.zero),
  );
  await a.init();
  await a.setLocale(Locale(lang));
  final p = await a.createProject(
    name: 'Tulpe',
    kind: ProjectKind.text,
    grid: _grid(),
    palette: demoCatalog.threads.sublist(0, 2),
    settings: const GenerationSettings(cols: 20, rows: 12),
  );
  return (a, p);
}

void main() {
  group('K30 iplik bırakma', () {
    test('boş ve işlenmiş hücreye bırakılmaz; ikinci dokunuş kaldırır; geri al ve yinele çalışır', () async {
      final (app, p) = await _setup();
      final c = await ProjectController.open(app, p.id);
      await c.toggleCell(5);
      expect([c.togglePark(5), c.togglePark(239), c.togglePark(-1), c.togglePark(240)], everyElement(isFalse));
      expect(c.togglePark(30), isTrue);
      expect(c.togglePark(7), isTrue);
      expect(c.parkedCells, [7, 30]);
      c.togglePark(7);
      expect(c.parkedCells, [30]);
      await c.undo();
      expect(c.parkedCells, [7, 30]);
      await c.undo();
      expect(c.parkedCells, [30]);
      await c.redo();
      expect(c.parkedCells, [7, 30]);
      expect(c.rev.progress.countSet, 1, reason: 'işaretler değişmedi');
      c.dispose();
    });

    test('ilmek işaretlenince kalkar, geri alınca döner; renk odağına uyar', () async {
      final (app, p) = await _setup();
      final c = await ProjectController.open(app, p.id);
      c.togglePark(4); // renk 0
      c.togglePark(7); // renk 1
      c.setFocusColor(1);
      expect(c.parkedCells, [7]);
      expect(c.togglePark(6), isFalse, reason: 'odak dışındaki renk değişmez');
      c.setFocusColor(null);
      await c.markRow(0);
      expect(c.parkedCells, isEmpty);
      await c.undo();
      expect(c.parkedCells, [4, 7]);
      c.dispose();
    });

    test('yeniden açılınca kalır; önceki oturumda işlenmiş olan silinir', () async {
      final (app, p) = await _setup();
      var c = await ProjectController.open(app, p.id);
      c.togglePark(4);
      c.togglePark(30);
      await c.toggleCell(4);
      await c.flush();
      c.dispose();
      c = await ProjectController.open(app, p.id);
      expect(c.parkedCells, [30]);
      expect(c.rev.parked.keys, [30]);
      await c.toggleCell(4);
      expect(c.parkedCells, [30], reason: 'eski işaret geri gelmez');
      c.dispose();
    });

    test('renk değişince geçersiz olur; yeni revizyon ve kontrol noktası taşır', () async {
      final (app, p) = await _setup();
      final c = await ProjectController.open(app, p.id);
      await c.toggleCell(0);
      c.togglePark(5);
      c.togglePark(30);
      final first = c.rev.id;
      c.selectedColor = 0;
      await c.editTap(5); // renk 1 → 0, ilerleme olduğundan yeni revizyon
      expect(c.rev.id, isNot(first));
      expect(c.parkedCells, [30]);
      await c.flush();
      await c.switchRevision(first);
      expect(c.parkedCells, [5, 30]);
      c.dispose();
    });

    test('yedekte taşınır; bozuk kayıt ve alanı olmayan eski yedek deseni bozmaz', () async {
      final (app, p) = await _setup();
      final c = await ProjectController.open(app, p.id);
      c.togglePark(30);
      final (bytes, _) = exportBackup(project: c.project, revisions: [c.rev], view: c.view);
      final back = importBackup(bytes);
      expect(back.revisions.single.parkedCells, [30]);
      final key = c.rev.palette[0].thread.key;
      expect(parkedFromJson({'3': key, 'x': key, '-1': key, '240': key, '5': 7}, 240), {3: key});
      expect(parkedFromJson(null, 240), isEmpty);
      expect(parkedFromJson('bozuk', 240), isEmpty);
      final json = (jsonDecode(jsonEncode(c.rev.toJson())) as Map).cast<String, Object?>();
      expect(PatternRevision.fromJson(json).parkedCells, [30]);
      expect(PatternRevision.fromJson(json..remove('parked')).parkedCells, isEmpty);
      c.dispose();
    });
  });

  group('ekran', () {
    Future<void> settle(WidgetTester tester, [int n = 4]) async {
      for (var i = 0; i < n; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 60));
      }
    }

    Future<void> open(WidgetTester tester, Size dp, double text, {String lang = 'de'}) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = dp * 2;
      tester.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final (app, p) = (await tester.runAsync(() => _setup(lang: lang)))!;
      await tester.pumpWidget(
        KanavellaApp(
          controller: app,
          home: ProjectScreen(projectId: p.id, initialTab: ProjectTab.stitch),
        ),
      );
      await settle(tester, 6);
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(seconds: 2));
      }
    }

    PatternView view(WidgetTester t) => t.widget<PatternView>(find.byType(PatternView));
    Offset at(WidgetTester t, int cell) {
      final vp = view(t).viewport;
      return t.getTopLeft(find.byType(PatternView)) + vp.offset + Offset((cell % 20 + 0.5) * vp.scale, (cell ~/ 20 + 0.5) * vp.scale);
    }

    Future<void> tapText(WidgetTester tester, Finder f) async {
      await tester.ensureVisible(f);
      await tester.pump();
      await tester.tap(f);
      await settle(tester, 2);
    }

    testWidgets('panel: yönerge, işlenmiş ilmekte uyarı, liste, kaldırma ve geri tuşu (320×568 + 2× yazı, de)', (tester) async {
      await open(tester, const Size(320, 568), 2);
      await tester.tapAt(at(tester, 45)); // işaretle
      await settle(tester, 2);
      expect(view(tester).data.progress!.countSet, 1);

      await tapText(tester, find.text('Faden parken'));
      expect(find.textContaining('an dem du weitermachst'), findsOneWidget);
      expect(view(tester).pointerMode, PointerMode.move);
      expect(view(tester).viewport.scale, greaterThanOrEqualTo(14), reason: 'dokunulabilir boya yaklaşır');
      await tester.binding.handlePopRoute();
      await settle(tester, 2);
      expect(find.byType(ProjectScreen), findsOneWidget, reason: 'geri tuşu yalnız seçimi bırakır');
      expect(find.text('Faden parken'), findsOneWidget);

      await tapText(tester, find.text('Faden parken'));
      await tester.tapAt(at(tester, 45));
      await settle(tester, 2);
      expect(find.text('Wähle einen Stich, der noch nicht fertig ist.'), findsOneWidget);
      expect(view(tester).data.parked, isEmpty);
      await tester.tapAt(at(tester, 46));
      await settle(tester, 2);
      expect(view(tester).data.parked, [46]);
      expect(view(tester).data.progress!.countSet, 1, reason: 'bırakma dokunuşu ilmek işaretlemez');
      expect(view(tester).pointerMode, PointerMode.mark, reason: 'işaretlemeye döner');
      expect(find.textContaining('Reihe 3, Spalte 7'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tapText(tester, find.byTooltip('Markierung entfernen'));
      expect(view(tester).data.parked, isEmpty);
      expect(tester.takeException(), isNull);
      await close(tester);
    });

    testWidgets('tam ekran: renk listesinden bırakılır, yönerge taşmaz (320×568 + 2× yazı, de)', (tester) async {
      await open(tester, const Size(320, 568), 2);
      await tester.tap(find.byIcon(Icons.fullscreen));
      await settle(tester, 2);
      await tester.tap(find.byIcon(Icons.palette_outlined));
      await settle(tester, 8);
      await tapText(tester, find.text('Faden parken'));
      await settle(tester, 6);
      expect(find.textContaining('an dem du weitermachst'), findsOneWidget);
      expect(tester.getSize(find.byType(PatternView)).height, greaterThan(100), reason: 'yönerge deseni kapatmaz');
      expect(tester.takeException(), isNull);
      final cell = view(tester).viewport.cellAt(tester.getSize(find.byType(PatternView)).center(Offset.zero))!;
      await tester.tapAt(at(tester, cell));
      await settle(tester, 2);
      expect(view(tester).data.parked, [cell]);
      expect(find.byIcon(Icons.fullscreen_exit), findsOneWidget, reason: 'tam ekranda kalır');
      await close(tester);
    });

    testWidgets('klavye P, uzun liste ve ekran okuyucu metni', (tester) async {
      await open(tester, const Size(1200, 900), 1, lang: 'en');
      for (var i = 0; i < 7; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
        await tester.pump();
      }
      expect(view(tester).data.parked, [1, 2, 3, 4, 5, 6, 7]);
      expect(view(tester).semanticsValue, contains('thread parked here'));
      expect(find.byTooltip('Remove marker'), findsNWidgets(4));
      await tapText(tester, find.text('Show all (7)'));
      expect(find.byTooltip('Remove marker'), findsNWidgets(7));
      await tester.tap(find.textContaining('Row 1, column 4'));
      await settle(tester, 2);
      expect(view(tester).data.cursor, 3);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await settle(tester, 2);
      expect(view(tester).data.parked, [1, 2, 4, 5, 6, 7], reason: 'işlenen ilmeğin işareti kalkar');
      await close(tester);
    });

    testWidgets('çizim: uzakta iğne, yakında köşe; ikisi de hücresinde', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 300);
      addTearDown(tester.view.reset);
      final vp = PatternViewport(), key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          home: RepaintBoundary(
            key: key,
            child: PatternView(
              data: PatternPaintData(grid: _grid(), colors: const [0xFFFFFF, 0xFFFFFF], symbols: const ['A', 'B'], gridVersion: 1, parked: const [110]),
              viewport: vp,
            ),
          ),
        ),
      );
      Future<Rect> marker() async => (await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 30));
        final im = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
        final d = (await im.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        var r = Rect.zero;
        for (var y = 0; y < im.height; y++) {
          for (var x = 0; x < im.width; x++) {
            final o = (y * im.width + x) * 4;
            if (d.getUint8(o) == 0xD8 && d.getUint8(o + 1) == 0x4A && d.getUint8(o + 2) == 0) {
              final p = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
              r = r == Rect.zero ? p : r.expandToInclude(p);
            }
          }
        }
        return r;
      }))!;
      Rect cell() => Rect.fromLTWH(vp.offset.dx + 10 * vp.scale, vp.offset.dy + 5 * vp.scale, vp.scale, vp.scale);
      vp.zoomAt(const Offset(200, 150), 8 / vp.scale);
      await tester.pump();
      var m = await marker();
      expect(m.height, inInclusiveRange(16, 28), reason: 'küçük ölçekte de seçilir');
      expect(m.bottom, closeTo(cell().center.dy, 2.5), reason: 'ucu hücrede');
      vp.zoomAt(const Offset(200, 150), 5);
      await tester.pump();
      m = await marker();
      expect(cell().inflate(1).contains(m.topLeft) && cell().inflate(1).contains(m.bottomRight), isTrue, reason: 'komşu sembolü örtmez');
      expect(m.width, greaterThan(vp.scale * 0.8));
      if (Platform.environment['PARK_SHOT'] case final path?) {
        await tester.runAsync(() async {
          final im = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          File(path).writeAsBytesSync((await im.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
        });
      }
      await tester.pumpWidget(const SizedBox());
    });
  });
}
