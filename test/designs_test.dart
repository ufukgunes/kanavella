import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/adapters/purchase/purchase_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/designs/catalog.dart';
import 'package:kanavella/designs/compose.dart';
import 'package:kanavella/designs/design.dart';
import 'package:kanavella/designs/names.dart';
import 'package:kanavella/domain/access.dart';
import 'package:kanavella/domain/entitlement.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/domain/thread.dart';
import 'package:kanavella/l10n/gen/app_localizations.dart';
import 'package:kanavella/pattern_engine/text_pattern.dart' show wrapLines;
import 'package:kanavella/pattern_engine/pixel_font.dart';
import 'package:kanavella/presentation/screens/design_screen.dart';
import 'package:kanavella/presentation/screens/designs_screen.dart';
import 'package:kanavella/presentation/screens/project_screen.dart';
import 'package:kanavella/presentation/widgets/grid_preview.dart';
import 'package:kanavella/storage/backup.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' hide Finder;

/// K38: tasarım paketleri. Özgün desenler, yazı ekleme, ipliklere çevirme ve paket yetkisi.
var _n = 0;

Future<AppController> _app({String locale = 'en', PurchaseGateway? gateway, Database? db}) async {
  final app = AppController(
    repo: Repository(db ?? await databaseFactoryMemory.openDatabase('designs-${_n++}')),
    engine: EngineRunner(),
    purchases: gateway ?? FakePurchaseGateway(delay: Duration.zero),
  );
  await app.init();
  await app.setLocale(Locale(locale));
  await pumpEventQueue();
  return app;
}

final _all = [for (final p in designPacks) ...p.designs];
DesignPack _pack(String id) => designPacks.firstWhere((p) => p.id == id);
Design _design(String id) => _all.firstWhere((d) => d.id == id);

