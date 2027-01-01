import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/file_adapter.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/app/app_info.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/catalog/demo_names.dart';
import 'package:kanavella/domain/access.dart';
import 'package:kanavella/domain/csv_import.dart';
import 'package:kanavella/domain/entitlement.dart';
import 'package:kanavella/domain/inventory.dart';
import 'package:kanavella/domain/thread.dart';
import 'package:kanavella/l10n/gen/app_localizations.dart';
import 'package:kanavella/pattern_engine/demo_images.dart';
import 'package:kanavella/pattern_engine/engine.dart';
import 'package:kanavella/pattern_engine/image_input.dart';
import 'package:kanavella/presentation/screens/inventory_screen.dart';
import 'package:kanavella/presentation/screens/privacy_screen.dart';
import 'package:kanavella/presentation/screens/settings_screen.dart';
import 'package:kanavella/presentation/screens/setup_screen.dart';
import 'package:kanavella/presentation/widgets/common.dart';
import 'package:kanavella/presentation/widgets/grid_preview.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

import 'package:kanavella/app/privacy_html.dart';

/// Yayın hazırlığı: kullanıcının kendi renk listesi, gizlilik metni, sürüm tutarlılığı.
var _n = 0;

Future<AppController> _app([Database? db]) async {
  final app = AppController(
    repo: Repository(db ?? await databaseFactoryMemory.openDatabase('release-${_n++}')),
    engine: EngineRunner(),
    purchases: FakePurchaseGateway(delay: Duration.zero),
  );
  await app.init();
  app.entitlement = const Entitlement(owned: true); // ücretsiz liste 15 kayıtla sınırlı
  await app.setLocale(const Locale('en'));
  return app;
}

/// [n] renkli örnek kullanıcı listesi (uydurma marka).
CsvImportPreview _list(int n) {
  final b = StringBuffer('brand,code,name,hex\n');
  for (var i = 0; i < n; i++) {
    b.writeln('Mine,${'$i'.padLeft(3, '0')},C$i,${((i * 0x2F3B17 + 0x101010) & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}');
  }
  return previewCsv(b.toString());
}

class _CsvFiles extends FileAdapter {
  const _CsvFiles(this.csv);
  final String csv;
  @override
  Future<PickedFile?> pickCsv() async => PickedFile('list.csv', utf8.encode(csv));
}

