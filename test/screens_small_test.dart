import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/pattern_engine/demo_images.dart';
import 'package:kanavella/pattern_engine/image_input.dart';
import 'package:kanavella/pattern_engine/sampler.dart';
import 'package:kanavella/presentation/screens/crop_screen.dart';
import 'package:kanavella/presentation/screens/home_screen.dart';
import 'package:kanavella/presentation/screens/inventory_screen.dart';
import 'package:kanavella/presentation/screens/privacy_screen.dart';
import 'package:kanavella/presentation/screens/project_screen.dart';
import 'package:kanavella/presentation/screens/settings_screen.dart';
import 'package:kanavella/presentation/screens/setup_screen.dart';
import 'package:kanavella/presentation/screens/text_pattern_screen.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

var _n = 0;

/// K16: 320 × 568 ekran, 2× yazı, Almanca (uzun sözcükler) — taşma olmamalı.
void main() {
  final screens = <String, Widget Function()>{
    'settings': () => const SettingsScreen(),
    'inventory': () => const InventoryScreen(),
    'text': () => const TextPatternScreen(),
    'setup': () {
      final img = buildDemoParrot(width: 120, height: 80);
      return SetupScreen(
        source: img,
        encodedSource: encodePngRgba(img),
        crop: null,
        transparentMode: TransparentMode.empty,
        backgroundRgb: 0xFFFFFF,
        suggestedName: 'Papagei',
      );
    },
  };
  for (final e in screens.entries) {
    testWidgets('K16 ${e.key}: küçük ekran + 2× yazı (de)', (tester) async {
      tester.view.physicalSize = const Size(640, 1136);
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = (await tester.runAsync(() async {
        final db = await databaseFactoryMemory.openDatabase('small-${_n++}');
        final a = AppController(
          repo: Repository(db),
          engine: EngineRunner(),
          purchases: FakePurchaseGateway(delay: Duration.zero),
        );
        await a.init();
        await a.setLocale(const Locale('de'));
        return a;
      }))!;
      await tester.pumpWidget(KanavellaApp(controller: app, home: e.value()));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('K16 ana ekran, gizlilik ve beş proje sekmesi: küçük ekran + 2× yazı (de)', (tester) async {
    tester.view.physicalSize = const Size(640, 1136);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final (app, id) = (await tester.runAsync(() async {
      final a = AppController(
        repo: Repository(await databaseFactoryMemory.openDatabase('small-${_n++}')),
        engine: EngineRunner(),
        purchases: FakePurchaseGateway(delay: Duration.zero),
      );
      await a.init();
      await a.setLocale(const Locale('de'));
      final p = await a.createSample(pro: false, name: 'Papagei 60 × 40');
      return (a, p.id);
    }))!;
    Future<void> show(String name, Widget w) async {
      await tester.pumpWidget(KanavellaApp(controller: app, home: w));
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull, reason: name);
      // Yükleniyor ekranında kalmadı: proje gerçekten çizildi.
      if (name.startsWith('project')) expect(find.byType(NavigationBar), findsOneWidget, reason: name);
    }

    await show('home', const HomeScreen());
    await show('privacy', const PrivacyScreen());
    for (final t in ProjectTab.values) {
      await show('project ${t.name}', ProjectScreen(projectId: id, initialTab: t));
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('K16 crop: küçük ekran + 2× yazı (de), saydamlık ve odak bölgesi seçenekleri açık', (tester) async {
    tester.view.physicalSize = const Size(640, 1136);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = (await tester.runAsync(() async {
      final db = await databaseFactoryMemory.openDatabase('small-${_n++}');
      final a = AppController(
        repo: Repository(db),
        engine: EngineRunner(),
        purchases: FakePurchaseGateway(delay: Duration.zero),
      );
      await a.init();
      await a.setLocale(const Locale('de'));
      return a;
    }))!;
    // Saydam kenarlı test görseli: saydam alan seçenekleri de görünür.
    final png = encodePngRgba(buildTestPattern(cols: 120, rows: 90, border: 6));
    await tester.pumpWidget(
      KanavellaApp(
        controller: app,
        home: CropScreen(bytes: png, fileName: 'Papagei.png'),
      ),
    );
    // Çözme ayrı isolate'te ve motor tarafında: gerçek zamanla bekle.
    for (var i = 0; i < 200 && find.byType(CircularProgressIndicator).evaluate().isNotEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    expect(find.byType(CircularProgressIndicator), findsNothing, reason: 'görsel yüklenmeli');
    expect(tester.takeException(), isNull);
    expect(find.text('Transparente Bereiche'), findsOneWidget);

    final focusChip = find.textContaining('Fokusbereich');
    await tester.ensureVisible(focusChip);
    await tester.tap(focusChip);
    await tester.pump();
    expect(find.text('Rahmen verschieben'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Ana eylem her zaman ekranda.
    final next = tester.getRect(find.byType(FilledButton));
    expect(next.bottom, lessThanOrEqualTo(568));
    expect(next.top, greaterThanOrEqualTo(0));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  test('Fotoğraf seçicinin anlamsız dosya adları proje adı olmaz', () {
    expect(projectNameFromFile('1000000018', 'My pattern'), 'My pattern');
    expect(projectNameFromFile('/data/user/0/cache/image_picker_123.jpg', 'X'), 'X');
    expect(projectNameFromFile('scaled_1000.jpg', 'X'), 'X');
    expect(projectNameFromFile('3f2b8c1e-9a4d-4c2b-8f11-0a1b2c3d4e5f.jpeg', 'X'), 'X');
    expect(projectNameFromFile('C:\\Fotos\\Oma 80.jpg', 'X'), 'Oma 80');
    expect(projectNameFromFile('Papağan.png', 'X'), 'Papağan');
    expect(projectNameFromFile('', 'X'), 'X');
  });

  // Öykünücüde 1080 × 2400 ekranda 1600 × 1200 fotoğrafla kırpma çerçevesi
  // görsele tam eşitken `double.clamp` sınır hatası fırlatıyordu (fotoğraf görünmüyordu).
  testWidgets('Kırpma ekranı farklı ekran boyutu, oran ve döndürmede hatasız çizer', (tester) async {
    final app = (await tester.runAsync(() async {
      final db = await databaseFactoryMemory.openDatabase('small-${_n++}');
      final a = AppController(
        repo: Repository(db),
        engine: EngineRunner(),
        purchases: FakePurchaseGateway(delay: Duration.zero),
      );
      await a.init();
      return a;
    }))!;
    addTearDown(tester.view.reset);
    final photos = [encodePngRgba(buildTestPattern(cols: 160, rows: 120)), encodePngRgba(buildTestPattern(cols: 120, rows: 160))];
    const screens = [Size(1080, 2400), Size(1080, 2340), Size(1440, 3120), Size(720, 1600), Size(2560, 1600), Size(1600, 2560)];
    const ratios = [2.625, 2.75, 3.5, 2.0, 2.0, 2.0];
    for (var s = 0; s < screens.length; s++) {
      for (final png in photos) {
        tester.view.physicalSize = screens[s];
        tester.view.devicePixelRatio = ratios[s];
        await tester.pumpWidget(
          KanavellaApp(
            controller: app,
            home: CropScreen(key: UniqueKey(), bytes: png, fileName: 'p.png'),
          ),
        );
        for (var i = 0; i < 200 && find.byType(CircularProgressIndicator).evaluate().isNotEmpty; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
          await tester.pump();
        }
        expect(tester.takeException(), isNull, reason: 'ekran ${screens[s]}');
        // Tüm oran seçenekleri ve bir döndürme.
        for (final label in ['1:1', '3:2', '2:3', '4:3', '3:4', 'Original']) {
          final chip = find.text(label);
          if (chip.evaluate().isEmpty) continue;
          await tester.ensureVisible(chip);
          await tester.tap(chip);
          await tester.pump();
          expect(tester.takeException(), isNull, reason: 'ekran ${screens[s]}, oran $label');
        }
        await tester.tap(find.byIcon(Icons.rotate_right));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'ekran ${screens[s]}, döndürme');
      }
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
