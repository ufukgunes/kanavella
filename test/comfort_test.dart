import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/app/project_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/csv_import.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/inventory.dart';
import 'package:kanavella/domain/progress.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/domain/work_log.dart';
import 'package:kanavella/pattern_engine/demo_images.dart';
import 'package:kanavella/pattern_engine/engine.dart';
import 'package:kanavella/pattern_engine/thumb.dart';
import 'package:kanavella/storage/backup.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:sembast/sembast_memory.dart';

/// İşleme rahatlığı paketi (şartname §13, K18–K22 ve K25–K26). Ekran ve görsel testleri: comfort_widget_test.dart.
var _n = 0;

Future<AppController> _app({String? db}) async {
  final a = AppController(
    repo: Repository(await databaseFactoryMemory.openDatabase(db ?? 'comfort-${_n++}')),
    engine: EngineRunner(),
    purchases: FakePurchaseGateway(delay: Duration.zero),
  );
  await a.init();
  return a;
}

/// 84 × 56: sütun çiftse renk 0, tekse 1; (0, 0) boş.
PatternGrid _striped() {
  final g = PatternGrid(84, 56);
  for (var i = 0; i < g.length; i++) {
    g.cells[i] = (i % 84) % 2;
  }
  return g..cells[0] = kEmptyCell;
}

Future<Project> _project(AppController app, PatternGrid g, {int colors = 2}) => app.createProject(
  name: 'Lale',
  kind: ProjectKind.text,
  grid: g,
  palette: demoCatalog.threads.sublist(0, colors),
  settings: GenerationSettings(cols: g.width, rows: g.height),
);

