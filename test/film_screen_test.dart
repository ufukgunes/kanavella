import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/file_adapter.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/adapters/video/video_adapter.dart';
import 'package:kanavella/adapters/video/video_encoder.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/app/project_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/entitlement.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/presentation/screens/film_screen.dart';
import 'package:kanavella/presentation/screens/project_screen.dart';
import 'package:kanavella/presentation/widgets/film_player.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' hide Finder;

/// İlerleme videosu ekranı (şartname §13 E21: K34).
var _n = 0;

class _Encoder implements VideoEncoder {
  _Encoder(this.width, this.height, this.failAt);
  final int width, height;
  final int? failAt;
  int frames = 0;
  bool cancelled = false;

  @override
  Future<void> add(Uint8List i420) async {
    if (frames == failAt) throw StateError('kodlayıcı durdu');
    expect(i420.length, width * height * 3 ~/ 2);
    frames++;
  }

  @override
  Future<Uint8List> finish() async => Uint8List.fromList([frames ~/ 30]);

  @override
  Future<void> cancel() async => cancelled = true;
}

class _Video extends VideoAdapter {
  _Video({this.supported = true});
  final bool supported;

  /// Tarayıcının "video üretebilir miyim" yanıtı bu tamamlanana kadar gelmez.
  Completer<void>? answer;
  int? failAt;
  final List<_Encoder> opened = [];

  @override
  Future<bool> available() async {
    await answer?.future;
    return supported;
  }

  @override
  Future<VideoEncoder> open({required int width, required int height, required int fps}) async {
    if (!supported) throw UnsupportedError('H.264');
    final e = _Encoder(width, height, failAt);
    opened.add(e);
    return e;
  }
}

class _Files extends FileAdapter {
  final List<(String, String, String, int)> out = [];

  /// Sistemin paylaşma penceresi bu tamamlanana kadar açık kalır.
  Completer<void>? sheet;

  @override
  Future<bool> save(Uint8List bytes, String fileName, String mimeType) async {
    out.add(('kaydet', fileName, mimeType, bytes.single));
    return true;
  }

  @override
  Future<void> share(Uint8List bytes, String fileName, String mimeType) async {
    out.add(('paylaş', fileName, mimeType, bytes.single));
    await sheet?.future;
  }
}

/// 20 × 14 desen; [rows] satırı işlenmiş, [unknown] ilmeğin sırası bilinmiyor.
Future<ProjectController> _open(_Video video, {_Files? files, bool pro = false, String lang = 'tr', int rows = 9, int unknown = 0, int height = 14}) async {
  final a = AppController(
    repo: Repository(await databaseFactoryMemory.openDatabase('film-${_n++}')),
    engine: EngineRunner(),
    files: files ?? _Files(),
    video: video,
    purchases: FakePurchaseGateway(delay: Duration.zero),
  );
  await a.init();
  if (pro) a.entitlement = const Entitlement(owned: true);
  await a.setLocale(Locale(lang));
  final g = PatternGrid(20, height);
  for (var i = 0; i < g.length; i++) {
    g.cells[i] = (i ~/ 3) % 4;
  }
  final p = await a.createProject(
    name: 'Lale',
    kind: ProjectKind.text,
    grid: g,
    palette: demoCatalog.threads.sublist(0, 4),
    settings: GenerationSettings(cols: 20, rows: height),
  );
  final c = await ProjectController.open(a, p.id);
  for (var i = 0; i < unknown; i++) {
    c.rev.progress[g.length - 1 - i] = true;
  }
  for (var y = 0; y < rows; y++) {
    await c.markRow(y);
  }
  await c.flush();
  return c;
}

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
      home: home ?? FilmScreen(controller: c),
    ),
  );
  if (home == null) await _until(tester, () => _image(tester) != null, reason: 'ilk kare');
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump();
}

Future<void> _close(WidgetTester tester, ProjectController c) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
  c.dispose();
}

RawImage? _raw(WidgetTester tester) {
  final f = find.descendant(of: find.byType(FilmPlayer), matching: find.byType(RawImage));
  return f.evaluate().isEmpty ? null : tester.widget<RawImage>(f);
}

Object? _image(WidgetTester tester) => _raw(tester)?.image;
double _position(WidgetTester tester) => tester.widget<Slider>(find.byType(Slider)).value;
bool _enabled(WidgetTester tester, String label) =>
    tester.widget<ButtonStyleButton>(find.ancestor(of: find.text(label), matching: find.bySubtype<ButtonStyleButton>())).enabled;

