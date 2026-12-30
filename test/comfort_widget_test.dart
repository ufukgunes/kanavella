import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/presentation/screens/home_screen.dart';
import 'package:kanavella/presentation/screens/project_screen.dart';
import 'package:kanavella/presentation/widgets/project_thumb.dart';
import 'package:kanavella/presentation/widgets/screen_awake.dart';
import 'package:kanavella/renderer/pattern_view.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

/// İşleme rahatlığı paketi, ekran ve görsel tarafı (şartname §13: K18, K19, K23, K24, K26, K27).
var _n = 0;

PatternGrid _full(int w, int h, [int colors = 1]) {
  final g = PatternGrid(w, h);
  for (var i = 0; i < g.length; i++) {
    g.cells[i] = (i % w) % colors;
  }
  return g;
}

Future<(AppController, Project)> _open(WidgetTester tester, PatternGrid g, {String lang = 'de', int colors = 2}) async => (await tester.runAsync(() async {
  final a = AppController(
    repo: Repository(await databaseFactoryMemory.openDatabase('comfort-w-${_n++}')),
    engine: EngineRunner(),
    purchases: FakePurchaseGateway(delay: Duration.zero),
  );
  await a.init();
  await a.setLocale(Locale(lang));
  final p = await a.createProject(
    name: 'Tulpe',
    kind: ProjectKind.text,
    grid: g,
    palette: demoCatalog.threads.sublist(0, colors),
    settings: GenerationSettings(cols: g.width, rows: g.height),
  );
  return (a, p);
}))!;

Future<void> _settle(WidgetTester tester, [int n = 6]) async {
  for (var i = 0; i < n; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump(const Duration(seconds: 1));
  }
}

