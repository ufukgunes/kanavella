import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/app/project_controller.dart';
import 'package:kanavella/catalog/demo_catalog.dart';
import 'package:kanavella/domain/csv_import.dart';
import 'package:kanavella/domain/entitlement.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/presentation/screens/project_screen.dart';
import 'package:kanavella/presentation/screens/share_tab.dart';
import 'package:kanavella/storage/open_database_io.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

/// Yetersiz depolama ve hasarlı veri dosyası: açıklamalı kurtarma, sessiz kayıp yok.
class _FullDisk extends Repository {
  _FullDisk(super.db);
  bool full = false;

  Future<T> _io<T>(Future<T> Function() f) => full ? Future<T>.error(const FileSystemException('No space left on device')) : f();

  @override
  Future<int> appendProgress(String projectId, ProgressEvent e) => _io(() => super.appendProgress(projectId, e));
  @override
  Future<void> saveRevision(PatternRevision rev) => _io(() => super.saveRevision(rev));
  @override
  Future<void> saveProject(Project p) => _io(() => super.saveProject(p));
  @override
  Future<void> saveView(String projectId, ViewState v) => _io(() => super.saveView(projectId, v));
  @override
  Future<void> addRevision(Project p, PatternRevision rev) => _io(() => super.addRevision(p, rev));
  @override
  Future<void> addCheckpoint(String projectId, PatternRevision rev, String reason) => _io(() => super.addCheckpoint(projectId, rev, reason));
  @override
  Future<void> repairAfterWriteError() => _io(super.repairAfterWriteError);
}

/// Diske yazılırken hata veren revizyon.
class _Unwritable extends PatternRevision {
  _Unwritable(PatternRevision r)
    : super(id: 'bad', projectId: r.projectId, createdAt: r.createdAt, settings: r.settings, grid: r.grid, baseGrid: r.baseGrid, palette: r.palette);
  @override
  Map<String, Object?> toJson() => throw StateError('yazılamadı');
}

var _n = 0;

Future<(AppController, _FullDisk, Project)> _setup() async {
  final repo = _FullDisk(await databaseFactoryMemory.openDatabase('full-${_n++}'));
  final app = AppController(
    repo: repo,
    engine: EngineRunner(),
    purchases: FakePurchaseGateway(delay: Duration.zero),
  );
  await app.init();
  await app.setLocale(const Locale('en'));
  final g = PatternGrid(6, 4);
  for (var i = 0; i < g.length; i++) {
    g.cells[i] = i % 2;
  }
  final t = demoCatalog.threads;
  final p = await app.createProject(
    name: 'Disk',
    kind: ProjectKind.text,
    grid: g,
    palette: [t[3], t[40]],
    settings: const GenerationSettings(cols: 6, rows: 4),
  );
  return (app, repo, p);
}

