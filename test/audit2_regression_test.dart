import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// ignore: depend_on_referenced_packages
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/adapters/purchase/purchase_gateway.dart';
import 'package:kanavella/adapters/purchase/store_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/app/project_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/entitlement.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/pattern_engine/demo_images.dart';
import 'package:kanavella/pattern_engine/engine.dart';
import 'package:kanavella/pattern_engine/image_input.dart';
import 'package:kanavella/presentation/screens/crop_screen.dart';
import 'package:kanavella/presentation/screens/project_screen.dart';
import 'package:kanavella/presentation/screens/setup_screen.dart';
import 'package:kanavella/presentation/widgets/paywall.dart';
import 'package:kanavella/renderer/pattern_view.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

/// İkinci denetim turunun (2026-12-19) regresyon testleri: satın alma akışı, üretim isolate'i,
/// ekran okuyucu, kırpmayı değiştirme ve açılış hatası.
var _n = 0;

Future<AppController> _app({PurchaseGateway? purchases}) async {
  final db = await databaseFactoryMemory.openDatabase('audit2-${_n++}');
  final app = AppController(
    repo: Repository(db),
    engine: EngineRunner(),
    purchases: purchases ?? FakePurchaseGateway(delay: Duration.zero),
  );
  await app.init();
  await app.setLocale(const Locale('en'));
  return app;
}

/// 6 × 4 ızgara; üç dikey renk şeridi, son hücre boş.
Future<Project> _project(AppController app) {
  final g = PatternGrid(6, 4);
  for (var i = 0; i < g.length; i++) {
    g.cells[i] = (i % 6) ~/ 2;
  }
  g.cells[g.length - 1] = kEmptyCell;
  final t = demoCatalog.threads;
  return app.createProject(name: 'Audit', kind: ProjectKind.text, grid: g, palette: [t[3], t[40], t[80]], settings: const GenerationSettings(cols: 6, rows: 4));
}