void _screen(WidgetTester tester, Size dp, {double text = 1}) {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = dp * 2;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  group('K24 cetvel', () {
    test('numara aralığı ölçeğe göre seyrelir ve hep PDF\'teki onluklara oturur', () {
      expect(
        [
          for (final s in [40.0, 12.0, 4.0, 1.6, 0.8]) rulerStep(s, 26),
        ],
        [1, 5, 10, 20, 50],
      );
      for (var s = 0.3; s < 90; s *= 1.2) {
        final step = rulerStep(s, 26);
        expect(step == 1 || step == 5 || step % 10 == 0, isTrue);
      }
    });

    Future<(PatternViewport, List<int> strokes, List<int> taps, List<(int, int)> areas)> pumpView(
      WidgetTester tester,
      PointerMode mode, {
      bool rulers = true,
    }) async {
      _screen(tester, const Size(400, 400));
      final vp = PatternViewport();
      final strokes = <int>[], taps = <int>[], areas = <(int, int)>[];
      await tester.pumpWidget(
        MaterialApp(
          home: PatternView(
            data: PatternPaintData(grid: _full(84, 56), colors: const [0xFF8899CC], symbols: const ['A'], gridVersion: 1, cursor: 90),
            viewport: vp,
            pointerMode: mode,
            showRulers: rulers,
            onStrokeCell: strokes.add,
            onTap: taps.add,
            onSelect: (a, b) => areas.add((a, b)),
          ),
        ),
      );
      await tester.pump();
      return (vp, strokes, taps, areas);
    }

    testWidgets('sığdırma cetvelin altında hücre bırakmaz; cetvel kapalıyken pay yok', (tester) async {
      final (vp, _, _, _) = await pumpView(tester, PointerMode.mark);
      expect(vp.rulers.left, greaterThan(15));
      expect(vp.offset.dx, greaterThanOrEqualTo(vp.rulers.left));
      expect(vp.offset.dy, greaterThanOrEqualTo(vp.rulers.top));
      final (plain, _, _, _) = await pumpView(tester, PointerMode.mark, rulers: false);
      expect(plain.rulers, EdgeInsets.zero);
    });

    testWidgets('cetvelden başlayan dokunuş işaretlemez, deseni kaydırır', (tester) async {
      final (vp, strokes, taps, _) = await pumpView(tester, PointerMode.mark);
      vp.zoomAt(const Offset(200, 200), 6); // cetvelin altında hücreler var
      await tester.pump();
      expect(vp.cellAt(const Offset(8, 200)), isNotNull);
      await tester.tapAt(const Offset(8, 200));
      await tester.pump();
      final before = vp.offset;
      await tester.dragFrom(const Offset(8, 200), const Offset(60, 40));
      await tester.pump();
      expect(taps, isEmpty);
      expect(strokes, isEmpty);
      expect(vp.offset, isNot(before));
      // Desenden başlayıp cetvele giren çizgi, cetvelin altındaki hücreleri işaretlemez.
      await tester.dragFrom(const Offset(200, 200), const Offset(-196, 0));
      await tester.pump();
      expect(strokes, isNotEmpty);
      final firstVisible = vp.cellAt(Offset(vp.rulers.left, 200))! % 84;
      expect(strokes.map((c) => c % 84).reduce(math.min), greaterThanOrEqualTo(firstVisible));
    });

    testWidgets('K18 alan seçimi iki köşeyi verir; desen dışına taşan sürükleme kenarda kalır', (tester) async {
      final (vp, strokes, _, areas) = await pumpView(tester, PointerMode.select);
      Offset at(int x, int y) => vp.offset + Offset((x + 0.5) * vp.scale, (y + 0.5) * vp.scale);
      Future<void> drag(Offset a, Offset b) async {
        final g = await tester.startGesture(a);
        for (var i = 1; i <= 8; i++) {
          await g.moveTo(Offset.lerp(a, b, i / 8)!);
          await tester.pump();
        }
        await g.up();
        await tester.pump();
      }

      await drag(at(2, 3), at(40, 20));
      await drag(at(80, 50), const Offset(399, 399));
      expect(areas, [(3 * 84 + 2, 20 * 84 + 40), (50 * 84 + 80, 55 * 84 + 83)]);
      expect(strokes, isEmpty);
    });

    testWidgets('K18 ikinci parmak alan seçimini iptal eder', (tester) async {
      final (vp, _, _, areas) = await pumpView(tester, PointerMode.select);
      final a = await tester.startGesture(vp.offset + const Offset(40, 40), pointer: 1);
      for (var i = 0; i < 6; i++) {
        await a.moveBy(const Offset(8, 8));
        await tester.pump();
      }
      final b = await tester.startGesture(vp.offset + const Offset(200, 60), pointer: 2);
      for (var i = 0; i < 4; i++) {
        await b.moveBy(const Offset(8, 2));
        await a.moveBy(const Offset(-6, -2));
        await tester.pump();
      }
      await a.up();
      await b.up();
      await tester.pump();
      expect(areas, isEmpty);
    });
  });

  group('Görünüm', () {
    testWidgets('kasnak halkası sığar; bütün görünürken yeniden sığar, yakınlaşınca bölge korunur', (tester) async {
      final vp = PatternViewport()..attach(const Size(360, 300), 60, 40);
      final flat = vp.scale;
      vp.attach(const Size(360, 300), 60, 40, hoop: true);
      expect(vp.scale, lessThan(flat));
      final outer = (math.sqrt(60 * 60 + 40 * 40) / 2 + 3 + 0.8) * vp.scale + 3 + math.max(6, 1.6 * vp.scale) / 2;
      final center = vp.offset + Offset(30 * vp.scale, 20 * vp.scale);
      expect(center.dy - outer, greaterThanOrEqualTo(0));
      expect(center.dx - outer, greaterThanOrEqualTo(0));
      vp.attach(const Size(360, 300), 60, 40);
      expect(vp.scale, closeTo(flat, 1e-9), reason: 'kasnaktan dönünce eski boy');

      vp.zoomAt(const Offset(100, 100), 4);
      final s = vp.scale, o = vp.offset;
      vp.attach(const Size(360, 300), 60, 40, hoop: true);
      vp.attach(const Size(360, 640), 60, 40);
      expect((vp.scale, vp.offset), (s, o));

      // Alan büyüyünce (tam ekran) sığmış desen de büyür; panelin küçük oynaması yerini değiştirmez.
      vp.attach(const Size(360, 300), 60, 40);
      vp.fit();
      vp.attach(const Size(360, 320), 60, 40);
      expect(vp.scale, closeTo(flat, 1e-9));
      final wide = PatternViewport()..attach(const Size(300, 200), 20, 30);
      final small = wide.scale;
      wide.attach(const Size(300, 600), 20, 30);
      expect(wide.scale, greaterThan(small * 2));
      await tester.pump();
    });

    test('öbek ortalanır; büyük öbekte ilk hücresi ortaya gelir', () {
      final vp = PatternViewport()..attach(const Size(400, 400), 84, 56);
      vp.showCells(left: 10, top: 10, right: 12, bottom: 11, anchor: 10 * 84 + 10);
      expect(vp.scale, greaterThanOrEqualTo(20));
      expect(vp.offset + Offset(11.5 * vp.scale, 11 * vp.scale), const Offset(200, 200));
      vp.showCells(left: 5, top: 20, right: 80, bottom: 50, anchor: 20 * 84 + 30);
      expect(vp.offset + Offset(30.5 * vp.scale, 20.5 * vp.scale), const Offset(200, 200));
    });
  });

  group('K23 görsel dışa aktar', () {
    Future<img.Image> render(WidgetTester tester, PatternImageKind kind, {BitMask? progress, PatternGrid? grid}) async {
      final Uint8List png = (await tester.runAsync(
        () => renderPatternImage(
          PatternPaintData(grid: grid ?? _full(60, 40), colors: const [0xCC2244], symbols: const [], gridVersion: 0, progress: progress),
          kind,
          longSide: 1024,
        ),
      ))!;
      expect(String.fromCharCodes(png), isNot(contains('Exif')));
      return img.decodePng(png)!;
    }

    testWidgets('işlenmiş: oran ve kenar payı doğru', (tester) async {
      final im = await render(tester, PatternImageKind.stitched);
      expect(im.width / im.height, closeTo(64 / 44, 0.01));
      final edge = im.getPixel(2, 2), mid = im.getPixel(im.width ~/ 2 + 8, im.height ~/ 2 + 8);
      expect((edge.r, edge.g, edge.b), (0xF3, 0xEF, 0xE6));
      expect(mid.r - mid.g, greaterThan(60), reason: 'desen rengi');
    });

    testWidgets('kasnak: kare görsel, halka hiçbir kenarda kesilmez', (tester) async {
      final im = await render(tester, PatternImageKind.hoop);
      expect(im.width, im.height);
      bool ring(img.Pixel p) => (p.r - 0xC4).abs() < 12 && (p.g - 0x9A).abs() < 12 && (p.b - 0x6C).abs() < 12;
      var found = 0;
      for (var i = 0; i < im.width; i++) {
        for (final p in [im.getPixel(i, 0), im.getPixel(i, im.height - 1), im.getPixel(0, i), im.getPixel(im.width - 1, i)]) {
          expect((p.r, p.g, p.b), (255, 255, 255));
        }
        if (ring(im.getPixel(i, im.height ~/ 2))) found++;
      }
      expect(found, greaterThan(8), reason: 'orta satır halkayı iki kez keser');
    });

    testWidgets('ilerleme: işlenen kısım canlı, kalan soluk', (tester) async {
      final g = _full(60, 40);
      final marks = BitMask(g.length);
      for (var i = 0; i < g.length; i++) {
        marks[i] = i % 60 < 30;
      }
      final im = await render(tester, PatternImageKind.progress, progress: marks, grid: g);
      double mean(int x0, int x1) {
        var sum = 0.0, n = 0;
        for (var y = im.height ~/ 4; y < im.height * 3 ~/ 4; y++) {
          for (var x = x0; x < x1; x++) {
            final p = im.getPixel(x, y);
            sum += p.r - p.g;
            n++;
          }
        }
        return sum / n;
      }

      final done = mean(im.width ~/ 8, im.width * 3 ~/ 8), left = mean(im.width * 5 ~/ 8, im.width * 7 ~/ 8);
      expect(done, greaterThan(left * 1.8));
      expect(left, greaterThan(10), reason: 'kalan da seçilir');
    });
  });

  group('K27 ekranı açık tut', () {
    testWidgets('dokunuşla uzar, 15 dakikada bırakılır, kapanınca ve arka planda bırakılır', (tester) async {
      final calls = <bool>[];
      Widget w({bool on = true}) => Directionality(
        textDirection: TextDirection.ltr,
        child: ScreenAwake(
          enabled: on,
          apply: (v) async => calls.add(v),
          child: const SizedBox.expand(child: ColoredBox(color: Color(0xFFFFFFFF))),
        ),
      );
      await tester.pumpWidget(w());
      expect(calls, [true]);
      await tester.pump(const Duration(minutes: 14));
      await tester.tapAt(const Offset(50, 50));
      await tester.pump(const Duration(minutes: 14));
      expect(calls, [true]);
      await tester.pump(const Duration(minutes: 2));
      expect(calls, [true, false]);
      await tester.tapAt(const Offset(50, 50));
      expect(calls, [true, false, true]);
      await tester.pumpWidget(w(on: false));
      expect(calls.last, isFalse);
      await tester.tapAt(const Offset(50, 50));
      expect(calls, [true, false, true, false]);
      await tester.pumpWidget(w());
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      expect(calls.last, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      expect(calls.last, isTrue);
      await tester.pumpWidget(const SizedBox());
      expect(calls.last, isFalse);
    });

    testWidgets('yalnız İşle sekmesinde ve ayar açıkken istenir', (tester) async {
      _screen(tester, const Size(400, 800));
      final calls = <Object?>[];
      const channel = MethodChannel('kanavella/screen');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (c) async {
        calls.add(c.arguments);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
      final (app, p) = await _open(tester, _full(20, 12, 2), lang: 'en');
      await tester.pumpWidget(
        KanavellaApp(
          controller: app,
          home: ProjectScreen(projectId: p.id),
        ),
      );
      await _settle(tester);
      expect(calls, isEmpty);
      await tester.tap(find.text('Stitch').last);
      await _settle(tester, 2);
      expect(calls, [true]);
      await tester.tap(find.text('Edit').last);
      await _settle(tester, 2);
      expect(calls, [true, false]);
      await tester.runAsync(() => app.setKeepScreenOn(false));
      await tester.tap(find.text('Stitch').last);
      await _settle(tester, 2);
      expect(calls, [true, false]);
      await _close(tester);
    });
  });

  group('İşle ekranı', () {
    for (final small in [false, true]) {
      testWidgets('tam ekran: alan işaretle, geri al, sonraki öbek, geri tuşu (320×568 + 2× yazı: $small)', (tester) async {
        _screen(tester, small ? const Size(320, 568) : const Size(400, 800), text: small ? 2 : 1);
        final (app, p) = await _open(tester, _full(20, 12, 2));
        await tester.pumpWidget(
          KanavellaApp(
            controller: app,
            home: ProjectScreen(projectId: p.id, initialTab: ProjectTab.stitch),
          ),
        );
        await _settle(tester);
        final before = tester.getSize(find.byType(PatternView));
        await tester.tap(find.byIcon(Icons.fullscreen));
        await _settle(tester, 2);
        expect(tester.takeException(), isNull);
        expect(find.byType(AppBar), findsNothing);
        expect(find.byType(NavigationBar), findsNothing);
        final view = tester.getRect(find.byType(PatternView));
        expect(view.height, greaterThan(before.height * 1.5));
        // Hiçbir düğme desenin üstünde değil, hepsi ekranda.
        for (final b in find.byType(IconButton).evaluate()) {
          final r = tester.getRect(find.byWidget(b.widget));
          expect(r.top, greaterThanOrEqualTo(view.bottom));
          expect(r.left, greaterThanOrEqualTo(0));
          expect(r.right, lessThanOrEqualTo(small ? 320 : 400));
        }

        await tester.tap(find.byIcon(Icons.highlight_alt));
        await tester.pump();
        final pv = tester.widget<PatternView>(find.byType(PatternView));
        expect(pv.pointerMode, PointerMode.select);
        final vp = pv.viewport;
        Offset at(int x, int y) => view.topLeft + vp.offset + Offset((x + 0.5) * vp.scale, (y + 0.5) * vp.scale);
        final g = await tester.startGesture(at(0, 0));
        for (var i = 1; i <= 6; i++) {
          await g.moveTo(Offset.lerp(at(0, 0), at(19, 9), i / 6)!);
          await tester.pump();
        }
        await g.up();
        await _settle(tester, 3);
        BitMask marks() => tester.widget<PatternView>(find.byType(PatternView)).data.progress!;
        expect(marks().countSet, 200);
        // Kalan iki satırda sütunlar tek tek renk: ilk öbek (0, 10).
        await tester.tap(find.byIcon(Icons.skip_next_outlined));
        await tester.pump();
        expect(tester.widget<PatternView>(find.byType(PatternView)).data.cursor, 200);
        await tester.tap(find.byIcon(Icons.undo));
        await _settle(tester, 3);
        expect(marks().isEmpty, isTrue);

        await tester.binding.handlePopRoute();
        await _settle(tester, 2);
        expect(find.byType(AppBar), findsOneWidget, reason: 'geri tuşu önce tam ekrandan çıkar');
        expect(find.byType(ProjectScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
        await _close(tester);
      });
    }

    testWidgets('kip seçicide üç yazı da aynı boydadır (beş dil, dar panel, 2× yazı)', (tester) async {
      for (final (lang, size, text) in [
        for (final lang in ['tr', 'en', 'de', 'es', 'pt']) ...[
          (lang, const Size(320, 568), 1.0),
          (lang, const Size(360, 740), 2.0),
          (lang, const Size(900, 1200), 1.0),
        ],
      ]) {
        _screen(tester, size, text: text);
        final (app, p) = await _open(tester, _full(20, 12, 2), lang: lang);
        await tester.pumpWidget(
          KanavellaApp(
            controller: app,
            home: ProjectScreen(projectId: p.id, initialTab: ProjectTab.stitch),
          ),
        );
        await _settle(tester, 3);
        final labels = find.descendant(of: find.byType(SegmentedButton<StitchMode>), matching: find.byType(Text));
        expect(labels, findsNWidgets(3));
        final heights = [for (final e in labels.evaluate()) tester.getRect(find.byWidget(e.widget)).height];
        for (final h in heights) {
          expect(h, closeTo(heights.first, 0.3), reason: '$lang $size $text: $heights');
        }
        expect(tester.takeException(), isNull);
        await _close(tester);
      }
    });

    testWidgets('renk altında kalan ilmek, bitende simge; klavye F ve N', (tester) async {
      _screen(tester, const Size(1200, 900));
      final (app, p) = await _open(tester, _full(20, 12, 2), lang: 'en');
      await tester.pumpWidget(
        KanavellaApp(
          controller: app,
          home: ProjectScreen(projectId: p.id, initialTab: ProjectTab.stitch),
        ),
      );
      await _settle(tester);
      expect(find.text('120'), findsNWidgets(2));
      expect(find.byIcon(Icons.check_circle), findsNothing);
      final semantics = tester.ensureSemantics();
      expect(find.bySemanticsLabel(RegExp('Remaining: 120')), findsWidgets);
      semantics.dispose();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await _settle(tester, 2);
      expect(find.byType(AppBar), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _settle(tester, 2);
      expect(find.byType(AppBar), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
      await tester.pump();
      expect(tester.widget<PatternView>(find.byType(PatternView)).data.cursor, 0);
      await _close(tester);
    });
  });

  testWidgets('K26 ana ekran: yedek önerisi, küçük resim, "Sonra" (320×568 + 2× yazı, de)', (tester) async {
    _screen(tester, const Size(320, 568), text: 2);
    final (app, p) = await _open(tester, _full(40, 20, 2));
    await tester.runAsync(() async {
      final saved = (await app.repo.getProject(p.id))!..doneStitches = 420;
      await app.repo.saveProject(saved);
      await app.refreshProjects();
    });
    await tester.pumpWidget(KanavellaApp(controller: app, home: const HomeScreen()));
    await _settle(tester, 3);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('420'), findsWidgets);
    await tester.ensureVisible(find.text('Später'));
    await tester.pump();
    await tester.tap(find.text('Später'));
    await _settle(tester, 2);
    expect(find.text('Sichern'), findsNothing);
    expect(find.byType(ProjectThumb), findsWidgets);
    expect(tester.takeException(), isNull);
    await _close(tester);
  });
}
