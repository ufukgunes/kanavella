import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/file_adapter.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/app/backup_all.dart';
import 'package:kanavella/app/project_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/entitlement.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/inventory.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/presentation/screens/backup_screen.dart';
import 'package:kanavella/presentation/screens/home_screen.dart';
import 'package:kanavella/presentation/screens/restore_set_screen.dart';
import 'package:kanavella/storage/backup.dart';
import 'package:kanavella/storage/backup_set.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' hide Finder;

/// Bütün projelerin tek dosyada yedeği (şartname §13 E15: K28, K29).
var _n = 0;

class _Repo extends Repository {
  _Repo(super.db);

  /// Bu kadar proje eklendikten sonra yazma hatası verir.
  int? roomFor;

  @override
  Future<void> importProject(Project p, List<PatternRevision> revisions, {Uint8List? source, required ViewState view}) {
    if (roomFor != null && roomFor! <= 0) return Future.error(const FileSystemException('No space left on device'));
    if (roomFor != null) roomFor = roomFor! - 1;
    return super.importProject(p, revisions, source: source, view: view);
  }
}

class _Files extends FileAdapter {
  Uint8List? saved;
  String? name;
  Uint8List? pick;
  bool accept = true;

  @override
  Future<bool> save(Uint8List bytes, String fileName, String mimeType) async {
    if (accept) saved = bytes;
    name = fileName;
    return accept;
  }

  @override
  Future<PickedFile?> pickBackup() async => pick == null ? null : PickedFile('yedek.kanavella', pick!);
}

Future<AppController> _app({bool pro = true, FileAdapter files = const FileAdapter()}) async {
  final a = AppController(
    repo: _Repo(await databaseFactoryMemory.openDatabase('backup-all-${_n++}')),
    engine: EngineRunner(),
    files: files,
    purchases: FakePurchaseGateway(delay: Duration.zero),
  );
  await a.init();
  if (pro) a.entitlement = const Entitlement(owned: true);
  return a;
}

Future<Project> _project(AppController app, String name, {int rows = 10, ProjectStatus status = ProjectStatus.active, Uint8List? photo}) async {
  final g = PatternGrid(40, 30);
  for (var i = 0; i < g.length; i++) {
    g.cells[i] = i % 3;
  }
  final p = await app.createProject(
    name: name,
    kind: ProjectKind.text,
    grid: g,
    palette: demoCatalog.threads.sublist(0, 3),
    settings: const GenerationSettings(cols: 40, rows: 30),
    normalizedSource: photo,
  );
  final c = await ProjectController.open(app, p.id);
  if (rows > 0) await c.markRect(0, g.index(39, rows - 1));
  await c.flush();
  c.dispose();
  await app.refreshProjects();
  final now = app.projects.firstWhere((x) => x.id == p.id);
  if (status != ProjectStatus.active) await app.setStatus(now, status);
  return app.projects.firstWhere((x) => x.id == p.id);
}

/// Sıkıştırılamayan sahte fotoğraf.
Uint8List _noise(int n) {
  var x = 12345;
  return Uint8List.fromList([for (var i = 0; i < n; i++) (x = (x * 1103515245 + 12345) & 0x7FFFFFFF) >> 16 & 0xFF]);
}

Future<BackupAllResult> _export(AppController app, {bool photos = false}) async => (await app.exportAllProjects(includePhotos: photos))!;

Uint8List _rewrite(Uint8List bytes, {Map<String, Object?> Function(Map<String, Object?>)? manifest, String? damage}) {
  final out = Archive();
  for (final f in ZipDecoder().decodeBytes(bytes)) {
    var data = Uint8List.fromList(f.readBytes()!);
    if (f.name == 'manifest.json' && manifest != null) {
      data = Uint8List.fromList(utf8.encode(jsonEncode(manifest((jsonDecode(utf8.decode(data)) as Map).cast<String, Object?>()))));
    }
    if (f.name == damage) data[data.length ~/ 2] ^= 0xFF;
    out.addFile(ArchiveFile.noCompress(f.name, data.length, data));
  }
  return ZipEncoder().encodeBytes(out);
}

