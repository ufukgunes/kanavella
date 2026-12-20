import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/pattern_engine/demo_images.dart';
import 'package:kanavella/pattern_engine/image_input.dart';
import 'package:kanavella/pattern_engine/sampler.dart';
import 'package:kanavella/presentation/screens/project_screen.dart';
import 'package:kanavella/presentation/screens/setup_screen.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

/// K02 arayüz akışı: Pro sınırını aşan ayar önizlenir; kaydederken ödeme teklifi
/// "ücretsiz sınıra indir" seçeneğini sunar; desen aynı fotoğraftan 60 × 40 ve
/// 15 renkle yeniden üretilip ücretsiz proje olarak kaydedilir.
void main() {
  testWidgets('K02: 84 × 56 / 16 renk → ücretsiz sınıra indir → 60 × 40 / 15 renk, fotoğraf korunur', (tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final app = (await tester.runAsync(() async {
      final db = await databaseFactoryMemory.openDatabase('k02-flow');
      final a = AppController(
        repo: Repository(db),
        engine: EngineRunner(),
        purchases: FakePurchaseGateway(delay: Duration.zero),
      );
      await a.init();
      await a.setLocale(const Locale('en'));
      return a;
    }))!;
    final image = buildDemoParrot(width: 300, height: 200);
    final encoded = encodePngRgba(image);

    Future<void> waitFor(bool Function() done, String what) async {
      for (var i = 0; i < 600 && !done(); i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 50));
      }
      if (!done()) {
        final texts = find.byType(Text).evaluate().map((e) => (e.widget as Text).data).whereType<String>().toList();
        fail('$what gelmedi. Ekrandaki metinler: $texts');
      }
    }

    await tester.pumpWidget(
      KanavellaApp(
        controller: app,
        home: SetupScreen(
          source: image,
          encodedSource: encoded,
          crop: null,
          transparentMode: TransparentMode.empty,
          backgroundRgb: 0xFFFFFF,
          suggestedName: 'Parrot',
          initial: const GenerationSettings(cols: 84, rows: 56, maxColors: 16),
        ),
      ),
    );
    final use = find.widgetWithText(FilledButton, 'Use this option');
    await waitFor(() => tester.widget<FilledButton>(use).onPressed != null, 'ilk sonuç');
    expect(find.text('Pro preview'), findsOneWidget, reason: 'sonuç önce görülür, ödeme duvarı yok');

    await tester.tap(use);
    await tester.pumpAndSettle();
    final fit = find.text('Reduce to free limits and continue');
    expect(fit, findsOneWidget);
    await tester.ensureVisible(fit);
    await tester.tap(fit);
    await tester.pump();

    // Ücretsiz sınıra inildi: Pro önizleme etiketi kalkar; yeniden üretim + otomatik kaydetme → proje ekranı.
    await waitFor(() => find.text('Pro preview').evaluate().isEmpty, 'ücretsiz ayarlar');
    await waitFor(() => find.byType(ProjectScreen).evaluate().isNotEmpty, 'proje ekranı');
    final (projects, rev, source) = (await tester.runAsync(() async {
      final ps = await app.repo.listProjects();
      final r = await app.repo.getRevision(ps.single.activeRevisionId);
      final s = await app.repo.getSource(ps.single.id);
      return (ps, r, s);
    }))!;
    expect(projects, hasLength(1));
    expect(rev!.grid.width, 60);
    expect(rev.grid.height, 40);
    expect(rev.settings.maxColors, 15);
    expect(rev.palette.length, lessThanOrEqualTo(15));
    expect(source, equals(encoded), reason: 'aynı fotoğraf korunur');
    expect(app.isPro, isFalse);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 800)));
    await tester.pump(const Duration(seconds: 1));
  });
}