void main() {
  group('K18 alan işaretleme', () {
    test('yalnız alandaki hücreler, tek hareket ve tek geri alma', () async {
      final app = await _app();
      final c = await ProjectController.open(app, (await _project(app, _striped())).id);
      final g = c.rev.grid;
      // 1.–12. sütun, 1.–10. satır; köşeler ters sırada verilse de aynı alan.
      await c.markRect(g.index(11, 9), g.index(0, 0));
      expect(c.rev.progress.countSet, 119, reason: '120 hücrenin biri boş');
      expect(c.rev.progress[0], isFalse, reason: 'boş hücre işaretlenmez');
      expect(c.rev.progress[g.index(12, 0)], isFalse);
      expect(c.rev.progress[g.index(0, 10)], isFalse);
      await c.undo();
      expect(c.rev.progress.isEmpty, isTrue);
      expect(c.canUndo, isFalse, reason: 'tek hareketti');
      c.dispose();
    });

    test('renk odağına uyar; hepsi işaretliyse kaldırır; işaret günlükte kalıcıdır', () async {
      final app = await _app(db: 'comfort-k18');
      final p = await _project(app, _striped());
      final c = await ProjectController.open(app, p.id);
      final g = c.rev.grid;
      c.setFocusColor(1);
      await c.markRect(g.index(0, 0), g.index(11, 9));
      expect(c.rev.progress.countSet, 60);
      expect(
        {
          for (var i = 0; i < g.length; i++)
            if (c.rev.progress[i]) g.cells[i],
        },
        {1},
      );
      // Bir kısmı işaretsizse hepsi işaretlenir, hepsi işaretliyse kaldırılır (satır kuralı).
      await c.toggleCell(g.index(1, 0));
      await c.markRect(g.index(0, 0), g.index(11, 9));
      expect(c.rev.progress.countSet, 60);
      await c.markRect(g.index(0, 0), g.index(3, 1));
      expect(c.rev.progress.countSet, 56);
      final reopened = await Repository(app.repo.db).getRevision(p.activeRevisionId);
      expect(reopened!.progress.countSet, 56);
      c.dispose();
    });
  });

  group('K19 sonraki öbek', () {
    test('üç öbek sırayla gezilir, başa döner, kalan yoksa yok', () {
      final g = PatternGrid(20, 10)..cells.fillRange(0, 200, 0);
      final marks = BitMask(200);
      for (var i = 0; i < 200; i++) {
        marks[i] = true;
      }
      // A: (2,1)–(3,2) çapraz bağlı; B: (15,1); C: (5,8)–(6,8).
      final a = [g.index(2, 1), g.index(3, 2)], b = [g.index(15, 1)], d = [g.index(5, 8), g.index(6, 8)];
      for (final i in [...a, ...b, ...d]) {
        marks[i] = false;
      }
      int? at;
      final visited = <int>[];
      final sizes = <int>[];
      for (var k = 0; k < 4; k++) {
        final n = nextRemaining(g, marks, from: at)!;
        visited.add(n.first);
        sizes.add(n.size);
        at = n.first;
      }
      expect(visited, [a.first, b.first, d.first, a.first]);
      expect(sizes, [2, 1, 2, 2]);
      // İmleç öbeğin ilk hücresinde değil içinde: yine sonrakine geçer.
      expect(nextRemaining(g, marks, from: a.last)!.first, b.first);
      // İmleç bitmiş bir hücredeyse ondan sonraki öbek gelir; sondaysa başa döner.
      expect(nextRemaining(g, marks, from: g.index(0, 5))!.first, d.first);
      expect(nextRemaining(g, marks, from: 199)!.first, a.first);
      for (final i in [...a, ...b, ...d]) {
        marks[i] = true;
      }
      expect(nextRemaining(g, marks, from: at), isNull);
    });

    test('farklı renkler ayrı öbektir, boş hücre öbek değildir, renk odağına uyar', () {
      final g = PatternGrid(6, 1, Uint16List.fromList([0, 0, 1, kEmptyCell, 1, 0]));
      final marks = BitMask(6);
      expect([for (int? at, k = 0; k! < 4; k++) at = nextRemaining(g, marks, from: at)!.first], [0, 2, 4, 5]);
      expect(nextRemaining(g, marks, focusColor: 1)!.first, 2);
      expect(nextRemaining(g, marks, from: 2, focusColor: 1)!.first, 4);
      expect(nextRemaining(g, marks, from: 4, focusColor: 1)!.first, 2);
    });

    test('500 × 500 desende hızlı', () {
      final g = PatternGrid(500, 500);
      for (var i = 0; i < g.length; i++) {
        g.cells[i] = (i * 7919) % 5;
      }
      final sw = Stopwatch()..start();
      expect(nextRemaining(g, BitMask(g.length), from: g.length - 1), isNotNull);
      expect(sw.elapsedMilliseconds, lessThan(2000));
    });
  });

  group('K20 süre tutma ve günlük', () {
    final t0 = DateTime(2026, 6, 10, 20);
    DateTime at(int minutes) => t0.add(Duration(minutes: minutes));

    test('100 ilmek, 30 dakika → saatte 200', () {
      final w = const WorkLog().start(t0).mark(100, at(1)).stop(at(30));
      expect(w.timedSeconds, 1800);
      expect(w.pace, 200);
      expect(w.running, isFalse);
      expect(w.stitchesOn(t0), 100);
    });

    test('açık unutulan sayaç: son işaretten 60 dakika sonrası sayılmaz', () {
      final w = const WorkLog().start(t0).mark(100, at(30));
      expect(w.elapsed(at(600)), const Duration(minutes: 90));
      expect(w.stop(at(600)).timedSeconds, 90 * 60);
      // Ertesi gün işaretlemeye devam edilirse dünkü oturum kapanır, yeni ilmekler ona eklenmez.
      final next = w.mark(10, at(14 * 60));
      expect(next.running, isFalse);
      expect(next.timedStitches, 100);
      expect(next.timedSeconds, 90 * 60);
      expect(next.stitchesOn(at(14 * 60)), 10);
    });

    test('30 dakikadan az kayıtta hız yok; kısa veya boş oturum sayılmaz', () {
      expect(const WorkLog().start(t0).mark(100, at(1)).stop(at(29)).pace, isNull);
      expect(const WorkLog().start(t0).mark(49, at(1)).stop(at(40)).pace, isNull);
      expect(const WorkLog().start(t0).stop(at(50)).timedSeconds, 0);
      expect(const WorkLog().start(t0).mark(5, t0).stop(t0.add(const Duration(seconds: 20))).sessions, 0);
      // Cihaz saati geri alındı: eksi süre oluşmaz.
      expect(const WorkLog().start(t0).mark(5, at(-90)).stop(at(-80)).timedSeconds, 0);
    });

    test('günlük: geri alma düşer, sıfırın altına inmez, son 7 gün toplanır', () {
      var w = const WorkLog().mark(40, t0).mark(-15, at(1));
      expect(w.stitchesOn(t0), 25);
      w = w.mark(-100, at(2));
      expect(w.days, isEmpty);
      w = w.mark(10, t0).mark(20, t0.add(const Duration(days: 6))).mark(5, t0.add(const Duration(days: 7)));
      expect(w.stitchesInLast(7, t0.add(const Duration(days: 6))), 30);
      expect(w.stitchesInLast(7, t0.add(const Duration(days: 7))), 25);
      for (var i = 0; i < 500; i++) {
        w = w.mark(1, t0.add(Duration(days: i)));
      }
      expect(w.days.length, WorkLog.maxDays);
    });

    test('JSON gidiş dönüş; bozuk alan projeyi açılmaz hale getirmez', () {
      final w = const WorkLog().start(t0).mark(12, at(3));
      final back = WorkLog.fromJson(jsonDecode(jsonEncode(w.toJson())));
      expect(back.toJson(), w.toJson());
      expect(back.running, isTrue);
      final bad = WorkLog.fromJson({
        'days': {'2026-06-10': -4, 'x': 3, '2026-06-11': 'a', '2026-06-12': 7},
        'timedSeconds': 'çok',
        'startedAt': 5,
        'pending': 9,
      });
      expect(bad.days, {'2026-06-12': 7});
      expect(bad.running, isFalse);
      expect(bad.pending, 0);
      expect(WorkLog.fromJson('?').isEmpty, isTrue);
    });

    test('denetleyici: işaretler günlüğe girer, elle yazılan hız önceliklidir, örnekler sayılmaz', () async {
      final app = await _app(db: 'comfort-k20');
      final p = await _project(app, _striped());
      final c = await ProjectController.open(app, p.id);
      c.startTimer(DateTime.now().subtract(const Duration(minutes: 50)));
      await c.markRect(0, c.rev.grid.index(83, 1));
      await c.undo();
      await c.markRow(2);
      c.stopTimer();
      final today = DateTime.now();
      expect(c.workLog.stitchesOn(today), 84);
      expect(c.workLog.timedStitches, 84);
      expect(app.measuredPace(c.project), closeTo(84 * 60 / 50, 1));
      await c.flush();
      await app.refreshProjects();
      expect(app.effectivePace(), closeTo(100.8, 1));
      await app.setStitchesPerHour(150);
      expect(app.effectivePace(), 150);
      c.dispose();
      final again = await _app(db: 'comfort-k20');
      expect(again.projects.single.workLog.timedStitches, 84);
    });
  });

  group('K21 rengi boş bırak', () {
    test('toplam düşer, işaret kalkar, geri alınır, yedekten döner', () async {
      final app = await _app();
      final p = await _project(app, _striped());
      final c = await ProjectController.open(app, p.id);
      final before = [...c.rev.grid.cells];
      final total = c.progress.total;
      final ones = c.counts[1];
      await c.clearColor(1);
      expect(c.progress.total, total - ones);
      expect(c.rev.palette, hasLength(1));
      expect(c.rev.grid.isValidFor(1), isTrue);
      expect(c.project.thumb, isNot(p.thumb), reason: 'küçük resim yenilenir');
      await c.clearColor(0);
      expect(c.rev.palette, hasLength(1), reason: 'son renk boş bırakılamaz');

      final (bytes, _) = exportBackup(project: c.project, revisions: await c.listRevisions(), view: c.view);
      final back = importBackup(bytes);
      final active = back.revisions.firstWhere((r) => r.id == back.project.activeRevisionId);
      expect(active.grid.stitchCount, total - ones);

      await c.undo();
      expect(c.rev.grid.cells, before);
      expect(c.rev.palette, hasLength(2));
      c.dispose();
    });

    test('işaretli desende yeni revizyon açılır, boşalan hücre tamamlanmış sayılmaz', () async {
      final app = await _app();
      final c = await ProjectController.open(app, (await _project(app, _striped())).id);
      await c.markRow(0);
      await c.clearColor(1);
      expect(c.project.revisionIds, hasLength(2));
      for (var i = 0; i < c.rev.grid.length; i++) {
        if (c.rev.grid.cells[i] == kEmptyCell) expect(c.rev.progress[i], isFalse);
      }
      expect(c.progress.done, 41);
      c.dispose();
    });
  });

  group('K22 fotoğraf ayarı', () {
    PatternResult run(PhotoAdjust a) => generatePatterns(
      PatternRequest(image: buildDemoParrot(width: 240, height: 160), cols: 60, rows: 40, maxColors: 12, catalog: demoCatalog.threads, adjust: a),
    )[PaletteMode.detailed]!;

    test('0/0/0 eski çıktıyla aynı; değişen ayar deseni değiştirir; iki yol aynı sonucu verir', () async {
      final base = generatePatterns(
        PatternRequest(image: buildDemoParrot(width: 240, height: 160), cols: 60, rows: 40, maxColors: 12, catalog: demoCatalog.threads),
      )[PaletteMode.detailed]!;
      final zero = run(const PhotoAdjust());
      expect(zero.grid.cells, base.grid.cells);
      expect(zero.sourceRgb8, base.sourceRgb8);
      const a = PhotoAdjust(brightness: 20, contrast: 10, saturation: -30);
      final changed = run(a);
      expect(changed.sourceRgb8, isNot(base.sourceRgb8));
      expect(run(a).grid.cells, changed.grid.cells);
      final staged = await generatePatternsStaged(
        PatternRequest(image: buildDemoParrot(width: 240, height: 160), cols: 60, rows: 40, maxColors: 12, catalog: demoCatalog.threads, adjust: a),
        yieldFn: () async {},
      );
      expect(staged[PaletteMode.detailed]!.grid.cells, changed.grid.cells);
    });

    test('yönler doğru; siyah ve beyaz yerinde; −50 doygunluk gridir', () {
      Uint8List px(PhotoAdjust a, List<int> rgb) {
        final v = Uint8List.fromList(rgb);
        a.applyTo(v);
        return v;
      }

      expect(px(const PhotoAdjust(brightness: 50), [0, 0, 0]), [0, 0, 0]);
      expect(px(const PhotoAdjust(brightness: -50), [255, 255, 255]), [255, 255, 255]);
      expect(px(const PhotoAdjust(brightness: 20), [100, 100, 100])[0], greaterThan(100));
      expect(px(const PhotoAdjust(contrast: 30), [60, 60, 60])[0], lessThan(60));
      final gray = px(const PhotoAdjust(saturation: -50), [200, 40, 90]);
      expect(gray.toSet(), hasLength(1));
      final vivid = px(const PhotoAdjust(saturation: 30), [150, 100, 100]);
      expect(vivid[0] - vivid[1], greaterThan(50));
    });

    test('ayar revizyonla saklanır; eski kayıtta nötrdür; bozuk değer sınırlanır', () {
      const s = GenerationSettings(cols: 10, rows: 8, adjust: PhotoAdjust(brightness: 12, saturation: -7));
      final back = GenerationSettings.fromJson((jsonDecode(jsonEncode(s.toJson())) as Map).cast<String, Object?>());
      expect(back.adjust, s.adjust);
      expect(s.copyWith(cols: 12).adjust, s.adjust);
      expect(const GenerationSettings(cols: 10, rows: 8).toJson().containsKey('adjust'), isFalse);
      expect(PhotoAdjust.fromJson({'brightness': 900, 'contrast': 'x'}), const PhotoAdjust(brightness: 50));
    });
  });

  group('K25 iplik listesini dışa aktar', () {
    test('kod, renk, elimde var, miktar, çile ve fiyat aynen döner', () async {
      final app = await _app();
      final demo = demoCatalog.threads[5];
      final list = [
        InventoryEntry(brand: demo.brand, code: demo.code, name: demo.name, owned: true, stockMeters: 12.5, skeinLengthM: 8, skeinStrands: 6),
        const InventoryEntry(brand: 'Ev', code: '007', name: 'Gül, "koyu"', rgb: 0xAA3355, owned: false, separable: false, unitPrice: 8.75, currency: 'TRY'),
        const InventoryEntry(
          brand: 'Ev',
          code: '010',
          name: 'Yaprak; açık',
          rgb: 0x00FF7F,
          stockMeters: 0,
          skeinLengthM: 10,
          skeinStrands: 4,
          separable: false,
        ),
      ];
      for (final e in list) {
        await app.upsertInventory(e);
      }
      final csv = app.exportInventoryCsv();
      for (final e in list) {
        await app.removeInventory(e.key);
      }
      final preview = previewCsv(csv);
      expect(preview.issues, isEmpty);
      expect(preview.ownedInFile, isTrue);
      await app.applyCsvImport(preview, owned: true);
      for (final e in list) {
        final want = e.toJson(), got = app.inventoryFor(e.key)!.toJson();
        if (e.rgb == null) {
          expect(got['rgb'], demo.rgb, reason: 'katalog ipliğinin rengi dosyada da yazar');
          want['rgb'] = demo.rgb;
        }
        expect(got, want, reason: e.key);
      }
      expect(app.userThreads.map((t) => t.code), ['007', '010'], reason: 'katalog ipliği kullanıcı rengi sayılmaz');
    });

    test('dosyadaki değer eldekini günceller; eski dosyalar aynen okunur', () {
      const have = InventoryEntry(brand: 'Ev', code: '1', rgb: 1, owned: true, stockMeters: 5, separable: false);
      final p = previewCsv('brand,code,hex,owned,stockM\nEv,1,#112233,0,2.5\nEv,2,#112233,,\n');
      expect(p.ownedInFile, isFalse, reason: 'ikinci satırda yazmıyor');
      final m = mergeCsvEntry(have, p.entries.first, owned: true, explicitOwned: p.explicitOwned.contains('Ev|1'));
      expect(m.owned, isFalse);
      expect(m.stockMeters, 2.5);
      expect(m.separable, isFalse, reason: 'dosyada yok, eldeki kalır');
      final old = previewCsv('brand,code,name,hex,lengthM,strands,unitPrice,currency\nEv,3,Mavi,#0000FF,8,6,1.5,EUR\n');
      expect(old.ownedInFile, isFalse);
      expect(old.entries.single.stockMeters, isNull);
      expect(old.entries.single.separable, isTrue);
      expect(previewCsv('brand,code,hex,stockM\nEv,4,#112233,-1\n').issues.single.error, CsvRowError.badNumber);
    });
  });

  group('K26 yedek önerisi', () {
    test('300 yeni ilmekte çıkar, "sonra" 7 gün susturur, yedekten sonra kalkar', () async {
      final app = await _app(db: 'comfort-k26');
      final p = await _project(app, _striped());
      final c = await ProjectController.open(app, p.id);
      Future<void> sync() async {
        await c.flush();
        await app.refreshProjects();
      }

      await c.markRect(1, c.rev.grid.index(83, 2)); // 249 ilmek
      await sync();
      expect(app.backupSuggestion(), isNull);
      await c.markRow(3);
      await sync();
      expect(app.backupSuggestion()?.id, p.id);

      final now = DateTime.now();
      await app.snoozeBackupSuggestion(now);
      expect(app.backupSuggestion(now.add(const Duration(days: 6))), isNull);
      expect(app.backupSuggestion(now.add(const Duration(days: 8)))?.id, p.id);
      final again = await _app(db: 'comfort-k26');
      expect(again.backupSuggestion(now.add(const Duration(days: 6))), isNull, reason: 'erteleme kalıcı');

      await c.markBackedUp();
      expect(app.backupSuggestion(now.add(const Duration(days: 30))), isNull, reason: 'yeni ilmek yok');
      await c.markRect(c.rev.grid.index(0, 10), c.rev.grid.index(83, 14));
      await sync();
      expect(app.backupSuggestion(now.add(const Duration(days: 3))), isNull);
      expect(app.backupSuggestion(now.add(const Duration(days: 9)))?.id, p.id);
      c.dispose();
    });

    test('örnek ve arşiv projede çıkmaz; yedekten gelen proje hemen öneri açmaz', () async {
      Project p({bool sample = false, ProjectStatus s = ProjectStatus.active}) => Project(
        id: 'x',
        name: 'x',
        kind: ProjectKind.photo,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        activeRevisionId: 'r',
        revisionIds: ['r'],
        isSample: sample,
        status: s,
        totalStitches: 900,
        doneStitches: 500,
      );
      expect(p().needsBackup(DateTime(2026, 2)), isTrue);
      expect(p(sample: true).needsBackup(DateTime(2026, 2)), isFalse);
      expect(p(s: ProjectStatus.archived).needsBackup(DateTime(2026, 2)), isFalse);

      final app = await _app();
      final c = await ProjectController.open(app, (await _project(app, _striped())).id);
      c.startTimer();
      await c.markRect(1, c.rev.grid.index(83, 9));
      await c.flush();
      final (bytes, _) = exportBackup(project: c.project, revisions: [c.rev], view: c.view);
      c.dispose();
      final (copy, _) = await app.importBackupBytes(bytes);
      expect(copy.doneStitches, 830, reason: '1.–83. sütun × 10 satır');
      expect(copy.needsBackup(DateTime.now()), isFalse);
      expect(copy.workLog.stitchesOn(DateTime.now()), 830, reason: 'günlük yedekle taşınır');
      expect(copy.workLog.running, isFalse, reason: 'süren sayaç taşınmaz');
      expect(copy.thumb, isNotNull);
    });
  });

  group('Küçük resim', () {
    test('en çok 64 piksel, oran korunur, boş hücre kumaş rengidir; yedeğe girmez', () async {
      final g = PatternGrid(200, 100)..cells.fillRange(0, 10000, 0);
      final im = img.decodePng(base64Decode(patternThumb(g, const [0xCC2244])))!;
      expect((im.width, im.height), (64, 32));
      final top = im.getPixel(10, 5), bottom = im.getPixel(10, 28);
      expect((top.r, top.g, top.b), (0xCC, 0x22, 0x44));
      expect((bottom.r, bottom.g, bottom.b), (0xF3, 0xEF, 0xE6));
      final tiny = img.decodePng(base64Decode(patternThumb(PatternGrid(3, 2)..cells[0] = 0, const [0])))!;
      expect((tiny.width, tiny.height), (3, 2));

      final app = await _app();
      final p = await _project(app, _striped());
      expect(p.thumb, isNotNull);
      expect(app.projects.single.thumb, p.thumb);
      final rev = (await app.repo.getRevision(p.activeRevisionId))!;
      final (bytes, _) = exportBackup(project: p, revisions: [rev], view: const ViewState());
      expect(importBackup(bytes).project.thumb, isNull);
    });
  });
}
