// K39: eski sürümün gerçekten yazdığı veri bu sürümde eksiksiz açılır.
// Veri `test/fixtures/upgrade/` altındadır; yeni sürümünki `tool/upgrade_fixture.dart` ile eklenir, eskiler değişmez.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/adapters/engine/engine_runner.dart';
import 'package:kanavella/adapters/purchase/fake_gateway.dart';
import 'package:kanavella/app/app.dart';
import 'package:kanavella/app/app_controller.dart';
import 'package:kanavella/app/backup_all.dart';
import 'package:kanavella/app/project_controller.dart';
import 'package:kanavella/domain/grid.dart';
import 'package:kanavella/domain/project.dart';
import 'package:kanavella/presentation/screens/home_screen.dart';
import 'package:kanavella/presentation/screens/project_screen.dart';
import 'package:kanavella/storage/backup_set.dart';
import 'package:kanavella/storage/open_database_io.dart';
import 'package:kanavella/storage/repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:sembast/utils/sembast_import_export.dart';

import 'support/data_dump.dart';
import 'support/regenerate.dart';

/// Hücre başına iplik anahtarı; palet sırası değişse de aynı desen aynı listeyi verir.
List<String?> _threads(PatternGrid g, List<PaletteEntry> palette) => [for (final c in g.cells) c == kEmptyCell ? null : palette[c].thread.key];

