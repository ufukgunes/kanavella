import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/app/project_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/access.dart';
import 'package:kanavella/domain/entitlement.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/domain/thread.dart';
import 'package:kanavella/pattern_engine/engine.dart';
import 'package:kanavella/pattern_engine/stats.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:kanavella/storage/backup.dart';
import 'package:sembast/sembast_memory.dart';

var _dbCounter = 0;

Future<AppController> _app({FakePurchaseGateway? gateway}) async {
  final db = await databaseFactoryMemory.openDatabase('test-${_dbCounter++}');
  final app = AppController(
    repo: Repository(db),
    engine: EngineRunner(),
    purchases: gateway ?? FakePurchaseGateway(delay: Duration.zero),
  );
  await app.init();
  return app;
}

/// 10×8 ızgara, iki renk (sol yarı 0, sağ yarı 1).
Future<Project> _simpleProject(AppController app, {String name = 'Test'}) {
  final g = PatternGrid(10, 8);
  for (var i = 0; i < g.length; i++) {
    g.cells[i] = (i % 10) < 5 ? 0 : 1;
  }
  final threads = demoCatalog.threads;
  return app.createProject(
    name: name,
    kind: ProjectKind.text,
    grid: g,
    palette: [threads[3], threads[40]],
    settings: const GenerationSettings(cols: 10, rows: 8),
  );
}

