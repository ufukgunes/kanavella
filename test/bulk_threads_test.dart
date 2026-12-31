import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/app/project_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/entitlement.dart';
import 'package:kanavella/domain/csv_import.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/inventory.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/domain/thread.dart';
import 'package:kanavella/domain/thread_codes.dart';
import 'package:kanavella/presentation/screens/bulk_threads_screen.dart';
import 'package:kanavella/presentation/screens/inventory_screen.dart';
import 'package:kanavella/presentation/screens/materials_tab.dart';
import 'package:kanavella/presentation/widgets/common.dart' show NoticeBox, OneLineLabel;
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' hide Finder;

/// Toplu iplik girişi (şartname §13 E23: K36). Marka ve kodlar uydurmadır.
var _n = 0;

const _brand = 'Mavi Kedi';

ThreadColor _own(String code, {String brand = _brand, String name = '', int rgb = 0x336699}) => ThreadColor(brand: brand, code: code, name: name, rgb: rgb);

List<ThreadColor> _demo(int from, int to) => demoCatalog.threads.sublist(from, to);

Future<AppController> _app({bool pro = false, String lang = 'tr', Repository? repo}) async {
  final a = AppController(
    repo: repo ?? Repository(await databaseFactoryMemory.openDatabase('bulk-${_n++}')),
    engine: EngineRunner(),
    purchases: FakePurchaseGateway(delay: Duration.zero),
  );
  await a.init();
  await a.setLocale(Locale(lang));
  if (pro) a.entitlement = const Entitlement(owned: true);
  return a;
}

