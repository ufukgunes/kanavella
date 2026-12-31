import 'dart:convert';
import 'dart:typed_data';

import 'package:sembast/sembast.dart';

import '../domain/grid.dart';
import '../domain/ids.dart';
import '../domain/inventory.dart';
import '../domain/project.dart';

/// Yerel veri deposu. Mobilde tek dosyalı ekleme-günlüklü veritabanı, web'de IndexedDB.
/// Fotoğraf, desen ve notlar hiçbir uzak servise gönderilmez.
class Repository {
  Repository(this.db);

  final Database db;

  static const int schemaVersion = 1;
  static const int maxCheckpoints = 5;

  final _projects = stringMapStoreFactory.store('projects');
  final _revisions = stringMapStoreFactory.store('revisions');
  final _events = intMapStoreFactory.store('progress_events');
  final _checkpoints = stringMapStoreFactory.store('checkpoints');
  final _views = stringMapStoreFactory.store('views');
  final _sources = stringMapStoreFactory.store('sources');
  final _inventory = stringMapStoreFactory.store('inventory');
  final _settings = StoreRef<String, Object?>('settings');

  Future<void> migrate() async {
    final v = await _settings.record('schemaVersion').get(db) as int?;
    if (v == null) {
      await _settings.record('schemaVersion').put(db, schemaVersion);
    } else if (v > schemaVersion) {
      throw StateError('Veritabanı daha yeni bir sürümle oluşturulmuş ($v)');
    }
  }

  /// Yazma yarıda kesildiyse (ör. depolama dolu) dosyanın sonunda eksik bir satır kalabilir ve
  /// sonraki ilk kayıt o satıra yapışıp açılışta atlanır. Asıl veriden önce önemsiz bir kayıt
  /// yazılır; kaybolan o olur.
  Future<void> repairAfterWriteError() => _settings.record('writeRepair').put(db, DateTime.now().millisecondsSinceEpoch);

  // ---------------------------------------------------------------- projeler

  Future<List<Project>> listProjects() async {
    final snaps = await _projects.find(db, finder: Finder(sortOrders: [SortOrder('updatedAt', false)]));
    final out = <Project>[];
    for (final s in snaps) {
      try {
        out.add(Project.fromJson(_clone(s.value)));
      } catch (_) {
        // Bozuk kayıt diğer projeleri engellemez.
      }
    }
    return out;
  }

  Future<Project?> getProject(String id) async {
    final v = await _projects.record(id).get(db);
    return v == null ? null : Project.fromJson(_clone(v));
  }

  Future<void> saveProject(Project p) => _projects.record(p.id).put(db, p.toJson());

  /// Yeni proje ve ilk revizyonu tek işlemde yazar.
  Future<void> createProject(Project p, PatternRevision rev, {Uint8List? source, Uint8List? fullSource}) async {
    await db.transaction((txn) async {
      await _revisions.record(rev.id).put(txn, rev.toJson());
      await _projects.record(p.id).put(txn, p.toJson());
      if (source != null) {
        await _sources.record(p.id).put(txn, {'normalized': base64Encode(source), if (fullSource != null) 'full': base64Encode(fullSource)});
      }
    });
  }

  /// Yedekten gelen projeyi bütün revizyonlarıyla tek işlemde ekler: yarıda kesilirse hiçbir parçası kalmaz.
  Future<void> importProject(Project p, List<PatternRevision> revisions, {Uint8List? source, required ViewState view}) async {
    await db.transaction((txn) async {
      for (final r in revisions) {
        await _revisions.record(r.id).put(txn, r.toJson());
      }
      if (source != null) await _sources.record(p.id).put(txn, {'normalized': base64Encode(source)});
      await _views.record(p.id).put(txn, view.toJson());
      await _projects.record(p.id).put(txn, p.toJson());
    });
  }