void main() {
  group('K09 ilerleme günlüğü', () {
    test('zorla kapatma sonrası olaylar yeniden oynatılır, tekrar eden olay tek uygulanır', () async {
      final app = await _app();
      final p = await _simpleProject(app);
      final c = await ProjectController.open(app, p.id);
      // Bir sürükleme: 0..4 (aynı satır) işaretlenir.
      c.beginMarkStroke();
      for (var i = 0; i < 5; i++) {
        c.markTouch(i);
      }
      c.markTouch(2); // aynı hücre ikinci kez tersine dönmez
      await c.commitMarkStroke();
      await c.toggleCell(15);
      // flush çağrılmadan "zorla kapatma": yeni depo örneği aynı veritabanından okur.
      final repo2 = Repository(app.repo.db);
      final rev = await repo2.getRevision(p.activeRevisionId);
      expect(rev, isNotNull);
      expect(rev!.progress.countSet, 6);
      for (final i in [0, 1, 2, 3, 4, 15]) {
        expect(rev.progress[i], isTrue, reason: 'hücre $i');
      }
      // Sıkıştırma sonrası olay kalmaz ve sonuç aynıdır.
      await c.flush();
      expect(await app.repo.pendingEventCount(rev.id), 0);
      final rev2 = await Repository(app.repo.db).getRevision(p.activeRevisionId);
      expect(rev2!.progress.countSet, 6);
      c.dispose();
    });

    test('satır işaretleme ve geri alma', () async {
      final app = await _app();
      final p = await _simpleProject(app);
      final c = await ProjectController.open(app, p.id);
      await c.markRow(3);
      expect(c.progress.done, 10);
      await c.undo();
      expect(c.progress.done, 0);
      await c.redo();
      expect(c.progress.done, 10);
      // Odak rengi: yalnız 0 rengindeki ilmekler.
      c.setFocusColor(1);
      await c.markRow(4);
      expect(c.progressFor(1).done, 10);
      await c.flush();
      c.dispose();
    });
  });

  group('K10 revizyonlar', () {
    test('ilerleme varken düzenleme yeni revizyon açar; eski revizyona kayıpsız dönülür', () async {
      final app = await _app();
      final p = await _simpleProject(app);
      final c = await ProjectController.open(app, p.id);
      await c.markRow(0);
      final firstRev = c.rev.id;
      c.tool = EditTool.paint;
      c.selectedColor = 1;
      await c.beginEditStroke();
      c.editTouch(70);
      c.commitEditStroke();
      expect(c.rev.id, isNot(firstRev), reason: 'ilerleme sonrası ilk düzenleme yeni revizyon');
      expect(c.project.revisionIds.length, 2);
      expect(c.rev.progress.countSet, 10, reason: 'aynı boyutta işaretler korunur');
      final cps = await c.listCheckpoints();
      expect(cps, isNotEmpty);
      await c.switchRevision(firstRev);
      expect(c.rev.id, firstRev);
      expect(c.rev.grid.cells[70], 0, reason: 'eski revizyon değişmemiş');
      expect(c.rev.progress.countSet, 10);
      await c.flush();
      c.dispose();
    });

    // Arayüz vuruş başlangıcını beklemez: ilk hücreler hazırlık (ilk değişiklik noktası,
    // yeni revizyon) bitmeden gelir. Öykünücüde bu hücreler kayboluyordu.
    test('vuruşun ilk hücreleri hazırlık sırasında gelse de boyanır, yeni revizyona yazılır', () async {
      final app = await _app();
      final p = await _simpleProject(app);
      final c = await ProjectController.open(app, p.id);
      await c.markRow(0);
      final firstRev = c.rev.id;
      c.tool = EditTool.paint;
      c.selectedColor = 1;
      final before = [
        for (final i in [40, 41, 42, 43]) c.rev.grid.cells[i],
      ];
      expect(before.where((v) => v != 1), isNotEmpty, reason: 'test hücrelerinin bir kısmı farklı renkte olmalı');
      final ready = c.beginEditStroke(); // beklenmez, arayüzdeki gibi
      c.editTouch(40);
      c.editTouch(41);
      c.editTouch(42);
      c.commitEditStroke(); // parmak hazırlık bitmeden kalktı
      await ready;
      expect(c.rev.id, isNot(firstRev));
      for (final i in [40, 41, 42]) {
        expect(c.rev.grid.cells[i], 1, reason: 'hücre $i boyanmalı');
      }
      expect(c.rev.grid.cells[43], before[3], reason: 'dokunulmayan hücre aynı');
      // Tek geri alma adımı tüm vuruşu geri alır.
      await c.undo();
      for (var k = 0; k < 3; k++) {
        expect(c.rev.grid.cells[40 + k], before[k]);
      }
      // Eski revizyon değişmedi.
      await c.switchRevision(firstRev);
      for (var k = 0; k < 3; k++) {
        expect(c.rev.grid.cells[40 + k], before[k]);
      }

      // İptal edilen vuruşun bekleyen dokunuşları uygulanmaz.
      final old44 = c.rev.grid.cells[44];
      final r2 = c.beginEditStroke();
      c.editTouch(44);
      c.cancelEditStroke();
      await r2;
      expect(c.rev.grid.cells[44], old44);
      await c.flush();
      c.dispose();
    });

    test('farklı boyuta işaret taşınmaz; aynı boyutta yalnız ipliği değişmeyenler taşınır; eski revizyon geri gelir', () async {
      final app = await _app();
      final p = await _simpleProject(app);
      final c = await ProjectController.open(app, p.id);
      await c.markRow(0);
      await c.markRow(1);
      final firstRev = c.rev.id;
      expect(c.rev.progress.countSet, 20);
      final threads = demoCatalog.threads;
      PatternResult result(int cols, int rows, List<ThreadColor> palette) {
        final g = PatternGrid(cols, rows);
        for (var i = 0; i < g.length; i++) {
          g.cells[i] = (i % cols) < cols / 2 ? 0 : 1;
        }
        return PatternResult(
          mode: PaletteMode.detailed,
          cols: cols,
          rows: rows,
          grid: g,
          palette: palette,
          sourceRgb8: Uint8List(cols * rows * 3),
          cleanupChanged: const [],
          stats: PatternStats(stitches: cols * rows, isolated: 0, colors: palette.length, rowColorChanges: rows),
          meanDeltaE: 0,
          p95DeltaE: 0,
          newKeys: const {},
          uniqueSourceColors: palette.length,
          requestedColors: palette.length,
        );
      }

      // 10 × 8 → 12 × 9: koordinatlar farklı ızgaraya ait, tahmini eşleme yapılmaz.
      await c.applyRegenerated(result(12, 9, [threads[3], threads[40]]), const GenerationSettings(cols: 12, rows: 9));
      expect(c.rev.id, isNot(firstRev));
      expect(c.rev.reason, 'resize');
      expect(c.rev.progress.countSet, 0, reason: 'yeni boyuta yanlış işaret taşınmaz');

      // Önceki revizyona dönüş: 20 işaret kayıpsız.
      await c.switchRevision(firstRev);
      expect(c.rev.progress.countSet, 20);

      // Aynı boyut, sağ yarının ipliği değişti: yalnız sol yarıdaki işaretler kalır.
      await c.applyRegenerated(result(10, 8, [threads[3], threads[50]]), const GenerationSettings(cols: 10, rows: 8));
      expect(c.rev.reason, 'regenerate');
      expect(c.rev.progress.countSet, 10);
      for (var i = 0; i < 20; i++) {
        expect(c.rev.progress[i], (i % 10) < 5, reason: 'hücre $i');
      }
      expect(c.project.revisionIds.length, 3);
      await c.flush();
      c.dispose();
    });

    test('renk birleştirme paleti sıkıştırır ve geri alınabilir', () async {
      final app = await _app();
      final p = await _simpleProject(app);
      final c = await ProjectController.open(app, p.id);
      await c.mergeColor(1, 0);
      expect(c.rev.palette.length, 1);
      expect(c.rev.grid.countsPerColor(1).first, 80);
      await c.undo();
      expect(c.rev.palette.length, 2);
      expect(c.rev.grid.cells[9], 1);
      await c.flush();
      c.dispose();
    });
  });

  group('K02 ücretsiz sınırlar', () {
    test('ikinci aktif proje engellenir, örnek projeler sayılmaz', () async {
      final app = await _app();
      expect(app.isPro, isFalse);
      await _simpleProject(app);
      expect(app.canCreateActiveProject, isFalse);
      final s = await app.createSample(pro: false, name: 'Papağan');
      expect(s.isSample, isTrue);
      expect(app.activeCount, 1);
      expect(proReasonsFor(limits: app.limits, width: 61, height: 40, colors: 12), [ProReason.size]);
      expect(proReasonsFor(limits: app.limits, width: 60, height: 60, colors: 16), [ProReason.colors]);
      expect(proReasonsFor(limits: AccessLimits.pro, width: 500, height: 500, colors: 120), isEmpty);
      expect(fitToAxisLimit(120, 80, 60), (60, 40));
    });

    test('ücretsiz boyuta dön: oran korunur, iki eksen 60 içinde, renk 15', () {
      const free = AccessLimits.free;
      // Referans 3:2 papağan 84 × 56 → 60 × 40.
      var f = fitSettingsToLimits(width: 84, aspect: 84 / 56, colors: 12, limits: free);
      expect((f.width, f.height, f.colors), (60, 40, 12));
      // 61 × 60 ve 16 renk → sınır içinde, Pro nedeni kalmaz.
      f = fitSettingsToLimits(width: 61, aspect: 61 / 60, colors: 16, limits: free);
      expect(f.width, lessThanOrEqualTo(60));
      expect(f.height, lessThanOrEqualTo(60));
      expect(f.colors, 15);
      expect(proReasonsFor(limits: free, width: f.width, height: f.height, colors: f.colors), isEmpty);
      // Dikey kadraj: yükseklik sınırı belirler.
      f = fitSettingsToLimits(width: 56, aspect: 56 / 84, colors: 20, limits: free);
      expect((f.width, f.height), (40, 60));
      // Zaten sınır içindeyse değişmez.
      f = fitSettingsToLimits(width: 60, aspect: 1, colors: 15, limits: free);
      expect((f.width, f.height, f.colors), (60, 60, 15));
      // Yuvarlama sınırı aşırsa genişlik bir azaltılır.
      for (final aspect in [0.59, 0.61, 0.99, 1.01, 1.7, 2.9]) {
        for (final w in [61, 100, 250, 500]) {
          final r = fitSettingsToLimits(width: w, aspect: aspect, colors: 50, limits: free);
          expect(r.width <= 60 && r.height <= 60, isTrue, reason: 'w=$w oran=$aspect → ${r.width}×${r.height}');
        }
      }
    });
  });

  group('K15 yetki olayları', () {
    test('başarılı, tekrar, iptal, bekleyen ve iade olayları', () {
      var e = Entitlement.none;
      PurchaseEvent ev(PurchaseEventKind k, String? tx, {bool test = false}) =>
          PurchaseEvent(kind: k, productId: kProProductId, transactionId: tx, isTest: test);
      var ch = applyPurchaseEvent(e, ev(PurchaseEventKind.pending, null), acceptTest: false);
      expect(ch.next.owned, isFalse);
      expect(ch.next.pending, isTrue);
      e = ch.next;
      ch = applyPurchaseEvent(e, ev(PurchaseEventKind.purchased, 't1'), acceptTest: false);
      expect(ch.next.owned, isTrue);
      e = ch.next;
      ch = applyPurchaseEvent(e, ev(PurchaseEventKind.purchased, 't1'), acceptTest: false);
      expect(ch.duplicate, isTrue);
      expect(ch.changed, isFalse);
      ch = applyPurchaseEvent(e, ev(PurchaseEventKind.cancelled, null), acceptTest: false);
      expect(ch.next.owned, isTrue, reason: 'iptal mevcut yetkiyi kaldırmaz');
      ch = applyPurchaseEvent(e, ev(PurchaseEventKind.refunded, 't1'), acceptTest: false);
      expect(ch.next.owned, isFalse);
      // Test olayı canlı derlemede kabul edilmez.
      ch = applyPurchaseEvent(Entitlement.none, ev(PurchaseEventKind.purchased, 'x', test: true), acceptTest: false);
      expect(ch.next.owned, isFalse);
      // Başka ürün yok sayılır.
      ch = applyPurchaseEvent(
        Entitlement.none,
        const PurchaseEvent(kind: PurchaseEventKind.purchased, productId: 'other', transactionId: 'y'),
        acceptTest: true,
      );
      expect(ch.next.owned, isFalse);
    });

    test('test sağlayıcısı ile satın alma, geri yükleme ve iade uygulamaya yansır; veri korunur', () async {
      final gw = FakePurchaseGateway(delay: Duration.zero);
      final app = await _app(gateway: gw);
      final p = await _simpleProject(app);
      gw.nextOutcome = FakeOutcome.success;
      await app.buyPro();
      await pumpEventQueue();
      expect(app.isPro, isTrue);
      expect(app.entitlement.test, isTrue);
      gw.nextOutcome = FakeOutcome.refund;
      await app.buyPro();
      await pumpEventQueue();
      expect(app.isPro, isFalse);
      expect((await app.repo.listProjects()).map((e) => e.id), contains(p.id));
    });
  });

  group('Yedek içe aktarma uygulama düzeyi', () {
    test('ücretsiz sürümde aktif proje varken içe aktarılan yedek arşive gider', () async {
      final app = await _app();
      final p = await _simpleProject(app);
      final c = await ProjectController.open(app, p.id);
      await c.markRow(1);
      await c.flush();
      c.dispose();
      final revs = [(await app.repo.getRevision(p.activeRevisionId))!];
      final (bytes, _) = exportBackup(project: p, revisions: revs, view: await app.repo.getView(p.id));
      final (imported, archived) = await app.importBackupBytes(bytes);
      expect(archived, isTrue);
      expect(imported.id, isNot(p.id));
      final r = await app.repo.getRevision(imported.activeRevisionId);
      expect(r!.progress.countSet, 10);
    });
  });
}
