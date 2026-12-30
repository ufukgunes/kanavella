import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/file_adapter.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/app/project_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/fabric.dart';
import 'package:kanavella/domain/frame_size.dart';
import 'package:kanavella/domain/framing.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/presentation/screens/framed_screen.dart';
import 'package:kanavella/presentation/screens/project_screen.dart';
import 'package:kanavella/renderer/pattern_view.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' hide Finder;

/// Çerçeve ve duvar görünümü (şartname §13 E22: K35).
var _n = 0;

const _red = 0xC02020;

/// Tek renk desen; [emptyLeft] sol yarıyı boş bırakır.
PatternPaintData _plain(int w, int h, {bool emptyLeft = false}) {
  final g = PatternGrid(w, h);
  for (var i = 0; i < g.length; i++) {
    g.cells[i] = emptyLeft && i % w < w ~/ 2 ? kEmptyCell : 0;
  }
  return PatternPaintData(grid: g, colors: const [_red], symbols: const [], gridVersion: 0);
}

FramedLook _look(Framing f, {bool onWall = false, FrameStyle style = FrameStyle.black, WallColor wall = WallColor.light, bool dark = false}) =>
    FramedLook(framing: f, style: style, wall: wall, onWall: onWall, darkFabric: dark);

/// Çizilen görselin pikselleri.
class _Pixels {
  _Pixels(this.width, this.height, this.bytes);
  final int width, height;
  final Uint8List bytes;

  static Future<_Pixels> of(PatternPaintData data, FramedLook look, {double longSide = 800}) async {
    final image = await renderFramed(data, look, longSide: longSide);
    final b = await image.toByteData();
    final p = _Pixels(image.width, image.height, Uint8List.sublistView(b!));
    image.dispose();
    return p;
  }

  (int, int, int) at(int x, int y) {
    final i = (y * width + x) * 4;
    return (bytes[i], bytes[i + 1], bytes[i + 2]);
  }

  /// [y] satırında koyu (siyah çerçeve) piksellerin ilk ve son yeri.
  (int, int) darkSpan(int y) {
    final xs = [
      for (var x = 0; x < width; x++)
        if (at(x, y) case (final r, final g, final b) when r < 90 && g < 90 && b < 90) x,
    ];
    return (xs.first, xs.last);
  }
}

bool _reddish((int, int, int) c) => c.$1 > c.$2 + 50 && c.$1 > c.$3 + 50;

class _Files extends FileAdapter {
  final List<(String, String, String)> out = [];
  Uint8List? last;
  bool fail = false;

  @override
  Future<bool> save(Uint8List bytes, String fileName, String mimeType) async {
    if (fail) throw StateError('disk dolu');
    out.add(('kaydet', fileName, mimeType));
    last = bytes;
    return true;
  }

  @override
  Future<void> share(Uint8List bytes, String fileName, String mimeType) async {
    out.add(('paylaş', fileName, mimeType));
    last = bytes;
  }
}

/// [cols] × [rows] desen, 14 ct.
Future<ProjectController> _open({_Files? files, String lang = 'tr', int cols = 60, int rows = 40, FrameSize? frame, LengthUnit unit = LengthUnit.cm}) async {
  final a = AppController(
    repo: Repository(await databaseFactoryMemory.openDatabase('framed-${_n++}')),
    engine: EngineRunner(),
    files: files ?? _Files(),
    purchases: FakePurchaseGateway(delay: Duration.zero),
  );
  await a.init();
  await a.setLocale(Locale(lang));
  await a.setUnit(unit);
  final g = PatternGrid(cols, rows);
  for (var i = 0; i < g.length; i++) {
    g.cells[i] = (i ~/ 5) % 4;
  }
  final p = await a.createProject(
    name: 'Lale',
    kind: ProjectKind.text,
    grid: g,
    palette: demoCatalog.threads.sublist(0, 4),
    settings: GenerationSettings(cols: cols, rows: rows, frame: frame),
  );
  return ProjectController.open(a, p.id);
}

Object? _image(WidgetTester tester) {
  final f = find.descendant(of: find.byType(FramedPicture), matching: find.byType(RawImage));
  return f.evaluate().isEmpty ? null : tester.widget<RawImage>(f).image;
}

FramedLook _shown(WidgetTester tester) => tester.widget<FramedPicture>(find.byType(FramedPicture)).look;