Future<void> _settle(WidgetTester tester, [int rounds = 6]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<void> _until(WidgetTester tester, bool Function() ok, {String? reason}) async {
  for (var i = 0; i < 400 && !ok(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(ok(), isTrue, reason: reason);
}

void _phone(WidgetTester tester, {double height = 2200}) {
  tester.view.physicalSize = Size(1080, height);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
}

/// Mağazaya ulaşılamayan veya istisna atan sağlayıcı.
class _BrokenGateway implements PurchaseGateway {
  final _c = StreamController<PurchaseEvent>.broadcast();
  GatewayStatus next = GatewayStatus.available;
  int statusCalls = 0;
  @override
  bool get isTest => false;
  @override
  Stream<PurchaseEvent> get events => _c.stream;
  @override
  Future<GatewayStatus> status() async {
    statusCalls++;
    return next;
  }

  @override
  Future<List<StoreProduct>> loadProducts() async => const [StoreProduct(id: kProProductId, title: 'Pro', price: '€9.99', isTest: false)];
  @override
  Future<void> buy(String productId) async => throw PlatformExceptionStub();
  @override
  Future<void> restore() async => throw PlatformExceptionStub();
  @override
  void dispose() => _c.close();
}

class PlatformExceptionStub implements Exception {}

/// Uygulama dinlemeye başlamadan önce bekleyen işlemi bildiren sahte mağaza platformu.
class _EagerStore extends InAppPurchasePlatform {
  final _c = StreamController<List<PurchaseDetails>>.broadcast(sync: true);
  final completed = <String?>[];
  @override
  Stream<List<PurchaseDetails>> get purchaseStream => _c.stream;
  @override
  Future<bool> isAvailable() async => false;
  @override
  Future<void> completePurchase(PurchaseDetails purchase) async => completed.add(purchase.purchaseID);
  void deliver(String id) => _c.add([
    PurchaseDetails(
      purchaseID: id,
      productID: kProProductId,
      verificationData: PurchaseVerificationData(localVerificationData: '', serverVerificationData: '', source: 'test'),
      transactionDate: null,
      status: PurchaseStatus.purchased,
    )..pendingCompletePurchase = true,
  ]);
}

void _exitSilently((SendPort, PatternRequest) _) => Isolate.exit();

void main() {
  test('Uygulama dinlemeden önce gelen mağaza işlemi kaybolmaz', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux; // gerçek mağaza eklentisi kaydedilmesin
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final store = _EagerStore();
    InAppPurchasePlatform.instance = store;
    final gateway = StorePurchaseGateway();
    store.deliver('tx-1'); // önceki oturumdan kalan, dinleyici henüz yok
    await Future<void>.delayed(Duration.zero);
    final app = await _app(purchases: gateway);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(app.isPro, isTrue, reason: 'bekleyen ödeme Pro hakkını açmalı');
    expect(store.completed, ['tx-1']);
    expect(Entitlement.fromJson(await app.repo.getJsonSetting('entitlement')).owned, isTrue);
    app.dispose();
  });

  test('Mağaza hatası ödeme akışını kilitlemez; erişim geri gelince yeniden denenir', () async {
    final g = _BrokenGateway()..next = GatewayStatus.unavailable;
    final app = await _app(purchases: g);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await app.buyPro();
    expect(app.purchaseNotice.value, PurchaseNotice.unavailable);
    g.next = GatewayStatus.available;
    await app.buyPro();
    expect(app.purchaseNotice.value, PurchaseNotice.failed, reason: 'istisna bildirime çevrilir');
    expect(app.products[kProProductId]?.price, '€9.99');
    app.purchaseNotice.value = null;
    await app.restorePurchases();
    expect(app.purchaseNotice.value, PurchaseNotice.failed);
    expect(app.isPro, isFalse);
    app.dispose();
  });

  testWidgets('Satın alma sonucu ödeme ekranının içinde görünür ve düğme yeniden açılır', (tester) async {
    _phone(tester);
    final app = (await tester.runAsync(() => _app(purchases: _BrokenGateway())))!;
    late BuildContext ctx;
    await tester.pumpWidget(
      KanavellaApp(
        controller: app,
        home: Builder(
          builder: (c) {
            ctx = c;
            return const Scaffold(body: SizedBox.expand());
          },
        ),
      ),
    );
    unawaited(showPaywall(ctx, reasons: const []));
    await _settle(tester, 3);
    final buy = find.widgetWithText(FilledButton, 'Buy Pro · €9.99');
    await tester.tap(buy);
    await _settle(tester, 6);
    expect(find.descendant(of: find.byType(BottomSheet), matching: find.text('Purchase failed. Your work is unchanged.')), findsOneWidget);
    expect(tester.widget<FilledButton>(buy).onPressed, isNotNull);
  });

  test('Üretim isolate\'i sonuç vermeden ölürse iş hata ile biter', () async {
    final dead = EngineRunner(entry: _exitSilently);
    final req = PatternRequest(image: buildDemoParrot(width: 30, height: 20), cols: 12, rows: 8, maxColors: 6, catalog: demoCatalog.threads);
    await expectLater(dead.generate(req).result.timeout(const Duration(seconds: 10)), throwsA(isA<StateError>()));
    // Normal işte çıkış iletisi sonucu ezmez.
    final ok = await EngineRunner().generate(req).result.timeout(const Duration(seconds: 30));
    expect(ok.values.single.ok, isTrue);
  });

  test('Revizyon değişince seçili renk yeni palete taşınır; geçersiz renk yazılmaz', () async {
    final app = await _app();
    final c = await ProjectController.open(app, (await _project(app)).id);
    c.selectedColor = 2;
    c.setFocusColor(2);
    final first = c.rev.id;
    // Yeni kadrajdan tek renkli desen.
    final t = demoCatalog.threads[120];
    final solid = RgbaImage(
      6,
      4,
      Uint8List.fromList([
        for (var i = 0; i < 24; i++) ...[t.rgb >> 16 & 255, t.rgb >> 8 & 255, t.rgb & 255, 255],
      ]),
    );
    final res = await app.engine.generate(PatternRequest(image: solid, cols: 6, rows: 4, maxColors: 4, catalog: demoCatalog.threads)).result;
    await c.applyRegenerated(res.values.single, const GenerationSettings(cols: 6, rows: 4));
    expect(c.rev.palette.length, 1);
    expect(c.selectedColor, 0);
    expect(c.view.focusColor, isNull);
    await c.editTap(5);
    expect(c.rev.grid.cells.every((v) => v == kEmptyCell || v < c.rev.palette.length), isTrue);
    await c.switchRevision(first);
    expect(c.rev.palette.length, 3);
    await c.flush();
    c.dispose();
  });

  testWidgets('Ekran okuyucu: imleç eylemlerle taşınır, hücre okunur, çift dokunma doğru hücreyi işaretler', (tester) async {
    _phone(tester);
    final semantics = tester.ensureSemantics();
    final app = (await tester.runAsync(_app))!;
    final p = (await tester.runAsync(() => _project(app)))!;
    await tester.pumpWidget(
      KanavellaApp(
        controller: app,
        home: ProjectScreen(projectId: p.id),
      ),
    );
    await _settle(tester);
    await tester.tap(find.text('Stitch').last);
    await _settle(tester, 2);
    final canvas = find.descendant(of: find.byType(PatternView), matching: find.bySemanticsLabel(RegExp('Audit')));
    SemanticsNode node() => tester.getSemantics(canvas);
    final owner = node().owner!;
    Future<void> act(String label) async {
      owner.performAction(node().id, SemanticsAction.customAction, CustomSemanticsAction.getIdentifier(CustomSemanticsAction(label: label)));
      await _settle(tester, 1);
    }

    await act('Go right');
    await act('Go right');
    await act('Go down');
    expect(node().value, startsWith('Row 2, column 3, '));
    expect(node().value, isNot(contains('done')));
    owner.performAction(node().id, SemanticsAction.tap);
    await _settle(tester, 4);
    expect(node().value, endsWith('done'));
    final rev = (await tester.runAsync(() => app.repo.getRevision(p.activeRevisionId)))!;
    expect(
      [
        for (var i = 0; i < 24; i++)
          if (rev.progress[i]) i,
      ],
      [8],
      reason: 'yalnız 2. satır 3. sütun işaretlenir',
    );
    for (var i = 0; i < 8; i++) {
      await act('Go right');
      await act('Go down');
    }
    expect(node().value, 'Row 4, column 6, empty');
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
    await _settle(tester, 3);
  });

  test('İşaretleme ve koruma sonrası "Geri al" durumu dinleyicilere hemen bildirilir', () async {
    final app = await _app();
    final c = await ProjectController.open(app, (await _project(app)).id);
    var seen = false;
    c.addListener(() => seen = c.canUndo);
    await c.toggleCell(0);
    expect(seen, isTrue, reason: 'işaretleme');
    await c.undo();
    expect(seen, isFalse);
    c.tool = EditTool.protect;
    await c.editTap(3);
    expect(seen, isTrue, reason: 'koruma');
    await c.flush();
    c.dispose();
  });

  testWidgets('Klavye: odaktaki yakınlaştırma düğmesi boşlukla çalışır, hücre işaretlenmez', (tester) async {
    _phone(tester);
    final app = (await tester.runAsync(_app))!;
    final p = (await tester.runAsync(() => _project(app)))!;
    await tester.pumpWidget(
      KanavellaApp(
        controller: app,
        home: ProjectScreen(projectId: p.id),
      ),
    );
    await _settle(tester);
    await tester.tap(find.text('Stitch').last);
    await _settle(tester, 2);
    final vp = tester.widget<PatternView>(find.byType(PatternView)).viewport;
    final before = vp.scale;
    Focus.of(tester.element(find.descendant(of: find.byTooltip('Zoom in'), matching: find.byType(Icon)).first)).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await _settle(tester, 4);
    expect(vp.scale, greaterThan(before));
    Future<int> done() async => (await tester.runAsync(() => app.repo.getRevision(p.activeRevisionId)))!.progress.countSet;
    expect(await done(), 0);
    // Desen odaktayken boşluk imleçteki hücreyi işaretler.
    tester.widget<PatternView>(find.byType(PatternView)).onTap!(9);
    await _settle(tester, 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await _settle(tester, 4);
    expect(await done(), 2);
    await tester.pumpWidget(const SizedBox());
    await _settle(tester, 3);
  });

  testWidgets('Saklanan fotoğrafla kırpma sonradan değişir; eski revizyon ve tam fotoğraf korunur', (tester) async {
    _phone(tester, height: 9000);
    final app = (await tester.runAsync(_app))!;
    final photo = encodePngRgba(buildDemoParrot(width: 300, height: 200));
    const crop = CropSpec(left: 0.25, top: 0.25, width: 0.5, height: 0.5);
    final p = (await tester.runAsync(() async {
      final norm = await app.engine.normalize((await app.engine.decodeWorking(photo)).image, crop);
      final res = await app.engine.generate(PatternRequest(image: norm.image, cols: 30, rows: 20, maxColors: 6, catalog: demoCatalog.threads)).result;
      final r = res.values.single;
      return app.createProject(
        name: 'Recrop',
        kind: ProjectKind.photo,
        grid: r.grid,
        palette: r.palette,
        settings: const GenerationSettings(cols: 30, rows: 20, maxColors: 6, crop: crop),
        sourceRgb8: r.sourceRgb8,
        normalizedSource: norm.encoded,
        fullSource: photo,
      );
    }))!;
    final before = (await tester.runAsync(() => app.repo.getSource(p.id)))!;
    await tester.pumpWidget(
      KanavellaApp(
        controller: app,
        home: ProjectScreen(projectId: p.id),
      ),
    );
    await _settle(tester);
    await tester.tap(find.byType(PopupMenuButton<String>));
    await _settle(tester, 2);
    await tester.tap(find.text('Change crop'));
    await _until(tester, () => find.text('1:1').evaluate().isNotEmpty, reason: 'kırpma ekranı açılmalı');
    expect(find.text('Keep the whole photo'), findsNothing, reason: 'mevcut projede yeniden sorulmaz');
    // Kare kadraj seç ve devam et (oran satırı yatay kayar).
    await tester.ensureVisible(find.text('1:1'));
    await tester.pump();
    await tester.tap(find.text('1:1'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Next'));
    await _until(tester, () => find.byType(SetupScreen).evaluate().isNotEmpty);
    final use = find.widgetWithText(FilledButton, 'Use this option');
    await _until(tester, () => use.evaluate().isNotEmpty && tester.widget<FilledButton>(use).onPressed != null, reason: 'desen üretilmeli');
    await tester.tap(use);
    await _until(tester, () => find.byType(SetupScreen).evaluate().isEmpty && find.byType(CropScreen).evaluate().isEmpty);
    await _settle(tester, 3);
    final (project, rev, source, full) = (await tester.runAsync(() async {
      final pr = (await app.repo.listProjects()).single;
      return (pr, (await app.repo.getRevision(pr.activeRevisionId))!, await app.repo.getSource(pr.id), await app.repo.getFullSource(pr.id));
    }))!;
    expect(project.revisionIds.length, 2);
    expect(project.name, 'Recrop');
    expect((rev.grid.width, rev.grid.height), (30, 30), reason: 'yeni kadraj kare');
    expect(rev.settings.crop!.width * 300, closeTo(rev.settings.crop!.height * 200, 1));
    expect(listEquals(source, before), isFalse, reason: 'kadraj yenilenmeli');
    expect(listEquals(full, photo), isTrue, reason: 'tam fotoğraf korunmalı');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await _settle(tester, 3);
  });

  testWidgets('Kırpma ekranı önceki kadrajla açılır', (tester) async {
    _phone(tester);
    final app = (await tester.runAsync(_app))!;
    final photo = encodePngRgba(buildDemoParrot(width: 300, height: 200));
    const crop = CropSpec(quarterTurns: 1, left: 0.1, top: 0.3, width: 0.6, height: 0.4);
    final c = (await tester.runAsync(() async {
      final p = await _project(app);
      final c = await ProjectController.open(app, p.id);
      c.rev.settings = GenerationSettings(cols: 6, rows: 4, crop: crop);
      return c;
    }))!;
    await tester.pumpWidget(
      KanavellaApp(
        controller: app,
        home: CropScreen(bytes: Uint8List.fromList(photo), fileName: '', existing: c),
      ),
    );
    await _until(tester, () => find.text('1:1').evaluate().isNotEmpty);
    // 200×300 (döndürülmüş) üzerinde 0.6×0.4 → 120×120: kare.
    expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '1:1')).selected, isTrue);
    await tester.tap(find.widgetWithText(FilledButton, 'Next'));
    await _until(tester, () => find.byType(SetupScreen).evaluate().isNotEmpty);
    final got = tester.widget<SetupScreen>(find.byType(SetupScreen)).crop!;
    expect(got.quarterTurns, 1);
    expect(got.left, closeTo(0.1, 0.005));
    expect(got.top, closeTo(0.3, 0.005));
    expect(got.width, closeTo(0.6, 0.005));
    expect(got.height, closeTo(0.4, 0.005));
    await tester.pumpWidget(const SizedBox());
    await _settle(tester, 3);
    c.dispose();
  });

  testWidgets('Veriler açılamazsa açıklama ve yeniden deneme gösterilir', (tester) async {
    var retries = 0;
    await tester.pumpWidget(StartupErrorApp(detail: 'disk full', onRetry: () async => retries++));
    await tester.pump();
    expect(find.textContaining('Kanavella could not open its data'), findsOneWidget);
    expect(find.text('disk full'), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(retries, 1);
  });
}