void main() {
  group('kendi renk listesi', () {
    test('küçük liste demo kataloğu değiştirmez, yeterli liste kendiliğinden kaynak olur', () async {
      final app = await _app();
      expect(app.ownColors, isFalse);
      await app.applyCsvImport(_list(kOwnListDefaultMin - 1));
      expect(app.ownColors, isFalse);
      expect(app.colorThreads, same(demoCatalog.threads));
      await app.applyCsvImport(_list(kOwnListDefaultMin));
      expect(app.ownColors, isTrue);
      expect(app.colorThreads, hasLength(kOwnListDefaultMin));
      expect(app.colorThreads.any((t) => t.isDemo), isFalse);
    });

    test('seçim yeniden açılışta korunur; liste boşalınca demo kataloğa dönülür', () async {
      final db = await databaseFactoryMemory.openDatabase('release-${_n++}');
      final app = await _app(db);
      await app.applyCsvImport(_list(30));
      await app.setOwnColors(false);
      final again = await _app(db);
      expect(again.ownColors, isFalse);
      await again.setOwnColors(true);
      expect(again.ownColors, isTrue);
      for (final e in [...again.inventory]) {
        await again.removeInventory(e.key);
      }
      expect(again.ownColors, isFalse);
      expect(again.colorThreads, same(demoCatalog.threads));
    });

    test('"elimde var" kapalıyken satırlar yalnız renk listesi olur; var olan işaret korunur', () async {
      final app = await _app();
      await app.upsertInventory(const InventoryEntry(brand: 'Mine', code: '003', rgb: 0x123456, stockMeters: 7));
      await app.applyCsvImport(_list(30), owned: false);
      expect(app.ownedKeys, {'Mine|003'});
      expect(app.inventoryFor('Mine|003')!.stockMeters, 7);
      // Demo kaynakta sahip olunmayan liste renkleri "eldeki" aday sayılmaz.
      expect(app.extraOwnedThreads.map((t) => t.code), ['003']);
      await app.applyCsvImport(_list(30));
      expect(app.ownedKeys, hasLength(30));
    });

    testWidgets('kurulum ekranı listeden üretir, kaynak değişince yeniden üretir', (tester) async {
      tester.view.physicalSize = const Size(1200, 2600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final app = (await tester.runAsync(() async {
        final a = await _app();
        await a.applyCsvImport(_list(24), owned: false);
        return a;
      }))!;
      final img = buildDemoParrot(width: 60, height: 40);
      await tester.pumpWidget(
        KanavellaApp(
          controller: app,
          home: SetupScreen(
            source: img,
            encodedSource: encodePngRgba(img),
            crop: null,
            transparentMode: TransparentMode.empty,
            backgroundRgb: 0xFFFFFF,
            suggestedName: 'Own',
          ),
        ),
      );
      Future<void> settle(bool Function() ok) async {
        for (var i = 0; i < 400 && !ok(); i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(ok(), isTrue);
      }

      bool ready() => find.textContaining('Isolated').evaluate().isNotEmpty && find.byType(LinearProgressIndicator).evaluate().isEmpty;
      await settle(ready);
      expect(find.text('My list (24)'), findsOneWidget);
      // Liste dolu ama hiçbiri "elimde var" değil: "listen boş" denmez.
      expect(find.text(lookupAppLocalizations(const Locale('en')).noneOwnedHint, skipOffstage: false), findsOneWidget);
      expect(find.text(lookupAppLocalizations(const Locale('en')).inventoryEmptyHint, skipOffstage: false), findsNothing);
      // Seçenek kartı önizlemeyi sarar; altında üstünde boş alan bırakmaz.
      final preview = find.byType(GridPreview).first;
      final box = find.ancestor(of: preview, matching: find.byType(Center)).first;
      expect(tester.getSize(box).height, closeTo(tester.getSize(preview).height, 1));
      await tester.tap(find.text('Use this option'));
      await settle(() => app.projects.isNotEmpty);
      final rev = (await tester.runAsync(() => app.repo.getRevision(app.projects.single.activeRevisionId)))!;
      expect(rev.palette, isNotEmpty);
      expect(rev.palette.every((p) => p.thread.brand == 'Mine'), isTrue);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    test('1500 renklik listeyle üç seçenek de üretilir', () async {
      final app = await _app();

      expect(app.limits.maxInventory, AccessLimits.pro.maxInventory);
      await app.applyCsvImport(_list(1500), owned: false);
      final sw = Stopwatch()..start();
      final r = await app.engine
          .generate(
            PatternRequest(
              image: buildDemoParrot(),
              cols: 120,
              rows: 80,
              maxColors: 30,
              catalog: app.colorThreads,
              modes: const [PaletteMode.detailed, PaletteMode.economic],
              ownedKeys: app.ownedKeys,
            ),
          )
          .result;
      expect(r.values.every((p) => p.ok), isTrue);
      // ignore: avoid_print
      print('1500 renk: ${sw.elapsedMilliseconds} ms');
    });
  });

  group('gizlilik metni', () {
    test('web sayfası uygulamadaki metinle aynıdır', () {
      final html = File('web/privacy.html').readAsStringSync().replaceAll('\r\n', '\n');
      expect(html, buildPrivacyHtml((p) => File(p).readAsStringSync()), reason: 'dart run tool/make_privacy.dart çalıştır');
      expect(html, isNot(contains('http')), reason: 'üçüncü taraf kaynak yok');
    });

    test('ekrandaki bölümler web sayfasıyla aynı sırada', () async {
      for (final loc in AppLocalizations.supportedLocales) {
        final arb = jsonDecode(File('lib/l10n/app_${loc.languageCode}.arb').readAsStringSync()) as Map<String, Object?>;
        final l = await AppLocalizations.delegate.load(loc);
        final s = policySections(l);
        expect(s, hasLength(kPolicyKeys.length));
        for (var i = 0; i < s.length; i++) {
          expect(s[i].$1, arb[kPolicyKeys[i].$1]);
          expect(s[i].$2, (arb[kPolicyKeys[i].$2]! as String).replaceAll('{contact}', kSupportContact));
        }
      }
    });

    testWidgets('ayarlardan açılır ve sonuna kadar kaydırılır', (tester) async {
      final app = (await tester.runAsync(_app))!;
      await tester.pumpWidget(KanavellaApp(controller: app, home: const SettingsScreen()));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.scrollUntilVisible(find.text('Privacy policy'), 200, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(find.text('Privacy policy'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Privacy policy'));
      await tester.pumpAndSettle();
      expect(find.byType(PrivacyScreen), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Questions and changes'), 300, scrollable: find.byType(Scrollable).last);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  });

  test('demo renk adları dört dilde çevrilir, kullanıcı iplikleri değişmez', () {
    for (final lang in ['tr', 'de', 'es', 'pt']) {
      final names = {for (final t in demoCatalog.threads) threadName(t, lang)};
      expect(names, hasLength(demoCatalog.threads.length), reason: '$lang: adlar ayırt edilebilir');
    }
    ThreadColor byName(String n) => demoCatalog.threads.firstWhere((t) => t.name == n);
    expect(threadName(byName('Soft Teal 3'), 'tr'), 'Mat petrol 3');
    expect(threadName(byName('Soft Indigo 2'), 'tr'), 'Mat çivit 2');
    expect(threadName(byName('Red 1'), 'de'), 'Rot 1');
    expect(threadName(byName('Warm gray 2'), 'es'), 'Gris cálido 2');
    expect(threadName(byName('Soft Blue 1'), 'en'), 'Soft Blue 1');
    expect(threadName(const ThreadColor(brand: 'Mine', code: '1', name: 'Red 1', rgb: 0), 'tr'), 'Red 1');
  });

  test('demo kataloğun yeni sürümü eski kodların rengini değiştirmez', () {
    expect(demoCatalog.byKey('Kanavella Demo|K001')!.rgb, 0xFFFFFF);
    final first = [
      for (final t in demoCatalog.threads)
        if (int.parse(t.code.substring(1)) <= 164) t.rgb,
    ];
    expect(first, hasLength(164));
    // demo-1 renklerinin sıralı özeti (FNV-1a).
    expect(first.fold<int>(0x811C9DC5, (h, c) => ((h ^ c) * 0x01000193) & 0xFFFFFFFF), 3892039802);
    expect(demoCatalog.threads.length, greaterThan(300));
    expect({for (final t in demoCatalog.threads) t.rgb}, hasLength(demoCatalog.threads.length));
  });

  testWidgets('CSV bildirimi kendiliğinden kapanır ve ücretsiz sınırı söyler; geri alma başlıkta kalır', (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final b = StringBuffer('brand,code,name,hex\n');
    for (var i = 10; i < 30; i++) {
      b.writeln('Mine,$i,C$i,1010$i');
    }
    final app = (await tester.runAsync(() async {
      final a = AppController(
        repo: Repository(await databaseFactoryMemory.openDatabase('release-${_n++}')),
        engine: EngineRunner(),
        files: _CsvFiles(b.toString()),
        purchases: FakePurchaseGateway(delay: Duration.zero),
      );
      await a.init();
      await a.setLocale(const Locale('en'));
      return a;
    }))!;
    await tester.pumpWidget(KanavellaApp(controller: app, home: const InventoryScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Import CSV'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    for (var i = 0; i < 40 && app.inventory.isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 10));
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(app.inventory, hasLength(15));
    expect(find.descendant(of: find.byType(SnackBar), matching: find.textContaining('15 of 15')), findsOneWidget);
    // Süre sayacı giriş animasyonundan sonraki çizimde başlar.
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
    await tester.tap(find.byTooltip('Undo bulk change'));
    for (var i = 0; i < 40 && app.inventory.isNotEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(app.inventory, isEmpty);
  });

  test('iOS fotoğraf izinlerinin metni beş dilde var; Portekizce hitap uygulamayla aynı', () {
    String read(String p) => File(p).readAsStringSync().replaceAll('\r', '');
    final plist = read('ios/Runner/Info.plist');
    final keys = [for (final m in RegExp(r'<key>(NS\w+UsageDescription)</key>').allMatches(plist)) m[1]!];
    // Paylaşma penceresindeki "Görüntüyü Kaydet" ve "Videoyu Kaydet" ekleme iznini ister; metni yoksa iOS uygulamayı kapatır.
    expect(keys, unorderedEquals(['NSPhotoLibraryUsageDescription', 'NSPhotoLibraryAddUsageDescription']));
    for (final lang in ['en', 'tr', 'de', 'es', 'pt']) {
      final strings = read('ios/Runner/$lang.lproj/InfoPlist.strings');
      for (final key in keys) {
        final text = RegExp('"$key" = "([^"]+)";').firstMatch(strings)?[1];
        expect(text, isNotNull, reason: '$lang $key');
        if (lang == 'en') expect(plist, contains('<string>$text</string>'));
        // Uygulama Portekizcede "você/seu" kullanır; "tu" biçimi karışmasın.
        if (lang == 'pt') expect(text, isNot(matches(RegExp(r'\b(teu|tua|tens|escolheste)\b'))));
      }
    }
  });

  testWidgets('ilerleme yüzdesi her ekranda aynı biçimde ve bitmeden %100 olmaz', (tester) async {
    final out = <String>[];
    for (final loc in const [Locale('en'), Locale('tr')]) {
      await tester.pumpWidget(
        MaterialApp(
          locale: loc,
          localizationsDelegates: kAppLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (c) {
              out.addAll([
                for (final f in [0.0, 0.123, 0.5, 0.9999, 1.0]) progressLabel(c, f),
              ]);
              return const SizedBox();
            },
          ),
        ),
      );
    }
    expect(out, [
      '0% done',
      '12.3% done',
      '50% done',
      '99.9% done',
      '100% done',
      '%0 tamamlandı',
      '%12,3 tamamlandı',
      '%50 tamamlandı',
      '%99,9 tamamlandı',
      '%100 tamamlandı',
    ]);
  });

  test('sürüm: pubspec ile uygulamada gösterilen aynı', () {
    final v = RegExp(r'^version: (\S+)\+(\d+)$', multiLine: true).firstMatch(File('pubspec.yaml').readAsStringSync().replaceAll('\r', ''))!;
    expect(v[1], kAppVersion);
    expect(kVersionText, kAppVersion, reason: 'deneme derlemesi etiketi yalnız android-apk.yml ile gelir');
    expect(int.parse(v[2]!), greaterThan(0));
  });
}