void main() {
  group('K28 tüm projeler tek dosyada', () {
    test('desen, işaret, durum, tarih, fotoğraf ve iplik listesi yeni cihazda aynen gelir', () async {
      final a = await _app();
      final photo = _noise(5000);
      final tulip = await _project(a, 'Lale', photo: photo);
      final done = await _project(a, 'Bitmiş', rows: 30, status: ProjectStatus.completed);
      await _project(a, 'Eski', rows: 2, status: ProjectStatus.archived);
      const entry = InventoryEntry(
        brand: 'Pamuk',
        code: '007',
        name: 'Gök, "açık"',
        rgb: 0x88AACC,
        owned: false,
        stockMeters: 12.25,
        skeinLengthM: 8,
        skeinStrands: 6,
        unitPrice: 21.5,
        currency: 'TRY',
      );
      await a.upsertInventory(entry);
      final r = await _export(a, photos: true);
      expect(r.projects.length, 3);
      expect([r.failed, r.omittedPhotos, r.omittedRevisions], [isEmpty, 0, 0]);

      final set = readBackupSet(r.bytes)!;
      expect(set.items.map((i) => i.name).toSet(), {'Lale', 'Bitmiş', 'Eski'});
      expect(set.items.firstWhere((i) => i.name == 'Lale').doneStitches, 400);

      final b = await _app();
      expect(set.items.every((i) => b.onDevice(i) == null), isTrue);
      final res = await b.restoreFromSet(set, items: set.items, threads: true);
      expect([res.restored, res.archived, res.failed, res.threadsAdded], [3, 0, isEmpty, 1]);
      expect(b.inventory.single.toJson(), entry.toJson());
      Project of(String n) => b.projects.firstWhere((p) => p.name == n);
      expect(of('Bitmiş').status, ProjectStatus.completed);
      expect(of('Eski').status, ProjectStatus.archived);
      expect(of('Lale').updatedAt, tulip.updatedAt);
      expect(of('Lale').createdAt, tulip.createdAt);
      expect(of('Bitmiş').doneStitches, done.doneStitches);
      expect(b.projects.map((p) => p.name), a.projects.map((p) => p.name), reason: 'ana ekran sırası korunur');
      expect(await b.repo.getSource(of('Lale').id), photo);
      final before = (await a.repo.getRevision(tulip.activeRevisionId))!, after = (await b.repo.getRevision(of('Lale').activeRevisionId))!;
      expect(after.grid.cells, before.grid.cells);
      expect(after.progress.bytes, before.progress.bytes);
      expect(of('Lale').lastBackupAt, isNotNull);
      expect(b.backupsDue(DateTime.now().add(const Duration(days: 30))), isEmpty, reason: 'zaten yedekli');
    });

    test('aynı dosya ikinci kez açılınca projeler cihazda bulunur; kopyanın yedeği de tanınır', () async {
      final a = await _app();
      await _project(a, 'Lale');
      final set = readBackupSet((await _export(a)).bytes)!;
      expect(a.onDevice(set.items.single)?.name, 'Lale');
      final b = await _app();
      await b.restoreFromSet(set, items: set.items, threads: true);
      expect(b.onDevice(set.items.single), isNotNull);
      final back = readBackupSet((await _export(b)).bytes)!;
      expect(a.onDevice(back.items.single)?.name, 'Lale', reason: 'gidip gelen proje ilk kimliğini taşır');
    });

    test('dokunulmamış örnek alınmaz, işlenmiş örnek alınır; tek proje yedeği toplu sayılmaz', () async {
      final a = await _app();
      final s = await a.createSample(pro: false, name: 'Papağan');
      expect(a.backupCandidates, isEmpty);
      final c = await ProjectController.open(a, s.id);
      await c.markRow(1);
      await c.flush();
      final (single, _) = exportBackup(project: c.project, revisions: [c.rev], view: c.view);
      c.dispose();
      await a.refreshProjects();
      expect(a.backupCandidates.length, 1);
      expect(readBackupSet(single), isNull);
      expect(readBackupSet(Uint8List.fromList(utf8.encode('zip değil'))), isNull);
    });

    test('yedekten sonra öneri kalkar; kaydetmekten vazgeçilirse kalır', () async {
      final a = await _app();
      await _project(a, 'Lale');
      await _project(a, 'Gül');
      expect(a.backupsDue().length, 2);
      final r = await _export(a);
      expect(a.backupsDue().length, 2, reason: 'dosya henüz kaydedilmedi');
      await a.markAllBackedUp(r);
      expect(a.backupsDue(DateTime.now().add(const Duration(days: 30))), isEmpty);
    });

    test('sığmayınca önce fotoğraflar, sonra eski revizyonlar bırakılır; desen atlanmaz', () async {
      final a = await _app();
      for (final n in ['A', 'B', 'C']) {
        final p = await _project(a, n, photo: _noise(60000));
        final c = await ProjectController.open(a, p.id);
        await c.mergeColor(0, 1); // işaretli desende yeni revizyon açar
        await c.flush();
        c.dispose();
      }
      final full = await _export(a, photos: true);
      expect(readBackupSet(full.bytes)!.items.every((i) => i.includesPhoto), isTrue);
      const base = 64 * 1024;
      final some = (await a.exportAllProjects(includePhotos: true, maxBytes: base + 140 * 1024))!;
      expect(some.omittedPhotos, inInclusiveRange(1, 2));
      expect(some.projects.length, 3);
      final bare = await _export(a);
      final partSizes = [for (final i in readBackupSet(bare.bytes)!.items) i.bytes!.length + kBackupSetItemOverhead];
      final tight = (await a.exportAllProjects(includePhotos: true, maxBytes: base + partSizes.fold<int>(0, (x, y) => x + y) - 200))!;
      expect(tight.omittedPhotos, 3);
      expect(tight.omittedRevisions, greaterThan(0));
      final items = readBackupSet(tight.bytes)!.items;
      // Birleşen rengin işaretleri kalktı; etkin revizyonun ilerlemesi aynen dosyada.
      expect([for (final i in items) i.doneStitches], [for (final p in a.projects) p.doneStitches]);
      expect(items.first.doneStitches, 266);
      await expectLater(
        a.exportAllProjects(includePhotos: false, maxBytes: base + 1000),
        throwsA(isA<BackupException>().having((e) => e.error, 'error', BackupError.tooLarge)),
      );
    });

    test('okunamayan proje ötekileri engellemez, adı bildirilir', () async {
      final a = await _app();
      final bad = await _project(a, 'Bozuk');
      await _project(a, 'Sağlam');
      await stringMapStoreFactory.store('revisions').record(bad.activeRevisionId).delete(a.repo.db);
      final r = await _export(a);
      expect(r.failed, ['Bozuk']);
      expect(readBackupSet(r.bytes)!.items.single.name, 'Sağlam');
      await a.markAllBackedUp(r);
      expect(a.backupsDue().single.name, 'Bozuk', reason: 'yedeğe girmeyen proje yedeklenmiş sayılmaz');
    });

    test('iptal edilince dosya oluşmaz', () async {
      final a = await _app();
      await _project(a, 'Lale');
      expect(await a.exportAllProjects(includePhotos: false, cancelled: () => true), isNull);
    });
  });

  group('K29 toplu geri yükleme sınırları', () {
    test('ücretsiz sürümde en son çalışılan aktif kalır, kalanlar arşive; iplik kotası bildirilir', () async {
      final a = await _app();
      for (final n in ['Bir', 'İki', 'Üç']) {
        await _project(a, n);
      }
      await _project(a, 'Bitmiş', status: ProjectStatus.completed);
      for (var i = 0; i < 20; i++) {
        await a.upsertInventory(InventoryEntry(brand: 'P', code: '$i', rgb: i));
      }
      final set = readBackupSet((await _export(a)).bytes)!;
      final b = await _app(pro: false);
      await b.upsertInventory(const InventoryEntry(brand: 'P', code: '3', rgb: 3, stockMeters: 5));
      final r = await b.restoreFromSet(set, items: set.items, threads: true);
      expect([r.restored, r.archived, r.threadsAdded, r.threadsSkipped], [4, 2, 14, 5]);
      expect(b.activeProjects.single.name, 'Üç');
      expect(b.projects.firstWhere((p) => p.name == 'Bitmiş').status, ProjectStatus.completed);
      expect(b.inventoryFor('P|3')!.stockMeters, 5, reason: 'var olan kayıt değişmez');
    });

    test('bir proje bozuksa kalanlar geri yüklenir', () async {
      final a = await _app();
      await _project(a, 'Bir');
      await _project(a, 'İki');
      await a.upsertInventory(const InventoryEntry(brand: 'P', code: '1', rgb: 1));
      final bytes = (await _export(a)).bytes;
      var set = readBackupSet(_rewrite(bytes, damage: 'projects/0001.kanavella'))!;
      expect([for (final i in set.items) i.damaged], [true, false]);
      final b = await _app();
      final r = await b.restoreFromSet(
        set,
        items: [
          for (final i in set.items)
            if (!i.damaged) i,
        ],
        threads: true,
      );
      expect([r.restored, r.threadsAdded], [1, 1]);
      set = readBackupSet(_rewrite(bytes, damage: 'threads.json'))!;
      expect([set.threadsDamaged, set.threads, set.items.any((i) => i.damaged)], [true, isEmpty, false]);
    });

    test('yeni sürüm ve bozuk manifest açıklamalı hata verir', () async {
      final a = await _app();
      await _project(a, 'Bir');
      final bytes = (await _export(a)).bytes;
      Matcher error(BackupError e) => throwsA(isA<BackupException>().having((x) => x.error, 'error', e));
      expect(() => readBackupSet(_rewrite(bytes, manifest: (m) => {...m, 'formatVersion': 2})), error(BackupError.unsupportedVersion));
      expect(() => readBackupSet(_rewrite(bytes, manifest: (m) => {...m, 'projects': 'yok'})), error(BackupError.missingManifest));
      // Yarım inen dosya hiçbir şey eklemez.
      final half = Uint8List.sublistView(bytes, 0, bytes.length ~/ 2);
      expect(readBackupSet(half), isNull);
      await expectLater(a.importBackupBytes(half), error(BackupError.notArchive));
      expect(a.projects.length, 1);
    });

    test('depolama dolarsa yazılanlar kalır, kalanların adı bildirilir', () async {
      final a = await _app();
      for (final n in ['Bir', 'İki', 'Üç']) {
        await _project(a, n);
      }
      await a.upsertInventory(const InventoryEntry(brand: 'P', code: '1', rgb: 1));
      final set = readBackupSet((await _export(a)).bytes)!;
      final b = await _app();
      (b.repo as _Repo).roomFor = 1;
      final r = await b.restoreFromSet(set, items: set.items, threads: true);
      expect(
        [r.restored, r.failed, r.threadsFailed, r.threadsAdded],
        [
          1,
          ['İki', 'Bir'],
          true,
          0,
        ],
      );
      expect(b.projects.single.name, 'Üç');
    });
  });

  group('ekranlar (320×568 + 2× yazı, de)', () {
    Future<void> settle(WidgetTester tester, [int n = 12]) async {
      for (var i = 0; i < n; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
        await tester.pump(const Duration(milliseconds: 80));
      }
    }

    Future<void> show(WidgetTester tester, AppController app, Widget home) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(640, 1136);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.runAsync(() => app.setLocale(const Locale('de')));
      await tester.pumpWidget(KanavellaApp(controller: app, home: home));
      await settle(tester, 2);
    }

    Future<void> tap(WidgetTester tester, Finder f) async {
      await tester.scrollUntilVisible(f, 120, scrollable: find.byType(Scrollable).last);
      await tester.pump();
      await tester.tap(f);
      await tester.pump();
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await settle(tester, 2);
      await tester.pump(const Duration(seconds: 5));
    }

    testWidgets('iki proje birikince ana ekran toplu yedeğe götürür; yedek kaydedilir', (tester) async {
      final files = _Files();
      final app = (await tester.runAsync(() async {
        final a = await _app(files: files);
        await _project(a, 'Lale');
        await _project(a, 'Gül');
        return a;
      }))!;
      await show(tester, app, const HomeScreen());
      expect(find.textContaining('in 2 Projekten'), findsOneWidget);
      await tap(tester, find.text('Sichern'));
      await settle(tester, 8);
      expect(find.byType(BackupScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      files.accept = false;
      await tap(tester, find.text('Alle sichern'));
      await settle(tester, 20);
      expect(files.name, matches(RegExp(r'^kanavella-\d{4}-\d\d-\d\d\.kanavella$')));
      expect(app.backupsDue().length, 2, reason: 'kaydetme penceresi kapatıldı');
      files.accept = true;
      await tap(tester, find.text('Alle sichern'));
      await settle(tester, 20);
      expect(find.textContaining('Sicherung gespeichert: 2 Projekte'), findsOneWidget);
      expect(app.backupsDue(), isEmpty);
      expect(readBackupSet(files.saved!)!.items.length, 2);
      expect(tester.takeException(), isNull);
      await close(tester);
    });

    testWidgets('geri yükleme: cihazdaki proje seçili gelmez, sınır uyarısı ve sonuç görünür', (tester) async {
      final files = _Files();
      final app = (await tester.runAsync(() async {
        final a = await _app();
        final kept = await _project(a, 'Lale');
        await _project(a, 'Gül');
        await _project(a, 'Karanfil', rows: 4);
        for (var i = 0; i < 20; i++) {
          await a.upsertInventory(InventoryEntry(brand: 'P', code: '$i', rgb: i));
        }
        files.pick = _rewrite((await _export(a)).bytes, damage: 'projects/0001.kanavella');
        final b = await _app(pro: false, files: files);
        final set = readBackupSet(files.pick!)!;
        await b.restoreFromSet(set, items: [set.items.firstWhere((i) => i.name == kept.name)], threads: false);
        return b;
      }))!;
      await show(tester, app, const BackupScreen());
      await tap(tester, find.widgetWithText(OutlinedButton, 'Sicherung wiederherstellen'));
      await settle(tester, 20);
      expect(find.byType(RestoreSetScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      Future<bool?> checked(String t) async {
        await tester.scrollUntilVisible(find.text(t), 100, scrollable: find.byType(Scrollable).last);
        return tester.widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, t)).value;
      }

      expect(await checked('Alle auswählen'), isNull, reason: 'bir kısmı seçili');
      expect(await checked('Karanfil'), isFalse, reason: 'dosyadaki kopyası bozuk');
      expect(await checked('Gül'), isTrue);
      expect(await checked('Lale'), isFalse, reason: 'cihazda var');
      await tester.scrollUntilVisible(find.textContaining('bis zu 15 Garne'), 100, scrollable: find.byType(Scrollable).last);
      await tap(tester, find.text('Auswahl wiederherstellen'));
      await settle(tester, 20);
      expect(find.textContaining('Wiederhergestellte Projekte: 1'), findsOneWidget);
      expect(find.textContaining('nicht hinzugefügte Garne: 5'), findsOneWidget);
      expect(app.projects.map((p) => p.name).toSet(), {'Lale', 'Gül'});
      expect(app.projects.firstWhere((p) => p.name == 'Gül').status, ProjectStatus.archived);
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  });
}