void main() {
  test('Depolama doluyken işaretler bellekte kalır, yer açılınca tamamı kaydedilir', () async {
    final (app, repo, p) = await _setup();
    final c = await ProjectController.open(app, p.id);
    await c.toggleCell(0);
    expect(c.saveFailed, isFalse);
    repo.full = true;
    await c.toggleCell(1);
    await c.markRow(1);
    expect(c.saveFailed, isTrue);
    expect(c.progress.done, 8, reason: 'ekrandaki ilerleme kaybolmaz');
    expect(await c.retrySave(), isFalse);
    repo.full = false;
    await c.toggleCell(23); // sonraki kayıt eskileri de tamamlar
    expect(c.saveFailed, isFalse);
    c.dispose(); // flush yok: süreç sonlanmış gibi
    final again = await ProjectController.open(app, p.id);
    expect(again.progress.done, 9);
    again.dispose();
  });

  test('Geri dönüş noktası yazılamazsa düzenleme başlamaz, desen değişmez', () async {
    final (app, repo, p) = await _setup();
    final c = await ProjectController.open(app, p.id);
    await c.toggleCell(0); // ilerleme var: düzenleme yeni revizyon ister
    final before = List.of(c.rev.grid.cells), id = c.rev.id;
    repo.full = true;
    c.selectedColor = 1;
    await c.editTap(0);
    await c.mergeColor(0, 1);
    expect(c.rev.grid.cells, before);
    expect(c.rev.palette.length, 2);
    expect(c.rev.id, id);
    expect(c.project.revisionIds, [id]);
    expect(c.saveFailed, isTrue);
    repo.full = false;
    await c.editTap(0);
    expect(c.rev.grid.cells[0], 1);
    expect(c.rev.id, isNot(id));
    await c.flush();
    expect(c.saveFailed, isFalse);
    expect((await repo.getRevision(c.rev.id))!.grid.cells[0], 1);
    expect((await repo.getRevision(id))!.progress[0], isTrue, reason: 'önceki revizyonun ilerlemesi korunur');
    c.dispose();
  });

  testWidgets('Kayıt hatası proje ekranında açıklanır ve yeniden denenebilir', (tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final (app, repo, p) = (await tester.runAsync(_setup))!;
    await tester.pumpWidget(
      KanavellaApp(
        controller: app,
        home: ProjectScreen(projectId: p.id),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    await settle();
    repo.full = true;
    tester.state<NavigatorState>(find.byType(Navigator).first); // ekran açık
    await tester.tap(find.text('Stitch').last);
    await settle();
    await tester.tap(find.byType(CustomPaint).hitTestable().first);
    await tester.pump(const Duration(seconds: 1)); // görünüm kaydı
    await settle();
    final banner = find.textContaining('not saved yet');
    expect(banner, findsOneWidget);
    await tester.tap(find.text('Try again'));
    await settle();
    expect(banner, findsOneWidget, reason: 'disk hâlâ dolu');
    repo.full = false;
    await tester.tap(find.text('Try again'));
    await settle();
    expect(banner, findsNothing);
    await tester.pumpWidget(const SizedBox());
    await settle();
  });

  group('Veri dosyası', () {
    late Directory dir;
    late String path;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('kanavella_db');
      path = '${dir.path}${Platform.pathSeparator}k.db';
    });
    tearDown(() => dir.deleteSync(recursive: true));
    final store = StoreRef<String, Object?>('s');

    test('Sağlam dosya kenara ayrılmaz', () async {
      var (db, aside) = await openDatabaseFile(path);
      expect(aside, isFalse);
      await store.record('a').put(db, 1);
      await db.close();
      (db, aside) = await openDatabaseFile(path);
      expect(aside, isFalse);
      expect(await store.record('a').get(db), 1);
      await db.close();
    });

    test('Okunamayan dosya silinmez; kenara ayrılıp boş başlanır', () async {
      File(path).writeAsBytesSync(List.filled(5000, 0));
      final (db, aside) = await openDatabaseFile(path);
      expect(aside, isTrue);
      await store.record('a').put(db, 1);
      await db.close();
      final kept = dir.listSync().whereType<File>().where((f) => f.path.contains('-damaged-')).single;
      expect(kept.lengthSync(), 5000);
    });

    test('Yarım kalan yazımdan sonraki ilk asıl kayıt kaybolmaz', () async {
      var (db, _) = await openDatabaseFile(path);
      await store.record('a').put(db, 1);
      File(path).writeAsStringSync('{"key":"b","store":"s","val', mode: FileMode.append); // disk doldu
      await Repository(db).repairAfterWriteError();
      await store.record('b').put(db, 2);
      await db.close();
      bool aside;
      (db, aside) = await openDatabaseFile(path);
      expect(aside, isFalse);
      expect(await store.record('a').get(db), 1);
      expect(await store.record('b').get(db), 2);
      await db.close();
    });
  });

  test('Yedekten ekleme yarıda kesilirse hiçbir parçası kalmaz', () async {
    final (app, repo, p) = await _setup();
    final good = (await repo.getRevision(p.activeRevisionId))!.copyAsNew(reason: 'edit');
    final bad = _Unwritable(good);
    final copy = Project.fromJson({...p.toJson(), 'id': 'copy', 'activeRevisionId': good.id});
    await expectLater(repo.importProject(copy, [good, bad], view: const ViewState()), throwsA(isA<StateError>()));
    expect(await repo.getRevision(good.id), isNull);
    expect((await repo.listProjects()).map((e) => e.id), [p.id]);
    app.dispose();
  });

  testWidgets('PDF vurgu rengi revizyon değişince aynı ipliği izler, yoksa kalkar', (tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final (app, _, p) = (await tester.runAsync(_setup))!;
    app.entitlement = applyPurchaseEvent(
      app.entitlement,
      const PurchaseEvent(kind: PurchaseEventKind.purchased, productId: kProProductId, transactionId: 't', isTest: true),
      acceptTest: true,
    ).next;
    final c = (await tester.runAsync(() => ProjectController.open(app, p.id)))!;
    await tester.pumpWidget(
      KanavellaApp(
        controller: app,
        home: Scaffold(
          body: ListenableBuilder(
            listenable: c,
            builder: (_, _) => ShareTab(controller: c),
          ),
        ),
      ),
    );
    await tester.pump();
    final drop = find.byType(DropdownButton<int?>);
    int? value() => tester.widget<DropdownButton<int?>>(drop).value;
    expect(app.limits.largePrintPdf, isTrue);
    tester.widget<DropdownButton<int?>>(drop).onChanged!(1);
    await tester.pump();
    await tester.pump();
    expect(value(), 1);
    await tester.runAsync(() => c.mergeColor(0, 1)); // kalan renk artık 0. sırada
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(value(), 0);
    await tester.runAsync(() => c.changeThread(0, demoCatalog.threads[90]));
    await tester.pump();
    expect(value(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(c.flush);
    c.dispose();
  });

  test('CSV: büyük harfli başlık, satır numarası, eksi sayı ve Türkçe kodlama', () {
    final p = previewCsv(
      'Brand;Code;Name;HEX;LengthM;Strands;UnitPrice\r\n\r\nDMC;007;"İki\nsatır";#fff;8;6;0\r\nDMC;008;;zz;8;6;1\r\nDMC;009;;#000;-8;6;1\r\nDMC;010;;#000;0;6;1\r\n',
    );
    expect(p.ok, isTrue);
    expect(p.entries.single.code, '007');
    expect(p.entries.single.skeinLengthM, 8);
    expect([for (final i in p.issues) (i.line, i.error)], [(5, CsvRowError.badColor), (6, CsvRowError.badNumber), (7, CsvRowError.badNumber)]);
    expect(previewCsv('brand,name,hex\nA,b,#fff').headerError, 'code');
    expect(decodeCsvBytes(const [0xDD, 0x70, 0x65, 0xF0, 0xFE, 0xFD], turkish: true), 'İpeğşı');
    expect(decodeCsvBytes(const [0x73, 0x65, 0xF1]), 'señ');
    expect(decodeCsvBytes(utf8.encode('çığ'), turkish: true), 'çığ');
  });
}
