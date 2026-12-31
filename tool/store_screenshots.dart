// Mağaza ekran görüntüleri: uygulamanın gerçek ekranlarını beş dilde çizer, başlıkla birleştirir.
//
//   flutter test tool/store_screenshots.dart                       # hepsi
//   LANGS=tr,en SIZES=phone flutter test tool/store_screenshots.dart   # seçilenler
//
// Kilitli desenler kilidiyle görünür; fiyat ülkeye göre değiştiği için görüntülere girmez.
// Çıktı: store/screenshots/<dil>/<boyut>-<sıra>-<ad>.jpg ve feature-1024x500.png (phone ile)
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/purchase_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/domain/entitlement.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/inventory.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/l10n/gen/app_localizations.dart';
import 'package:kanavella/pattern_engine/demo_images.dart';
import 'package:kanavella/pattern_engine/engine.dart';
import 'package:kanavella/pattern_engine/image_input.dart';
import 'package:kanavella/presentation/screens/designs_screen.dart';
import 'package:kanavella/presentation/screens/home_screen.dart';
import 'package:kanavella/presentation/screens/project_screen.dart';
import 'package:kanavella/presentation/screens/setup_screen.dart';
import 'package:kanavella/presentation/screens/text_pattern_screen.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

class _Size {
  const _Size(this.name, this.w, this.h, this.logicalW);
  final String name;
  final int w, h;
  final double logicalW;
}

/// Play telefon (9:16), iPhone 6,9", iPad 13" (Play tablet alanlarında da kullanılabilir).
const _sizes = [_Size('phone', 1080, 1920, 400), _Size('iphone', 1320, 2868, 410), _Size('ipad', 2064, 2752, 1024)];

const _captions = {
  'en': [
    'Your photo, in cross stitch',
    'Compare three versions',
    'Mark every stitch',
    'Know which threads you need',
    'Names and dates',
    'Pick up where you left off',
    '40 ready-made designs',
  ],
  'tr': [
    'Fotoğrafın kanaviçe olsun',
    'Üç seçeneği karşılaştır',
    'Her ilmeği işaretle',
    'Hangi iplik gerekir, gör',
    'İsimler ve tarihler',
    'Kaldığın yerden devam et',
    '40 hazır desen',
  ],
  'de': [
    'Dein Foto als Kreuzstich',
    'Drei Varianten vergleichen',
    'Jeden Stich markieren',
    'Wissen, welches Garn fehlt',
    'Namen und Daten',
    'Weitersticken, wo du warst',
    '40 fertige Motive',
  ],
  'es': [
    'Tu foto, en punto de cruz',
    'Compara tres versiones',
    'Marca cada puntada',
    'Mira qué hilos necesitas',
    'Nombres y fechas',
    'Sigue donde lo dejaste',
    '40 diseños listos',
  ],
  'pt': [
    'A sua foto em ponto de cruz',
    'Compare três versões',
    'Marque cada ponto',
    'Veja que linhas precisa',
    'Nomes e datas',
    'Continue onde parou',
    '40 desenhos prontos',
  ],
};
const _sampleName = {'en': 'Parrot', 'tr': 'Papağan', 'de': 'Papagei', 'es': 'Loro', 'pt': 'Papagaio'};
const _names = {
  'en': ('Emma', '14.02.2026'),
  'tr': ('Elif', '14.02.2026'),
  'de': ('Jürgen', '14.02.2026'),
  'es': ('Begoña', '14.02.2026'),
  'pt': ('João', '14.02.2026'),
};
const _shots = ['preview', 'compare', 'stitch', 'materials', 'text', 'home', 'designs'];

final _boundary = GlobalKey();

Future<void> _loadFonts() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<Object?>;
  for (final f in manifest.cast<Map<String, Object?>>()) {
    final loader = FontLoader(f['family']! as String);
    for (final a in (f['fonts']! as List<Object?>).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(a['asset']! as String));
    }
    await loader.load();
  }
}

