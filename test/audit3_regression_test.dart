import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/app/project_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/csv_import.dart';
import 'package:kanavella/domain/entitlement.dart';
import 'package:kanavella/domain/fabric.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/inventory.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/pattern_engine/cleanup.dart';
import 'package:kanavella/pattern_engine/color_science.dart';
import 'package:kanavella/pattern_engine/demo_images.dart';
import 'package:kanavella/pattern_engine/engine.dart';
import 'package:kanavella/pattern_engine/image_input.dart';
import 'package:kanavella/pattern_engine/sampler.dart';
import 'package:kanavella/presentation/screens/project_screen.dart';
import 'package:kanavella/presentation/widgets/common.dart';
import 'package:kanavella/presentation/widgets/paywall.dart';
import 'package:kanavella/renderer/pattern_view.dart';
import 'package:kanavella/app/theme.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

/// Üçüncü denetim turunun (2026-12-29, şartnameye karşı bağımsız okuma) regresyon testleri.
var _n = 0;

Future<AppController> _app() async {
  final db = await databaseFactoryMemory.openDatabase('audit3-${_n++}');
  final app = AppController(
    repo: Repository(db),
    engine: EngineRunner(),
    purchases: FakePurchaseGateway(delay: Duration.zero),
  );
  await app.init();
  await app.setLocale(const Locale('en'));
  return app;
}

PatternGrid _grid(List<String> rows) {
  final g = PatternGrid(rows.first.length, rows.length);
  for (var y = 0; y < rows.length; y++) {
    for (var x = 0; x < rows[y].length; x++) {
      final ch = rows[y][x];
      g.cells[g.index(x, y)] = ch == '.' ? kEmptyCell : int.parse(ch);
    }
  }
  return g;
}

double _dE(int a, int b) => deltaE00Lab(rgbIntToLab(a), rgbIntToLab(b));

Float64List _labOf(List<int> rgbs) {
  final out = Float64List(rgbs.length * 3);
  for (var i = 0; i < rgbs.length; i++) {
    final l = rgbIntToLab(rgbs[i]);
    out.setAll(i * 3, [l.l, l.a, l.b]);
  }
  return out;
}

