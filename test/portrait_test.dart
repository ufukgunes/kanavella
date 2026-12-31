import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/entitlement.dart';
import 'package:kanavella/domain/focus_region.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/portrait.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/pattern_engine/cleanup.dart' show isIsolated;
import 'package:kanavella/pattern_engine/demo_images.dart';
import 'package:kanavella/pattern_engine/engine.dart';
import 'package:kanavella/pattern_engine/image_input.dart';
import 'package:kanavella/pattern_engine/portrait.dart';
import 'package:kanavella/pattern_engine/thread_match.dart';
import 'package:kanavella/presentation/screens/crop_screen.dart';
import 'package:kanavella/presentation/screens/portrait_screen.dart';
import 'package:kanavella/presentation/screens/project_screen.dart';
import 'package:kanavella/presentation/screens/setup_screen.dart';
import 'package:kanavella/presentation/widgets/portrait_paint.dart';
import 'package:kanavella/storage/backup.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' hide Finder;

/// K37: portre şablonu. Biçimin içi fotoğraf, dışı boş; yazı, süs ve çizgi gerçek ilmek.
var _n = 0;

Future<AppController> _app([String locale = 'en']) async {
  final app = AppController(
    repo: Repository(await databaseFactoryMemory.openDatabase('portrait-${_n++}')),
    engine: EngineRunner(),
    purchases: FakePurchaseGateway(delay: Duration.zero),
  );
  await app.init();
  await app.setLocale(Locale(locale));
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
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

PatternRequest _request({
  PortraitTemplate? portrait,
  int cols = 60,
  int rows = 60,
  int maxColors = 10,
  List<PaletteMode> modes = const [PaletteMode.detailed],
  Set<String> owned = const {},
  int newLimit = 5,
  TransparentMode transparent = TransparentMode.empty,
  FocusRegion? focus,
  CleanupLevel cleanup = CleanupLevel.balanced,
}) => PatternRequest(
  image: buildDemoParrot(width: 300, height: 300),
  cols: cols,
  rows: rows,
  maxColors: maxColors,
  catalog: demoCatalog.threads,
  modes: modes,
  ownedKeys: owned,
  economicNewLimit: newLimit,
  transparentMode: transparent,
  backgroundRgb: 0x1B1B1B,
  focus: focus,
  cleanup: cleanup,
  portrait: portrait,
);

const _heart = PortraitTemplate(shape: PortraitShape.heart, name: 'Pamuk', motif: PortraitMotif.paw, outline: true, ink: 0x8A2846);

void main() {
  group('Yerleşim', () {
    test('Her biçim simetriktir, kutusunun içinde kalır ve alanı beklenen orandadır', () {
      const area = {PortraitShape.full: 1.0, PortraitShape.oval: 0.785, PortraitShape.circle: 0.785, PortraitShape.heart: 0.62, PortraitShape.arch: 0.914};
      for (final shape in PortraitShape.values) {
        for (final (cols, rows) in [(60, 60), (48, 60), (61, 60), (150, 100), (33, 90)]) {
          final t = PortraitTemplate(shape: shape);
          final l = layoutPortrait(t, cols, rows);
          final b = t.box(cols / rows);
          for (var y = 0; y < rows; y++) {
            for (var x = 0; x < cols; x++) {
              if (!l.photo[y * cols + x]) continue;
              expect(l.photo[y * cols + cols - 1 - x], isTrue, reason: '$shape $cols×$rows simetri');
              expect((x + 0.5) / cols, inInclusiveRange(b.left - 1e-9, b.left + b.width + 1e-9));
              expect((y + 0.5) / rows, inInclusiveRange(b.top - 1e-9, b.top + b.height + 1e-9));
            }
          }
          final fill = l.photo.countSet / (b.width * cols * b.height * rows);
          expect(fill, closeTo(area[shape]!, 0.05), reason: '$shape $cols×$rows');
          expect(l.ink.isEmpty, isTrue);
        }
      }
    });

    test('Daire gerçekten yuvarlaktır: eni ve boyu aynı ilmek sayısı', () {
      final l = layoutPortrait(const PortraitTemplate(shape: PortraitShape.circle), 80, 50);
      int count(Iterable<int> cells) => cells.where((i) => l.photo[i]).length;
      expect(count([for (var x = 0; x < 80; x++) 25 * 80 + x]), 50);
      expect(count([for (var y = 0; y < 50; y++) y * 80 + 40]), 50);
    });

    test('Yazı şeritte kalır, fotoğrafa değmez ve ortalanır', () {
      for (final t in const [
        PortraitTemplate(shape: PortraitShape.full, name: 'Pamuk'),
        PortraitTemplate(shape: PortraitShape.oval, name: 'Özge', date: '12.01.2026'),
        PortraitTemplate(shape: PortraitShape.circle, motif: PortraitMotif.star),
        PortraitTemplate(shape: PortraitShape.heart, name: 'İdil', date: '2026', motif: PortraitMotif.flower),
      ]) {
        for (final side in [60, 97, 200]) {
          final l = layoutPortrait(t, side, side);
          expect(PortraitText(t).fits(side, side), isTrue, reason: '${t.lines} $side');
          var left = side, right = 0;
          for (var i = 0; i < l.ink.length; i++) {
            if (!l.ink[i]) continue;
            final x = i % side, y = i ~/ side;
            expect(y, greaterThan(l.bandTop), reason: 'fotoğrafla yazı arasında boşluk var');
            if (x < left) left = x;
            if (x > right) right = x;
          }
          expect(right, greaterThan(left));
          // Harfin kendi boş sütunu ("l") ortayı en çok bir harf çizgisi kaydırır.
          expect((left - (side - 1 - right)).abs(), lessThanOrEqualTo(1 + side ~/ 30), reason: 'ortalı');
        }
      }
    });

    test('Büyük desende yazı da büyür', () {
      int height(int side) {
        final l = layoutPortrait(const PortraitTemplate(name: 'Emma'), side, side);
        final rows = {
          for (var i = 0; i < l.ink.length; i++)
            if (l.ink[i]) i ~/ side,
        };
        return rows.length;
      }

      expect(height(60), 7);
      expect(height(120), 21);
      expect(height(300), greaterThanOrEqualTo(42));
    });

    test('Sığmayan süs söylenir, sığmayan yazı hiç konmaz ve gereken boyut bulunur', () {
      const crowded = PortraitTemplate(name: 'İdil Güneş', motif: PortraitMotif.heart);
      expect(PortraitText(crowded).motifDropped(60, 60), isTrue);
      expect(PortraitText(crowded).motifDropped(120, 120), isFalse);
      const long = PortraitTemplate(name: 'Maximilian Alexander');
      final text = PortraitText(long);
      expect(text.fits(60, 60), isFalse);
      expect(layoutPortrait(long, 60, 60).ink.isEmpty, isTrue, reason: 'yarım yazı işlenmez');
      final w = text.widthFor(aspect: 1, from: 60, max: 500)!;
      expect(text.fits(w, w) && !text.fits(w - 1, w - 1), isTrue);
      expect(text.widthFor(aspect: 1, from: 60, max: 80), isNull);
      // Desteklenmeyen harf hiçbir boyutta "sığdı" sayılmaz.
      expect(PortraitText(const PortraitTemplate(name: '猫')).fits(500, 500), isFalse);
    });
  });

  PatternResult run(PatternRequest r) => generatePatterns(r)[r.modes.single]!;

  group('Üretim', () {
    test('Biçimin dışı boş, yazı ve çizgi tek iplik; aynı girdi aynı deseni verir', () {
      final r = run(_request(portrait: _heart));
      final l = layoutPortrait(_heart, 60, 60);
      final ink = r.palette.indexWhere((t) => t.key == nearestThread(demoCatalog.threads, _heart.ink).key);
      expect(ink, greaterThanOrEqualTo(0));
      for (var i = 0; i < r.grid.length; i++) {
        final want = l.ink[i] ? ink : null;
        if (want != null) {
          expect(r.grid.cells[i], want, reason: 'hücre $i');
        } else {
          expect(r.grid.cells[i] == kEmptyCell, !l.photo[i], reason: 'hücre $i');
        }
      }
      expect(r.palette.length, lessThanOrEqualTo(10));
      expect(run(_request(portrait: _heart)).grid.cells, r.grid.cells);
    });

    test('Web\'deki aşamalı üretim aynı deseni verir; en büyük desen makul sürede yerleşir', () async {
      final staged = await generatePatternsStaged(_request(portrait: _heart), yieldFn: () async {});
      expect(staged.values.single.grid.cells, run(_request(portrait: _heart)).grid.cells);
      final watch = Stopwatch()..start();
      final l = layoutPortrait(_heart, 500, 500);
      expect(watch.elapsedMilliseconds, lessThan(1500));
      expect(l.ink.countSet, greaterThan(5000));
    });

    test('Şablonsuz çıktı değişmez; şablon içindeki fotoğraf renk sınırını aşmaz', () {
      final plain = run(_request());
      expect(run(_request(portrait: const PortraitTemplate(shape: PortraitShape.full))).grid.cells, plain.grid.cells);
      for (final max in [2, 5, 15]) {
        expect(run(_request(portrait: _heart, maxColors: max)).palette.length, lessThanOrEqualTo(max));
      }
    });

    test('Dolgu seçilince biçimin dışı tek renkle işlenir, yazı üstünde okunur', () {
      const t = PortraitTemplate(shape: PortraitShape.circle, name: 'Luna', ink: 0xF5F0E6);
      final r = run(_request(portrait: t, transparent: TransparentMode.fill, cleanup: CleanupLevel.easy));
      final l = layoutPortrait(t, 60, 60);
      expect(r.stats.stitches, 3600);
      final outside = {
        for (var i = 0; i < 3600; i++)
          if (!l.photo[i] && !l.ink[i]) r.grid.cells[i],
      };
      final text = {
        for (var i = 0; i < 3600; i++)
          if (l.ink[i]) r.grid.cells[i],
      };
      expect((outside.length, text.length), (1, 1));
      expect(outside.single, isNot(text.single));
      expect(r.cleanupChanged.any((i) => l.ink[i]), isFalse, reason: 'temizleme yazıya dokunmaz');
      expect(
        [
          for (var i = 0; i < 3600; i++)
            if (l.ink[i] && isIsolated(r.grid, i % 60, i ~/ 60)) i,
        ],
        isNotEmpty,
        reason: 'sınama anlamlı: tekil yazı ilmeği var',
      );
    });

    test('Elimdekilerle yalnız eldeki iplikler kullanılır; ekonomik yeni kod sınırına uyar', () {
      final owned = {for (final t in demoCatalog.threads.take(6)) t.key};
      final o = run(_request(portrait: _heart, modes: const [PaletteMode.owned], owned: owned));
      expect(o.palette.every((t) => owned.contains(t.key)), isTrue);
      expect(o.newKeys, isEmpty);
      for (final limit in [0, 1, 3]) {
        final e = run(_request(portrait: _heart, modes: const [PaletteMode.economic], owned: owned, newLimit: limit));
        expect(e.newKeys.length, lessThanOrEqualTo(limit));
      }
    });

    test('Odak bölgesi korunur; yazı hücreleri koruma maskesine karışmaz', () {
      final r = run(_request(portrait: _heart, focus: const FocusRegion(0.4, 0.3, 0.2, 0.2)));
      expect(r.protect!.countSet, 144);
      expect(run(_request(portrait: _heart)).protect, isNull);
    });
  });

  group('Kayıt', () {
    test('Ayarlarla birlikte saklanır; bozuk değer deseni etkilemez', () {
      const t = PortraitTemplate(shape: PortraitShape.arch, name: 'İdil', date: '2026', motif: PortraitMotif.star, outline: true, ink: 0x112233, bandLines: 2);
      const s = GenerationSettings(cols: 40, rows: 40, portrait: t);
      expect(GenerationSettings.fromJson(s.toJson()).portrait, t);
      expect(const GenerationSettings(cols: 4, rows: 4).toJson().containsKey('portrait'), isFalse);
      expect(PortraitTemplate.fromJson({'shape': 'spiral'}), isNull);
      expect(PortraitTemplate.fromJson('x'), isNull);
      expect(PortraitTemplate.fromJson({'shape': 'full'}), isNull, reason: 'hiçbir şey değiştirmeyen şablon yok sayılır');
      final broken = PortraitTemplate.fromJson({'shape': 'oval', 'name': 'a' * 5000, 'ink': -5, 'motif': 7, 'bandLines': 99, 'outline': 'x'})!;
      expect(broken.name.length, PortraitTemplate.maxTextLength);
      expect((broken.ink, broken.motif, broken.bandLines, broken.outline), (PortraitTemplate.defaultInk, PortraitMotif.none, null, false));
    });

    test('Yedekten geri yüklenen projede şablon ve yazısı durur', () async {
      final app = await _app();
      final r = run(_request(portrait: _heart));
      final p = await app.createProject(
        name: 'Pamuk',
        kind: ProjectKind.photo,
        grid: r.grid,
        palette: r.palette,
        settings: const GenerationSettings(cols: 60, rows: 60, portrait: _heart),
        sourceRgb8: r.sourceRgb8,
      );
      final rev = (await app.repo.getRevision(p.activeRevisionId))!;
      final (bytes, _) = exportBackup(project: p, revisions: [rev], view: const ViewState());
      final back = importBackup(bytes).revisions.single;
      expect(back.settings.portrait, _heart);
      expect(back.grid.cells, r.grid.cells);
    });

    test('Yazıya ayrılan yer sabitlenince satır eklemek fotoğrafı kaydırmaz', () {
      const one = PortraitTemplate(name: 'Pamuk');
      final locked = one.copyWith(date: '2026', bandLines: one.effectiveBandLines);
      expect(locked.box(1), one.box(1));
      expect(one.copyWith(date: '2026').box(1), isNot(one.box(1)));
    });
  });

  group('Ekran', () {
    Future<AppController> open(WidgetTester tester, {bool pro = true, String locale = 'en', int width = 300, int height = 200}) async {
      final app = (await tester.runAsync(() => _app(locale)))!;
      if (pro) app.entitlement = const Entitlement(owned: true);
      await tester.pumpWidget(
        KanavellaApp(
          controller: app,
          home: CropScreen(
            bytes: encodePngRgba(buildDemoParrot(width: width, height: height)),
            fileName: 'IMG.png',
          ),
        ),
      );
      await _until(tester, () => find.text('1:1').evaluate().isNotEmpty);
      return app;
    }

    Future<void> settle(WidgetTester tester) => tester.pump(const Duration(milliseconds: 600));

    Future<void> openTemplate(WidgetTester tester, String label) async {
      await _tap(tester, find.text(label));
      await _until(tester, () => find.byType(PortraitScreen).evaluate().isNotEmpty);
      await settle(tester);
    }

    Future<void> apply(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(FilledButton, 'Apply'));
      await _until(tester, () => find.byType(PortraitScreen).evaluate().isEmpty);
      await settle(tester);
    }

    Future<SetupScreen> next(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(FilledButton, 'Next'));
      await _until(tester, () => find.byType(SetupScreen).evaluate().isNotEmpty);
      await settle(tester);
      return tester.widget<SetupScreen>(find.byType(SetupScreen));
    }

    final use = find.widgetWithText(FilledButton, 'Use this option');
    bool ready(WidgetTester tester) => use.evaluate().isNotEmpty && tester.widget<FilledButton>(use).onPressed != null;
    bool selected(WidgetTester tester, String label) => tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;

    testWidgets('Fotoğraftan şablonlu projeye: fotoğraf biçimi doldurur, kadraj ve yazı yeniden açılınca gelir', (tester) async {
      _screen(tester, const Size(1080, 9000), 2.5);
      final app = await open(tester);
      await openTemplate(tester, 'Portrait template');
      await _tap(tester, find.widgetWithText(ChoiceChip, 'Circle'));
      await tester.enterText(find.widgetWithText(TextField, 'Name (optional)'), 'Emma');
      await _tap(tester, find.widgetWithText(ChoiceChip, 'Flower'));
      await _tap(tester, find.text('Line around the shape'));
      await apply(tester);
      expect(selected(tester, '1:1'), isTrue, reason: 'oran seçilmemişti: şablona yakışan oran');
      expect(find.text('Template: Circle'), findsOneWidget);
      expect(find.text('Outside the shape'), findsOneWidget);
      await _tap(tester, find.text('Keep the whole photo'));
      final setup = await next(tester);
      expect(setup.suggestedName, 'Emma', reason: 'proje adı şablondaki addır');
      // 3:2 fotoğraf, kare kadrajın üstteki %80'inde 0,8 boyunda bir daireyi kaplar.
      final b = setup.portrait!.box(1), c = setup.crop!;
      expect(c.height * b.height, closeTo(1, 1e-6), reason: 'fotoğrafın boyu dairenin boyuna oturur');
      expect(c.top, closeTo(0, 1e-6));
      expect(c.height, greaterThan(1), reason: 'yazı şeridinin altı fotoğrafsızdır');
      await _until(tester, () => ready(tester));
      await tester.tap(use);
      await _until(tester, () => find.byType(ProjectScreen).evaluate().isNotEmpty);
      final p = (await tester.runAsync(() async => (await app.repo.listProjects()).single))!;
      final rev = (await tester.runAsync(() => app.repo.getRevision(p.activeRevisionId)))!;
      expect(p.name, 'Emma');
      expect(rev.settings.portrait!.lines, ['Emma']);
      final l = layoutPortrait(rev.settings.portrait!, rev.grid.width, rev.grid.height);
      for (var i = 0; i < rev.grid.length; i++) {
        expect(rev.grid.cells[i] == kEmptyCell, !l.photo[i] && !l.ink[i], reason: 'dairenin içi eksiksiz dolu (hücre $i)');
      }

      // Kırpma yeniden açılınca: aynı kadraj, "boşluk ekle" seçili değil.
      await _until(tester, () => find.byType(PopupMenuButton<String>).evaluate().isNotEmpty);
      await settle(tester);
      await tester.tap(find.byType(PopupMenuButton<String>));
      await _until(tester, () => find.text('Change crop').evaluate().isNotEmpty);
      await settle(tester);
      await tester.tap(find.text('Change crop'));
      await _until(tester, () => find.text('1:1').evaluate().isNotEmpty);
      await settle(tester);
      expect(selected(tester, 'Crop') && selected(tester, '1:1') && selected(tester, 'Template: Circle'), isTrue);
      final again = await next(tester);
      for (final (got, want) in [(again.crop!.left, c.left), (again.crop!.top, c.top), (again.crop!.width, c.width), (again.crop!.height, c.height)]) {
        expect(got, closeTo(want, 2e-3));
      }
      expect(again.portrait, setup.portrait);
      expect(tester.takeException(), isNull);
      await _close(tester);
    });

    testWidgets('Yazı sığmıyorsa kaydedilmez, gereken boyut tek dokunuşla ayarlanır; yazı kurulumda düzeltilir', (tester) async {
      _screen(tester, const Size(1080, 9000), 2.5);
      await open(tester);
      await openTemplate(tester, 'Portrait template');
      await tester.enterText(find.widgetWithText(TextField, 'Name (optional)'), 'Maximilian');
      await tester.enterText(find.widgetWithText(TextField, 'Date or 2nd line (optional)'), '12.01.2026 Hamburg');
      await apply(tester);
      await next(tester);
      expect(find.textContaining('The text does not fit this size.'), findsOneWidget);
      await _until(tester, () => find.byType(LinearProgressIndicator).evaluate().isEmpty);
      expect(ready(tester), isFalse);
      await _tap(tester, find.textContaining('Change size to'));
      expect(find.textContaining('The text does not fit this size.'), findsNothing);
      await _until(tester, () => ready(tester), reason: 'yazı sığınca kaydedilebilir');
      final crop = tester.widget<SetupScreen>(find.byType(SetupScreen)).crop;

      await _tap(tester, find.textContaining('Template: Oval'));
      await _until(tester, () => find.byType(PortraitScreen).evaluate().isNotEmpty);
      await settle(tester);
      expect(find.text('Shape'), findsNothing, reason: 'kadraj belli olduktan sonra biçim değişmez');
      await tester.enterText(find.widgetWithText(TextField, 'Date or 2nd line (optional)'), '');
      await apply(tester);
      expect(find.text('Template: Oval · Maximilian'), findsOneWidget);
      expect(tester.widget<SetupScreen>(find.byType(SetupScreen)).crop, same(crop));
      await _until(tester, () => ready(tester));
      expect(tester.takeException(), isNull);
      await _close(tester);
    });

    testWidgets('Ücretsiz sınıra indirince yazı sığmazsa eksik yazıyla kaydedilmez', (tester) async {
      _screen(tester, const Size(1080, 9000), 2.5);
      final app = await open(tester, pro: false);
      await openTemplate(tester, 'Portrait template');
      await tester.enterText(find.widgetWithText(TextField, 'Name (optional)'), 'Maximilian Alexander');
      await apply(tester);
      await next(tester);
      await _tap(tester, find.textContaining('Change size to'));
      await _until(tester, () => ready(tester));
      await tester.tap(use);
      await _until(tester, () => find.text('Reduce to free limits and continue').evaluate().isNotEmpty);
      await settle(tester);
      await _tap(tester, find.text('Reduce to free limits and continue'));
      await settle(tester);
      await _until(tester, () => find.byType(LinearProgressIndicator).evaluate().isEmpty);
      expect(find.textContaining('The text does not fit this size.'), findsOneWidget);
      expect(find.byType(SetupScreen), findsOneWidget);
      expect((await tester.runAsync(app.repo.listProjects))!, isEmpty);
      await _close(tester);
    });

    testWidgets('Yalnız yazı değişince fotoğraf yerinde kalır; şablon kaldırılınca kadraj normale döner', (tester) async {
      _screen(tester, const Size(1080, 2400), 2.5);
      await open(tester);
      await openTemplate(tester, 'Portrait template');
      await _tap(tester, find.widgetWithText(ChoiceChip, 'Heart').first);
      await tester.enterText(find.widgetWithText(TextField, 'Name (optional)'), 'Mia');
      await apply(tester);
      final area = find.byWidgetPredicate((w) => w is CustomPaint && w.painter.runtimeType.toString() == '_CropPainter');
      await tester.dragFrom(tester.getCenter(area), const Offset(-300, 0));
      await tester.pump();
      Future<CropSpec> crop() async {
        final c = (await next(tester)).crop!;
        await tester.tap(find.byType(BackButton));
        await _until(tester, () => find.byType(SetupScreen).evaluate().isEmpty);
        await settle(tester);
        return c;
      }

      final dragged = await crop();
      final b = const PortraitTemplate(shape: PortraitShape.heart, name: 'Mia').box(1);
      expect(dragged.left + (b.left + b.width) * dragged.width, closeTo(1, 1e-6), reason: 'fotoğraf biçimi boş bırakmaz: sağ kenarında durur');
      await openTemplate(tester, 'Template: Heart');
      await tester.enterText(find.widgetWithText(TextField, 'Name (optional)'), 'Leo');
      await apply(tester);
      final renamed = await crop();
      expect((renamed.left, renamed.top, renamed.width, renamed.height), (dragged.left, dragged.top, dragged.width, dragged.height));
      await openTemplate(tester, 'Template: Heart');
      await tester.tap(find.byTooltip('Remove template'));
      await _until(tester, () => find.byType(PortraitScreen).evaluate().isEmpty);
      await settle(tester);
      expect(find.text('Portrait template'), findsOneWidget);
      expect((await crop()).padded, isFalse);
      expect(tester.takeException(), isNull);
      await _close(tester);
    });

    testWidgets('Desteklenmeyen harf söylenir ve uygulanamaz; geri tuşu bir şey değiştirmez', (tester) async {
      _screen(tester, const Size(1080, 9000), 2.5);
      await open(tester);
      await openTemplate(tester, 'Portrait template');
      await tester.enterText(find.widgetWithText(TextField, 'Name (optional)'), 'Mia 猫');
      await tester.pump();
      expect(find.textContaining('猫'), findsWidgets);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Apply')).onPressed, isNull);
      await tester.tap(find.byType(BackButton));
      await _until(tester, () => find.byType(PortraitScreen).evaluate().isEmpty);
      await settle(tester);
      expect(selected(tester, 'Portrait template'), isFalse);
      await _close(tester);
    });
  });

  for (final locale in const ['tr', 'en', 'de', 'es', 'pt']) {
    testWidgets('K16: şablon ekranları küçük ekranda, 2× yazıyla sığar ($locale)', (tester) async {
      _screen(tester, const Size(640, 1136), 2, text: 2);
      final app = (await tester.runAsync(() => _app(locale)))!;
      await tester.pumpWidget(
        KanavellaApp(
          controller: app,
          home: CropScreen(bytes: encodePngRgba(buildDemoParrot(width: 120, height: 90)), fileName: 'a.png'),
        ),
      );
      await _until(tester, () => find.text('1:1').evaluate().isNotEmpty);
      await _tap(tester, find.byWidgetPredicate((w) => w is ChoiceChip && w.avatar is PortraitShapeIcon));
      await _until(tester, () => find.byType(PortraitScreen).evaluate().isNotEmpty);
      await tester.pump(const Duration(milliseconds: 600));
      final chips = find.descendant(of: find.byType(PortraitScreen), matching: find.byType(ChoiceChip));
      expect(chips, findsNWidgets(10));
      for (var i = 0; i < 10; i++) {
        await _tap(tester, chips.at(i));
        final label = find.descendant(of: chips.at(i), matching: find.byType(RichText)).last;
        expect(tester.renderObject<RenderParagraph>(label).didExceedMaxLines, isFalse, reason: 'seçenek kesilmez');
        expect(tester.getRect(chips.at(i)).right, lessThanOrEqualTo(320));
      }
      await tester.enterText(find.byType(TextField).first, 'Maximilian Alexander');
      await _tap(tester, find.byType(SwitchListTile));
      expect(tester.takeException(), isNull);
      // Klavye açıkken de yer kalır.
      tester.view.viewInsets = const FakeViewPadding(bottom: 500);
      await tester.pump();
      expect(tester.takeException(), isNull);
      tester.view.resetViewInsets();
      await tester.pump();
      await tester.tap(find.byType(FilledButton));
      await _until(tester, () => find.byType(PortraitScreen).evaluate().isEmpty);
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(FilledButton));
      await _until(tester, () => find.byType(SetupScreen).evaluate().isNotEmpty);
      await tester.pump(const Duration(milliseconds: 600));
      await _until(tester, () => find.byType(LinearProgressIndicator).evaluate().isEmpty);
      await tester.scrollUntilVisible(find.byIcon(Icons.open_in_full), 200, scrollable: find.byType(Scrollable).first);
      await _tap(tester, find.byIcon(Icons.open_in_full));
      expect(tester.takeException(), isNull);
      await _until(tester, () => find.byType(LinearProgressIndicator).evaluate().isEmpty);
      await _close(tester);
    });
  }
}
