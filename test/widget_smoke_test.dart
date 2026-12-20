import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/presentation/screens/project_screen.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

var _n = 0;

Future<AppController> _app(String? lang) async {
  final db = await databaseFactoryMemory.openDatabase('w-${_n++}');
  final app = AppController(
    repo: Repository(db),
    engine: EngineRunner(),
    purchases: FakePurchaseGateway(delay: Duration.zero),
  );
  await app.init();
  if (lang != null) await app.setLocale(Locale(lang));
  return app;
}

void main() {
  for (final lang in ['en', 'tr', 'de', 'es', 'pt']) {
    testWidgets('Ana ekran açılır ($lang)', (tester) async {
      tester.view.physicalSize = const Size(1080, 2200);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      final app = (await tester.runAsync(() => _app(lang)))!;
      await tester.pumpWidget(KanavellaApp(controller: app));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Kanavella'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  for (final small in [false, true]) {
    testWidgets('Proje ekranı sekmeleri hatasız açılır (küçük ekran + 2× yazı: $small)', (tester) async {
      tester.view.physicalSize = small ? const Size(640, 1136) : const Size(1080, 2200);
      tester.view.devicePixelRatio = small ? 2 : 2.5;
      if (small) tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = (await tester.runAsync(() => _app('en')))!;
      final p = (await tester.runAsync(() {
        final g = PatternGrid(20, 12);
        for (var i = 0; i < g.length; i++) {
          g.cells[i] = (i ~/ 3) % 3;
        }
        return app.createProject(
          name: 'Widget',
          kind: ProjectKind.text,
          grid: g,
          palette: [demoCatalog.threads[2], demoCatalog.threads[30], demoCatalog.threads[60]],
          settings: const GenerationSettings(cols: 20, rows: 12),
        );
      }))!;
      await tester.pumpWidget(
        KanavellaApp(
          controller: app,
          home: ProjectScreen(projectId: p.id),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Widget'), findsWidgets);
      for (final tab in ['Edit', 'Stitch', 'Materials', 'Share', 'Preview']) {
        await tester.tap(find.text(tab).last);
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull, reason: tab);
      }
      // Ekran kapanınca bekleyen kayıt zamanlayıcıları boşaltılır.
      await tester.pumpWidget(const SizedBox());
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(seconds: 1));
      }
    });
  }
}