void main() {
  group('Palet', () {
    test('Ekonomik: elde iplik yok ve yeni kod izni 0 ise çökmez, eksikliği bildirir; diğer seçenekler üretilir', () {
      final req = PatternRequest(
        image: buildDemoParrot(width: 30, height: 20),
        cols: 12,
        rows: 8,
        maxColors: 6,
        catalog: demoCatalog.threads,
        modes: const [PaletteMode.detailed, PaletteMode.economic, PaletteMode.owned],
        economicNewLimit: 0,
      );
      final out = generatePatterns(req);
      expect(out[PaletteMode.detailed]!.ok, isTrue);
      expect(out[PaletteMode.economic]!.ok, isFalse);
      expect(out[PaletteMode.economic]!.error, PaletteError.inventoryEmpty);
      expect(out[PaletteMode.owned]!.error, PaletteError.inventoryEmpty);
    });

    test('Ekonomik: elde iplik varsa izin 0 iken yalnız eldekiler kullanılır', () {
      final owned = {demoCatalog.threads[3].key, demoCatalog.threads[90].key};
      final req = PatternRequest(
        image: buildDemoParrot(width: 30, height: 20),
        cols: 12,
        rows: 8,
        maxColors: 6,
        catalog: demoCatalog.threads,
        ownedKeys: owned,
        modes: const [PaletteMode.economic],
        economicNewLimit: 0,
      );
      final r = generatePatterns(req)[PaletteMode.economic]!;
      expect(r.ok, isTrue);
      expect(r.palette.every((p) => owned.contains(p.key)), isTrue);
    });
  });

  group('Temizleme', () {
    // 0 zemin (krem), 1 zeminden belirgin farklı (koyu), 2 zemine çok yakın bir ton.
    final lab = _labOf([0xFFF8F0, 0x493B3B, 0xFFF7EE]);

    test('Kaynak örnek yokken zeminden farklı tek ilmek (harf noktası) silinmez, yakın ton temizlenir', () {
      final dot = cleanupIsolated(grid: _grid(['000', '010', '000']), level: CleanupLevel.easy, sourceLab: null, paletteLab: lab);
      expect(dot.changedCount, 0, reason: 'İ, ö, ü noktaları ve noktalama korunmalı');
      final near = cleanupIsolated(grid: _grid(['000', '020', '000']), level: CleanupLevel.balanced, sourceLab: null, paletteLab: lab);
      expect(near.grid.at(1, 1), 0, reason: 'fark eşiğin altındaysa temizlenir');
    });

    test('İsim/tarih deseninde "Dengeli" temizlik harf noktalarını silmez', () async {
      final app = await _app();
      final t = demoCatalog.threads;
      final g = _grid(['00000', '00100', '00000', '00100', '00100', '00000']);
      final p = await app.createProject(
        name: 'i',
        kind: ProjectKind.text,
        grid: g,
        palette: [t[0], t[100]],
        settings: const GenerationSettings(cols: 5, rows: 6),
      );
      final c = await ProjectController.open(app, p.id);
      expect(c.rev.sourceRgb8, isNull);
      final dE = _dE(t[0].rgb, t[100].rgb);
      expect(dE, greaterThan(4), reason: 'test iplikleri belirgin farklı olmalı');
      expect(await c.runCleanup(CleanupLevel.easy), 0);
      expect(c.rev.grid.at(2, 1), 1);
      await c.flush();
      c.dispose();
    });

    test('Var olan koruma maskesi Pro olmadan da geçerlidir', () async {
      final app = await _app();
      expect(app.limits.protectMask, isFalse);
      final t = demoCatalog.threads;
      final g = _grid(['00000', '02000', '00000', '00020', '00000']);
      // 2 numaralı iplik zemine çok yakın olsun ki temizlik onu aday saysın.
      final near = t.skip(1).reduce((a, b) => _dE(t[0].rgb, a.rgb) <= _dE(t[0].rgb, b.rgb) ? a : b);
      expect(_dE(t[0].rgb, near.rgb), lessThan(4));
      final p = await app.createProject(
        name: 'm',
        kind: ProjectKind.text,
        grid: g,
        palette: [t[0], t[100], near],
        settings: const GenerationSettings(cols: 5, rows: 5),
      );
      final c = await ProjectController.open(app, p.id);
      c.rev.protect = BitMask(g.length)..[g.index(1, 1)] = true;
      await c.runCleanup(CleanupLevel.easy);
      expect(c.rev.grid.at(1, 1), 2, reason: 'korunan hücre değişmez');
      expect(c.rev.grid.at(3, 3), 0, reason: 'korunmayan aday temizlenir');
      await c.flush();
      c.dispose();
    });
  });

  group('Görsel küçültme', () {
    test('Saydam zemindeki şeklin kenarı koyulaşmaz (alfa ağırlıklı)', () {
      // 8 × 2: sol yarı sarı ve opak, sağ yarı tam saydam (0,0,0,0). 3 sütuna inince orta sütun iki bölgeyi karıştırır.
      final src = Uint8List(8 * 2 * 4);
      for (var y = 0; y < 2; y++) {
        for (var x = 0; x < 4; x++) {
          src.setAll((y * 8 + x) * 4, [255, 220, 0, 255]);
        }
      }
      final out = downscaleArea(src, 8, 2, 4, 3, 1);
      expect(out.pixels.sublist(0, 4), [255, 220, 0, 255]);
      expect(out.pixels.sublist(4, 7), [255, 220, 0], reason: 'yarı saydam kenar pikseli sarı kalmalı');
      expect(out.pixels[7], inInclusiveRange(125, 130), reason: 'alfa kapsamı kadar');
      expect(out.pixels.sublist(8, 12), [0, 0, 0, 0]);
    });

    test('Ortalama doğrusal ışıkta alınır; üç kanallı girdi de okunur', () {
      // Siyah-beyaz dama: gama uzayında ortalama 128, doğrusal ışıkta 188 olur.
      final rgb = Uint8List.fromList([0, 0, 0, 255, 255, 255, 255, 255, 255, 0, 0, 0]);
      final out = downscaleArea(rgb, 2, 2, 3, 1, 1);
      expect(out.pixels, [188, 188, 188, 255]);
    });

    test('Büyük kadraj küçültülürken saydam kenarlı sarı şekil koyu çerçeve almaz', () {
      const n = 1600;
      final px = Uint8List(n * n * 4);
      for (var y = 401; y < 1199; y++) {
        for (var x = 401; x < 1199; x++) {
          px.setAll((y * n + x) * 4, [255, 220, 0, 255]);
        }
      }
      final out = applyCrop(RgbaImage(n, n, px), const CropSpec());
      expect(out.width, kNormalizedMaxEdge);
      for (var i = 0; i < out.pixels.length; i += 4) {
        if (out.pixels[i + 3] == 0) continue;
        expect(out.pixels.sublist(i, i + 3), [255, 220, 0], reason: 'piksel ${i ~/ 4}');
      }
    });
  });

  group('İplik CSV', () {
    test('İşaretli onaltılık değer geçersiz renktir', () {
      expect(parseHexColor('-12345'), isNull);
      expect(parseHexColor('#+1234F'), isNull);
      expect(parseHexColor('#1a2B3c'), 0x1A2B3C);
      expect(parseHexColor('fa0'), 0xFFAA00);
      final p = previewCsv('brand,code,hex\nA,1,-12345\nA,2,#00ff00');
      expect(p.entries.single.code, '2');
      expect(p.issues.single.error, CsvRowError.badColor);
    });

    test('Tel sayısı boşsa çile kapasitesi bilinmiyor; 1 yazılırsa ayrılamayan ip', () {
      final p = previewCsv('brand,code,hex,lengthM,strands\nA,1,#000000,8,\nA,2,#000000,8,1\nA,3,#000000,8,6');
      expect(p.entries[0].skeinCapacityM, isNull, reason: 'kesin adet önerilmez');
      expect(p.entries[1].skeinCapacityM, 8);
      expect(p.entries[2].skeinCapacityM, 48);
    });

    test('Listede olan kayıt önizlemede sayılır; boş alanlar eldeki değeri silmez', () async {
      final app = await _app();
      await app.upsertInventory(
        const InventoryEntry(
          brand: 'A',
          code: '310',
          name: 'Black',
          rgb: 0x000000,
          stockMeters: 12,
          skeinLengthM: 8,
          skeinStrands: 6,
          unitPrice: 25,
          currency: 'TRY',
        ),
      );
      final p = previewCsv(
        'brand,code,name,hex,lengthM,strands,unitPrice,currency\nA,310,,#111111,,,,\nA,311,Grey,#888888,,,,',
        existingKeys: {for (final e in app.inventory) e.key},
      );
      expect(p.updates, 1);
      await app.applyCsvImport(p, owned: false);
      final e = app.inventory.firstWhere((e) => e.code == '310');
      expect(e.rgb, 0x111111, reason: 'CSV\'de dolu alan güncellenir');
      expect([e.name, e.stockMeters, e.skeinLengthM, e.skeinStrands, e.unitPrice, e.currency, e.owned], ['Black', 12, 8, 6, 25, 'TRY', true]);
      expect(e.skeinCapacityM, 48);
      expect(app.inventory.firstWhere((e) => e.code == '311').owned, isFalse);
      app.dispose();
    });
  });

  group('İlerleme günlüğü', () {
    test('Anahtarlar yeniden 1\'den başlasa da kapanmadan önceki işaretler geri gelir (K09)', () async {
      final app = await _app();
      final g = _grid(['0000', '0000', '0000']);
      final p = await app.createProject(
        name: 'k09',
        kind: ProjectKind.text,
        grid: g,
        palette: [demoCatalog.threads[0]],
        settings: const GenerationSettings(cols: 4, rows: 3),
      );
      var c = await ProjectController.open(app, p.id);
      for (var i = 0; i < 5; i++) {
        await c.toggleCell(i);
      }
      await c.flush();
      expect(await app.repo.pendingEventCount(c.rev.id), 0);
      // Veri dosyası sıkıştırılıp uygulama yeniden açılınca günlük anahtarları 1'den başlar; anlık görüntüde
      // ise önceki oturumun yüksek sıra numarası durur. Bu durumu doğrudan kur.
      c.rev.progressSeq = 1000;
      await app.repo.saveRevision(c.rev);
      c.dispose();

      c = await ProjectController.open(app, p.id);
      await c.toggleCell(7);
      await c.toggleCell(8);
      await c.toggleCell(0); // önceki oturumun işareti geri alındı
      // Zorla kapatma: flush yok, yalnız günlük kayıtları yazıldı.
      final again = await app.repo.getRevision(c.rev.id);
      expect(
        [
          for (var i = 0; i < 12; i++)
            if (again!.progress[i]) i,
        ],
        [1, 2, 3, 4, 7, 8],
      );
      // Sonraki anlık görüntü günlüğü boşaltır, hiçbir kayıt ikinci kez oynatılmaz.
      await c.flush();
      expect(await app.repo.pendingEventCount(c.rev.id), 0);
      final saved = await app.repo.getRevision(c.rev.id);
      expect(saved!.progress.countSet, 6);
      c.dispose();
    });
  });

  group('Ödeme ekranı', () {
    testWidgets('Başarılı satın almadan sonra yalnız ödeme sayfası kapanır, alttaki ekran açık kalır', (tester) async {
      tester.view.physicalSize = const Size(1080, 2200);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      final app = (await tester.runAsync(_app))!;
      late BuildContext inner;
      await tester.pumpWidget(
        KanavellaApp(
          controller: app,
          home: const Scaffold(body: Text('home')),
        ),
      );
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(
        nav.push(
          MaterialPageRoute<void>(
            builder: (_) => Builder(
              builder: (c) {
                inner = c;
                return const Scaffold(body: Text('second screen'));
              },
            ),
          ),
        ),
      );
      await _settle(tester, 3);
      PaywallChoice? result;
      unawaited(showPaywall(inner, reasons: const []).then((r) => result = r));
      await _settle(tester, 3);
      await tester.tap(find.byIcon(Icons.star_outline));
      await _settle(tester, 12);
      expect(app.isPro, isTrue);
      expect(result, PaywallChoice.purchased);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('second screen'), findsOneWidget, reason: 'ödeme sayfasının altındaki ekran kapanmamalı');
      await tester.pumpWidget(const SizedBox());
      app.dispose();
    });
  });

  group('Tek aktif proje', () {
    Future<Project> make(AppController app, String name, {bool sample = false}) => app.createProject(
      name: name,
      kind: ProjectKind.text,
      grid: _grid(['0000', '0000']),
      palette: [demoCatalog.threads[0]],
      settings: const GenerationSettings(cols: 4, rows: 2),
      isSample: sample,
    );

    test('Ücretsiz sürümde arşivdeki proje kilitlidir; aktif proje, örnek ve Pro kilitli değildir', () async {
      final app = await _app();
      final p = await make(app, 'a');
      final s = await make(app, 's', sample: true);
      var c = await ProjectController.open(app, p.id);
      expect(c.archiveLocked, isFalse);
      await app.setStatus(c.project, ProjectStatus.archived);
      c.project.status = ProjectStatus.archived;
      expect(c.archiveLocked, isTrue);
      c.project.status = ProjectStatus.completed;
      expect(c.archiveLocked, isTrue);
      app.entitlement = const Entitlement(owned: true);
      expect(c.archiveLocked, isFalse, reason: 'Pro sürümde proje kotası yok');
      c.dispose();
      app.entitlement = const Entitlement();
      c = await ProjectController.open(app, s.id);
      c.project.status = ProjectStatus.archived;
      expect(c.archiveLocked, isFalse, reason: 'örnekler hakkı kullanmaz');
      c.dispose();
      app.dispose();
    });

    testWidgets('Arşivdeki projede işaretleme kapalıdır, "Make active" ile açılır', (tester) async {
      tester.view.physicalSize = const Size(1080, 2200);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      final app = (await tester.runAsync(_app))!;
      final p = (await tester.runAsync(() => make(app, 'a')))!;
      await tester.runAsync(() => app.setStatus(p, ProjectStatus.archived));
      await tester.pumpWidget(
        KanavellaApp(
          controller: app,
          home: ProjectScreen(projectId: p.id, initialTab: ProjectTab.stitch),
        ),
      );
      await _settle(tester, 8);
      expect(find.textContaining('This project is in the archive'), findsOneWidget);
      expect(find.text('Mark'), findsNothing, reason: 'işaretleme kipi düğmesi gizli');
      final view = tester.widget<PatternView>(find.byType(PatternView));
      expect(view.pointerMode, PointerMode.move);
      view.onTap!(0);
      await _settle(tester, 2);
      final rev = (await tester.runAsync(() async => app.repo.getRevision((await app.repo.getProject(p.id))!.activeRevisionId)))!;
      expect(rev.progress.countSet, 0);
      await tester.tap(find.text('Make active'));
      await _settle(tester, 6);
      expect(find.textContaining('This project is in the archive'), findsNothing);
      expect(find.text('Mark'), findsOneWidget);
      expect(tester.widget<PatternView>(find.byType(PatternView)).pointerMode, PointerMode.mark);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('Geri dönüş noktası ve görünüm', () {
    test('Oturumun ilk işaretinden sonra bir kontrol noktası oluşur, sonrakilerde yenisi oluşmaz', () async {
      final app = await _app();
      final p = await app.createProject(
        name: 'cp',
        kind: ProjectKind.text,
        grid: _grid(['0000', '0000']),
        palette: [demoCatalog.threads[0]],
        settings: const GenerationSettings(cols: 4, rows: 2),
      );
      final c = await ProjectController.open(app, p.id);
      expect(await c.listCheckpoints(), isEmpty);
      await c.toggleCell(0);
      var cps = await c.listCheckpoints();
      expect(cps.map((e) => e.reason), ['firstChange']);
      expect(cps.single.revision.progress[0], isTrue, reason: 'ilk değişiklikten sonraki durum');
      await c.toggleCell(1);
      await c.markRow(1);
      cps = await c.listCheckpoints();
      expect(cps, hasLength(1));
      await c.flush();
      c.dispose();
      app.dispose();
    });

    testWidgets('Düğmeyle yapılan yakınlaştırma kaydedilir', (tester) async {
      tester.view.physicalSize = const Size(1080, 2200);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      final app = (await tester.runAsync(_app))!;
      final p = (await tester.runAsync(
        () => app.createProject(
          name: 'z',
          kind: ProjectKind.text,
          grid: _grid(['0000', '0000']),
          palette: [demoCatalog.threads[0]],
          settings: const GenerationSettings(cols: 4, rows: 2),
        ),
      ))!;
      await tester.pumpWidget(
        KanavellaApp(
          controller: app,
          home: ProjectScreen(projectId: p.id, initialTab: ProjectTab.stitch),
        ),
      );
      await _settle(tester, 8);
      final before = (await tester.runAsync(() => app.repo.getView(p.id)))!.scale;
      await tester.tap(find.byTooltip('Zoom out'));
      await tester.tap(find.byTooltip('Zoom out'));
      await _settle(tester, 4);
      final after = (await tester.runAsync(() => app.repo.getView(p.id)))!.scale;
      expect(after, isNot(before));
      expect(after, tester.widget<PatternView>(find.byType(PatternView)).viewport.scale);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('Kumaş ve arayüz', () {
    test('Alışveriş önerisi inçte de tam sayıya yukarı yuvarlanır', () {
      const f = FabricCalc(columns: 84, rows: 56, count: 14, marginCm: 5);
      expect([f.shoppingWidth(LengthUnit.cm), f.shoppingHeight(LengthUnit.cm)], [26, 21]);
      expect([f.shoppingWidth(LengthUnit.inch), f.shoppingHeight(LengthUnit.inch)], [10, 8], reason: '9,94 × 7,94 inç');
    });

    testWidgets('Uyarı kutusu yalnız renkle değil simgeyle de ayrılır; sürgü adını ve gerçek değerini okur', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Scaffold(
            body: Column(
              children: [
                const NoticeBox(text: 'info'),
                const NoticeBox(text: 'warn', warning: true),
                LabeledSlider(label: 'Colors', value: 12, min: 5, max: 50, divisions: 45, onChanged: (_) {}),
              ],
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.info_outline), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      final node = tester.getSemantics(find.byType(Slider)).getSemanticsData();
      expect(node.label, startsWith('Colors'));
      expect(node.value, '12');
      expect(node.increasedValue, '13');
      handle.dispose();
    });
  });
}

Future<void> _settle(WidgetTester tester, [int rounds = 6]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await tester.pump(const Duration(milliseconds: 400));
  }
}