void _screen(WidgetTester tester, Size size, double ratio, {double text = 1}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = ratio;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _until(WidgetTester tester, bool Function() ok, {String? reason}) async {
  for (var i = 0; i < 400 && !ok(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(ok(), isTrue, reason: reason);
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump();
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 2));
}

/// Hücreleri satır satır verir; '.' boş.
int _filled(PatternGrid g, int x0, int y0, int x1, int y1) {
  var n = 0;
  for (var y = y0; y < y1; y++) {
    for (var x = x0; x < x1; x++) {
      if (g.at(x, y) != kEmptyCell) n++;
    }
  }
  return n;
}

void main() {
  group('Tasarımlar', () {
    test('beş paket, sekizer tasarım; kimlikler ayrı, her adın beş dilde karşılığı var', () {
      expect(designPacks.map((p) => p.id), ['pets', 'baby', 'wedding', 'flowers', 'folk']);
      expect(designPacks.every((p) => p.designs.length == 8), isTrue);
      expect({for (final d in _all) d.id}, hasLength(40));
      expect(kDesignNames.keys.toSet(), {for (final p in designPacks) p.id, for (final d in _all) d.id});
      for (final e in kDesignNames.entries) {
        expect(e.value, hasLength(5), reason: e.key);
        expect(e.value.every((n) => n.trim() == n && n.isNotEmpty), isTrue, reason: e.key);
      }
      expect(designName('petCat', 'tr'), 'Kedi');
      expect(designName('petCat', 'fr'), 'Cat', reason: 'desteklenmeyen dilde İngilizce');
      expect(kStoreProductIds, hasLength(6));
    });

    test('her tasarım ücretsiz boyut ve renk sınırında, kenarında boş satır yok, her rengi kullanılıyor', () {
      for (final d in _all) {
        final g = d.grid;
        expect(g.width <= AccessLimits.free.maxAxis && g.height <= AccessLimits.free.maxAxis, isTrue, reason: '${d.id} ${g.width}x${g.height}');
        expect(d.colors.length, lessThanOrEqualTo(AccessLimits.free.maxColors), reason: d.id);
        expect(d.colors.toSet(), hasLength(d.colors.length), reason: '${d.id}: aynı renk iki kez');
        expect(g.isValidFor(d.colors.length), isTrue, reason: d.id);
        expect(g.countsPerColor(d.colors.length).every((n) => n > 0), isTrue, reason: '${d.id}: kullanılmayan renk');
        expect(g.stitchCount, greaterThan(400), reason: d.id);
        for (final edge in [(0, 0, g.width, 1), (0, g.height - 1, g.width, g.height), (0, 0, 1, g.height), (g.width - 1, 0, g.width, g.height)]) {
          expect(_filled(g, edge.$1, edge.$2, edge.$3, edge.$4), greaterThan(0), reason: d.id);
        }
      }
    });

    test('demo katalogda hiçbir renk başka renkle birleşmez ve iplik asıl renge yakındır', () {
      for (final d in _all) {
        final r = threadsForDesign(d.grid, d.colors, demoCatalog.threads);
        expect(r.merged, 0, reason: d.id);
        expect(r.palette, hasLength(d.colors.length), reason: d.id);
        expect(r.palette.toSet(), hasLength(d.colors.length), reason: d.id);
        expect(r.grid.stitchCount, d.grid.stitchCount);
      }
    });
  });

  group('Yazı', () {
    test('yazı altta ortalanır, tasarım değişmez, en koyu renk kullanılır', () {
      final d = _design('petCat');
      expect(composeDesign(d, ['', '  ']), same(d.grid));
      final g = composeDesign(d, ['Emma', '2027'])!;
      final a = renderLine('Emma'), b = renderLine('2027');
      expect(g.width, d.grid.width);
      expect(g.height, d.grid.height + 3 + a.height + 2 + b.height);
      for (var y = 0; y < d.grid.height; y++) {
        for (var x = 0; x < d.grid.width; x++) {
          expect(g.at(x, y), d.grid.at(x, y));
        }
      }
      expect(_filled(g, 0, d.grid.height, g.width, d.grid.height + 3), 0, reason: 'arada boşluk');
      final text = {for (var i = d.grid.length; i < g.length; i++) g.cells[i]}..remove(kEmptyCell);
      expect(text, {0}, reason: 'koyu çizgi rengi');
    });

    test('uzun yazı kelimelerden bölünür, genişlik 60 ilmeği aşmaz; bölünemeyen kelime ve bilinmeyen karakter null', () {
      final d = _design('weddingRings');
      final g = composeDesign(d, ['Anna Magdalena & Max', '14.02.2027'])!;
      expect(g.width, lessThanOrEqualTo(kDesignTextWidth));
      expect(
        g.stitchCount,
        d.grid.stitchCount +
            [
              for (final l in wrapLines(['Anna Magdalena & Max', '14.02.2027'], 60)!) ...renderLine(l).bits,
            ].where((v) => v).length,
      );
      expect(composeDesign(d, ['WWWWWWWWWWWWWWWW']), isNull);
      expect(composeDesign(d, ['愛']), isNull);
    });

    test('çelenklerde yazı ortaya, çevresinde boşlukla yerleşir; sığmayan yazı alta iner', () {
      for (final id in ['weddingWreath', 'flowerWreath']) {
        final d = _design(id);
        for (final lines in [
          ['Emma'],
          ['A & B'],
          ['2027'],
          if (id == 'flowerWreath') ...[
            ['Emma', '2027'],
            ['A & B', '12.06'],
          ],
        ]) {
          final g = composeDesign(d, lines)!;
          expect(g.sameShape(d.grid), isTrue, reason: '$id $lines: içeride');
          final added = [
            for (var i = 0; i < g.length; i++)
              if (g.cells[i] != d.grid.cells[i]) i,
          ];
          expect(added.length, [for (final l in lines) ...renderLine(l).bits].where((v) => v).length, reason: 'hiçbir ilmeğin üstüne yazılmaz');
          for (final i in added) {
            final x = i % g.width, y = i ~/ g.width;
            for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, -1), (1, -1), (-1, 1)]) {
              expect(d.grid.at(x + dx, y + dy), kEmptyCell, reason: '$id $lines ($x, $y)');
            }
          }
        }
        expect(composeDesign(d, ['Wilhelmina Alexandra', '14.02.2027'])!.height, greaterThan(d.grid.height), reason: id);
      }
      expect(_all.where((d) => d.open).map((d) => d.id), ['weddingWreath', 'flowerWreath']);
    });
  });

  group('İpliklere çevirme', () {
    ThreadColor t(String code, int rgb) => ThreadColor(brand: 'Mine', code: code, name: code, rgb: rgb);
    final grid = PatternGrid(3, 1)
      ..set(0, 0, 0)
      ..set(1, 0, 1)
      ..set(2, 0, 2);

    test('aynı ipliğe en yakın iki renk ayrı ipliklere dağılır', () {
      final r = threadsForDesign(grid, [0xC00000, 0xC80808, 0x0000C0], [t('1', 0xC40404), t('2', 0xB80000), t('3', 0x0000B0)]);
      expect(r.merged, 0);
      expect(r.palette.map((e) => e.code).toSet(), {'1', '2', '3'});
    });

    test('yakın iplik kalmadıysa ilgisiz renk seçilmez, renkler birleşir ve sayısı bildirilir', () {
      final r = threadsForDesign(grid, [0xC00000, 0xC80808, 0x0000C0], [t('1', 0xC40404), t('2', 0x00B000), t('3', 0x0000B0)]);
      expect(r.merged, 1);
      expect(r.palette.map((e) => e.code).toSet(), {'1', '3'}, reason: 'yeşil kırmızının yerine geçmez');
      expect(r.grid.cells[0], r.grid.cells[1]);
      expect(r.grid.isValidFor(r.palette.length), isTrue);
    });

    test('kullanılmayan renk palete girmez', () {
      final r = threadsForDesign(PatternGrid(1, 1)..set(0, 0, 1), [0, 0xFFFFFF], demoCatalog.threads);
      expect(r.palette, hasLength(1));
      expect(r.grid.at(0, 0), 0);
    });
  });

  group('Paket yetkisi', () {
    test('Pro ve paketler ayrıdır; yalnız örnek ücretsizdir', () async {
      final app = await _app();
      final pets = _pack('pets'), baby = _pack('baby');
      expect(app.canUseDesign(pets, pets.sample), isTrue);
      expect(app.canUseDesign(pets, pets.designs[1]), isFalse);
      await app.buyPro();
      await pumpEventQueue();
      expect(app.isPro, isTrue);
      expect(app.purchaseNotice.value, PurchaseNotice.success);
      expect(designPacks.any(app.ownsPack), isFalse, reason: 'Pro paketleri açmaz');
      await app.buy(baby.productId);
      await pumpEventQueue();
      expect(app.purchaseNotice.value, PurchaseNotice.packSuccess);
      expect(app.ownsPack(baby), isTrue);
      expect(app.ownsPack(pets), isFalse);
      expect(app.canUseDesign(baby, baby.designs.last), isTrue);
      app.dispose();
    });

    test('paket Pro’yu açmaz; yetki yeniden açılışta durur; geri yükleme ve iade paket başınadır', () async {
      final db = await databaseFactoryMemory.openDatabase('designs-${_n++}');
      final gw = FakePurchaseGateway(delay: Duration.zero);
      final app = await _app(gateway: gw, db: db);
      final pets = _pack('pets'), folk = _pack('folk');
      await app.buy(pets.productId);
      await app.buy(folk.productId);
      await pumpEventQueue();
      expect(app.isPro, isFalse);
      final again = AppController(repo: Repository(db), engine: EngineRunner(), purchases: gw);
      await again.init();
      expect(again.ownsPack(pets) && again.ownsPack(folk), isTrue);
      expect(again.isPro, isFalse);

      again.purchaseNotice.value = null;
      await again.restorePurchases();
      expect(again.purchaseNotice.value, PurchaseNotice.restoredSame, reason: 'yeni işlem yok, zaten açık');

      gw.nextOutcome = FakeOutcome.refund;
      await again.buy(pets.productId);
      await pumpEventQueue();
      expect(again.purchaseNotice.value, PurchaseNotice.packRefunded);
      expect(again.ownsPack(pets), isFalse);
      expect(again.ownsPack(folk), isTrue, reason: 'öteki paket etkilenmez');
    });

    test('başka cihazda geri yükleme paketi açar; hiç alınmadıysa söylenir', () async {
      final gw = FakePurchaseGateway(delay: Duration.zero);
      final first = await _app(gateway: gw);
      await first.restorePurchases();
      expect(first.purchaseNotice.value, PurchaseNotice.restoredNone);
      await first.buy(_pack('wedding').productId);
      await pumpEventQueue();
      final second = await _app(gateway: gw);
      expect(second.ownsPack(_pack('wedding')), isFalse);
      await second.restorePurchases();
      expect(second.ownsPack(_pack('wedding')), isTrue);
      expect(second.purchaseNotice.value, PurchaseNotice.packSuccess);
    });

    test('mağazada tanımlı olmayan paket satın alınamaz, Pro alınabilir; bilinmeyen ürün yok sayılır, ürünü belirtilmeyen iptal söylenir', () async {
      final gw = _ProOnlyGateway();
      final app = await _app(gateway: gw);
      await app.buy(_pack('pets').productId);
      expect(app.purchaseNotice.value, PurchaseNotice.notConfigured);
      expect(gw.bought, isEmpty);
      await app.buyPro();
      expect(gw.bought, [kProProductId]);
      app.purchaseNotice.value = null;
      gw.emit(const PurchaseEvent(kind: PurchaseEventKind.purchased, productId: 'other', transactionId: 'x'));
      await pumpEventQueue();
      expect(app.purchaseNotice.value, isNull);
      expect(app.packs, isEmpty);
      // Android iptal ve hatayı ürün kimliği olmadan bildirir.
      for (final (kind, notice) in [(PurchaseEventKind.cancelled, PurchaseNotice.cancelled), (PurchaseEventKind.failed, PurchaseNotice.failed)]) {
        gw.emit(PurchaseEvent(kind: kind, productId: ''));
        await pumpEventQueue();
        expect(app.purchaseNotice.value, notice);
      }
      expect(app.packs, isEmpty);
      app.dispose();
    });

    test('eski kayıttaki Pro yetkisi okunur', () {
      expect(Entitlement.fromJson(const {'pro': true}).owned, isTrue);
      expect(Entitlement.fromJson(const Entitlement(owned: true).toJson()).owned, isTrue);
      expect(Entitlement.fromJson(const {}).owned, isFalse);
    });
  });

  group('Ekranlar', () {
    testWidgets('ücretsiz örnek isimle projeye çevrilir; 60 ilmeği aşsa da ücretsiz düzenlenir', (tester) async {
      _screen(tester, const Size(1080, 2340), 2.6);
      final app = (await tester.runAsync(_app))!;
      final flowers = _pack('flowers');
      await tester.pumpWidget(
        KanavellaApp(
          controller: app,
          home: DesignScreen(pack: flowers, design: flowers.sample),
        ),
      );
      await _settle(tester);
      expect(find.text('Daisy'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Emma');
      await tester.pump();
      final g = composeDesign(flowers.sample, ['Emma'])!;
      expect(g.height, greaterThan(60));
      expect(find.textContaining('${g.width} × ${g.height}'), findsOneWidget);
      await _tap(tester, find.text('16 ct'));
      await _tap(tester, find.text('Create pattern'));
      await _until(tester, () => find.byType(ProjectScreen).evaluate().isNotEmpty, reason: 'proje açılmadı');
      await _until(tester, () => app.projects.isNotEmpty);
      final p = app.projects.single;
      expect(p.name, 'Daisy · Emma');
      expect(p.kind, ProjectKind.design);
      expect(p.countsAsActive, isTrue);
      final rev = (await tester.runAsync(() => app.repo.getRevision(p.activeRevisionId)))!;
      expect(rev.settings.count, 16);
      expect(rev.grid.height, g.height);
      expect(rev.palette.every((e) => e.thread.isDemo), isTrue);
      // Düzenleme kilitli değil, "boyutu değiştir" yok (kaynak fotoğraf yok).
      await _until(tester, () => find.text('Edit').evaluate().isNotEmpty);
      expect(find.widgetWithText(ChoiceChip, 'Colors'), findsOneWidget, reason: 'fotoğrafı olmayan projede "Fotoğraf" görünümü yok');
      expect(find.widgetWithText(ChoiceChip, 'Photo'), findsNothing);
      await tester.tap(find.text('Edit').last);
      await _settle(tester);
      expect(find.textContaining('read-only', findRichText: true), findsNothing);
      await tester.tap(find.byType(PopupMenuButton<String>).first);
      await _settle(tester);
      expect(find.text('Rename'), findsOneWidget);
      expect(find.text('Change size or colors'), findsNothing);
      // Yedekten geri gelen proje de tasarım kalır.
      final (bytes, _) = exportBackup(project: p, revisions: [rev], view: const ViewState());
      final (back, archived) = (await tester.runAsync(() => app.importBackupBytes(bytes)))!;
      expect(back.kind, ProjectKind.design);
      expect(archived, isTrue, reason: 'ücretsizde ikinci aktif proje arşive gider');
      await _close(tester);
    });

    testWidgets('önizleme: boyut değişince eski resim yeni orana esnemez', (tester) async {
      Future<void> show(PatternGrid g) => tester.pumpWidget(
        Center(
          child: GridPreview(grid: g, colors: const [0x112233]),
        ),
      );
      double ratio() => tester.widget<AspectRatio>(find.byType(AspectRatio)).aspectRatio;
      ui.Image? shown() =>
          (tester.widget<CustomPaint>(find.descendant(of: find.byType(GridPreview), matching: find.byType(CustomPaint))).painter as dynamic).img as ui.Image?;
      await show(PatternGrid(40, 40)..set(0, 0, 0));
      await _until(tester, () => shown() != null, reason: 'ilk resim');
      expect(ratio(), 1);
      await show(PatternGrid(40, 60)..set(0, 0, 0));
      expect(ratio(), 1, reason: 'yeni resim hazır değil: eski resim kendi oranında kalır');
      await _until(tester, () => ratio() != 1, reason: 'yeni resim gelince oran da değişir');
      expect(ratio(), closeTo(40 / 60, 1e-9));
      expect((shown()!.width, shown()!.height), (40, 60));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('kilitli tasarım önizlenir; paket alınınca aynı ekranda açılır', (tester) async {
      _screen(tester, const Size(1080, 2340), 2.6);
      final app = (await tester.runAsync(_app))!;
      await tester.pumpWidget(KanavellaApp(controller: app, home: const DesignsScreen()));
      await _settle(tester);
      await _tap(tester, find.bySemanticsLabel('Dog, Locked'));
      await _settle(tester);
      expect(find.byType(GridPreview), findsOneWidget);
      expect(find.text('Create pattern'), findsNothing);
      await _tap(tester, find.text('Unlock pack · TEST'));
      await _settle(tester);
      expect(find.text('Pets'), findsOneWidget);
      expect(find.textContaining('Original designs: 8'), findsOneWidget);

      app.fakeGateway!.nextOutcome = FakeOutcome.cancel;
      await _tap(tester, find.text('Buy pack · TEST TEST'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Purchase cancelled. Your work is unchanged.'), findsWidgets);
      expect(app.ownsPack(_pack('pets')), isFalse);

      app.fakeGateway!.nextOutcome = FakeOutcome.success;
      await _tap(tester, find.text('Buy pack · TEST TEST'));
      await tester.pump(const Duration(seconds: 2));
      await _settle(tester);
      expect(app.ownsPack(_pack('pets')), isTrue);
      expect(find.text('Buy pack · TEST TEST'), findsNothing, reason: 'pencere kapanır');
      expect(find.byType(DesignScreen), findsOneWidget, reason: 'alttaki ekran kapanmaz');
      await _until(tester, () => find.text('Create pattern').evaluate().isNotEmpty, reason: 'düğme açılır');
      await _close(tester);
    });

    testWidgets('ücretsizde ikinci aktif proje için arşivleme önerilir', (tester) async {
      _screen(tester, const Size(1080, 2340), 2.6);
      final app = (await tester.runAsync(_app))!;
      final pets = _pack('pets');
      await tester.runAsync(
        () => app.createProject(
          name: 'Old one',
          kind: ProjectKind.text,
          grid: PatternGrid(4, 4)..set(0, 0, 0),
          palette: [demoCatalog.threads.first],
          settings: const GenerationSettings(cols: 4, rows: 4),
        ),
      );
      await tester.pumpWidget(
        KanavellaApp(
          controller: app,
          home: DesignScreen(pack: pets, design: pets.sample),
        ),
      );
      await _settle(tester);
      await _tap(tester, find.text('Create pattern'));
      await _settle(tester);
      await _tap(tester, find.textContaining('Old one'));
      await _until(tester, () => find.byType(ProjectScreen).evaluate().isNotEmpty);
      await _until(tester, () => app.projects.length == 2);
      expect(app.projects.firstWhere((p) => p.name == 'Old one').status, ProjectStatus.archived);
      expect(app.activeProjects.single.name, 'Cat');
      await _close(tester);
    });

    testWidgets('tarayıcıda satın alma düğmesi yerine açıklama; ücretsiz örnek kullanılır', (tester) async {
      _screen(tester, const Size(1080, 2340), 2.6);
      final app = (await tester.runAsync(() => _app(gateway: UnavailableGateway())))!;
      final pets = _pack('pets');
      await tester.pumpWidget(KanavellaApp(controller: app, home: const DesignsScreen()));
      await _settle(tester);
      expect(find.textContaining("Purchases aren't available in the browser"), findsOneWidget);
      expect(find.textContaining('Unlock pack'), findsNothing);
      await tester.pumpWidget(
        KanavellaApp(
          key: const ValueKey('locked'),
          controller: app,
          home: DesignScreen(pack: pets, design: pets.designs[1]),
        ),
      );
      await _settle(tester);
      await _tap(tester, find.text('Unlock pack'));
      await _settle(tester);
      expect(find.textContaining('Buy pack'), findsNothing);
      expect(find.text('Restore purchases'), findsNothing);
      await _close(tester);
    });

    testWidgets('sığmayan ve desteklenmeyen yazıda proje oluşturulamaz, nedeni yazar', (tester) async {
      _screen(tester, const Size(1080, 2340), 2.6);
      final app = (await tester.runAsync(_app))!;
      final pets = _pack('pets');
      await tester.pumpWidget(
        KanavellaApp(
          controller: app,
          home: DesignScreen(pack: pets, design: pets.sample),
        ),
      );
      await _settle(tester);
      FilledButton button() =>
          tester.widget<FilledButton>(find.ancestor(of: find.text('Create pattern'), matching: find.byWidgetPredicate((w) => w is FilledButton)));
      expect(button().onPressed, isNotNull);
      await tester.enterText(find.byType(TextField).first, 'WWWWWWWWWWWWWWWW');
      await tester.pump();
      expect(find.textContaining('This word is too long'), findsOneWidget);
      expect(button().onPressed, isNull);
      await tester.enterText(find.byType(TextField).first, '愛');
      await tester.pump();
      expect(find.textContaining('not supported: 愛'), findsOneWidget);
      expect(button().onPressed, isNull);
      await tester.enterText(find.byType(TextField).first, '');
      await tester.pump();
      expect(button().onPressed, isNotNull);
      await _close(tester);
    });

    for (final locale in ['de', 'es', 'pt', 'tr', 'en']) {
      testWidgets('K16: 320 × 568, iki kat yazı ($locale)', (tester) async {
        _screen(tester, const Size(640, 1136), 2, text: 2);
        final app = (await tester.runAsync(() => _app(locale: locale)))!;
        void whole(Finder f, String what) {
          for (final p in f.evaluate()) {
            final r = p.renderObject;
            if (r is RenderParagraph) expect(r.didExceedMaxLines, isFalse, reason: '$what: ${r.text.toPlainText()}');
          }
        }

        await tester.pumpWidget(KanavellaApp(controller: app));
        await _settle(tester);
        expect(tester.takeException(), isNull, reason: 'ana ekran');
        await tester.pumpWidget(KanavellaApp(key: const ValueKey('list'), controller: app, home: const DesignsScreen()));
        await _settle(tester);
        for (var i = 0; i < 30; i++) {
          whole(find.byType(RichText), 'liste');
          expect(tester.takeException(), isNull, reason: 'liste');
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
          await tester.pump(const Duration(milliseconds: 100));
        }
        final folk = _pack('folk');
        await tester.pumpWidget(
          KanavellaApp(
            key: const ValueKey('one'),
            controller: app,
            home: DesignScreen(pack: folk, design: folk.designs[1]),
          ),
        );
        await _settle(tester);
        await tester.scrollUntilVisible(find.text(lookupAppLocalizations(Locale(locale)).textLine1), 150, scrollable: find.byType(Scrollable).first);
        // İki alan da dolu: boş alanın etiketi, deneme yazı tipinin kare harfleriyle tam sınırda kalıyor.
        await tester.enterText(find.byType(TextField).last, '2027');
        await tester.enterText(find.byType(TextField).first, 'WWWWWWWWWWWWWWWW');
        await tester.pump();
        for (var i = 0; i < 8; i++) {
          whole(find.byType(RichText), 'tasarım');
          expect(tester.takeException(), isNull, reason: 'tasarım');
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -250));
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.tap(find.byIcon(Icons.lock_open_outlined));
        await _settle(tester);
        whole(find.byType(RichText), 'paket penceresi');
        expect(tester.takeException(), isNull, reason: 'paket penceresi');
        await _close(tester);
      });
    }
  });
}

/// Yalnız Pro'nun tanımlı olduğu mağaza.
class _ProOnlyGateway extends UnavailableGateway {
  final bought = <String>[];
  final _events = <void Function(PurchaseEvent)>[];
  @override
  Stream<PurchaseEvent> get events => Stream.multi((c) => _events.add(c.add));
  void emit(PurchaseEvent e) {
    for (final f in _events) {
      f(e);
    }
  }

  @override
  Future<GatewayStatus> status() async => GatewayStatus.available;
  @override
  Future<List<StoreProduct>> loadProducts() async => const [StoreProduct(id: kProProductId, title: 'Pro', price: '€9.99', isTest: false)];
  @override
  Future<void> buy(String productId) async => bought.add(productId);
}
