// Yükseltme testinin verisi: bu sürümün gerçekten yazdığı veri dosyası, yedekler ve okunabilir dökümü.
// Her yayından önce bir kez çalıştırılır; klasör değişmeden kalır, sonraki sürümler onu açabilmelidir.
//
//   NAME=1.0.0-20261231 flutter test tool/upgrade_fixture.dart
//
// Çıktı: test/fixtures/upgrade/<NAME>/ (kanavella.db, *.kanavella, expected.json). Var olan klasörün üstüne yazmaz.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/app/backup_all.dart';
import 'package:kanavella/app/project_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/designs/catalog.dart';
import 'package:kanavella/designs/compose.dart';
import 'package:kanavella/domain/fabric.dart';
import 'package:kanavella/domain/focus_region.dart';
import 'package:kanavella/domain/frame_size.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/inventory.dart';
import 'package:kanavella/domain/portrait.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/domain/thread_estimate.dart';
import 'package:kanavella/pattern_engine/engine.dart';
import 'package:kanavella/pattern_engine/image_input.dart';
import 'package:kanavella/pattern_engine/text_pattern.dart';
import 'package:kanavella/storage/backup.dart';
import 'package:kanavella/storage/open_database_io.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart' show Locale, ThemeMode;

import '../test/support/data_dump.dart';
import '../test/support/regenerate.dart';

/// 160 × 120 çizim: gökyüzü, ağaç, güneş. Özgün; fotoğraf değildir.
Uint8List _photo() {
  final im = img.Image(width: 160, height: 120);
  for (final p in im) {
    final v = p.y * 90 ~/ 120;
    p.setRgb(120 + v, 170 + v ~/ 2, 230 - v ~/ 3);
  }
  img.fillRect(im, x1: 0, y1: 88, x2: 159, y2: 119, color: img.ColorRgb8(96, 150, 70));
  img.fillRect(im, x1: 72, y1: 60, x2: 84, y2: 100, color: img.ColorRgb8(110, 72, 44));
  img.fillCircle(im, x: 78, y: 48, radius: 26, color: img.ColorRgb8(40, 110, 58));
  img.fillCircle(im, x: 132, y: 24, radius: 13, color: img.ColorRgb8(250, 206, 60));
  return img.encodeJpg(im, quality: 88);
}

