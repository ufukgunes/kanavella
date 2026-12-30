import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/fabric.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/pattern_engine/demo_images.dart';
import 'package:kanavella/pattern_engine/engine.dart';
import 'package:kanavella/pattern_engine/image_input.dart';
import 'package:kanavella/presentation/screens/crop_screen.dart';
import 'package:kanavella/presentation/screens/project_screen.dart';
import 'package:kanavella/presentation/screens/setup_screen.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' hide Finder;

/// K31: oran uymayınca kırpmak yerine boşluk ekleme ve "bu ölçüyü aşma" kuralının iki eksende uygulanması.
var _n = 0;

Future<AppController> _app([String locale = 'en']) async {
  final app = AppController(
    repo: Repository(await databaseFactoryMemory.openDatabase('pad-${_n++}')),
    engine: EngineRunner(),
    purchases: FakePurchaseGateway(delay: Duration.zero),
  );
  await app.init();
  await app.setLocale(Locale(locale));
  return app;
}

Future<void> _until(WidgetTester tester, bool Function() ok, {String? reason}) async {
  for (var i = 0; i < 400 && !ok(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(ok(), isTrue, reason: reason);
}

void _screen(WidgetTester tester, Size size, double ratio, {double text = 1}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = ratio;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump();
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

/// Her pikseli farklı, opak görüntü.
RgbaImage _photo(int w, int h) {
  final px = Uint8List(w * h * 4);
  for (var i = 0; i < w * h; i++) {
    px[i * 4] = (i % w) * 255 ~/ w;
    px[i * 4 + 1] = (i ~/ w) * 255 ~/ h;
    px[i * 4 + 2] = 90;
    px[i * 4 + 3] = 255;
  }
  return RgbaImage(w, h, px);
}

void _expectCrop(CropSpec c, {double? left, double? top, double? width, double? height, double tolerance = 1e-6, String? reason}) {
  for (final (name, got, want) in [('left', c.left, left), ('top', c.top, top), ('width', c.width, width), ('height', c.height, height)]) {
    if (want != null) expect(got, closeTo(want, tolerance), reason: '$name${reason == null ? '' : ': $reason'}');
  }
}

/// Fotoğrafın çıktıdaki yeri: opak piksellerin dış sınırı.
({int left, int top, int right, int bottom}) _opaqueBox(RgbaImage im) {
  var l = im.width, t = im.height, r = 0, b = 0;
  for (var y = 0; y < im.height; y++) {
    for (var x = 0; x < im.width; x++) {
      final a = im.pixels[(y * im.width + x) * 4 + 3];
      expect(a == 0 || a == 255, isTrue, reason: 'opak fotoğrafın kenarı boşlukla karışmaz');
      if (a == 0) continue;
      if (x < l) l = x;
      if (y < t) t = y;
      if (x >= r) r = x + 1;
      if (y >= b) b = y + 1;
    }
  }
  return (left: l, top: t, right: r, bottom: b);
}

void main() {
  group('K31 boşluk ekleme', () {
    test('Fotoğrafın her pikseli kalır, artan yer saydam olur', () {
      final src = _photo(40, 20);
      final out = applyCrop(src, const CropSpec(top: -0.5, height: 2));
      expect((out.width, out.height), (40, 40));
      expect(_opaqueBox(out), (left: 0, top: 10, right: 40, bottom: 30));
      expect(listEquals(out.pixels.sublist(10 * 40 * 4, 30 * 40 * 4), src.pixels), isTrue);
      // Üste yaslı: boşluğun tamamı altta.
      expect(_opaqueBox(applyCrop(src, const CropSpec(height: 2))), (left: 0, top: 0, right: 40, bottom: 20));
      // Döndürülmüş ve her yandan boşluklu.
      final turned = applyCrop(src, const CropSpec(quarterTurns: 1, left: -0.5, top: -0.25, width: 2, height: 1.5));
      expect((turned.width, turned.height), (40, 60));
      expect(_opaqueBox(turned), (left: 10, top: 10, right: 30, bottom: 50));
    });

    test('Bir eksende kırpılıp öbür eksende boşluk eklenebilir', () {
      final out = applyCrop(_photo(40, 20), const CropSpec(left: 0.25, top: -0.25, width: 0.5, height: 1.5));
      expect((out.width, out.height), (20, 30));
      expect(_opaqueBox(out), (left: 0, top: 5, right: 20, bottom: 25));
      expect(out.pixels[5 * 20 * 4], _photo(40, 20).pixels[10 * 4], reason: 'soldaki çeyrek kırpılmış');
    });

    test('Büyük fotoğraf küçültülürken esnemez ve sınır aşılmaz', () {
      final out = applyCrop(_photo(2000, 500), const CropSpec(top: -1.5, height: 4));
      expect((out.width, out.height), (kNormalizedMaxEdge, kNormalizedMaxEdge));
      expect(_opaqueBox(out), (left: 0, top: 450, right: 1200, bottom: 750));
      // Bozuk ya da elle değiştirilmiş yedekteki aşırı değer belleği şişirmez.
      final huge = applyCrop(_photo(40, 20), const CropSpec(left: -1e9, top: -1e9, width: 2e9, height: 1e9));
      expect(huge.width, kNormalizedMaxEdge);
      expect(huge.pixels.length, lessThanOrEqualTo(kNormalizedMaxEdge * kNormalizedMaxEdge * 4));
      expect(applyCrop(_photo(40, 20), const CropSpec(left: 5, width: 3)).hasTransparency, isTrue);
    });

    test('Kırpma kararı değişmez: yuvarlama payı boşluk sayılmaz', () {
      expect(const CropSpec().padded, isFalse);
      expect(const CropSpec(left: 0.4, width: 0.6 + 1e-12).padded, isFalse);
      expect(const CropSpec(left: -0.01, width: 1.02).padded, isTrue);
      expect(const CropSpec(height: 1.5).padded, isTrue);
      const c = CropSpec(quarterTurns: 3, left: -0.2, top: 0.1, width: 1.4, height: 0.9);
      final back = CropSpec.fromJson(c.toJson());
      expect((back.quarterTurns, back.left, back.top, back.width, back.height, back.padded), (3, -0.2, 0.1, 1.4, 0.9, true));
    });

    test('Boşluk işlenmeden kalır ya da seçilen renkle dolar; saklanan kopyada korunur', () {
      // 3:2 fotoğraf kare çerçevede: 24 satırın 4'ü üstte, 4'ü altta boş.
      final img = applyCrop(buildDemoParrot(width: 300, height: 200), const CropSpec(top: -0.25, height: 1.5));
      final stored = decodeNormalized(encodeNormalized(img));
      expect((stored.width, stored.height), (300, 300));
      expect(stored.hasTransparency, isTrue);
      PatternResult run(TransparentMode mode, int bg) => generatePatterns(
        PatternRequest(image: stored, cols: 24, rows: 24, maxColors: 10, catalog: demoCatalog.threads, transparentMode: mode, backgroundRgb: bg),
      ).values.first;
      bool margin(int i) => i ~/ 24 < 4 || i ~/ 24 >= 20;
      final open = run(TransparentMode.empty, 0xFFFFFF);
      for (var i = 0; i < open.grid.length; i++) {
        expect(open.grid.cells[i] == kEmptyCell, margin(i), reason: 'hücre $i');
      }
      expect(open.stats.stitches, 24 * 16);
      final filled = run(TransparentMode.fill, 0x1B1B1B);
      expect(filled.stats.stitches, 24 * 24);
      final edge = {
        for (var i = 0; i < filled.grid.length; i++)
          if (margin(i)) filled.grid.cells[i],
      };
      expect(edge.length, 1, reason: 'dolgu tek renk');
      final rgb = filled.palette[edge.single].rgb;
      expect(((rgb >> 16) & 0xFF) + ((rgb >> 8) & 0xFF) + (rgb & 0xFF), lessThan(200), reason: 'koyu dolgu');
    });

    testWidgets('Boşluk ekle: çerçeve oranı değişir, fotoğraf bütün kalır; proje yeniden açılınca kadraj geri gelir', (tester) async {
      _screen(tester, const Size(1080, 9000), 2.5);
      final app = (await tester.runAsync(_app))!;
      final photo = encodePngRgba(buildDemoParrot(width: 300, height: 200));
      final p = (await tester.runAsync(() async {
        final img = (await app.engine.decodeWorking(photo)).image;
        final norm = await app.engine.normalize(img, const CropSpec());
        final r =
            (await app.engine.generate(PatternRequest(image: norm.image, cols: 30, rows: 20, maxColors: 6, catalog: demoCatalog.threads)).result).values.single;
        return app.createProject(
          name: 'Pad',
          kind: ProjectKind.photo,
          grid: r.grid,
          palette: r.palette,
          settings: const GenerationSettings(cols: 30, rows: 20, maxColors: 6, crop: CropSpec()),
          sourceRgb8: r.sourceRgb8,
          normalizedSource: norm.encoded,
          fullSource: photo,
        );
      }))!;
      Future<void> openCrop() async {
        await _until(tester, () => find.byType(PopupMenuButton<String>).evaluate().isNotEmpty);
        await tester.tap(find.byType(PopupMenuButton<String>));
        await _until(tester, () => find.text('Change crop').evaluate().isNotEmpty);
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(find.text('Change crop'));
        await _until(tester, () => find.text('1:1').evaluate().isNotEmpty, reason: 'kırpma ekranı açılmalı');
        await tester.pump(const Duration(milliseconds: 400));
      }

      Future<CropSpec> next() async {
        await tester.tap(find.widgetWithText(FilledButton, 'Next'));
        await _until(tester, () => find.byType(SetupScreen).evaluate().isNotEmpty);
        return tester.widget<SetupScreen>(find.byType(SetupScreen)).crop!;
      }

      bool selected(String label) => tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;

      await tester.pumpWidget(
        KanavellaApp(
          controller: app,
          home: ProjectScreen(projectId: p.id),
        ),
      );
      await openCrop();
      expect(selected('Crop'), isTrue);
      expect(find.text('Added space'), findsNothing, reason: 'opak fotoğrafta renk seçimi yalnız boşlukla görünür');
      await _tap(tester, find.text('1:1'));
      await _tap(tester, find.text('Add space'));
      expect(find.text('Added space'), findsOneWidget);
      final crop = await next();
      _expectCrop(crop, left: 0, width: 1, reason: 'yanlardan hiçbir şey kesilmez');
      _expectCrop(crop, top: -0.25, height: 1.5);
      final use = find.widgetWithText(FilledButton, 'Use this option');
      await _until(tester, () => use.evaluate().isNotEmpty && tester.widget<FilledButton>(use).onPressed != null, reason: 'desen üretilmeli');
      await tester.tap(use);
      await _until(tester, () => find.byType(SetupScreen).evaluate().isEmpty && find.byType(CropScreen).evaluate().isEmpty);
      final rev = (await tester.runAsync(() async => (await app.repo.getRevision((await app.repo.listProjects()).single.activeRevisionId))!))!;
      expect((rev.grid.width, rev.grid.height), (30, 30));
      expect(rev.grid.cells.take(30 * 4).every((c) => c == kEmptyCell), isTrue, reason: 'üst boşluk işlenmez');
      expect(rev.grid.cells.skip(30 * 5).take(30 * 20).every((c) => c != kEmptyCell), isTrue);
      expect(rev.settings.crop!.padded, isTrue);

      // Kırpma yeniden açılınca boşluk seçili ve kadraj aynı.
      await openCrop();
      expect(selected('1:1') && selected('Add space'), isTrue);
      final again = await next();
      _expectCrop(again, left: 0, top: -0.25, width: 1, height: 1.5, tolerance: 1e-3);
      expect(tester.takeException(), isNull);
      await _close(tester);
    });

    testWidgets('Fotoğraf çerçevede küçültülüp taşınır ama dışına çıkmaz; kırpmaya dönünce boşluk kalmaz', (tester) async {
      _screen(tester, const Size(1080, 2400), 2.5);
      final app = (await tester.runAsync(_app))!;
      await tester.pumpWidget(
        KanavellaApp(
          controller: app,
          home: CropScreen(bytes: encodePngRgba(buildDemoParrot(width: 300, height: 200)), fileName: 'p.png'),
        ),
      );
      await _until(tester, () => find.text('1:1').evaluate().isNotEmpty);
      await _tap(tester, find.text('Add space'));
      final area = find.byWidgetPredicate((w) => w is CustomPaint && w.painter.runtimeType.toString() == '_CropPainter');
      final center = tester.getCenter(area);
      Future<void> pinch(double from, double to) async {
        final a = await tester.startGesture(center - Offset(from, 0)), b = await tester.startGesture(center + Offset(from, 0));
        for (var i = 1; i <= 8; i++) {
          final d = from + (to - from) * i / 8;
          await a.moveTo(center - Offset(d, 0));
          await b.moveTo(center + Offset(d, 0));
        }
        await a.up();
        await b.up();
        await tester.pump();
      }

      Future<CropSpec> next() async {
        await tester.tap(find.widgetWithText(FilledButton, 'Next'));
        await _until(tester, () => find.byType(SetupScreen).evaluate().isNotEmpty);
        final c = tester.widget<SetupScreen>(find.byType(SetupScreen)).crop!;
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(find.byType(BackButton));
        await _until(tester, () => find.byType(SetupScreen).evaluate().isEmpty);
        return c;
      }

      // Özgün oranda da seçim görünür bir sonuç verir: her yanda eşit pay.
      var c = await next();
      _expectCrop(c, left: -0.5 / 9, top: -0.5 / 9, width: 10 / 9, height: 10 / 9);
      // Sınırın çok altına sıkıştır: yarı boyda durur.
      await pinch(150, 10);
      c = await next();
      _expectCrop(c, width: 2, height: 2);
      // Sola yukarı sürükle: fotoğraf çerçevenin köşesine dayanır.
      await tester.dragFrom(center, const Offset(-600, -900));
      await tester.pump();
      c = await next();
      _expectCrop(c, left: 0, top: 0);
      await tester.dragFrom(center, const Offset(600, 900));
      await tester.pump();
      c = await next();
      _expectCrop(c, left: -1, top: -1);
      await _tap(tester, find.widgetWithText(ChoiceChip, 'Crop'));
      c = await next();
      expect(c.padded, isFalse);
      _expectCrop(c, left: 0, top: 0, width: 1, height: 1);
      expect(tester.takeException(), isNull);
      await _close(tester);
    });
  });

  group('K31 bu ölçüyü aşma', () {
    test('Oran korunur, iki sınır da aşılmaz ve bundan geniş desen sığmaz', () {
      for (final aspect in [0.2, 0.5, 2 / 3, 0.75, 1.0, 1.25, 1.5, 16 / 9, 5.0]) {
        for (final (cols, rows) in [(1, 1), (71, 99), (99, 71), (85, 200), (200, 85), (300, 12), (12, 300)]) {
          final w = FabricCalc.widthWithin(maxCols: cols, maxRows: rows, aspect: aspect);
          expect(w, inInclusiveRange(1, cols));
          if (w > 1) expect(otherAxis(w, aspect), lessThanOrEqualTo(rows), reason: '$aspect $cols×$rows');
          if (w < cols) expect(otherAxis(w + 1, aspect), greaterThan(rows), reason: '$aspect $cols×$rows daha geniş olabilirdi');
        }
      }
    });

    testWidgets('Kurulumda yükseklik sınırı deseni küçültür, silinince yalnız genişlik sınırlanır', (tester) async {
      _screen(tester, const Size(1080, 9000), 2.5);
      final app = (await tester.runAsync(_app))!;
      // 2:3 dikey fotoğraf, 13 × 18 cm çerçeve: 13 cm genişlik 19,5 cm yükseklik isterdi.
      final img = buildDemoParrot(width: 200, height: 300);
      await tester.pumpWidget(
        KanavellaApp(
          controller: app,
          home: SetupScreen(
            source: img,
            encodedSource: Uint8List(0),
            crop: null,
            transparentMode: TransparentMode.empty,
            backgroundRgb: 0xFFFFFF,
            suggestedName: 'x',
          ),
        ),
      );
      await tester.pump();
      await _tap(tester, find.text('Finished width'));
      expect(find.text('Maximum height (cm)'), findsNothing);
      await tester.enterText(find.widgetWithText(TextField, 'Width (cm)'), '13');
      await _tap(tester, find.text('Do not exceed this size'));
      // 13 / 2,54 × 14 = 71,6 → 71 ilmek; yükseklik 107 ilmek = 19,4 cm.
      expect(find.textContaining('71 × 107'), findsWidgets);
      await tester.enterText(find.widgetWithText(TextField, 'Maximum height (cm)'), '18');
      await tester.pump();
      // 18 / 2,54 × 14 = 99,2 → en çok 99 satır; 66 × 99 oranı korur.
      expect(find.textContaining('66 × 99'), findsWidgets);
      expect(FabricCalc.finishedCm(99, 14), lessThanOrEqualTo(18));
      // İlmek kipinde büyütülüp dönülünce duran sınır yeniden uygulanır.
      await _tap(tester, find.text('Stitches'));
      tester.widget<Slider>(find.byType(Slider).first).onChanged!(200);
      await tester.pump();
      expect(find.text('200 × 300'), findsOneWidget);
      await _tap(tester, find.text('Finished width'));
      expect(find.textContaining('66 × 99'), findsWidgets);
      // En küçük desen (10 ilmek genişlik) bile sığmıyorsa sınır sessizce aşılmaz.
      const tooSmall = 'The pattern does not fit this size: it needs a width of at least 10 stitches.';
      expect(find.text(tooSmall), findsNothing);
      await tester.enterText(find.widgetWithText(TextField, 'Maximum height (cm)'), '2');
      await tester.pump();
      expect(find.text(tooSmall), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, 'Width (cm)'), '13');
      await tester.enterText(find.widgetWithText(TextField, 'Maximum height (cm)'), '');
      await tester.pump();
      expect(find.text(tooSmall), findsNothing);
      expect(find.textContaining('71 × 107'), findsWidgets);
      expect(tester.takeException(), isNull);
      await _until(tester, () => find.byType(LinearProgressIndicator).evaluate().isEmpty);
      await _close(tester);
    });
  });

  testWidgets('K16: boşluk ekleme ve yükseklik sınırı küçük ekranda, 2× yazıyla (de) sığar', (tester) async {
    _screen(tester, const Size(640, 1136), 2, text: 2);
    final app = (await tester.runAsync(() => _app('de')))!;
    await tester.pumpWidget(
      KanavellaApp(
        controller: app,
        home: CropScreen(bytes: encodePngRgba(_photo(120, 90)), fileName: 'Papagei.png'),
      ),
    );
    await _until(tester, () => find.text('1:1').evaluate().isNotEmpty);
    await _tap(tester, find.text('Rand ergänzen'));
    expect(find.text('Ergänzter Rand'), findsOneWidget);
    await _tap(tester, find.text('Mit Farbe füllen'));
    await _tap(tester, find.text('Leer lassen'));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(FilledButton));
    await _until(tester, () => find.byType(SetupScreen).evaluate().isNotEmpty);
    await tester.pump(const Duration(milliseconds: 600)); // geçiş animasyonu bitsin
    await _until(tester, () => find.byType(LinearProgressIndicator).evaluate().isEmpty);
    final list = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Fertige Breite'), 300, scrollable: list, maxScrolls: 200);
    await _tap(tester, find.text('Fertige Breite'));
    await tester.scrollUntilVisible(find.text('Diese Größe nicht überschreiten'), 200, scrollable: list);
    await _tap(tester, find.text('Diese Größe nicht überschreiten'));
    await tester.scrollUntilVisible(find.text('Maximale Höhe (cm)'), 200, scrollable: list);
    expect(find.text('Leer lassen, um nur die Breite zu begrenzen.'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _until(tester, () => find.byType(LinearProgressIndicator).evaluate().isEmpty);
    await _close(tester);
  });
}