  /// Kullanıcı onayıyla proje ve tüm verisini siler.
  Future<void> deleteProject(String id) async {
    await db.transaction((txn) async {
      final p = await _projects.record(id).get(txn);
      if (p != null) {
        for (final r in (p['revisionIds'] as List)) {
          await _revisions.record(r as String).delete(txn);
        }
      }
      await _projects.record(id).delete(txn);
      await _views.record(id).delete(txn);
      await _sources.record(id).delete(txn);
      await _checkpoints.delete(txn, finder: Finder(filter: Filter.equals('projectId', id)));
      await _events.delete(txn, finder: Finder(filter: Filter.equals('pid', id)));
    });
  }

  // -------------------------------------------------------------- revizyonlar

  /// Revizyonu anlık görüntü + başarılı günlük kayıtlarıyla yükler.
  Future<PatternRevision?> getRevision(String id) async {
    final v = await _revisions.record(id).get(db);
    if (v == null) return null;
    final rev = PatternRevision.fromJson(_clone(v));
    await _applyPendingEvents(rev);
    return rev;
  }

  /// Günlükte kalan her kayıt anlık görüntüden sonradır: anlık görüntü yazılırken o ana kadarki kayıtlar aynı
  /// işlemde silinir. Kayıt anahtarı [PatternRevision.progressSeq] ile karşılaştırılmaz, çünkü veri dosyası
  /// sıkıştırıldıktan sonra uygulama yeniden açılınca anahtarlar yeniden 1'den başlar.
  Future<void> _applyPendingEvents(PatternRevision rev) async {
    final events = await _events.find(
      db,
      finder: Finder(filter: Filter.equals('rev', rev.id), sortOrders: [SortOrder(Field.key)]),
    );
    final applied = <String>{};
    for (final s in events) {
      final e = ProgressEvent.fromJson(_clone(s.value));
      if (!applied.add(e.id)) continue; // aynı işlem kimliği iki kez işlenmez
      final cells = [
        for (final i in e.indices)
          if (i >= 0 && i < rev.grid.length && rev.grid.cells[i] != kEmptyCell) i, // boş hücre tamamlanmış sayılmaz
      ];
      for (final i in cells) {
        rev.progress[i] = e.value;
      }
      if (e.value && !e.keepsOrder) rev.order.mark(cells, e.at);
      rev.progressSeq = s.key;
    }
  }

  Future<void> saveRevision(PatternRevision rev) async {
    await db.transaction((txn) async {
      // Bu sırada silinen projenin verisi geri yazılmaz.
      if (!await _projects.record(rev.projectId).exists(txn)) return;
      await _revisions.record(rev.id).put(txn, rev.toJson());
      // Bellekteki durum, günlüğe yazılmış bütün hareketleri içerir (önce bellek güncellenir, sonra günlüğe eklenir).
      await _events.delete(txn, finder: Finder(filter: Filter.equals('rev', rev.id)));
    });
  }

  /// Yeni revizyonu projeye ekleyip etkin yapar (tek işlem).
  Future<void> addRevision(Project p, PatternRevision rev) async {
    await db.transaction((txn) async {
      await _revisions.record(rev.id).put(txn, rev.toJson());
      await _projects.record(p.id).put(txn, p.toJson());
    });
  }

  /// Onaylanan ilerleme hareketini atomik olarak günlüğe ekler. Dönen değer sıra numarasıdır.
  Future<int> appendProgress(String projectId, ProgressEvent e) => _events.add(db, {...e.toJson(), 'pid': projectId});

  /// Günlüğü anlık görüntüye işler ve eski kayıtları siler.
  Future<void> compactProgress(PatternRevision rev) async {
    final last = await _events.findFirst(
      db,
      finder: Finder(filter: Filter.equals('rev', rev.id), sortOrders: [SortOrder(Field.key, false)]),
    );
    if (last != null && last.key > rev.progressSeq) rev.progressSeq = last.key;
    await saveRevision(rev);
  }

  Future<int> pendingEventCount(String revisionId) => _events.count(db, filter: Filter.equals('rev', revisionId));

  // ----------------------------------------------------------- kontrol noktası

