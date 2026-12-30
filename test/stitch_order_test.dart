import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/app/project_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/domain/stitch_order.dart';
import 'package:kanavella/pattern_engine/engine.dart';
import 'package:kanavella/pattern_engine/stats.dart';
import 'package:kanavella/storage/backup.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:sembast/sembast_memory.dart' hide Finder;

/// İşleme sırası kaydı (şartname §13 E20: K33).
var _n = 0;

/// 10 × 6; sütunlar sırayla renk 0 ve 1, son hücre boş.
PatternGrid _grid() {
  final g = PatternGrid(10, 6);
  for (var i = 0; i < g.length; i++) {
    g.cells[i] = i % 2;
  }
  return g..cells[59] = kEmptyCell;
}

Future<(AppController, ProjectController)> _open() async {
  final a = AppController(
    repo: Repository(await databaseFactoryMemory.openDatabase('order-${_n++}')),
    engine: EngineRunner(),
    purchases: FakePurchaseGateway(delay: Duration.zero),
  );
  await a.init();
  await a.setLocale(const Locale('tr'));
  final p = await a.createProject(
    name: 'Lale',
    kind: ProjectKind.text,
    grid: _grid(),
    palette: demoCatalog.threads.sublist(0, 2),
    settings: const GenerationSettings(cols: 10, rows: 6),
  );
  return (a, await ProjectController.open(a, p.id));
}

List<int> _cells(PatternRevision r) => [for (final d in r.order.timeline(r.progress)) ...d.cells];

/// Uygulama şu an zorla kapansa diskten okunacak sıra (anlık görüntü + günlük).
Future<List<int>> _fromDisk(AppController app, ProjectController c) async => _cells((await Repository(app.repo.db).getRevision(c.rev.id))!);

/// Her gün için [gün, hücreler…].
List<List<int>> _days(StitchOrder o, BitMask done) => [
  for (final d in o.timeline(done)) [d.day, ...d.cells],
];