void main() {
  final versions = Directory('test/fixtures/upgrade').listSync().whereType<Directory>().toList()..sort((a, b) => a.path.compareTo(b.path));

  test('K39 en az iki sürümün verisi var', () => expect(versions.length, greaterThanOrEqualTo(2)));

  for (final dir in versions) {
    final name = dir.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
    group('K39 $name', () {
      late Directory tmp;
      late String path;
      final expected = jsonDecode(File('${dir.path}/expected.json').readAsStringSync()) as Map<String, Object?>;

      setUp(() {
        tmp = Directory.systemTemp.createTempSync('kanavella-upgrade');
        path = '${tmp.path}/kanavella.db';
        File('${dir.path}/kanavella.db').copySync(path);
      });
      tearDown(() => tmp.deleteSync(recursive: true));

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

      test('her kayıt aynı okunur', () async {
        final app = await open();
        expectContains(await dumpData(app), expected);
        await app.repo.close();
      });

      test('işlemeye devam edilir, kapatıp açınca hiçbir şey kaybolmaz', () async {
        var app = await open();
        final done = <String, int>{};
        for (final p in [...app.projects]) {
          final c = await ProjectController.open(app, p.id);
          final before = Uint8List.fromList(c.rev.progress.bytes);
          final free = [
            for (var i = 0; i < c.rev.grid.length; i++)
              if (c.rev.grid.cells[i] != kEmptyCell && !c.rev.progress[i]) i,
          ];
          if (free.isNotEmpty) {
            await c.toggleCell(free.first);
            await c.undo();
            expect(c.rev.progress.bytes, before, reason: p.name);
            await c.toggleCell(free.last);
          }
          await c.flush();
          done[p.name] = c.progress.done;
          c.dispose();
        }
        await app.repo.close();

        app = await open();
        for (final p in app.projects) {
          final c = await ProjectController.open(app, p.id);
          expect(c.progress.done, done[p.name], reason: p.name);
          expect(p.doneStitches, done[p.name], reason: p.name);
          final old = ((expected['projects'] as Map)[p.name] as Map)['revisions'] as List;
          for (final (i, r) in (await c.listRevisions()).reversed.indexed) {
            // İşaretler dışındaki her şey eski dosyadakiyle aynı kalır.
            final j = (old[i] as Map).cast<String, Object?>();
            expect(r.id, j['id']);
            expect(
              r.palette.map((e) => e.thread.key),
              (j['palette'] as List).map((e) => ((e as Map)['thread'] as Map)).map((t) => '${t['brand']}|${t['code']}'),
            );
          }
          c.dispose();
        }
        await app.repo.close();
      });

      test('kayıtlı fotoğraf ve ayarlardan aynı desen çıkar', () async {
        final app = await open();
        var compared = 0;
        for (final p in app.projects.where((p) => p.hasSource)) {
          final image = await app.engine.decodeStored((await app.repo.getSource(p.id))!);
          for (final id in p.revisionIds) {
            final r = (await app.repo.getRevision(id))!;
            final res = (await app.engine.generate(requestFor(r.settings, image, app.catalog.threads)).result)[r.settings.mode]!;
            final now = [for (final c in res.grid.cells) c == kEmptyCell ? null : res.palette[c].key];
            expect(now, _threads(r.baseGrid, r.effectiveBasePalette), reason: '${p.name} ${r.reason}');
            compared++;
          }
        }
        expect(compared, greaterThanOrEqualTo(3));
        await app.repo.close();
      });

      test('yedekleri geri yüklenir', () async {
        final app = await open();
        final originals = {for (final p in app.projects) p.id: p};
        for (final f in dir.listSync().whereType<File>().where((f) => f.path.endsWith('.kanavella'))) {
          final bytes = f.readAsBytesSync();
          final set = readBackupSet(bytes);
          final before = {for (final p in app.projects) p.id};
          if (set == null) {
            await app.importBackupBytes(bytes);
          } else {
            final r = await app.restoreFromSet(set, items: set.items, threads: true);
            expect(r.failed, isEmpty);
            expect(r.restored, set.items.length);
          }
          final added = [
            for (final p in app.projects)
              if (!before.contains(p.id)) p,
          ];
          expect(added, isNotEmpty, reason: f.path);
          for (final p in added) {
            final o = originals[p.originId]!;
            final a = (await app.repo.getRevision(p.activeRevisionId))!, b = (await app.repo.getRevision(o.activeRevisionId))!;
            expect((p.name, p.kind, p.doneStitches), (o.name, o.kind, o.doneStitches));
            expect(a.grid.cells, b.grid.cells);
            expect(a.progress.bytes, b.progress.bytes);
            expect(a.parkedCells, b.parkedCells);
            expect(jsonEncode(a.toJson()['palette']), jsonEncode(b.toJson()['palette']));
            expect(jsonEncode(a.settings.toJson()), jsonEncode(b.settings.toJson()));
            expect(p.revisionIds.length, o.revisionIds.length);
          }
        }
        await app.repo.close();
      });

      testWidgets('ana ekran ve her projenin bütün sekmeleri açılır', (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.625;
        addTearDown(tester.view.reset);
        // Bileşen testinin sahte saatinde dosyaya yazma bitmez; aynı kayıtlar belleğe alınır.
        final app = (await tester.runAsync(() async {
          final (file, _) = await openDatabaseFile(path);
          final db = await importDatabase(await exportDatabase(file), databaseFactoryMemory, 'upgrade-$name');
          await file.close();
          final a = AppController(
            repo: Repository(db),
            engine: EngineRunner(),
            purchases: FakePurchaseGateway(delay: Duration.zero),
          );
          await a.init();
          return a;
        }))!;
        Future<void> show(String what, Widget w) async {
          await tester.pumpWidget(KanavellaApp(controller: app, home: w));
          for (var i = 0; i < 6; i++) {
            await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(tester.takeException(), isNull, reason: what);
        }

        await show('ana ekran', const HomeScreen());
        expect(find.text('Papağan 60 × 40'), findsWidgets);
        for (final p in [...app.projects]) {
          for (final t in ProjectTab.values) {
            await show('${p.name} ${t.name}', ProjectScreen(key: ValueKey((p.id, t)), projectId: p.id, initialTab: t));
            expect(find.byType(NavigationBar), findsOneWidget, reason: '${p.name} ${t.name}');
          }
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    });
  }

  test('K39 yedeği alınmış eski projede "son yedekten beri" sayısı baştan başlamaz', () {
    final now = DateTime.utc(2027, 1, 20);
    Project read([Map<String, Object?> more = const {}]) => Project.fromJson({
      'id': 'p',
      'name': 'Eski',
      'createdAt': '2026-12-24T10:00:00.000Z',
      'updatedAt': '2026-12-26T10:00:00.000Z',
      'activeRevisionId': 'r',
      'revisionIds': ['r'],
      'totalStitches': 2400,
      'doneStitches': 1200,
      'lastBackupAt': '2026-12-26T10:00:00.000Z',
      ...more,
    });
    final p = read();
    expect(p.needsBackup(now), isFalse, reason: 'yedekten sonra ilmek işlendiği bilinmiyor');
    p.doneStitches += 300;
    expect(Project.fromJson(p.toJson()).needsBackup(now), isTrue, reason: 'yeni 300 ilmek sayılır');
    expect(read({'lastBackupAt': null}).needsBackup(now), isTrue, reason: 'hiç yedeklenmemiş');
    expect(read({'doneAtBackup': 800}).needsBackup(now), isTrue);
  });
}