Future<void> _settle(WidgetTester t, [bool Function()? ok]) async {
  for (var i = 0; i < 300; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 12)));
    await t.pump(const Duration(milliseconds: 120));
    if (i >= 5 && (ok == null || ok())) return;
  }
  fail('ekran hazır olmadı');
}

ui.Paragraph _paragraph(String text, double size, double width, Color color, {TextAlign align = TextAlign.center, FontWeight weight = FontWeight.w700}) {
  final b = ui.ParagraphBuilder(ui.ParagraphStyle(textAlign: align, height: 1.2))
    ..pushStyle(ui.TextStyle(color: color, fontSize: size, fontWeight: weight, fontFamily: 'NotoSans'))
    ..addText(text);
  return b.build()..layout(ui.ParagraphConstraints(width: width));
}

Future<img.Image> _toImage(ui.Image i) async {
  final d = (await i.toByteData())!;
  return img.Image.fromBytes(width: i.width, height: i.height, bytes: d.buffer, numChannels: 4);
}

/// Başlık üstte, uygulama ekranı altta.
Future<void> _compose(ui.Image shot, _Size s, String caption, Rect frame, String path, {required bool dark}) async {
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  final w = s.w.toDouble(), h = s.h.toDouble();
  c.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = dark ? const Color(0xFF3A2A30) : const Color(0xFFF6D9D8));
  // Seyrek çarpı dokusu: kumaş hissi, okunurluğu bozmayacak kadar soluk.
  final cross = Paint()
    ..color = dark ? const Color(0x14FFFFFF) : const Color(0x18A64D69)
    ..strokeWidth = w / 300;
  final step = w / 24;
  for (var y = 0.5; y * step < frame.top; y++) {
    for (var x = 0.5; x < 24; x++) {
      final o = Offset(x * step, y * step), d = step * .22;
      c
        ..drawLine(o - Offset(d, d), o + Offset(d, d), cross)
        ..drawLine(o - Offset(d, -d), o + Offset(d, -d), cross);
    }
  }
  final p = _paragraph(caption, w * (s.name == 'ipad' ? .05 : .068), w * .9, dark ? const Color(0xFFFBE9EA) : const Color(0xFF5A2438));
  c.drawParagraph(p, Offset(w * .05, (frame.top - p.height) / 2));
  final r = RRect.fromRectAndRadius(frame, Radius.circular(w * .035));
  c
    ..drawRRect(
      r.shift(Offset(0, w * .006)),
      Paint()
        ..color = const Color(0x40000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * .012),
    )
    ..save()
    ..clipRRect(r)
    ..drawImageRect(shot, Rect.fromLTWH(0, 0, shot.width.toDouble(), shot.height.toDouble()), frame, Paint()..filterQuality = FilterQuality.medium)
    ..restore();
  final out = await rec.endRecording().toImage(s.w, s.h);
  final f = File(path)..parent.createSync(recursive: true);
  f.writeAsBytesSync(img.encodeJpg(await _toImage(out), quality: 90));
}