void main() {
  group('K33 işleme sırası kaydı', () {
    test('Sıra ve gün tutulur; işareti kalkan sayılmaz, geri gelince eski yerine döner, yeniden işlenen sona geçer', () {
      final o = StitchOrder(12), done = BitMask(12);
      final gece = DateTime(2027, 1, 5, 23, 59), sabah = DateTime(2027, 1, 6, 0, 1);
      void mark(List<int> cells, DateTime at) {
        for (final i in cells) {
          done[i] = true;
        }
        o.mark(cells, at);
      }

      expect(o.timeline(done), isEmpty);
      mark([3, 4, 5], gece);
      mark([0], gece);
      mark([9], sabah);
      final d1 = StitchOrder.dayOf(gece), d2 = StitchOrder.dayOf(sabah);
      expect(d2, d1 + 1, reason: 'yerel gece yarısı yeni gündür');
      expect(o.timeline(done).first.date, DateTime.utc(2027, 1, 5));
      expect(o.timeline(done).map((d) => d.day), [d1, d2]);
      expect(o.timeline(done).map((d) => d.cells), [
        [3, 4, 5, 0],
        [9],
      ]);
      done[4] = false;
      expect(o.timeline(done).first.cells, [3, 5, 0]);
      done[4] = true; // geri alma: yeni işaret bildirilmez
      expect(o.timeline(done).first.cells, [3, 4, 5, 0]);
      mark([4], sabah); // söküp yeniden işledi
      expect(o.timeline(done).map((d) => d.cells), [
        [3, 5, 0],
        [9, 4],
      ]);
    });

    test('Rastgele işaretlemede sade bir günlükle aynı sonucu verir; yazılıp okununca değişmez', () {
      for (var seed = 0; seed < 60; seed++) {
        final r = Random(seed);
        final n = 1 + r.nextInt(50);
        final o = StitchOrder(n);
        final done = BitMask(n);
        final log = <(int, int)>[]; // (hücre, gün): her işaret sona eklenir
        var day = DateTime(2027, 5, 1);
        List<List<int>> model() {
          final last = {for (var k = 0; k < log.length; k++) log[k].$1: k};
          final out = <List<int>>[];
          for (var k = 0; k < log.length; k++) {
            final (cell, d) = log[k];
            if (last[cell] != k || !done[cell]) continue;
            out.isNotEmpty && out.last.first == d ? out.last.add(cell) : out.add([d, cell]);
          }
          return out;
        }

        for (var step = 0; step < 80; step++) {
          final cells = {for (var k = 0; k <= r.nextInt(12); k++) r.nextInt(n)}.toList();
          switch (r.nextInt(5)) {
            case 0:
              for (final i in cells) {
                done[i] = false;
              }
            case 1: // geri alma ya da sırası bilinmeyen eski işaret
              for (final i in cells) {
                done[i] = true;
              }
            case 2:
              day = day.add(Duration(days: r.nextInt(4) - 1)); // cihaz saati geri de alınabilir
            default:
              for (final i in cells) {
                done[i] = true;
                log.add((i, StitchOrder.dayOf(day)));
              }
              o.mark(cells, day);
          }
          expect(_days(o, done), model(), reason: 'tohum $seed adım $step');
        }
        expect(_days(StitchOrder.decode(o.encode(done), n), done), model(), reason: 'tohum $seed');
        expect(_days(StitchOrder.fromJson(base64Encode(o.encode(done)), n), done), model());
        final copy = o.copy();
        o.mark([0], day.add(const Duration(days: 9)));
        expect(_days(copy, done), model(), reason: 'kopya özgün kayıttan bağımsız');
      }
    });

    test('Bozuk veya yarım kayıt sırayı siler, hata vermez ve desenin dışına çıkmaz', () {
      const n = 40;
      final o = StitchOrder(n), done = BitMask(n);
      for (var i = 0; i < n; i++) {
        done[i] = true;
      }
      o.mark([for (var i = 0; i < 12; i++) i, 30, 25, 26, 39], DateTime(2027, 1, 5));
      o.mark([20, 18, 16], DateTime(2027, 1, 9));
      final good = o.encode(done);
      void check(Uint8List bytes) {
        final cells = [for (final d in StitchOrder.decode(bytes, n).timeline(done)) ...d.cells];
        expect(cells.toSet().length, cells.length);
        expect(cells, everyElement(inInclusiveRange(0, n - 1)));
      }

      for (var len = 0; len < good.length; len++) {
        check(Uint8List.sublistView(good, 0, len));
      }
      final r = Random(3);
      for (var k = 0; k < 4000; k++) {
        final b = k.isEven ? Uint8List.fromList(good) : Uint8List.fromList([1, for (var i = 0; i < r.nextInt(30); i++) r.nextInt(256)]);
        b[r.nextInt(b.length)] = r.nextInt(256);
        check(b);
      }
      for (final Object? bad in [null, 7, '%%%', '', <int>[]]) {
        expect(StitchOrder.fromJson(bad, n).timeline(done), isEmpty);
      }
      // Büyük desenin kaydı küçük desene uygulanamaz.
      expect(StitchOrder.decode(good, 20).timeline(BitMask(20, Uint8List.fromList([255, 255, 255]))), isEmpty);
    });

    test('Zorla kapatma, kaydetme ve yeniden açma sırayı değiştirmez', () async {
      final (app, opened) = await _open();
      var c = opened;
      await c.toggleCell(33);
      c.beginMarkStroke();
      for (final i in [14, 13, 12]) {
        c.markTouch(i);
      }
      await c.commitMarkStroke();
      await c.markRow(5); // son hücre boş: 50..58
      final first = [33, 14, 13, 12, 50, 51, 52, 53, 54, 55, 56, 57, 58];
      expect(_cells(c.rev), first);
      expect(await _fromDisk(app, c), first, reason: 'yalnız günlükten');
      await c.flush();
      expect(await app.repo.pendingEventCount(c.rev.id), 0);
      expect(await _fromDisk(app, c), first, reason: 'yalnız anlık görüntüden');
      await c.toggleCell(13); // işaret kalktı
      await c.toggleCell(2);
      await c.toggleCell(13); // yeniden işlendi
      final second = [33, 14, 12, 50, 51, 52, 53, 54, 55, 56, 57, 58, 2, 13];
      expect(_cells(c.rev), second);
      expect(await _fromDisk(app, c), second, reason: 'anlık görüntü + günlük');
      await c.flush();
      c.dispose();
      c = await ProjectController.open(app, c.project.id);
      expect(_cells(c.rev), second);
      await c.toggleCell(0);
      expect(_cells(c.rev), [...second, 0]);
      c.dispose();
      app.dispose();
    });

    test('Yanlışlıkla kaldırılıp geri alınan satır eski yerine döner', () async {
      final (app, c) = await _open();
      final row = [for (var i = 0; i < 10; i++) i];
      await c.markRow(0);
      await c.toggleCell(25);
      await c.markRow(0); // satır tamamdı: işaretler kalktı
      expect(_cells(c.rev), [25]);
      await c.undo();
      expect(_cells(c.rev), [...row, 25]);
      expect(await _fromDisk(app, c), [...row, 25], reason: 'günlük de geri almayı yeni işleme saymaz');
      await c.undo(); // 25
      await c.undo(); // satır
      expect(_cells(c.rev), isEmpty);
      await c.redo();
      await c.redo();
      expect(_cells(c.rev), [...row, 25]);
      await c.flush();
      expect(await _fromDisk(app, c), [...row, 25]);
      c.dispose();
      app.dispose();
    });

    test('Düzenleme, aynı boyutta yeniden üretme, kontrol noktası ve eski revizyon sırayı taşır; yeni boyut sıfırdan başlar', () async {
      final (app, c) = await _open();
      await c.toggleCell(21);
      await c.toggleCell(20);
      await c.toggleCell(7);
      final first = c.rev.id;
      c.selectedColor = 1;
      await c.editTap(20); // iplik değişti: işareti kalkar, yeni revizyon açılır
      expect(c.rev.id, isNot(first));
      expect(_cells(c.rev), [21, 7]);
      await c.undo();
      expect(_cells(c.rev), [21, 20, 7], reason: 'düzenleme geri alındı');
      await c.toggleCell(3);
      await c.flush();
      await c.switchRevision(first);
      expect(_cells(c.rev), [21, 20, 7]);

      PatternResult result(PatternGrid g) => PatternResult(
        mode: PaletteMode.detailed,
        cols: g.width,
        rows: g.height,
        grid: g,
        palette: demoCatalog.threads.sublist(0, 2),
        sourceRgb8: Uint8List(g.length * 3),
        cleanupChanged: const [],
        stats: const PatternStats(stitches: 0, isolated: 0, colors: 2, rowColorChanges: 0),
        meanDeltaE: 0,
        p95DeltaE: 0,
        newKeys: const {},
        uniqueSourceColors: 2,
        requestedColors: 2,
      );
      await c.applyRegenerated(result(_grid()..cells[21] = 0), const GenerationSettings(cols: 10, rows: 6));
      expect(_cells(c.rev), [20, 7], reason: '21. hücrenin ipliği değişti');
      expect(await _fromDisk(app, c), [20, 7]);
      final cp = (await c.listCheckpoints()).firstWhere((p) => p.reason == 'regenerate');
      final small = PatternGrid(4, 3)..cells.fillRange(0, 12, 0);
      await c.applyRegenerated(result(small), const GenerationSettings(cols: 4, rows: 3));
      expect(_cells(c.rev), isEmpty);
      await c.toggleCell(11);
      expect(_cells(c.rev), [11]);
      await c.restoreCheckpoint(cp);
      expect(_cells(c.rev), [21, 20, 7]);
      c.dispose();
      app.dispose();
    });

    test('Yedekte taşınır; sırası olmayan eski yedek açılır ve sonraki işaretler sıraya girer', () async {
      final (app, c) = await _open();
      final (none, before) = exportBackup(project: c.project, revisions: [c.rev], view: c.view);
      expect(before.files.where((f) => f.endsWith('order.bin')), isEmpty);
      expect(importBackup(none).revisions.single.order.timeline(c.rev.progress), isEmpty);
      await c.toggleCell(40);
      await c.markRow(1);
      final (bytes, _) = exportBackup(project: c.project, revisions: [c.rev], view: c.view);
      final back = importBackup(bytes).revisions.single;
      expect(_cells(back), [40, for (var i = 10; i < 20; i++) i]);
      expect(_days(back.order, back.progress), _days(c.rev.order, c.rev.progress));
      // Sırası kayıtlı revizyon yedekte en çok 8 dosyadır; sınır hesabı bunu bilir.
      final two = [c.rev, c.rev.copyAsNew(reason: 'edit')];
      expect(revisionsForBackup(two, c.rev.id, maxFiles: 15), hasLength(1));
      expect(revisionsForBackup(two, c.rev.id, maxFiles: 16), hasLength(2));

      final old = (jsonDecode(jsonEncode(c.rev.toJson())) as Map).cast<String, Object?>()..remove('order');
      final rev = PatternRevision.fromJson(old);
      expect(rev.progress.countSet, 11);
      expect(_cells(rev), isEmpty);
      rev.progress[5] = true;
      rev.order.mark([5], DateTime.now());
      expect(_cells(PatternRevision.fromJson((jsonDecode(jsonEncode(rev.toJson())) as Map).cast<String, Object?>())), [5]);
      c.dispose();
      app.dispose();
    });

    test('En büyük desende kayıt küçük kalır ve defalarca işaretlemek onu büyütmez', () {
      const n = 500 * 500;
      final all = [for (var i = 0; i < n; i++) i], done = BitMask(n);
      for (final i in all) {
        done[i] = true;
      }
      final o = StitchOrder(n);
      for (var k = 0; k < 12; k++) {
        o.mark(all, DateTime(2027, 1, 1 + k));
      }
      expect(o.timeline(done).single.cells.length, n);
      expect(o.encode(done).length, lessThan(2000), reason: 'satır satır işlenen desen');
      o.mark([...all]..shuffle(Random(1)), DateTime(2027, 2, 1));
      expect(o.encode(done).length, lessThan(n * 3.1), reason: 'en kötü durum: rastgele sıra');
    });
  });
}