  Future<void> addCheckpoint(String projectId, PatternRevision rev, String reason) async {
    final cp = Checkpoint(id: newId(), projectId: projectId, createdAt: DateTime.now().toUtc(), reason: reason, revision: rev);
    await db.transaction((txn) async {
      await _checkpoints.record(cp.id).put(txn, {...cp.toJson(), 'createdAtMs': cp.createdAt.millisecondsSinceEpoch});
      final keys = await _checkpoints.findKeys(
        txn,
        finder: Finder(filter: Filter.equals('projectId', projectId), sortOrders: [SortOrder('createdAtMs', false)]),
      );
      for (final k in keys.skip(maxCheckpoints)) {
        await _checkpoints.record(k).delete(txn);
      }
    });
  }

  Future<List<Checkpoint>> listCheckpoints(String projectId) async {
    final snaps = await _checkpoints.find(
      db,
      finder: Finder(filter: Filter.equals('projectId', projectId), sortOrders: [SortOrder('createdAtMs', false)]),
    );
    return [for (final s in snaps) Checkpoint.fromJson(_clone(s.value))];
  }

  // --------------------------------------------------------------- görünüm

  Future<ViewState> getView(String projectId) async {
    final v = await _views.record(projectId).get(db);
    return ViewState.fromJson(v == null ? null : _clone(v));
  }

  Future<void> saveView(String projectId, ViewState v) => _views.record(projectId).put(db, v.toJson());

  // ---------------------------------------------------------------- kaynak

  Future<Uint8List?> getSource(String projectId) async {
    final v = await _sources.record(projectId).get(db);
    final s = v?['normalized'] as String?;
    return s == null ? null : Uint8List.fromList(base64Decode(s));
  }

  /// Kullanıcı saklamayı seçtiyse fotoğrafın tamamı (kırpmayı değiştirmek için).
  Future<Uint8List?> getFullSource(String projectId) async {
    final s = (await _sources.record(projectId).get(db))?['full'] as String?;
    return s == null ? null : Uint8List.fromList(base64Decode(s));
  }

  /// Kırpma değişince kadrajı yeniler; saklanan tam fotoğraf korunur.
  Future<void> replaceNormalizedSource(String projectId, Uint8List source) async {
    await db.transaction((txn) async {
      final v = await _sources.record(projectId).get(txn);
      await _sources.record(projectId).put(txn, {'normalized': base64Encode(source), if (v?['full'] != null) 'full': v!['full']});
    });
  }

  // --------------------------------------------------------------- envanter

  Future<List<InventoryEntry>> listInventory() async {
    final snaps = await _inventory.find(db, finder: Finder(sortOrders: [SortOrder(Field.key)]));
    return [for (final s in snaps) InventoryEntry.fromJson(_clone(s.value))];
  }

  Future<void> putInventory(InventoryEntry e) => _inventory.record(e.key).put(db, e.toJson());

  Future<void> deleteInventory(String key) => _inventory.record(key).delete(db);

  /// Birden çok kaydı tek seferde yazar; değeri null olan silinir. Yarıda kalırsa hiçbiri değişmez.
  Future<void> updateInventory(Map<String, InventoryEntry?> changes) async {
    await db.transaction((txn) async {
      for (final MapEntry(:key, :value) in changes.entries) {
        final record = _inventory.record(key);
        await (value == null ? record.delete(txn) : record.put(txn, value.toJson()));
      }
    });
  }

  // ----------------------------------------------------------------- ayarlar

  Future<Object?> getSetting(String key) => _settings.record(key).get(db);

  Future<void> putSetting(String key, Object? value) async {
    if (value == null) {
      await _settings.record(key).delete(db);
    } else {
      await _settings.record(key).put(db, value);
    }
  }

  Future<Map<String, Object?>?> getJsonSetting(String key) async {
    final v = await getSetting(key);
    if (v is! Map) return null;
    return _clone(v);
  }

  Future<void> close() => db.close();
}

/// Sembast'ın değiştirilemez haritalarını düz JSON kopyasına çevirir.
Map<String, Object?> _clone(Map<Object?, Object?> v) => (jsonDecode(jsonEncode(v)) as Map).cast<String, Object?>();