void main() {
  test('yükseltme verisi', () async {
    final name = Platform.environment['NAME'];
    if (name == null || name.isEmpty) fail('NAME verilmedi (ör. 1.0.0-20261231)');
    final target = Directory('test/fixtures/upgrade/$name');
    if (target.existsSync()) fail('${target.path} zaten var; eski sürümün verisi değiştirilmez');
    // Yarıda kalırsa test klasöründe eksik veri bırakmaz.
    final out = Directory.systemTemp.createTempSync('kanavella-fixture');
    addTearDown(() => out.deleteSync(recursive: true));
    final path = '${out.path}/kanavella.db';

    Future<AppController> open() async {
      final (db, damaged) = await openDatabaseFile(path);
      expect(damaged, isFalse);
      final app = AppController(
        repo: Repository(db),
        engine: EngineRunner(),
        purchases: FakePurchaseGateway(delay: Duration.zero),
      );
      await app.init();
      return app;
    }

    Future<void> until(bool Function() done) async {
      for (var i = 0; i < 200 && !done(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(done(), isTrue);
    }

    final app = await open();
    final t = demoCatalog.threads;
    await app.setLocale(const Locale('pt'));
    await app.setThemeMode(ThemeMode.dark);
    await app.setUnit(LengthUnit.inch);
    await app.setCalibration(const UsageCalibration(metersPer100Stitches: 1.4, strandsUsed: 3, wastePct: 15));
    await app.setStitchesPerHour(140);
    await app.setKeepScreenOn(false);
    await app.setOwnColors(true);
    await app.buyPro();
    await until(() => app.isPro);
    await app.buy(designPacks[3].productId);
    await until(() => app.ownsPack(designPacks[3]));
    await app.upsertInventory(InventoryEntry(brand: t[3].brand, code: t[3].code, name: t[3].name, stockMeters: 24.5));
    await app.upsertInventory(InventoryEntry(brand: t[40].brand, code: t[40].code, name: t[40].name, owned: false));
    await app.upsertInventory(
      const InventoryEntry(brand: 'Örnek', code: '007', name: 'Şeftali', rgb: 0xF2B48C, skeinLengthM: 8, skeinStrands: 6, unitPrice: 12.5, currency: 'TRY'),
    );

    // 1: şablonlu, boşluk eklenmiş fotoğraf; düzenlenmiş, yeniden boyutlandırılmış, yarım işlenmiş.
    final photo = _photo();
    final working = await app.engine.decodeWorking(photo);
    const crop = CropSpec(left: -0.1, top: -0.2, width: 1.2, height: 1.4);
    final norm = await app.engine.normalize(working.image, crop);
    GenerationSettings settings(int w, int h) => GenerationSettings(
      cols: w,
      rows: h,
      count: 16,
      marginCm: 4,
      maxColors: 9,
      crop: crop,
      focus: const FocusRegion(0.3, 0.2, 0.3, 0.4),
      frame: const FrameSize(18, 15.75),
      adjust: const PhotoAdjust(brightness: 8, contrast: -12, saturation: 20),
      portrait: const PortraitTemplate(shape: PortraitShape.heart, name: 'Ada', motif: PortraitMotif.star, outline: true),
      transparentMode: TransparentMode.fill,
      backgroundRgb: 0xF3EEE2,
    );
    Future<PatternResult> generate(GenerationSettings s) async =>
        (await app.engine.generate(requestFor(s, norm.image, app.catalog.threads)).result)[PaletteMode.detailed]!;
    final first = settings(40, 35);
    final r1 = await generate(first);
    final p1 = await app.createProject(
      name: 'Ağaç',
      kind: ProjectKind.photo,
      grid: r1.grid,
      palette: r1.palette,
      settings: first,
      sourceRgb8: r1.sourceRgb8,
      normalizedSource: norm.encoded,
      fullSource: photo,
      protect: r1.protect,
    );
    final c1 = await ProjectController.open(app, p1.id);
    await c1.markRow(0);
    await c1.markRow(1);
    c1.tool = EditTool.paint;
    c1.selectedColor = 1;
    await c1.beginEditStroke();
    for (final i in [200, 201, 202, 243]) {
      c1.editTouch(i);
    }
    c1.commitEditStroke();
    await c1.mergeColor(3, 0);
    await c1.changeThread(1, t[100]);
    await c1.flush();
    final second = settings(48, 42);
    await c1.applyRegenerated(await generate(second), second);
    final start = DateTime.now().subtract(const Duration(minutes: 50));
    c1.startTimer(start);
    c1.beginMarkStroke();
    for (var i = 480; i < 520; i++) {
      c1.markTouch(i);
    }
    await c1.commitMarkStroke();
    c1.stopTimer();
    expect(c1.togglePark(600), isTrue);
    expect(c1.togglePark(777), isTrue);
    c1.updateView(const ViewState(scale: 2.5, dx: -40, dy: 12, lastX: 9, lastY: 10));
    await c1.flush();
    final (b1, _) = exportBackup(project: c1.project, revisions: await c1.listRevisions(), view: c1.view, source: await app.repo.getSource(p1.id));
    File('${out.path}/agac.kanavella').writeAsBytesSync(b1);
    await c1.markBackedUp();

    // 2: isim deseni, bitmiş.
    final text = buildTextPattern(TextPatternSpec(lines: const ['İpek', '2026'], textThread: t[90], borderThread: t[12], border: true));
    final p2 = await app.createProject(
      name: 'İpek',
      kind: ProjectKind.text,
      grid: text.grid!,
      palette: text.palette,
      settings: GenerationSettings(cols: text.grid!.width, rows: text.grid!.height, maxColors: text.palette.length),
    );
    final c2 = await ProjectController.open(app, p2.id);
    for (var y = 0; y < text.grid!.height; y++) {
      await c2.markRow(y);
    }
    await c2.flush();
    await app.setStatus(c2.project, ProjectStatus.completed);

    // 3: satın alınmış paketin deseni, yazı eklenmiş.
    final design = designPacks[3].designs[2];
    final composed = composeDesign(design, const ['Ela', '12.05.2026'])!;
    final r3 = threadsForDesign(composed, design.colors, t);
    final p3 = await app.createProject(
      name: 'Çiçek',
      kind: ProjectKind.design,
      grid: r3.grid.copy(),
      palette: r3.palette,
      settings: GenerationSettings(cols: r3.grid.width, rows: r3.grid.height, maxColors: r3.palette.length),
    );
    final c3 = await ProjectController.open(app, p3.id);
    await c3.markRow(r3.grid.height - 2);
    await c3.flush();

    // 4: silinmiş proje iz bırakmaz.
    final p4 = await app.createProject(
      name: 'Silinen',
      kind: ProjectKind.text,
      grid: PatternGrid(10, 10)..cells.fillRange(0, 100, 0),
      palette: [t[5]],
      settings: const GenerationSettings(cols: 10, rows: 10),
    );
    await app.deleteProject(p4);

    final all = (await app.exportAllProjects(includePhotos: true))!;
    File('${out.path}/hepsi.kanavella').writeAsBytesSync(all.bytes);

    // 5: örnek proje; işaretler yalnız günlükte (uygulama zorla kapatıldı).
    final p5 = await app.createSample(pro: false, name: 'Papağan 60 × 40');
    final c5 = await ProjectController.open(app, p5.id);
    await c5.markRow(2);
    await c5.toggleCell(5);
    await c5.toggleCell(6);
    await c5.undo();
    expect(await app.repo.pendingEventCount(p5.activeRevisionId), greaterThan(0));
    await app.repo.close();
    for (final c in [c1, c2, c3, c5]) {
      c.dispose();
    }

    // Aynı sürüm dosyayı yeniden açınca ne görüyor?
    final again = await open();
    final dump = await dumpData(again);
    File('${out.path}/expected.json').writeAsStringSync('${const JsonEncoder.withIndent(' ').convert(dump)}\n');
    await again.repo.close();
    target.createSync(recursive: true);
    for (final f in out.listSync().whereType<File>()) {
      f.copySync('${target.path}/${f.uri.pathSegments.last}');
    }
  }, timeout: const Timeout(Duration(minutes: 2)));
}
