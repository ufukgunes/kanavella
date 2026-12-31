import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/entitlement.dart';
import 'package:kanavella/domain/fabric.dart';
import 'package:kanavella/domain/frame_size.dart';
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

/// K32: çerçeve ölçüsünü yazınca kadrajın oranı ve desenin boyutu ona göre kurulur.
var _n = 0;

Future<AppController> _app({String locale = 'en', LengthUnit unit = LengthUnit.cm}) async {
  final app = AppController(
    repo: Repository(await databaseFactoryMemory.openDatabase('frame-${_n++}')),
    engine: EngineRunner(),
    purchases: FakePurchaseGateway(delay: Duration.zero),
  );
  await app.init();
  await app.setLocale(Locale(locale));
  await app.setUnit(unit);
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
  await tester.pump(const Duration(milliseconds: 400));
}

/// Ekran geçişi biter ve alttaki ekran aramalardan düşer.
Future<void> _route(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

bool _selected(WidgetTester t, String label) => t.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;
String _text(WidgetTester t, String label) => t.widget<TextField>(find.widgetWithText(TextField, label)).controller!.text;
bool _canApply(WidgetTester t, [String label = 'Apply']) => t.widget<FilledButton>(find.widgetWithText(FilledButton, label)).onPressed != null;

void main() {
  test('K32 ölçü: sınırlar, bozuk kayıt ve ayarlarla saklama', () {
    expect(const FrameSize(13, 18).valid, isTrue);
    expect(const FrameSize(1, 10).valid, isTrue);
    expect(const FrameSize(1, 10.1).valid, isFalse, reason: 'en çok 10 kat');
    expect(const FrameSize(0.9, 5).valid, isFalse);
    expect(const FrameSize(250, 250).valid, isTrue);
    expect(const FrameSize(251, 200).valid, isFalse);
    // İnçten çevrilen sınır değeri yuvarlama yüzünden dışarıda kalmaz.
    expect(const FrameSize(10 * kCmPerInch, 1 * kCmPerInch).valid, isTrue);

    const s = GenerationSettings(cols: 71, rows: 98, crop: CropSpec(), frame: FrameSize(13, 18));
    expect(GenerationSettings.fromJson(s.toJson()).frame, const FrameSize(13, 18));
    expect(s.copyWith(cols: 60).frame, const FrameSize(13, 18));
    // Eski proje ve yedeklerde alan yoktur.
    final old = const GenerationSettings(cols: 5, rows: 5).toJson();
    expect(old.containsKey('frame'), isFalse);
    expect(GenerationSettings.fromJson(old).frame, isNull);
    for (final bad in <Object?>[
      'x',
      <String, Object?>{},
      {'w': 'a', 'h': 3},
      {'w': 0, 'h': 0},
      {'w': -13, 'h': -18},
      {'w': 13, 'h': 1e9},
      {'w': double.nan, 'h': 18},
    ]) {
      expect(FrameSize.fromJson(bad), isNull, reason: '$bad');
    }
  });

  testWidgets('K32: çerçeve seçilir, desen ona sığar; projede saklanır ve kırpma aynı ölçüyle açılır', (tester) async {
    _screen(tester, const Size(1080, 9000), 2.5);
    final app = (await tester.runAsync(_app))!;
    app.entitlement = const Entitlement(owned: true); // 77 ilmek ücretsiz sınırın üstünde
    final photo = encodePngRgba(buildDemoParrot(width: 300, height: 200));
    final p = (await tester.runAsync(() async {
      final norm = await app.engine.normalize((await app.engine.decodeWorking(photo)).image, const CropSpec());
      final r =
          (await app.engine.generate(PatternRequest(image: norm.image, cols: 30, rows: 20, maxColors: 6, catalog: demoCatalog.threads)).result).values.single;
      return app.createProject(
        name: 'Frame',
        kind: ProjectKind.photo,
        grid: r.grid,
        palette: r.palette,
        settings: const GenerationSettings(cols: 30, rows: 20, maxColors: 6, count: 11, crop: CropSpec()),
        sourceRgb8: r.sourceRgb8,
        normalizedSource: norm.encoded,
        fullSource: photo,
      );
    }))!;
    Future<void> menu(String item) async {
      await _until(tester, () => find.byType(PopupMenuButton<String>).evaluate().isNotEmpty);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byType(PopupMenuButton<String>));
      await _until(tester, () => find.text(item).evaluate().isNotEmpty);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text(item));
    }

    Future<void> openCrop() async {
      await menu('Change crop');
      await _until(tester, () => find.text('1:1').evaluate().isNotEmpty, reason: 'kırpma ekranı açılmalı');
      await _route(tester);
    }

    Future<SetupScreen> next() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Next'));
      await _until(tester, () => find.byType(SetupScreen).evaluate().isNotEmpty);
      await _route(tester);
      return tester.widget<SetupScreen>(find.byType(SetupScreen));
    }

    Future<void> use() async {
      final b = find.widgetWithText(FilledButton, 'Use this option');
      await _until(tester, () => b.evaluate().isNotEmpty && tester.widget<FilledButton>(b).onPressed != null, reason: 'desen üretilmeli');
      await tester.tap(b);
      await _until(tester, () => find.byType(SetupScreen).evaluate().isEmpty && find.byType(CropScreen).evaluate().isEmpty);
    }

    Future<PatternRevision> revision() async =>
        (await tester.runAsync(() async => (await app.repo.getRevision((await app.repo.listProjects()).single.activeRevisionId))!))!;

    await tester.pumpWidget(
      KanavellaApp(
        controller: app,
        home: ProjectScreen(projectId: p.id),
      ),
    );
    await openCrop();
    await _tap(tester, find.text('Frame size'));
    // Yatay fotoğrafta hazır ölçüler de yatay önerilir.
    expect(find.text('13 × 18'), findsNothing);
    expect(_canApply(tester), isFalse, reason: 'boş ölçü uygulanmaz');
    await _tap(tester, find.text('18 × 13'));
    expect((_text(tester, 'Width (cm)'), _text(tester, 'Height (cm)')), ('18', '13'));
    await _tap(tester, find.text('Apply'));
    expect(_selected(tester, '18 × 13 cm'), isTrue);
    expect(_selected(tester, 'Original'), isFalse);

    var setup = await next();
    expect(setup.source.width / setup.source.height, closeTo(18 / 13, 0.01));
    // 11 count: 18 cm = 77,9 → 77 ilmek, 13 cm = 56,3 → en çok 56; 77 × 56 = 17,78 × 12,93 cm.
    expect((_text(tester, 'Width (cm)'), _text(tester, 'Maximum height (cm)')), ('18', '13'));
    expect(find.textContaining('77 × 56'), findsWidgets);
    // Kumaş değişince desen yine çerçeveye sığar.
    await _tap(tester, find.text('14 ct'));
    expect(find.textContaining('99 × 71'), findsWidgets);
    await _tap(tester, find.text('11 ct'));
    await tester.pump(const Duration(milliseconds: 400));
    await use();
    var rev = await revision();
    expect((rev.grid.width, rev.grid.height, rev.settings.frame), (77, 56, const FrameSize(18, 13)));
    expect(rev.settings.fabric().patternWidthCm, lessThanOrEqualTo(18));
    expect(rev.settings.fabric().patternHeightCm, lessThanOrEqualTo(13));

    // Boyut ekranı aynı ölçüyle açılır; elle değiştirilen boyut sonraki açılışta korunur.
    await menu('Change size or colors');
    await _until(tester, () => find.byType(SetupScreen).evaluate().isNotEmpty);
    await _route(tester);
    expect((_text(tester, 'Width (cm)'), _text(tester, 'Maximum height (cm)')), ('18', '13'));
    await _tap(tester, find.text('Stitches'));
    tester.widget<Slider>(find.byType(Slider).first).onChanged!(40);
    tester.widget<Slider>(find.byType(Slider).first).onChangeEnd!(40);
    await tester.pump(const Duration(milliseconds: 500));
    await use();
    rev = await revision();
    expect((rev.grid.width, rev.settings.frame), (40, const FrameSize(18, 13)));
    await menu('Change size or colors');
    await _until(tester, () => find.byType(SetupScreen).evaluate().isNotEmpty);
    await _route(tester);
    expect(find.text('40 × ${rev.grid.height}'), findsOneWidget, reason: 'kullanıcının boyutu açılışta değişmez');
    expect(find.text('Maximum height (cm)'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await _until(tester, () => find.byType(SetupScreen).evaluate().isEmpty);

    // Kırpma aynı ölçü ve kadrajla açılır; başka oran seçilince ölçü projeden kalkar.
    await openCrop();
    expect(_selected(tester, '18 × 13 cm'), isTrue);
    setup = await next();
    final before = rev.settings.crop!, again = setup.crop!;
    expect(again.left, closeTo(before.left, 1e-3));
    expect(again.width, closeTo(before.width, 1e-3));
    expect(setup.frame, const FrameSize(18, 13));
    await tester.tap(find.byType(BackButton));
    await _until(tester, () => find.byType(SetupScreen).evaluate().isEmpty);
    await tester.pump(const Duration(milliseconds: 400));
    await _tap(tester, find.text('1:1'));
    setup = await next();
    expect(setup.frame, isNull);
    expect(find.text('Maximum height (cm)'), findsNothing);
    expect(tester.takeException(), isNull);
    await _close(tester);
  });

  testWidgets('K32 pencere: yanlış değer söylenir, virgül okunur, kenarlar yer değiştirir', (tester) async {
    _screen(tester, const Size(1080, 2400), 2.5);
    final app = (await tester.runAsync(() => _app(locale: 'tr')))!;
    await tester.pumpWidget(
      KanavellaApp(
        controller: app,
        home: CropScreen(bytes: encodePngRgba(buildDemoParrot(width: 200, height: 300)), fileName: 'p.png'),
      ),
    );
    await _until(tester, () => find.text('1:1').evaluate().isNotEmpty);
    await _tap(tester, find.text('Çerçeve ölçüsü'));
    final w = find.widgetWithText(TextField, 'Genişlik (cm)'), h = find.widgetWithText(TextField, 'Yükseklik (cm)');
    await _tap(tester, find.text('21 × 29,7 (A4)'));
    expect((_text(tester, 'Genişlik (cm)'), _text(tester, 'Yükseklik (cm)')), ('21', '29,7'), reason: 'yerel ondalık işareti');
    expect(_canApply(tester, 'Uygula'), isTrue);
    await tester.enterText(w, '0,5');
    await tester.pump();
    expect(find.text('1–250 cm arasında bir değer yaz.'), findsOneWidget);
    expect(_canApply(tester, 'Uygula'), isFalse);
    // Yükseklik sınırı genişliğe göre değişir: en çok 10 kat.
    await tester.enterText(w, '4');
    await tester.enterText(h, '45');
    await tester.pump();
    expect(find.text('1–40 cm arasında bir değer yaz.'), findsOneWidget);
    await tester.enterText(h, 'abc');
    await tester.pump();
    expect(find.text('1–40 cm arasında bir değer yaz.'), findsOneWidget);
    expect(_canApply(tester, 'Uygula'), isFalse);
    await tester.enterText(h, '');
    await tester.pump();
    expect(find.textContaining('arasında bir değer yaz'), findsNothing, reason: 'boş kutu henüz hata değil');
    await tester.enterText(w, '12.5');
    await tester.enterText(h, '17,5');
    await tester.pump();
    await _tap(tester, find.text('Yatay/dikey çevir'));
    expect((_text(tester, 'Genişlik (cm)'), _text(tester, 'Yükseklik (cm)')), ('17,5', '12.5'));
    // Klavyenin "bitti" tuşu da uygular.
    await tester.showKeyboard(h);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump(const Duration(milliseconds: 400));
    expect(_selected(tester, '17,5 × 12,5 cm'), isTrue);
    // Yeniden açınca ölçü durur; vazgeçince seçim değişmez.
    await _tap(tester, find.text('17,5 × 12,5 cm'));
    expect(_text(tester, 'Genişlik (cm)'), '17,5');
    await tester.enterText(w, '20');
    await _tap(tester, find.text('Vazgeç'));
    expect(_selected(tester, '17,5 × 12,5 cm'), isTrue);
    expect(tester.takeException(), isNull);
    await _close(tester);
  });

  testWidgets('K32 inç: hazır ölçüler ve kurulum inç olarak dolar', (tester) async {
    _screen(tester, const Size(1080, 9000), 2.5);
    final app = (await tester.runAsync(() => _app(unit: LengthUnit.inch)))!;
    await tester.pumpWidget(
      KanavellaApp(
        controller: app,
        home: CropScreen(bytes: encodePngRgba(buildDemoParrot(width: 200, height: 300)), fileName: 'p.png'),
      ),
    );
    await _until(tester, () => find.text('1:1').evaluate().isNotEmpty);
    await _tap(tester, find.text('Frame size'));
    expect(find.text('13 × 18'), findsNothing);
    await _tap(tester, find.text('5 × 7'));
    await _tap(tester, find.text('Apply'));
    expect(_selected(tester, '5 × 7 in'), isTrue);
    await tester.tap(find.widgetWithText(FilledButton, 'Next'));
    await _until(tester, () => find.byType(SetupScreen).evaluate().isNotEmpty);
    await tester.pump(const Duration(milliseconds: 400));
    expect((_text(tester, 'Width (in)'), _text(tester, 'Maximum height (in)')), ('5', '7'));
    // 14 count: 5 inç = 70, 7 inç = 98 ilmek; çerçeve tam dolar.
    expect(find.textContaining('70 × 98'), findsWidgets);
    expect(tester.takeException(), isNull);
    await _until(tester, () => find.byType(LinearProgressIndicator).evaluate().isEmpty);
    await _close(tester);
  });

  testWidgets('K31, K32: fotoğrafla aynı orandaki çerçevede de "boşluk ekle" görünür bir pay bırakır', (tester) async {
    _screen(tester, const Size(1080, 2400), 2.5);
    final app = (await tester.runAsync(_app))!;
    await tester.pumpWidget(
      KanavellaApp(
        controller: app,
        home: CropScreen(bytes: encodePngRgba(buildDemoParrot(width: 300, height: 200)), fileName: 'p.png'),
      ),
    );
    await _until(tester, () => find.text('1:1').evaluate().isNotEmpty);
    Future<CropSpec> next() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Next'));
      await _until(tester, () => find.byType(SetupScreen).evaluate().isNotEmpty);
      final c = tester.widget<SetupScreen>(find.byType(SetupScreen)).crop!;
      await _route(tester);
      await tester.tap(find.byType(BackButton));
      await _until(tester, () => find.byType(SetupScreen).evaluate().isEmpty);
      await _route(tester);
      return c;
    }

    void expectGap(CropSpec c, String reason) {
      expect(c.padded, isTrue, reason: reason);
      expect(c.width, closeTo(10 / 9, 1e-6), reason: reason);
      expect(c.height, closeTo(10 / 9, 1e-6), reason: reason);
      expect(c.left, closeTo(-0.5 / 9, 1e-6), reason: reason);
    }

    await _tap(tester, find.text('Add space'));
    // Fotoğraf 3:2; hem listedeki oran hem yazılan çerçeve onunla aynı.
    await _tap(tester, find.text('3:2'));
    expectGap(await next(), 'listedeki 3:2');
    await _tap(tester, find.text('Frame size'));
    await _tap(tester, find.text('15 × 10'));
    await _tap(tester, find.text('Apply'));
    expectGap(await next(), '15 × 10 cm çerçeve');
    expect(tester.takeException(), isNull);
    await _close(tester);
  });

  testWidgets('K16: ölçü penceresi küçük ekranda, 2× yazıyla (de) ve klavye açıkken sığar', (tester) async {
    _screen(tester, const Size(640, 1136), 2, text: 2);
    final app = (await tester.runAsync(() => _app(locale: 'de')))!;
    await tester.pumpWidget(
      KanavellaApp(
        controller: app,
        home: CropScreen(bytes: encodePngRgba(buildDemoParrot(width: 120, height: 90)), fileName: 'Papagei.png'),
      ),
    );
    await _until(tester, () => find.text('1:1').evaluate().isNotEmpty);
    await _tap(tester, find.text('Rahmengröße'));
    expect(tester.takeException(), isNull);
    final w = find.widgetWithText(TextField, 'Breite (cm)'), h = find.widgetWithText(TextField, 'Höhe (cm)');
    await tester.ensureVisible(w);
    tester.view.viewInsets = const FakeViewPadding(bottom: 480); // ekran klavyesi: 240 dp
    await tester.enterText(w, '0');
    await tester.enterText(h, '999');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Gib einen Wert von 1 bis 250 cm ein.'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
    await tester.enterText(w, '18');
    await tester.enterText(h, '13');
    await tester.pump();
    tester.view.resetViewInsets();
    await tester.pump(const Duration(milliseconds: 400));
    await _tap(tester, find.text('Übernehmen'));
    expect(_selected(tester, '18 × 13 cm'), isTrue);
    expect(tester.takeException(), isNull);
    await _close(tester);
  });
}