void main() {
  group('K34 ilerleme videosu ekranı', () {
    testWidgets('Ücretsiz: kendiliğinden oynar, örnek kaydedilir; paylaşınca yeniden hazırlanmaz', (tester) async {
      final video = _Video(), files = _Files();
      final c = (await tester.runAsync(() => _open(video, files: files)))!;
      await _show(tester, c);
      expect(find.byTooltip('Duraklat'), findsOneWidget);
      final first = _image(tester);
      await tester.pump(const Duration(seconds: 3));
      await _until(tester, () => _image(tester) != first, reason: 'kareler ilerliyor');
      expect(_position(tester), closeTo(0.5, 0.2));
      await tester.pump(const Duration(seconds: 4));
      expect(_position(tester), 1);
      expect(find.byTooltip('Baştan oynat'), findsOneWidget);

      await _tap(tester, find.text('Cihaza kaydet'));
      expect(find.textContaining('Video hazırlanıyor'), findsOneWidget);
      expect(
        [
          for (final t in ['Cihaza kaydet', 'Paylaş']) _enabled(tester, t),
        ],
        [false, false],
      );
      await _until(tester, () => files.out.isNotEmpty);
      await tester.pump();
      expect(files.out.single, ('kaydet', 'Lale.mp4', 'video/mp4', 6));
      expect((video.opened.single.width, video.opened.single.height, video.opened.single.frames), (720, 720, 180));
      expect(find.text('Video kaydedildi.'), findsOneWidget);
      expect(find.textContaining('Video hazırlanıyor'), findsNothing);

      await _tap(tester, find.text('Paylaş'));
      await _until(tester, () => files.out.length == 2);
      expect(files.out.last, ('paylaş', 'Lale.mp4', 'video/mp4', 6));
      expect(video.opened.length, 1, reason: 'hazır dosya paylaşıldı');

      files.sheet = Completer();
      await _tap(tester, find.text('Dikey'));
      await _tap(tester, find.text('Paylaş'));
      await _until(tester, () => files.out.length == 3);
      expect((video.opened.last.width, video.opened.last.height), (720, 1280));
      await tester.pump();
      expect(find.textContaining('Video hazırlanıyor'), findsNothing, reason: 'dosya hazır, paylaşma penceresi açık');
      expect(_enabled(tester, 'Paylaş'), isFalse, reason: 'ikinci pencere açılmaz');
      files.sheet!.complete();
      await _until(tester, () => _enabled(tester, 'Paylaş'));
      expect(tester.takeException(), isNull);
      await _close(tester, c);
    });

    testWidgets('Uzun video ücretsizde izlenir, kaydetmek Pro ister; satın alınca istek kaldığı yerden sürer', (tester) async {
      final video = _Video(), files = _Files();
      final c = (await tester.runAsync(() => _open(video, files: files)))!;
      await _show(tester, c);
      await _tap(tester, find.text('15 sn · Pro'));
      await tester.pump(const Duration(milliseconds: 7500));
      expect(_position(tester), closeTo(0.5, 0.05), reason: 'seçilen uzunlukta oynar');
      expect(find.byType(BottomSheet), findsNothing);

      const reason = 'Uzun ve yüksek çözünürlüklü ilerleme videosu Pro gerektirir.';
      await _tap(tester, find.text('Cihaza kaydet'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(reason), findsOneWidget);
      await _tap(tester, find.text('Şimdi değil'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(reason), findsNothing);
      expect([...video.opened, ...files.out], isEmpty);

      await _tap(tester, find.text('Cihaza kaydet'));
      await tester.pump(const Duration(seconds: 1));
      await _tap(tester, find.byIcon(Icons.star_outline));
      await _until(tester, () => files.out.isNotEmpty);
      expect(files.out.single.$4, 15);
      expect((video.opened.single.width, video.opened.single.height, video.opened.single.frames), (1080, 1080, 450));
      await tester.pump();
      expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '15 sn')).selected, isTrue);
      expect(find.textContaining('Pro'), findsNothing);
      expect(tester.takeException(), isNull);
      await _close(tester, c);
    });

    testWidgets('Vazgeçince ve hatada kodlayıcı bırakılır, dosya çıkmaz, yeniden denenebilir', (tester) async {
      final video = _Video(), files = _Files();
      final c = (await tester.runAsync(() => _open(video, files: files, pro: true)))!;
      await _show(tester, c);
      expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '15 sn')).selected, isTrue);
      await _tap(tester, find.text('Paylaş'));
      await _until(tester, () => video.opened.isNotEmpty && video.opened.last.frames > 3);
      await _tap(tester, find.byTooltip('Vazgeç'));
      await _until(tester, () => find.textContaining('Video hazırlanıyor').evaluate().isEmpty);
      expect(video.opened.single.cancelled, isTrue);
      expect(files.out, isEmpty);
      expect(find.byType(SnackBar), findsNothing);

      video.failAt = 20;
      await _tap(tester, find.text('Paylaş'));
      await _until(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
      expect(find.text('Video hazırlanamadı. Uygulamayı açık tutup yeniden dene.'), findsOneWidget);
      expect(video.opened.last.cancelled, isTrue);
      expect(files.out, isEmpty);

      video.failAt = null;
      await _tap(tester, find.text('Paylaş'));
      await _until(tester, () => files.out.isNotEmpty);
      // Hazırlanırken ekrandan çıkınca iş durur.
      await _tap(tester, find.text('30 sn'));
      await _tap(tester, find.text('Paylaş'));
      await _until(tester, () => video.opened.length == 4 && video.opened.last.frames > 3);
      await tester.pumpWidget(const SizedBox());
      await _until(tester, () => video.opened.last.cancelled);
      expect(files.out.length, 1);
      expect(tester.takeException(), isNull);
      await _close(tester, c);
    });

    testWidgets('Oynatıcı: sardırma, yazı ve biçim değişimi; ekran okuyucu tarihi ve yüzdeyi okur', (tester) async {
      final semantics = tester.ensureSemantics();
      final c = (await tester.runAsync(() => _open(_Video(), unknown: 20)))!;
      await _show(tester, c);
      await _tap(tester, find.byTooltip('Duraklat'));
      final at = _position(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(_position(tester), at, reason: 'duraklatıldı');
      expect(find.textContaining('videonun başında hazır görünür: 20.'), findsOneWidget);

      final bar = tester.getRect(find.byType(Slider));
      await tester.tapAt(bar.centerRight - const Offset(1, 0));
      await tester.pump();
      expect(_position(tester), 1);
      final node = tester.getSemantics(find.byType(Slider)).getSemanticsData();
      expect(node.label, 'Videodaki yer');
      expect(node.value, matches(RegExp(r'^\d+ \S+ \d{4} · %71$')));
      await _until(tester, () => (_raw(tester)!.image!.width, _raw(tester)!.image!.height) == (720, 720));

      await _tap(tester, find.text('Dikey'));
      await _until(tester, () => _raw(tester)!.image!.height == 1280);
      expect(_position(tester), 1, reason: 'yer korunur');
      final box = tester.getSize(find.descendant(of: find.byType(FilmPlayer), matching: find.byType(RawImage)));
      expect(box.width / box.height, closeTo(9 / 16, 0.01));
      final withCaption = _image(tester);
      await _tap(tester, find.byType(Switch));
      await _until(tester, () => _image(tester) != withCaption);

      // Geniş ekrana geçince ayarlar solda, video sağda; kaldığı yer değişmez.
      tester.view.physicalSize = const Size(2400, 1600);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(_position(tester), 1);
      expect(tester.getRect(find.byType(FilmPlayer)).left, greaterThan(tester.getRect(find.text('Dikey')).right));
      await _tap(tester, find.byTooltip('Baştan oynat'));
      await tester.pump(const Duration(seconds: 1));
      expect(_position(tester), lessThan(0.4));
      semantics.dispose();
      await _close(tester, c);
    });

    testWidgets('"Hareketi azalt" açıkken kendiliğinden başlamaz, varılan yeri gösterir; istenince oynar', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final c = (await tester.runAsync(() => _open(_Video())))!;
      await _show(tester, c);
      expect(_position(tester), 1);
      await _tap(tester, find.text('30 sn · Pro'));
      await tester.pump(const Duration(seconds: 1));
      expect(_position(tester), 1);
      await _tap(tester, find.byTooltip('Baştan oynat'));
      await tester.pump(const Duration(seconds: 6));
      expect(_position(tester), closeTo(0.2, 0.05), reason: 'gerçek hızında oynar');
      await _close(tester, c);
    });

    testWidgets('Kodlayıcı yoksa yalnız izlenir ve nedeni yazar', (tester) async {
      final c = (await tester.runAsync(() => _open(_Video(supported: false))))!;
      await _show(tester, c);
      await tester.pump();
      expect(find.text('Bu tarayıcı video dosyası hazırlayamıyor. Videoyu burada izleyebilirsin.'), findsOneWidget);
      expect(find.text('Cihaza kaydet'), findsNothing);
      expect(find.text('Paylaş'), findsNothing);
      expect(find.byTooltip('Duraklat'), findsOneWidget);
      await _close(tester, c);
    });

    testWidgets('Tarayıcı yanıtlayana kadar düğme açıktır; kodlayıcı yoksa basınca nedeni yazar', (tester) async {
      final video = _Video(supported: false)..answer = Completer();
      final c = (await tester.runAsync(() => _open(video)))!;
      await _show(tester, c);
      await _tap(tester, find.text('Cihaza kaydet'));
      await _until(tester, () => find.text('Cihaza kaydet').evaluate().isEmpty);
      expect(find.text('Bu tarayıcı video dosyası hazırlayamıyor. Videoyu burada izleyebilirsin.'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing, reason: 'yeniden denemesi önerilmez');
      video.answer!.complete();
      await tester.pump();
      expect(tester.takeException(), isNull);
      await _close(tester, c);
    });

    testWidgets('Paylaş sekmesi: sıra kaydı yokken nasıl oluşacağını yazar, varken videoyu açar', (tester) async {
      Future<ProjectController> tab({required int rows, required String visible}) async {
        final c = (await tester.runAsync(() => _open(_Video(), rows: rows, unknown: 5)))!;
        await _show(
          tester,
          c,
          home: ProjectScreen(key: UniqueKey(), projectId: c.project.id, initialTab: ProjectTab.share),
        );
        await _until(tester, () => find.byType(NavigationBar).evaluate().isNotEmpty);
        await tester.scrollUntilVisible(find.text(visible), 200, scrollable: find.byType(Scrollable).first);
        await tester.pump();
        return c;
      }

      final empty = await tab(rows: 0, visible: 'İlmekleri işaretledikçe sıraları kaydedilir ve video burada oluşur.');
      expect(find.text('Videoyu izle'), findsNothing);
      await _close(tester, empty);
      final c = await tab(rows: 1, visible: 'Videoyu izle');
      await _tap(tester, find.text('Videoyu izle'));
      await _until(tester, () => _image(tester) != null);
      expect(tester.takeException(), isNull);
      await _close(tester, c);
    });

    testWidgets('Desen bitince pencereden video izlenir; dönünce pencerenin sorusu durur (küçük ekran + 2× yazı, de)', (tester) async {
      final c = (await tester.runAsync(() => _open(_Video(), rows: 1, height: 2, lang: 'de')))!;
      await _show(
        tester,
        c,
        size: const Size(320, 568),
        text: 2,
        home: ProjectScreen(projectId: c.project.id, initialTab: ProjectTab.stitch),
      );
      await _until(tester, () => find.byType(NavigationBar).evaluate().isNotEmpty);
      await tester.pump(const Duration(milliseconds: 300));
      await _tap(tester, find.byIcon(Icons.skip_next_outlined)); // son satır
      await _tap(tester, find.byIcon(Icons.table_rows_outlined));
      await _until(tester, () => find.text('Muster fertig!').evaluate().isNotEmpty);
      await tester.pump(const Duration(milliseconds: 300));
      final hint = tester.renderObject<RenderParagraph>(find.descendant(of: find.textContaining('Alle Stiche'), matching: find.byType(RichText)));
      expect(hint.size.height, hint.getMaxIntrinsicHeight(hint.size.width), reason: 'metin kesilmez, kaydırılır');
      await _tap(tester, find.text('Video ansehen'));
      await _until(tester, () => _image(tester) != null);
      await tester.pump(const Duration(seconds: 1));
      await _tap(tester, find.byType(BackButton));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(FilmScreen), findsNothing);
      await _tap(tester, find.text('Als fertig markieren'));
      await _until(tester, () => c.app.projects.single.status == ProjectStatus.completed);
      expect(tester.takeException(), isNull);
      await _close(tester, c);
    });

    for (final lang in ['tr', 'en', 'de', 'es', 'pt']) {
      testWidgets('K16 küçük ekran + 2× yazı ($lang): iki biçim ve hazırlanırken taşma yok', (tester) async {
        final video = _Video();
        final c = (await tester.runAsync(() => _open(video, lang: lang, unknown: 12)))!;
        await _show(tester, c, size: const Size(320, 568), text: 2);
        final screen = tester.getRect(find.byType(Scaffold));
        for (final chip in find.byType(ChoiceChip).evaluate().toList().reversed) {
          await _tap(tester, find.byWidget(chip.widget));
          expect(tester.takeException(), isNull);
          final r = tester.getRect(find.byWidgetPredicate((w) => w is ChoiceChip && w.selected).last);
          expect(r.left >= 0 && r.right <= screen.right, isTrue, reason: '$lang: seçenek ekrana sığıyor');
        }
        await _tap(tester, find.byIcon(Icons.save_alt));
        await tester.pump();
        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        await tester.ensureVisible(find.byIcon(Icons.close));
        await tester.pump();
        expect(tester.takeException(), isNull);
        await _tap(tester, find.byIcon(Icons.close));
        await _until(tester, () => find.byType(LinearProgressIndicator).evaluate().isEmpty);
        expect(tester.takeException(), isNull);
        await _close(tester, c);
      });
    }
  });
}