Future<void> _until(WidgetTester tester, bool Function() done, {String? reason}) async {
  for (var i = 0; i < 1500 && !done(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(done(), isTrue, reason: reason);
}

Future<void> _show(WidgetTester tester, ProjectController c, {Widget? home, Size size = const Size(390, 844), double text = 1}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    KanavellaApp(
      controller: c.app,
      home: home ?? FramedScreen(controller: c),
    ),
  );
  if (home == null) await _until(tester, () => _image(tester) != null, reason: 'ilk resim');
}

/// [f]'e dokunur; [redraw] ise yeni resmin gelmesini bekler.
Future<void> _tap(WidgetTester tester, Finder f, {bool redraw = false}) async {
  final before = redraw ? _image(tester) : null;
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump();
  if (redraw) await _until(tester, () => _image(tester) != before, reason: 'yeni resim');
}

Future<void> _close(WidgetTester tester, ProjectController c) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
  c.dispose();
}

bool _selected(WidgetTester t, String label) => t.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;

void main() {
  group('K35 ölçüler', () {
    test('Desene göre: desen, kumaş, karton ve çerçeve iç içe, her yanda eşit', () {
      for (final (w, h) in [(3.0, 3.0), (10.9, 7.3), (18.0, 54.0), (90.0, 60.0)]) {
        for (final mat in [false, true]) {
          final f = Framing.of(patternW: w, patternH: h, mat: mat)!;
          expect(f.hasMat, mat);
          expect(f.windowW - w, closeTo(f.windowH - h, 1e-9));
          expect(f.windowW, greaterThan(w));
          expect(f.openingW - f.windowW, closeTo(f.openingH - f.windowH, 1e-9));
          if (mat) expect((f.openingW - f.windowW) / 2, greaterThanOrEqualTo(Framing.minMatCm));
          expect(f.outerW - f.openingW, closeTo(2 * f.moulding, 1e-9));
        }
      }
    });

    test('Seçilen çerçeve: iç ölçü aynen kalır; sığmayan desen reddedilir, kartona yer yoksa kumaş çerçeveye dayanır', () {
      const frame = FrameSize(18, 13);
      final roomy = Framing.of(patternW: 10, patternH: 7, frame: frame, mat: true)!;
      expect((roomy.openingW, roomy.openingH, roomy.hasMat), (18, 13, true));
      expect(Framing.matFits(patternW: 10, patternH: 9.5, frame: frame), isFalse);
      final tight = Framing.of(patternW: 10, patternH: 9.5, frame: frame, mat: true)!;
      expect((tight.windowW, tight.windowH, tight.hasMat), (18, 13, false));
      expect(Framing.of(patternW: 18, patternH: 13, frame: frame), isNotNull);
      expect(Framing.of(patternW: 18.1, patternH: 13, frame: frame), isNull);
      expect(Framing.of(patternW: 7, patternH: 13.1, frame: frame), isNull);
    });

    test('Hazır ölçüler desenin yönünde ve birimin kendi serisinden; büyük desene kalmayabilir', () {
      expect(FrameSize.readyFor(10.9, 7.3, LengthUnit.cm), const [FrameSize(15, 10), FrameSize(18, 13), FrameSize(20, 15)]);
      expect(FrameSize.readyFor(7.3, 10.9, LengthUnit.cm).first, const FrameSize(10, 15));
      expect(FrameSize.readyFor(7.3, 10.9, LengthUnit.inch).first, const FrameSize(4 * 2.54, 6 * 2.54));
      expect(FrameSize.readyFor(29, 38, LengthUnit.cm), const [FrameSize(30, 40), FrameSize(40, 50)]);
      expect(FrameSize.readyFor(60, 60, LengthUnit.cm), isEmpty);
    });
  });

  group('K35 çizim', () {
    test('Yakından: ortada ilmekler, çevresinde kumaş, karton, çerçeve ve duvar', () async {
      final f = Framing.of(patternW: 11, patternH: 7, mat: true)!;
      final p = await _Pixels.of(_plain(60, 38, emptyLeft: true), _look(f));
      expect(p.width, 800);
      final k = p.width / (f.outerW * 1.28);
      int x(double cmFromCenter) => (p.width / 2 + cmFromCenter * k).round();
      final y = p.height ~/ 2;
      final right = [for (var i = 0; i < 40; i++) p.at(x(1) + i, y + i % 7)];
      expect(right.where(_reddish).length, greaterThan(20), reason: 'ilmekler');
      expect(p.at(x(-3), y), (0xF3, 0xEF, 0xE6), reason: 'boş hücrede açık kumaş');
      expect(p.at(x((f.windowW + f.openingW) / 4), y), (0xFB, 0xF8, 0xF2), reason: 'karton');
      final bar = p.at(x((f.openingW + f.moulding) / 2), y);
      expect(bar.$1, lessThan(70), reason: 'siyah çıta');
      expect(p.at(3, 3).$1, greaterThan(200), reason: 'duvar');
    });

    test('Kumaş, çıta ve duvar rengi seçime uyar', () async {
      final f = Framing.of(patternW: 11, patternH: 7)!;
      final data = _plain(60, 38, emptyLeft: true);
      final light = await _Pixels.of(data, _look(f, style: FrameStyle.white));
      final dark = await _Pixels.of(data, _look(f, style: FrameStyle.darkWood, wall: WallColor.dark, dark: true));
      final quarter = (light.width ~/ 2 - 60, light.height ~/ 2);
      expect(light.at(quarter.$1, quarter.$2), (0xF3, 0xEF, 0xE6));
      expect(dark.at(quarter.$1, quarter.$2), (0x2E, 0x2E, 0x33));
      final barX = (light.width * (0.5 - (f.openingW + f.moulding) / 2 / (f.outerW * 1.28))).round();
      expect(light.at(barX, light.height ~/ 2).$1, greaterThan(220));
      expect(_reddish(dark.at(barX, light.height ~/ 2)), isFalse);
      expect(dark.at(barX, light.height ~/ 2).$1, inInclusiveRange(90, 115));
      expect(light.at(3, 3).$1 - dark.at(3, 3).$1, greaterThan(100));
    });

    test('Rafta: iş ile 10 cm kupanın oranı gerçektir', () async {
      final f = Framing.of(patternW: 11, patternH: 7, mat: true)!;
      final look = _look(f, onWall: true);
      expect(look.onShelf, isTrue);
      final p = await _Pixels.of(_plain(60, 38), look, longSide: 1000);
      final (left, right) = p.darkSpan((p.height * 0.54).round());
      // Kupanın ortasına yakın bir sütun: üstte ağzın beyazı, altta gövde.
      final cupX = right + ((3 + 3) * p.width / (f.outerW * 2.4 < 40 ? 40 : f.outerW * 2.4)).round();
      final body = [
        for (var y = 0; y < p.height; y++)
          if (p.at(cupX, y) case (0xDD, 0xE5, 0xE6) || (0xF4, 0xF7, 0xF7)) y,
      ];
      final cmPerPixel = FramedLook.mugCm / (body.last - body.first + 1);
      expect((right - left + 1) * cmPerPixel, closeTo(f.outerW, 0.5));
    });

    test('Odada: iş ile 200 cm kanepenin oranı gerçektir; çok uzun iş de kanepeyle birlikte sığar', () async {
      for (final (w, h) in [(54.0, 40.0), (60.0, 150.0)]) {
        final f = Framing.of(patternW: w, patternH: h)!;
        final look = _look(f, onWall: true);
        expect(look.onShelf, isFalse);
        final p = await _Pixels.of(_plain(w ~/ 0.6, h ~/ 0.6), look, longSide: 1000);
        (int, int) span(bool Function((int, int, int)) test, int y) {
          final xs = [
            for (var x = 0; x < p.width; x++)
              if (test(p.at(x, y))) x,
          ];
          return (xs.first, xs.last);
        }

        // Aşağıdan yukarı ilk kolçak satırı: kanepenin en geniş yeri.
        final arm = [
          for (var y = 0; y < p.height; y++)
            if (p.at(p.width ~/ 2, y) == (0x7E, 0x8B, 0x94)) y,
        ];
        final sofa = span((c) => c == (0x8E, 0x9B, 0xA4), arm.first);
        final cm = FramedLook.sofaCm / (sofa.$2 - sofa.$1 + 1);
        final rows = [
          for (var y = 0; y < p.height; y++)
            if (p.at(p.width ~/ 2, y).$1 < 90) y,
        ];
        expect(rows.first * cm, greaterThan(20), reason: 'üstte duvar kalır');
        final (left, right) = p.darkSpan(((rows.first + rows.last) / 2).round());
        expect((right - left + 1) * cm, closeTo(f.outerW, 2), reason: '$w × $h');
        expect((rows.last - rows.first + 1) * cm, closeTo(f.outerH, 2), reason: '$w × $h');
      }
    });

    test('Görsel her ölçekte ve en büyük desende üretilir; uzun kenarı istenen kadardır', () async {
      for (final (w, h) in [(1, 1), (300, 20), (20, 300), (300, 300), (500, 500)]) {
        final data = _plain(w, h);
        for (final onWall in [false, true]) {
          final f = Framing.of(patternW: FabricCalc.finishedCm(w, 14), patternH: FabricCalc.finishedCm(h, 14), mat: true)!;
          final p = await _Pixels.of(data, _look(f, onWall: onWall), longSide: 600);
          expect(p.width > p.height ? p.width : p.height, 600, reason: '$w × $h');
        }
      }
    });
  });

  group('K35 ekran', () {
    testWidgets('Seçenekler resmi değiştirir; ölçüler ve ölçek açıklaması yazılır', (tester) async {
      final c = (await tester.runAsync(_open))!;
      await _show(tester, c);
      expect(_selected(tester, 'Desene göre'), isTrue);
      expect((_shown(tester).onWall, _shown(tester).framing.hasMat), (false, true));
      expect(find.textContaining('kupa'), findsNothing);

      await _tap(tester, find.text('Odada'), redraw: true);
      expect(find.text('Yanındaki kupa 10 cm yüksekliğinde.'), findsOneWidget);

      // 60 × 40 ilmek, 14 ct: 10,9 × 7,3 cm.
      await _tap(tester, find.text('15 × 10 cm'), redraw: true);
      expect(find.textContaining('İç ölçü: 15 × 10 cm'), findsOneWidget);
      expect(find.text('Bu ölçüde kartona yer kalmıyor.'), findsOneWidget);
      expect(_shown(tester).framing.hasMat, isFalse);
      expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).onChanged, isNull);

      await _tap(tester, find.text('20 × 15 cm'), redraw: true);
      expect(find.text('Bu ölçüde kartona yer kalmıyor.'), findsNothing);
      expect(_shown(tester).framing.hasMat, isTrue, reason: 'kartonun seçimi korunur');
      await _tap(tester, find.byType(SwitchListTile), redraw: true);
      expect(_shown(tester).framing.hasMat, isFalse);

      await _tap(tester, find.text('Koyu ahşap'), redraw: true);
      await _tap(tester, find.text('Yeşil'), redraw: true);
      expect((_shown(tester).style, _shown(tester).wall), (FrameStyle.darkWood, WallColor.green));
      await _close(tester, c);
    });

    testWidgets('Projede yazılan çerçeve kendiliğinden seçilir; desenin sığmadığı çerçeve gösterilmez', (tester) async {
      var c = (await tester.runAsync(() => _open(frame: const FrameSize(16, 12))))!;
      await _show(tester, c);
      expect(_selected(tester, '16 × 12 cm'), isTrue);
      expect((_shown(tester).framing.openingW, _shown(tester).framing.openingH), (16, 12));
      await _close(tester, c);

      c = (await tester.runAsync(() => _open(frame: const FrameSize(10, 8))))!;
      await _show(tester, c);
      expect(_selected(tester, 'Desene göre'), isTrue);
      expect(find.text('10 × 8 cm'), findsNothing);
      await _close(tester, c);
    });

    testWidgets('İnç seçiliyken ölçüler inçtir; büyük işte kanepe gösterilir', (tester) async {
      final c = (await tester.runAsync(() => _open(lang: 'en', cols: 200, rows: 160, unit: LengthUnit.inch)))!;
      await _show(tester, c);
      expect(find.text('16 × 12 in'), findsOneWidget);
      await _tap(tester, find.text('In a room'), redraw: true);
      expect(find.textContaining('79 in'), findsOneWidget);
      await _close(tester, c);
    });

    testWidgets('Kaydet ve paylaş: seçilen görünüm 2048 piksellik PNG olur; hata bildirilir, düğmeler geri açılır', (tester) async {
      final files = _Files();
      final c = (await tester.runAsync(() => _open(files: files)))!;
      await _show(tester, c);
      await _tap(tester, find.text('Odada'), redraw: true);
      await _tap(tester, find.text('Cihaza kaydet'));
      await _until(tester, () => files.out.isNotEmpty);
      await tester.pump();
      expect(files.out.single, ('kaydet', 'Lale.png', 'image/png'));
      expect(find.text('Görsel kaydedildi.'), findsOneWidget);
      final size = (await tester.runAsync(() async {
        final codec = await ui.instantiateImageCodec(files.last!);
        final image = (await codec.getNextFrame()).image;
        return (image.width, image.height);
      }))!;
      expect(size, (2048, 2048));

      await _tap(tester, find.text('Paylaş'));
      await _until(tester, () => files.out.length == 2);
      expect(files.out.last, ('paylaş', 'Lale.png', 'image/png'));

      files.fail = true;
      await tester.pump(const Duration(seconds: 5));
      await _tap(tester, find.text('Cihaza kaydet'));
      await _until(tester, () => find.textContaining('disk dolu').evaluate().isNotEmpty);
      await tester.pump();
      expect(tester.widget<ButtonStyleButton>(find.ancestor(of: find.text('Paylaş'), matching: find.bySubtype<ButtonStyleButton>())).enabled, isTrue);
      await _close(tester, c);
    });

    testWidgets('Desen ve Paylaş sekmelerinden açılır', (tester) async {
      final c = (await tester.runAsync(_open))!;
      for (final tab in [ProjectTab.preview, ProjectTab.share]) {
        await tester.pumpWidget(const SizedBox()); // önceki turun açık ekranı kalmasın
        await _show(
          tester,
          c,
          home: ProjectScreen(projectId: c.project.id, initialTab: tab),
        );
        expect(find.byType(FramedScreen), findsNothing);
        await _until(tester, () => find.text('Çerçevede gör').evaluate().isNotEmpty, reason: tab.name);
        final dark = tab == ProjectTab.preview;
        if (dark) {
          await _tap(tester, find.text('İşlenmiş'));
          await _tap(tester, find.text('Koyu kumaş'));
        }
        await _tap(tester, find.text('Çerçevede gör'));
        await _until(tester, () => _image(tester) != null, reason: tab.name);
        expect(_shown(tester).darkFabric, dark, reason: 'önizlemede seçilen kumaş korunur');
        expect(tester.takeException(), isNull);
      }
      await _close(tester, c);
    });

    testWidgets('Seçenek arka arkaya değişince yalnız sonuncusunun resmi kalır', (tester) async {
      final c = (await tester.runAsync(_open))!;
      await _show(tester, c);
      for (final t in ['Beyaz', 'Siyah', 'Koyu ahşap']) {
        await _tap(tester, find.text(t));
      }
      await _until(tester, () => true);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
      await tester.pump();
      final shown = _image(tester)! as ui.Image;
      final bar = (await tester.runAsync(() async {
        final b = await shown.toByteData();
        final f = _shown(tester).framing;
        final x = (shown.width * (0.5 - (f.openingW + f.moulding) / 2 / (f.outerW * 1.28))).round();
        return b!.getUint8((shown.height ~/ 2 * shown.width + x) * 4);
      }))!;
      expect(bar, inInclusiveRange(90, 115), reason: 'koyu ahşap');
      await _close(tester, c);
    });

    for (final lang in ['tr', 'en', 'de', 'es', 'pt']) {
      testWidgets('K16: 320 × 568, 2× yazı ($lang) ve geniş ekran', (tester) async {
        final c = (await tester.runAsync(() => _open(lang: lang, frame: const FrameSize(15, 10))))!;
        await _show(tester, c, size: const Size(320, 568), text: 2);
        expect(tester.takeException(), isNull);
        for (final r in tester.renderObjectList<RenderParagraph>(find.descendant(of: find.byType(ChoiceChip), matching: find.byType(RichText)))) {
          expect(r.softWrap && !r.didExceedMaxLines, isTrue, reason: 'kesilen seçenek: ${r.text.toPlainText()}');
        }
        final wall = find.byType(ChoiceChip).at(1);
        await _tap(tester, wall, redraw: true);
        expect(_shown(tester).onWall, isTrue);
        await tester.ensureVisible(find.byType(OutlinedButton));
        await tester.pump();
        expect(tester.takeException(), isNull);

        tester.view.physicalSize = const Size(1180, 820) * 2;
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(FramedPicture)).width, greaterThan(700));
        await _close(tester, c);
      });
    }
  });
}
