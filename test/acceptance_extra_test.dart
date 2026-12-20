import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/inventory.dart';
import 'package:kanavella/domain/thread_estimate.dart';
import 'package:kanavella/pattern_engine/demo_images.dart';
import 'package:kanavella/pattern_engine/engine.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

void main() {
  test('K06 yalnız iki envanter kodu; miktarı belirsiz kod "yeterli" gösterilmez', () {
    final k001 = demoCatalog.threads.firstWhere((t) => t.code == 'K001');
    final k003 = demoCatalog.threads.firstWhere((t) => t.code == 'K003');
    final res = generatePatterns(
      PatternRequest(
        image: buildDemoParrot(width: 300, height: 200),
        cols: 60,
        rows: 40,
        maxColors: 12,
        catalog: demoCatalog.threads,
        modes: const [PaletteMode.owned],
        ownedKeys: {k001.key, k003.key},
      ),
    );
    final r = res[PaletteMode.owned]!;
    expect(r.ok, isTrue);
    expect(r.palette.map((t) => t.key).toSet().difference({k001.key, k003.key}), isEmpty);
    final need = estimateNeed(stitches: 500, count: 14, cal: const UsageCalibration());
    final line = shoppingFor(need, InventoryEntry(brand: k003.brand, code: k003.code));
    expect(line.state, StockState.unknownStock);
    expect(line.state, isNot(StockState.enough));
    // Boş envanter: hata, sessiz geri dönüş yok.
    final empty = generatePatterns(
      PatternRequest(image: buildTestPattern(), cols: 40, rows: 30, maxColors: 8, catalog: demoCatalog.threads, modes: const [PaletteMode.owned]),
    );
    expect(empty[PaletteMode.owned]!.ok, isFalse);
  });

  test('K17 iptal ve yeniden üretme: eski iş yeni işin neslini ezmez', () async {
    final runner = EngineRunner();
    PatternRequest req(int cols) => PatternRequest(
      image: buildDemoParrot(width: 800, height: 800),
      cols: cols,
      rows: cols,
      maxColors: 60,
      catalog: demoCatalog.threads,
      modes: PaletteMode.values,
    );
    final a = runner.generate(req(400));
    final b = runner.generate(req(120));
    a.cancel();
    expect(b.generation, greaterThan(a.generation));
    expect(runner.latestGeneration, b.generation);
    await expectLater(a.result, throwsA(anything));
    final rb = await b.result;
    expect(rb[PaletteMode.detailed]!.grid.width, 120);
    expect(runner.latestGeneration, b.generation);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('K14 çevrimdışı: uygulama kodunda ağ isteği yok, yazı tipleri pakette', () {
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      final s = f.readAsStringSync();
      if (RegExp(r"package:http/|HttpClient\(|dart:io'.*Socket|Uri\.https?\(|google_fonts").hasMatch(s)) offenders.add(f.path);
    }
    expect(offenders, isEmpty);
    expect(File('assets/fonts/NotoSans-Regular.ttf').existsSync(), isTrue);
    expect(File('assets/fonts/NotoSans-Bold.ttf').existsSync(), isTrue);
  });

  for (final lang in ['tr', 'de']) {
    testWidgets('K16 küçük ekran + büyük yazı ($lang): ana ekran taşmadan açılır', (tester) async {
      tester.view.physicalSize = const Size(320 * 2, 568 * 2);
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = (await tester.runAsync(() async {
        final db = await databaseFactoryMemory.openDatabase('k16-$lang');
        final a = AppController(
          repo: Repository(db),
          engine: EngineRunner(),
          purchases: FakePurchaseGateway(delay: Duration.zero),
        );
        await a.init();
        await a.setLocale(Locale(lang));
        return a;
      }))!;
      await tester.pumpWidget(KanavellaApp(controller: app));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
      // Ana işlem düğmesi erişilebilir ve dokunulabilir boyutta.
      final buttons = find.byWidgetPredicate((w) => w is FilledButton || w is OutlinedButton);
      expect(buttons, findsWidgets);
      final size = tester.getSize(buttons.first);
      expect(size.height, greaterThanOrEqualTo(40));
    });
  }
}