Future<void> _until(WidgetTester tester, bool Function() done, {String? reason}) async {
  for (var i = 0; i < 1000 && !done(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(done(), isTrue, reason: reason);
  await tester.pump();
}

Future<void> _show(WidgetTester tester, AppController app, {Widget home = const BulkThreadsScreen(), Size size = const Size(390, 844), double text = 1}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(KanavellaApp(controller: app, home: home));
  await tester.pumpAndSettle();
}

/// Görünmüyorsa [f]'e kaydırır; liste tembel olduğundan uzaktaki öğe henüz kurulmamış olabilir.
Future<void> _reach(WidgetTester tester, Finder f) async {
  if (f.hitTestable().evaluate().isNotEmpty) return;
  if (f.evaluate().isEmpty) {
    final list = find.byType(Scrollable).first;
    tester.state<ScrollableState>(list).position.jumpTo(0);
    await tester.pumpAndSettle();
    if (f.evaluate().isEmpty) await tester.scrollUntilVisible(f, 150, scrollable: list);
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await _reach(tester, f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// Ekranı kapatır; bekleyen bildirim süreleri dolsun.
Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 10));
}

Finder _cell(String code) => find.descendant(of: find.byType(SliverGrid), matching: find.text(code));

bool _enabled(WidgetTester tester, String label) =>
    tester.widget<ButtonStyleButton>(find.ancestor(of: find.text(label), matching: find.bySubtype<ButtonStyleButton>()).last).enabled;

String _codes(ThreadCodes r) => '${r.found.join(' ')} | ${[for (final u in r.unknown) '${u.code}/${u.name}/${u.rgb?.toRadixString(16) ?? '-'}'].join(' ')}';

void main() {
  group('K36 kod çözme', () {
    final known = [for (final t in demoCatalog.threads) t.code];

    test('Ayırıcılar, büyük/küçük harf, baştaki sıfır ve tekrarlar', () {
      for (final text in [
        'K001, K002, K010',
        'k1 k2 k10',
        'K001;K002;\n\nK010',
        '- K001\n- K002\n• K010',
        'K001\tK002\tK010\r\n',
        'K1, k001 K2 K10 K10',
        '(K001) "K002" K010.',
      ]) {
        expect(_codes(readThreadCodes(text, known)), 'K001 K002 K010 | ', reason: text);
      }
      expect(_codes(readThreadCodes('  \n, ;', known)), ' | ');
    });

    test('Aralıklar: iki uç da içindedir; listede olmayan aralık bulunamadı sayılır', () {
      for (final text in ['K004-K006', 'k4-6', 'K004 - K006', 'K004–K006', 'K004—6']) {
        expect(_codes(readThreadCodes(text, known)), 'K004 K005 K006 | ', reason: text);
      }
      expect(_codes(readThreadCodes('K006-K004', known)), ' | K006-K004//-');
      expect(_codes(readThreadCodes('K900-K910', known)), ' | K900-K910//-');
    });

    test('Kodun kendisinde tire varsa aralık sanılmaz', () {
      const own = ['A-1', 'A-2', 'A-3', '10-20', '10', '15', '20'];
      expect(_codes(readThreadCodes('a-1 10-20', own)), 'A-1 10-20 | ');
      expect(_codes(readThreadCodes('A-1-A-3', own)), 'A-1 A-2 A-3 | ');
      expect(_codes(readThreadCodes('15-20', own)), '15 20 | ');
    });

    test('Baştaki sıfırın ayırdığı kodlar: yalnız aynen yazılan bulunur', () {
      const own = ['1', '01', '002'];
      expect(_codes(readThreadCodes('1 2', own)), '1 002 | ');
      expect(_codes(readThreadCodes('01', own)), '01 | ');
      expect(_codes(readThreadCodes('0001', own)), ' | 0001//-');
    });

    test('Tablodan yapıştırılan satır: kod, ad ve renk; marka sözcüğü kod sayılmaz', () {
      final r = readThreadCodes('Mavi Kedi A1 Koyu Gri #1A1A1A\nMavi Kedi\tA2\tGece\t(#aabbcc)\nA3 #zzzzzz\nKrem', const ['A9'], brand: _brand);
      expect(_codes(r), ' | A1/Koyu Gri/1a1a1a A2/Gece/aabbcc A3/zzzzzz/- Krem//-');
      // Sütunlar sekmeyle ayrılmışsa addaki sayı, virgül ve tire kod sanılmaz.
      final table = readThreadCodes('Mavi Kedi\tB1\tGri 2, koyu - mat\t#333333\t8\nB2\t\t#444444\na9\tEski\t#555555\nB3\tB4\tB5', const ['A9'], brand: _brand);
      expect(_codes(table), 'A9 | B1/Gri 2, koyu - mat/333333 B2//444444 B3//- B4//- B5//-');
      expect(_codes(readThreadCodes('A9 Eski ad #112233, A9', const ['A9'])), 'A9 | ', reason: 'bilinen kodun rengi değişmez');
      expect(_codes(readThreadCodes('#310, #321 #0F0F0F #15', const ['321'])), '321 | 310//- 15//-', reason: '"#310" renk değil koddur');
      expect(_codes(readThreadCodes('#1A1A1A', const [])), ' | 1A1A1A//-', reason: 'kodu olmayan renk sessizce atılmaz');
      expect(readThreadCodes('A|1', const []).unknown.map((u) => u.code), everyElement(isNot(contains('|'))));
    });

    test('Katalogdaki her kod kendisini bulur', () {
      expect(readThreadCodes(known.join(' '), known).found, known);
      expect(readThreadCodes('${known.first}-${known.last}', known).found, unorderedEquals(known));
    });
  });

  group('K36 kayıt', () {
    test('Toplu işaret: değişenler sayılır, var olan bilgiler korunur, geri alınınca önceki hâl döner', () async {
      final a = await _app();
      final t = _demo(0, 4);
      await a.upsertInventory(InventoryEntry(brand: t[0].brand, code: t[0].code, owned: false, stockMeters: 12));
      await a.upsertInventory(InventoryEntry(brand: t[1].brand, code: t[1].code));
      expect(a.canUndoBulk, isFalse);
      expect(await a.setOwned(t, owned: true), 3, reason: 'biri zaten işaretliydi');
      expect(a.ownedKeys, {for (final x in t) x.key});
      expect(a.inventoryFor(t[0].key)!.stockMeters, 12);
      expect(await a.setOwned(t, owned: true), 0);

      // Aradaki tek dokunuş geri almaya karışmaz.
      final other = _demo(9, 10).single;
      await a.setOwned([other], owned: true);
      expect(a.canUndoBulk, isTrue);
      await a.undoBulkChange();
      expect(a.canUndoBulk, isFalse);
      expect(a.ownedKeys, {t[1].key, other.key});
      expect(a.inventory, hasLength(3));
      expect(a.inventoryFor(t[0].key)!.stockMeters, 12);
    });

    test('İşaret kalkınca: bilgisi olmayan katalog kaydı silinir, bilgisi olan ve kendi ipliğin kalır', () async {
      final a = await _app();
      final t = _demo(0, 2);
      await a.setOwned([...t, _own('A1')], owned: true);
      await a.upsertInventory(a.inventoryFor(t[1].key)!.copyWith(unitPrice: 2));
      expect(await a.setOwned([...t, _own('A1')], owned: false), 3);
      expect(a.inventoryFor(t[0].key), isNull);
      expect(a.inventoryFor(t[1].key)!.owned, isFalse);
      expect(a.userThreads.single.rgb, 0x336699);
      expect(a.ownedKeys, isEmpty);
    });

    test('Ücretsiz sınır: aşılacaksa hiçbiri yazılmaz; art arda gelen istekler de sınırı aşmaz', () async {
      final a = await _app();
      expect(await a.setOwned(_demo(0, 16), owned: true), isNull);
      expect(a.inventory, isEmpty);
      expect(await a.setOwned(_demo(0, 14), owned: true), 14);
      final r = await Future.wait([
        for (final t in _demo(14, 17)) a.setOwned([t], owned: true),
      ]);
      expect(r, [1, null, null]);
      expect(a.inventory, hasLength(15));
      expect(await a.setOwned(_demo(0, 15), owned: true), 0, reason: 'yeni kayıt yoksa sınır engel değildir');
      a.entitlement = const Entitlement(owned: true);
      expect(await a.setOwned(demoCatalog.threads, owned: true), demoCatalog.threads.length - 15);
    });

    test('Kayıtlar kalıcıdır; kendi ipliğin rengi ve adı saklanır, CSV geri alması da aynı yoldan çalışır', () async {
      final repo = Repository(await databaseFactoryMemory.openDatabase('bulk-${_n++}'));
      final a = await _app(repo: repo);
      await a.setOwned([_own('A1', name: 'Gece'), ..._demo(0, 1)], owned: true);
      final b = await _app(repo: repo);
      expect(b.userThreads.single, _own('A1'));
      expect(b.userThreads.single.name, 'Gece');
      expect(b.inventoryFor(_demo(0, 1).single.key)!.rgb, isNull, reason: 'katalog rengi kayda kopyalanmaz');
      await b.applyCsvImport(previewCsv('brand,code,name,hex\n$_brand,A1,Yeni,#ff0000\n$_brand,A2,,#00ff00'));
      expect([for (final t in b.userThreads) (t.code, t.rgb)], [('A1', 0xff0000), ('A2', 0x00ff00)]);
      await b.undoBulkChange();
      expect([for (final t in b.userThreads) (t.code, t.rgb)], [('A1', 0x336699)]);
    });
  });

  group('K36 ekran', () {
    testWidgets('Renge dokununca işaretlenir, bir daha dokununca kalkar; ekran okuyucuya adı ve durumu söylenir', (tester) async {
      final semantics = tester.ensureSemantics();
      final app = (await tester.runAsync(_app))!;
      await _show(tester, app);
      final t = demoCatalog.threads.first;
      final node = find.bySemanticsLabel(RegExp('^${t.code} · .+'));
      expect(tester.getSemantics(node), isSemantics(hasCheckedState: true, isChecked: false, hasTapAction: true));
      expect(find.text('Elimde: 0 / ${demoCatalog.threads.length}'), findsOneWidget);
      await _tap(tester, _cell(t.code));
      await _until(tester, () => app.ownedKeys.contains(t.key));
      expect(tester.getSemantics(node), isSemantics(hasCheckedState: true, isChecked: true));
      expect(find.text('Elimde: 1 / ${demoCatalog.threads.length}'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing, reason: 'tek dokunuş görünür, bildirim gerekmez');
      await _tap(tester, _cell(t.code));
      await _until(tester, () => app.inventory.isEmpty);
      semantics.dispose();
      await _close(tester);
    });

    testWidgets('Yazılan kodlar işaretlenir; bulunamayan kutuda kalır ve ne yapılacağı yazılır; geri alınır', (tester) async {
      final app = (await tester.runAsync(_app))!;
      await _show(tester, app);
      expect(_enabled(tester, 'Kodları işaretle'), isFalse);
      await tester.enterText(find.byType(TextField), 'k1, K003-K005 310');
      await tester.pump();
      await _tap(tester, find.text('Kodları işaretle'));
      await _until(tester, () => app.inventory.length == 4);
      await tester.pumpAndSettle();
      expect([for (final e in app.inventory) e.code], ['K001', 'K003', 'K004', 'K005']);
      expect(find.text('4 iplik işaretlendi'), findsOneWidget);
      expect(find.textContaining('Bu renk listesinde yok: 310'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, '310');
      await tester.tap(find.widgetWithText(SnackBarAction, 'Geri al'));
      await _until(tester, () => app.inventory.isEmpty);
      await _close(tester);
    });

    testWidgets('Başka marka: rengi yazılan kod hemen, yazılmayan kod rengi seçilince eklenir', (tester) async {
      final app = (await tester.runAsync(_app))!;
      await _show(tester, app);
      await _tap(tester, find.text('Başka marka'));
      expect(_enabled(tester, 'Uygula'), isFalse);
      await tester.enterText(find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)), ' Mavi|Kedi ');
      await tester.pump();
      await _tap(tester, find.text('Uygula'));
      expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, _brand)).selected, isTrue);
      expect(find.byType(SliverGrid), findsOneWidget);
      expect(_cell('K001'), findsNothing);

      await tester.enterText(find.byType(TextField), 'A1 Gece #1A1A1A\nA2 Kiraz\nA3');
      await tester.pump();
      await _tap(tester, find.text('Kodları işaretle'));
      await _until(tester, () => app.inventory.length == 1);
      await tester.pumpAndSettle();
      expect(find.text('Rengi seçilecek kodlar (2)'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);

      await _tap(tester, find.widgetWithText(InputChip, 'A2'));
      expect(find.text('A2 için renk seç'), findsOneWidget);
      expect(_enabled(tester, 'Kaydet'), isFalse, reason: 'seçilmemiş renk kaydedilmez');
      final hex = find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField));
      await tester.enterText(hex, '#C0203');
      await tester.pump();
      expect(_enabled(tester, 'Kaydet'), isFalse);
      await tester.enterText(hex, '#C0203A');
      await tester.pump();
      await _tap(tester, find.text('Kaydet'));
      await _until(tester, () => app.inventory.length == 2);
      await tester.pumpAndSettle();
      expect(app.userThreads.last, _own('A2', rgb: 0xC0203A));
      expect(app.userThreads.last.name, 'Kiraz');

      await tester.enterText(find.byType(TextField), 'a3 #20A060 A4');
      await tester.pump();
      await _tap(tester, find.text('Kodları işaretle'));
      await _until(tester, () => app.inventory.length == 3);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(InputChip, 'A3'), findsNothing, reason: 'rengi yazılınca beklemekten çıkar');
      await _tap(tester, find.byTooltip('Sil'));
      expect(find.textContaining('Rengi seçilecek'), findsNothing);
      expect(_cell('A1'), findsOneWidget);

      // Yeniden açılınca kendi markası seçili gelir; adı farklı yazılınca ikinci marka oluşmaz.
      await _show(tester, app);
      expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, _brand)).selected, isTrue);
      await _tap(tester, find.widgetWithText(ChoiceChip, 'Kanavella Demo'));
      await _tap(tester, find.text('Başka marka'));
      await tester.enterText(find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)), 'MAVI KEDI');
      await tester.pump();
      await _tap(tester, find.text('Uygula'));
      expect(find.byType(ChoiceChip), findsNWidgets(2));
      expect(_cell('A1'), findsOneWidget);
      await _close(tester);
    });

    testWidgets('Renk penceresi: sürgü kodu yazar, yazılan kod sürgüyü taşır', (tester) async {
      final app = (await tester.runAsync(_app))!;
      await tester.runAsync(() => app.setOwned([_own('A1', rgb: 0x808080)], owned: true));
      await _show(tester, app, home: const InventoryScreen());
      await _tap(tester, find.text('$_brand A1'));
      await _tap(tester, find.text('A1 için renk seç'));
      final dialog = find.byType(AlertDialog).last;
      final hex = find.descendant(of: dialog, matching: find.byType(TextField));
      Slider slider(int i) => tester.widget<Slider>(find.descendant(of: dialog, matching: find.byType(Slider)).at(i));
      expect(tester.widget<TextField>(hex).controller!.text, '#808080');
      await tester.enterText(hex, '#00FF00');
      await tester.pump();
      expect((slider(0).value, slider(1).value, slider(2).value), (120, 100, 50));
      slider(0).onChanged!(240);
      await tester.pump();
      expect(tester.widget<TextField>(hex).controller!.text, '#0000FF');
      slider(2).onChanged!(100);
      await tester.pump();
      slider(2).onChanged!(50);
      await tester.pump();
      expect(tester.widget<TextField>(hex).controller!.text, '#0000FF', reason: 'beyazdan dönünce renk tonu kaybolmaz');
      await _tap(tester, find.descendant(of: dialog, matching: find.text('Kaydet')));
      await _tap(tester, find.text('Kaydet'));
      await _until(tester, () => app.userThreads.single.rgb == 0x0000FF);
      await _close(tester);
    });

    testWidgets('Tümünü işaretle ve kaldır; ücretsiz sınırda ödeme ekranı açılır, hiçbir şey değişmez', (tester) async {
      final app = (await tester.runAsync(_app))!;
      await _show(tester, app);
      expect(find.text('Ücretsiz liste: 0 / 15'), findsOneWidget);
      await tester.tap(find.text('Tümünü işaretle'));
      await _until(
        tester,
        () => find.byType(BulkThreadsScreen).evaluate().isEmpty || ModalRoute.of(tester.element(find.byType(BulkThreadsScreen)))?.isCurrent != true,
      );
      expect(app.inventory, isEmpty);

      app.entitlement = const Entitlement(owned: true);
      await _show(tester, app);
      expect(find.textContaining('Ücretsiz liste'), findsNothing);
      await _tap(tester, find.text('Tümünü işaretle'));
      await _until(tester, () => app.ownedKeys.length == demoCatalog.threads.length);
      await tester.pumpAndSettle();
      expect((_enabled(tester, 'Tümünü işaretle'), _enabled(tester, 'İşaretleri kaldır')), (false, true));
      await _tap(tester, find.text('İşaretleri kaldır'));
      await _until(tester, () => app.inventory.isEmpty);
      await tester.pumpAndSettle();
      expect(find.text('${demoCatalog.threads.length} ipliğin işareti kaldırıldı'), findsOneWidget);
      await _tap(tester, find.byTooltip('Toplu değişikliği geri al'));
      await _until(tester, () => app.ownedKeys.length == demoCatalog.threads.length);
      await _close(tester);
    });

    testWidgets('İpliklerim ekranından açılır', (tester) async {
      final app = (await tester.runAsync(_app))!;
      await _show(tester, app, home: const InventoryScreen());
      await _tap(tester, find.text('Toplu ekle'));
      expect(find.byType(BulkThreadsScreen), findsOneWidget);
      await _close(tester);
    });

    testWidgets('Malzemeler: eksik renklerin hepsi tek dokunuşla işaretlenir ve geri alınır', (tester) async {
      final own = _own('A1');
      final c = (await tester.runAsync(() async {
        final a = await _app();
        final g = PatternGrid(6, 4);
        for (var i = 0; i < g.length; i++) {
          g.cells[i] = i % 3;
        }
        final p = await a.createProject(
          name: 'Lale',
          kind: ProjectKind.text,
          grid: g,
          palette: [..._demo(0, 2), own],
          settings: const GenerationSettings(cols: 6, rows: 4),
        );
        return ProjectController.open(a, p.id);
      }))!;
      final app = c.app;
      await _show(
        tester,
        app,
        home: Scaffold(body: MaterialsTab(controller: c)),
      );
      expect(find.text('Eksik kodlar (3)'), findsOneWidget);
      await _tap(tester, find.text('Hepsi elimde'));
      await _until(tester, () => app.ownedKeys.length == 3);
      await tester.pumpAndSettle();
      expect(find.text('Hepsi elimde'), findsNothing);
      expect(app.userThreads.single, own, reason: 'katalogda olmayan ipliğin rengi kaybolmaz');
      await tester.tap(find.widgetWithText(SnackBarAction, 'Geri al'));
      await _until(tester, () => app.inventory.isEmpty);
      await tester.pumpAndSettle();
      expect(find.text('Hepsi elimde'), findsOneWidget);
      await _close(tester);
      c.dispose();
    });

    for (final lang in ['tr', 'en', 'de', 'es', 'pt']) {
      testWidgets('K16: 320 × 568, 2× yazı ($lang) ve geniş ekran', (tester) async {
        final app = (await tester.runAsync(() => _app(lang: lang)))!;
        await tester.runAsync(() => app.setOwned([..._demo(0, 3), _own('UZUN-KOD-12345')], owned: true));
        Future<void> type(String text) async {
          await _reach(tester, find.byType(TextField));
          await tester.enterText(find.byType(TextField), text);
          await tester.pump();
          await _tap(tester, find.byIcon(Icons.playlist_add_check));
        }

        await _show(tester, app, home: const InventoryScreen(), size: const Size(320, 568), text: 2);
        final fab = tester.getRect(find.byType(FloatingActionButton)).deflate(8);
        final label = tester.getRect(find.descendant(of: find.byType(FloatingActionButton), matching: find.byType(OneLineLabel)));
        expect(fab.left <= label.left && label.right <= fab.right && fab.left >= 0, isTrue, reason: '$fab $label');
        await _show(tester, app, size: const Size(320, 568), text: 2);
        await type('A1 A2 A3');
        await _reach(tester, find.widgetWithText(InputChip, 'A1'));
        expect(find.byType(InputChip), findsNWidgets(3));
        await _tap(tester, find.byType(InputChip).first);
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(tester.takeException(), isNull);
        await _tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextButton)));
        await _reach(tester, _cell('UZUN-KOD-12345'));
        expect(tester.takeException(), isNull);

        await _tap(tester, find.widgetWithText(ChoiceChip, 'Kanavella Demo'));
        await type('X1 X2');
        await _reach(tester, find.byType(NoticeBox));
        for (final r in tester.renderObjectList<RenderParagraph>(
          find.descendant(of: find.byWidgetPredicate((w) => w is RawChip || w is ButtonStyleButton), matching: find.byType(RichText)),
        )) {
          expect(r.didExceedMaxLines, isFalse, reason: 'kesilen yazı: ${r.text.toPlainText()}');
        }
        await _reach(tester, _cell('K009'));
        expect(tester.takeException(), isNull);

        tester.view.physicalSize = const Size(1180, 820) * 2;
        tester.platformDispatcher.textScaleFactorTestValue = 1;
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await _close(tester);
      });
    }
  });
}