/// Play "öne çıkan görsel" (1024 × 500): solda ad ve cümle, sağda kasnakta işlenmiş papağan.
Future<void> _feature(PatternRevision rev, String caption, String path) async {
  const w = 1024.0, h = 500.0;
  final rec = ui.PictureRecorder();
  final c = Canvas(rec)..drawRect(const Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFFF6D9D8));
  final g = rev.grid;
  const center = Offset(745, 250), radius = 218.0;
  final cell = radius * 2 / g.height;
  c
    ..drawCircle(
      center + const Offset(0, 8),
      radius + 22,
      Paint()
        ..color = const Color(0x33000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    )
    ..drawCircle(center, radius + 20, Paint()..color = const Color(0xFFC89A6A))
    ..drawCircle(center, radius + 8, Paint()..color = const Color(0xFFA87848))
    ..save()
    ..clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: radius)))
    ..drawRect(Rect.fromCircle(center: center, radius: radius), Paint()..color = const Color(0xFFFBF6EC));
  final x0 = center.dx - g.width * cell / 2, y0 = center.dy - g.height * cell / 2;
  final stroke = Paint()
    ..strokeWidth = cell * .34
    ..strokeCap = StrokeCap.round;
  for (var y = 0; y < g.height; y++) {
    for (var x = 0; x < g.width; x++) {
      final v = g.at(x, y);
      if (v == kEmptyCell) continue;
      final o = Offset(x0 + (x + .5) * cell, y0 + (y + .5) * cell), d = cell * .34;
      stroke.color = Color(0xFF000000 | rev.palette[v].thread.rgb);
      c
        ..drawLine(o - Offset(d, d), o + Offset(d, d), stroke)
        ..drawLine(o - Offset(d, -d), o + Offset(d, -d), stroke);
    }
  }
  c.restore();
  final title = _paragraph('Kanavella', 72, 420, const Color(0xFF5A2438), align: TextAlign.left);
  final sub = _paragraph(caption, 34, 400, const Color(0xFF6B3A4A), align: TextAlign.left, weight: FontWeight.w400);
  final top = (h - title.height - sub.height - 8) / 2;
  c
    ..drawParagraph(title, Offset(60, top))
    ..drawParagraph(sub, Offset(62, top + title.height + 8));
  final im = await _toImage(await rec.endRecording().toImage(w.toInt(), h.toInt()));
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(img.encodePng(im.convert(numChannels: 3)));
}

/// Satın alma düğmeleri görünür, fiyat gelmez.
class _Shop extends Fake implements PurchaseGateway {
  @override
  bool get isTest => false;
  @override
  Stream<PurchaseEvent> get events => const Stream.empty();
  @override
  Future<GatewayStatus> status() async => GatewayStatus.available;
  @override
  Future<List<StoreProduct>> loadProducts() async => const [];
  @override
  void dispose() {}
}

Future<AppController> _app(String lang) async {
  final app = AppController(
    repo: Repository(await databaseFactoryMemory.openDatabase('shot-$lang-${DateTime.now().microsecondsSinceEpoch}')),
    engine: EngineRunner(),
    purchases: _Shop(),
  );
  await app.init();
  app.entitlement = const Entitlement(owned: true);
  await app.setLocale(Locale(lang));
  return app;
}

void main() {
  final langs = (Platform.environment['LANGS'] ?? _captions.keys.join(',')).split(',');
  final sizes = (Platform.environment['SIZES'] ?? _sizes.map((s) => s.name).join(',')).split(',');
  setUpAll(_loadFonts);

  for (final lang in langs) {
    testWidgets('ekran görüntüleri $lang', (t) async {
      addTearDown(t.view.reset);
      debugDisableShadows = false;
      for (final s in _sizes.where((s) => sizes.contains(s.name))) {
        final fw = s.w * (s.name == 'ipad' ? .9 : .88);
        final top = s.h * (s.name == 'phone' ? .15 : .14);
        final frame = Rect.fromLTWH((s.w - fw) / 2, top, fw, s.h - top - s.w * .05);
        final scale = fw / s.logicalW;
        t.view
          ..devicePixelRatio = scale
          ..physicalSize = frame.size;
        final app = (await t.runAsync(() => _app(lang)))!;
        final name = _sampleName[lang]!;
        late Project p;
        await t.runAsync(() async {
          p = await app.createSample(pro: true, name: name);
          final rev = (await app.repo.getRevision(p.activeRevisionId))!;
          // Üstten yaklaşık beşte iki işlenmiş; ipliklerin bir bölümü elde var.
          final bits = BitMask(rev.grid.length);
          for (var i = 0; i < rev.grid.length; i++) {
            final x = i % rev.grid.width, y = i ~/ rev.grid.width;
            if (rev.grid.cells[i] != kEmptyCell && (y < 20 || (y < 26 && x < 46))) bits[i] = true;
          }
          rev.progress = bits;
          await app.repo.saveRevision(rev);
          if (s.name == 'phone') await _feature(rev, _captions[lang]!.first, 'store/screenshots/$lang/feature-1024x500.png');
          p.doneStitches = bits.countSet;
          await app.repo.saveProject(p);
          await app.refreshProjects();
          // Malzeme listesinde yeterli, eksik ve miktarı bilinmeyen örnekler.
          for (final (i, e) in rev.palette.take(9).indexed) {
            await app.upsertInventory(
              InventoryEntry(
                brand: e.thread.brand,
                code: e.thread.code,
                name: e.thread.name,
                owned: i != 1,
                stockMeters: i == 2 || i == 1 ? null : (i == 0 ? 4 : 48),
                skeinLengthM: 8,
                skeinStrands: 6,
              ),
            );
          }
        });
        final photo = buildDemoParrot();
        for (final (i, shot) in _shots.indexed) {
          final dark = shot == 'home';
          app.themeMode = dark ? ThemeMode.dark : ThemeMode.light;
          final home = switch (shot) {
            'preview' => ProjectScreen(projectId: p.id),
            'compare' => SetupScreen(
              source: photo,
              encodedSource: encodePngRgba(photo),
              crop: null,
              transparentMode: TransparentMode.empty,
              backgroundRgb: 0xFFFFFF,
              suggestedName: name,
            ),
            'stitch' => ProjectScreen(projectId: p.id, initialTab: ProjectTab.stitch),
            'materials' => ProjectScreen(projectId: p.id, initialTab: ProjectTab.materials),
            'text' => const TextPatternScreen(),
            'designs' => const DesignsScreen(),
            _ => const HomeScreen(),
          };
          await t.pumpWidget(
            RepaintBoundary(
              key: _boundary,
              child: KanavellaApp(key: ValueKey(shot), controller: app, home: home),
            ),
          );
          await _settle(t, () => find.byWidgetPredicate((w) => w is CircularProgressIndicator && w.value == null).evaluate().isEmpty);
          final l = AppLocalizations.of(t.element(find.byType(Scaffold).first));
          if (shot == 'compare') {
            await _settle(t, () => find.byType(LinearProgressIndicator).evaluate().isEmpty);
            if (s.name != 'ipad') {
              await t.scrollUntilVisible(find.text(l.optionsTitle), 300, scrollable: find.byType(Scrollable).first);
              await Scrollable.ensureVisible(t.element(find.text(l.optionsTitle)));
            }
            await _settle(t);
          }
          if (shot == 'preview') {
            await t.tap(find.text(l.viewHoop));
            await _settle(t);
          }
          if (shot == 'stitch') {
            for (var k = 0; k < (s.name == 'ipad' ? 3 : 6); k++) {
              await t.tap(find.byTooltip(l.zoomIn));
              await t.pump();
            }
            await _settle(t);
          }
          if (shot == 'text') {
            await t.enterText(find.byType(TextField).at(0), _names[lang]!.$1);
            await t.enterText(find.byType(TextField).at(1), _names[lang]!.$2);
            FocusManager.instance.primaryFocus?.unfocus();
            await _settle(t);
            if (s.name == 'phone') {
              await t.drag(find.byType(Scrollable).first, const Offset(0, -260));
              await _settle(t);
            }
          }
          expect(t.takeException(), isNull);
          await t.runAsync(() async {
            final b = _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            final im = await b.toImage(pixelRatio: scale);
            await _compose(im, s, _captions[lang]![i], frame, 'store/screenshots/$lang/${s.name}-${i + 1}-$shot.jpg', dark: dark);
            im.dispose();
          });
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 1));
        }
      }
      debugDisableShadows = true;
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
}
