import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../adapters/background_tasks.dart';
import '../adapters/engine/engine_runner.dart';
import '../adapters/file_adapter.dart';
import '../adapters/purchase/fake_gateway.dart';
import '../adapters/purchase/gateway_factory.dart';
import '../adapters/purchase/purchase_gateway.dart';
import '../adapters/video/video_adapter.dart';
import '../catalog/demo_catalog.dart';
import '../designs/catalog.dart';
import '../designs/design.dart';
import '../domain/access.dart';
import '../domain/csv_import.dart';
import '../domain/entitlement.dart';
import '../domain/fabric.dart';
import '../domain/grid.dart';
import '../domain/ids.dart';
import '../domain/inventory.dart';
import '../domain/project.dart';
import '../domain/symbols.dart';
import '../domain/thread.dart';
import '../domain/thread_estimate.dart';
import '../domain/work_log.dart';
import '../pattern_engine/demo_images.dart';
import '../pattern_engine/engine.dart';
import '../pattern_engine/image_input.dart';
import '../pattern_engine/thumb.dart';
import '../storage/backup.dart';
import '../storage/repository.dart';

enum PurchaseNotice { success, packSuccess, pending, failed, cancelled, refunded, packRefunded, restoredNone, restoredSame, unavailable, notConfigured }

/// Kullanıcı listesi en az bu kadar renk içeriyorsa kendiliğinden desen kaynağı olur.
const int kOwnListDefaultMin = 20;

/// Uygulama durumu: ayarlar, yetki, projeler, envanter. Ağ ve hesap gerektirmez.
class AppController extends ChangeNotifier {
  AppController({required this.repo, required this.engine, this.files = const FileAdapter(), this.video = const VideoAdapter(), PurchaseGateway? purchases})
    : purchases = purchases ?? createPurchaseGateway();

  final Repository repo;
  final EngineRunnerBase engine;
  final FileAdapter files;
  final VideoAdapter video;
  final PurchaseGateway purchases;

  Locale? locale;
  ThemeMode themeMode = ThemeMode.system;
  LengthUnit unit = LengthUnit.cm;
  Entitlement entitlement = Entitlement.none;

  /// Tasarım paketlerinin yetkisi: ürün kimliği → yetki. Pro'dan bağımsızdır.
  Map<String, Entitlement> packs = {};
  UsageCalibration calibration = const UsageCalibration();

  /// Kullanıcının elle yazdığı hız; boşsa süre tutulan oturumların ortalaması kullanılır.
  double? stitchesPerHour;

  /// İşleme sekmesi açıkken ekran kararmasın.
  bool keepScreenOn = true;
  DateTime? _backupSnoozedUntil;
  List<Project> projects = [];
  List<InventoryEntry> inventory = [];

  /// Son toplu değişiklikte dokunulan kayıtların önceki hâli (null: yoktu).
  Map<String, InventoryEntry?>? _beforeBulk;
  Future<void> _bulkQueue = Future.value();
  GatewayStatus? storeStatus;

  /// Mağazanın döndürdüğü ürünler (yerelleştirilmiş fiyatla), kimliğe göre.
  Map<String, StoreProduct> products = {};
  bool ready = false;

  /// Arayüze iletilecek son satın alma bildirimi.
  final ValueNotifier<PurchaseNotice?> purchaseNotice = ValueNotifier(null);
  StreamSubscription<PurchaseEvent>? _purchaseSub;

  static bool _valid(Entitlement e) => e.owned && (!e.test || kAcceptTestPurchases);
  bool get isPro => _valid(entitlement);
  bool ownsPack(DesignPack p) => _valid(packs[p.productId] ?? Entitlement.none);
  bool canUseDesign(DesignPack p, Design d) => d == p.sample || ownsPack(p);
  AccessLimits get limits => AccessLimits.forPro(isPro);
  ThreadCatalog get catalog => demoCatalog;

  /// Kullanıcının açık seçimi; null ise liste yeterince genişse kendi listesi varsayılır.
  bool? _ownColors;

  /// Desenler kullanıcının içe aktardığı renk listesinden mi, demo kataloğundan mı üretilir?
  bool get ownColors {
    final n = userThreads.length;
    return n > 0 && (_ownColors ?? n >= kOwnListDefaultMin);
  }

  /// "Tam katalog" olarak kullanılacak renkler.
  List<ThreadColor> get colorThreads => ownColors ? userThreads : catalog.threads;

  /// Demo katalogla üretirken ayrıca aday olan, kullanıcının elindeki iplikler.
  List<ThreadColor> get extraOwnedThreads {
    final owned = ownedKeys;
    return [
      for (final t in userThreads)
        if (owned.contains(t.key)) t,
    ];
  }

  Future<void> setOwnColors(bool v) async {
    _ownColors = v;
    await repo.putSetting('ownColors', v);
    notifyListeners();
  }

  bool get canUndoBulk => _beforeBulk != null;

  /// Veri dosyası okunamadığı için kenara ayrıldı ve boş başlandı; ana ekranda bildirilir.
  bool dataSetAside = false;

  void dismissDataNotice() {
    dataSetAside = false;
    notifyListeners();
  }

  Future<void> init() async {
    await repo.migrate();
    final loc = await repo.getSetting('locale') as String?;
    locale = loc == null ? null : Locale(loc);
    final theme = await repo.getSetting('theme');
    themeMode = ThemeMode.values.firstWhere((m) => m.name == theme, orElse: () => ThemeMode.system);
    unit = (await repo.getSetting('unit')) == 'inch' ? LengthUnit.inch : LengthUnit.cm;
    entitlement = Entitlement.fromJson(await repo.getJsonSetting('entitlement'));
    packs = {
      for (final e in (await repo.getJsonSetting('packs') ?? const {}).entries)
        if (e.value case final Map<Object?, Object?> j) e.key: Entitlement.fromJson(j.cast<String, Object?>()),
    };
    calibration = UsageCalibration.fromJson(await repo.getJsonSetting('calibration'));
    stitchesPerHour = (await repo.getSetting('stitchesPerHour') as num?)?.toDouble();
    keepScreenOn = await repo.getSetting('keepScreenOn') != false;
    final snooze = await repo.getSetting('backupSnoozedUntil');
    _backupSnoozedUntil = snooze is String ? DateTime.tryParse(snooze) : null;
    _ownColors = await repo.getSetting('ownColors') as bool?;
    projects = await repo.listProjects();
    inventory = await repo.listInventory();
    _purchaseSub = purchases.events.listen(_onPurchase);
    ready = true;
    notifyListeners();
    unawaited(_loadStore());
  }

  Future<void> _loadStore() async {
    try {
      storeStatus = await purchases.status();
      if (storeStatus == GatewayStatus.available) products = {for (final p in await purchases.loadProducts()) p.id: p};
    } catch (_) {
      storeStatus = GatewayStatus.unavailable;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _purchaseSub?.cancel();
    purchases.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ ayarlar

  Future<void> setLocale(Locale? l) async {
    locale = l;
    await repo.putSetting('locale', l?.languageCode);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode m) async {
    themeMode = m;
    await repo.putSetting('theme', m.name);
    notifyListeners();
  }

  Future<void> setUnit(LengthUnit u) async {
    unit = u;
    await repo.putSetting('unit', u.name);
    notifyListeners();
  }

  Future<void> setCalibration(UsageCalibration c) async {
    calibration = c;
    await repo.putSetting('calibration', c.toJson());
    notifyListeners();
  }

  Future<void> setStitchesPerHour(double? v) async {
    stitchesPerHour = v;
    await repo.putSetting('stitchesPerHour', v);
    notifyListeners();
  }

  /// Süre tutulan bütün oturumlardan saat başına ilmek; veri azsa null. [live] açık projenin
  /// henüz listeye yansımamış hâlidir. Örnek projeler sayılmaz.
  double? measuredPace([Project? live]) {
    var stitches = 0, seconds = 0;
    for (final p in projects) {
      if (p.isSample) continue;
      final w = live?.id == p.id ? live!.workLog : p.workLog;
      stitches += w.timedStitches;
      seconds += w.timedSeconds;
    }
    return WorkLog.paceOf(stitches, seconds);
  }

  /// Süre tahminlerinde kullanılan hız: önce elle yazılan, yoksa ölçülen.
  double? effectivePace([Project? live]) => stitchesPerHour ?? measuredPace(live);

  Future<void> setKeepScreenOn(bool v) async {
    keepScreenOn = v;
    await repo.putSetting('keepScreenOn', v);
    notifyListeners();
  }

  // ------------------------------------------------------------ satın alma

  Future<void> _onPurchase(PurchaseEvent e) async {
    final pro = e.productId == kProProductId;
    if (!kStoreProductIds.contains(e.productId)) {
      // Hangi ürün olduğu bilinmeyen iptal ve hata yetkiyi değiştirmez ama kullanıcıya yine söylenir.
      if (e.kind == PurchaseEventKind.cancelled) purchaseNotice.value = PurchaseNotice.cancelled;
      if (e.kind == PurchaseEventKind.failed) purchaseNotice.value = PurchaseNotice.failed;
      return;
    }
    final cur = pro ? entitlement : packs[e.productId] ?? Entitlement.none;
    final ch = applyPurchaseEvent(cur, e, acceptTest: kAcceptTestPurchases, productId: e.productId);
    if (ch.changed) {
      if (pro) {
        entitlement = ch.next;
        await repo.putSetting('entitlement', entitlement.toJson());
      } else {
        packs = {...packs, e.productId: ch.next};
        await repo.putSetting('packs', {for (final p in packs.entries) p.key: p.value.toJson()});
      }
      if (e.kind == PurchaseEventKind.refunded && cur.owned && !ch.next.owned) {
        purchaseNotice.value = pro ? PurchaseNotice.refunded : PurchaseNotice.packRefunded;
      }
      notifyListeners();
    }
    switch (e.kind) {
      case PurchaseEventKind.purchased:
      case PurchaseEventKind.restored:
        if (ch.changed) purchaseNotice.value = pro ? PurchaseNotice.success : PurchaseNotice.packSuccess;
      case PurchaseEventKind.pending:
        purchaseNotice.value = PurchaseNotice.pending;
      case PurchaseEventKind.failed:
        purchaseNotice.value = PurchaseNotice.failed;
      case PurchaseEventKind.cancelled:
        purchaseNotice.value = PurchaseNotice.cancelled;
      case PurchaseEventKind.refunded:
        break;
    }
  }

  /// Mağaza henüz sorulmadıysa veya açılışta erişilemediyse yeniden dener.
  Future<void> _ensureStore() async {
    if (storeStatus == null || storeStatus == GatewayStatus.unavailable) await _loadStore();
  }

  Future<void> buyPro() => buy(kProProductId);

  Future<void> buy(String productId) async {
    await _ensureStore();
    if (storeStatus == GatewayStatus.unavailable) {
      purchaseNotice.value = PurchaseNotice.unavailable;
      return;
    }
    if (!products.containsKey(productId)) {
      purchaseNotice.value = PurchaseNotice.notConfigured;
      return;
    }
    try {
      await purchases.buy(productId);
    } catch (_) {
      purchaseNotice.value = PurchaseNotice.failed; // ödeme ekranı kilitlenmez, çalışma korunur
    }
  }

  Future<void> restorePurchases() async {
    await _ensureStore();
    if (storeStatus == GatewayStatus.unavailable) {
      purchaseNotice.value = PurchaseNotice.unavailable;
      return;
    }
    int transactions() => [entitlement, ...packs.values].fold(0, (n, e) => n + e.transactions.length);
    final before = transactions();
    try {
      await purchases.restore();
    } catch (_) {
      purchaseNotice.value = PurchaseNotice.failed;
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (transactions() == before) {
      purchaseNotice.value = isPro || designPacks.any(ownsPack) ? PurchaseNotice.restoredSame : PurchaseNotice.restoredNone;
    }
  }

  /// Bu ortamda hiç satın alma yok (web): ödeme ekranı satın alma düğmesi yerine açıklama gösterir.
  bool get canPurchaseHere => purchases is! UnavailableGateway;

  /// Yalnız test sağlayıcısında: sonraki test ödemesinin sonucu.
  FakePurchaseGateway? get fakeGateway => purchases is FakePurchaseGateway ? purchases as FakePurchaseGateway : null;

  // -------------------------------------------------------------- projeler

  Future<void> refreshProjects() async {
    projects = await repo.listProjects();
    notifyListeners();
  }

  List<Project> get activeProjects => projects.where((p) => p.status == ProjectStatus.active).toList();
  List<Project> get archivedProjects => projects.where((p) => p.status != ProjectStatus.active).toList();
  int get activeCount => projects.where((p) => p.countsAsActive).length;

  /// Ücretsiz kotada yeni aktif proje açılabilir mi?
  bool get canCreateActiveProject => limits.maxActiveProjects == null || activeCount < limits.maxActiveProjects!;

  Project? get lastProject {
    final act = activeProjects;
    if (act.isEmpty) return null;
    act.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return act.first;
  }

  /// Yedeği hatırlatılacak projeler, en çok yeni ilmeği birikmiş olan başta. Kullanıcı ertelediyse boş.
  List<Project> backupsDue([DateTime? now]) {
    now ??= DateTime.now();
    final until = _backupSnoozedUntil;
    if (until != null && now.isBefore(until)) return const [];
    return [
      for (final p in projects)
        if (p.needsBackup(now)) p,
    ]..sort((a, b) => (b.doneStitches - (b.doneAtBackup ?? 0)).compareTo(a.doneStitches - (a.doneAtBackup ?? 0)));
  }

  Project? backupSuggestion([DateTime? now]) => backupsDue(now).firstOrNull;

  Future<void> snoozeBackupSuggestion([DateTime? now]) async {
    _backupSnoozedUntil = (now ?? DateTime.now()).toUtc().add(Project.kBackupAfter);
    await repo.putSetting('backupSnoozedUntil', _backupSnoozedUntil!.toIso8601String());
    notifyListeners();
  }

  List<PaletteEntry> paletteFor(List<ThreadColor> threads) {
    final symbols = assignSymbols(threads.length);
    return [for (var i = 0; i < threads.length; i++) PaletteEntry(thread: threads[i], symbol: symbols[i])];
  }

  /// Üretim sonucundan proje oluşturur ve kaydeder.
  Future<Project> createProject({
    required String name,
    required ProjectKind kind,
    required PatternGrid grid,
    required List<ThreadColor> palette,
    required GenerationSettings settings,
    Uint8List? sourceRgb8,
    Uint8List? normalizedSource,
    Uint8List? fullSource,
    BitMask? protect,
    bool isSample = false,
  }) async {
    final now = DateTime.now().toUtc();
    final pid = newId();
    final rev = PatternRevision(
      id: newId(),
      projectId: pid,
      createdAt: now,
      settings: settings,
      grid: grid,
      baseGrid: grid.copy(),
      palette: paletteFor(palette),
      sourceRgb8: sourceRgb8,
      protect: protect?.copy(),
    );
    final p = Project(
      id: pid,
      name: name,
      kind: kind,
      createdAt: now,
      updatedAt: now,
      activeRevisionId: rev.id,
      revisionIds: [rev.id],
      isSample: isSample,
      hasSource: normalizedSource != null,
      keepFullSource: fullSource != null,
      totalStitches: grid.stitchCount,
      colorCount: palette.length,
      thumb: patternThumb(grid, [for (final t in palette) t.rgb]),
    );
    await repo.createProject(p, rev, source: normalizedSource, fullSource: fullSource);
    await refreshProjects();
    return p;
  }

  /// Örnek proje (aktif proje hakkını tüketmez). [pro] = 84 × 56 Pro demo.
  Future<Project> createSample({required bool pro, required String name}) async {
    final image = buildDemoParrot();
    final cols = pro ? 84 : 60, rows = pro ? 56 : 40;
    final settings = GenerationSettings(cols: cols, rows: rows, count: 14, marginCm: 5, maxColors: pro ? 18 : 12);
    final job = engine.generate(
      PatternRequest(
        image: image,
        cols: cols,
        rows: rows,
        maxColors: settings.maxColors,
        catalog: catalog.threads,
        seed: settings.seed,
        cleanup: settings.cleanup,
      ),
    );
    final res = (await job.result)[PaletteMode.detailed]!;
    final png = encodePngRgba(image);
    return createProject(
      name: name,
      kind: ProjectKind.sample,
      grid: res.grid,
      palette: res.palette,
      settings: settings,
      sourceRgb8: res.sourceRgb8,
      normalizedSource: png,
      isSample: true,
    );
  }

  Future<void> setStatus(Project p, ProjectStatus s) async {
    p.status = s;
    p.updatedAt = DateTime.now().toUtc();
    await repo.saveProject(p);
    await refreshProjects();
  }

  Future<void> renameProject(Project p, String name) async {
    p.name = name.trim().isEmpty ? p.name : name.trim();
    await repo.saveProject(p);
    await refreshProjects();
  }

  /// Yalnız kullanıcı onayından sonra çağrılır.
  Future<void> deleteProject(Project p) async {
    await repo.deleteProject(p.id);
    await refreshProjects();
  }

  // -------------------------------------------------------------- envanter

  Set<String> get ownedKeys => {
    for (final e in inventory)
      if (e.owned) e.key,
  };

  InventoryEntry? inventoryFor(String key) {
    for (final e in inventory) {
      if (e.key == key) return e;
    }
    return null;
  }

  /// Katalogda olmayan, kullanıcı CSV'sinden gelen iplikler.
  List<ThreadColor> get userThreads => [
    for (final e in inventory)
      if (e.rgb != null && catalog.byKey(e.key) == null) ThreadColor(brand: e.brand, code: e.code, name: e.name, rgb: e.rgb!),
  ];

  bool get canAddInventory => limits.maxInventory == null || inventory.length < limits.maxInventory!;

  Future<void> upsertInventory(InventoryEntry e) async {
    await repo.putInventory(e);
    inventory = await repo.listInventory();
    notifyListeners();
  }

  Future<void> removeInventory(String key) async {
    await repo.deleteInventory(key);
    inventory = await repo.listInventory();
    notifyListeners();
  }

  /// Listenin tamamı CSV olarak; başka cihazda aynı ekrandan içe aktarılır.
  String exportInventoryCsv() => inventoryCsv(inventory, rgbOf: (e) => catalog.byKey(e.key)?.rgb);

  /// CSV önizlemesini uygular; önceki envanter geri alma için saklanır. Ücretsiz kotayı aşan satırlar alınmaz.
  /// [owned] kapalıysa yeni satırlar yalnız renk listesi olarak eklenir; var olan işaret korunur. Dosyada
  /// "elimde var" sütunu doluysa o satırda dosyadaki değer geçerlidir.
  Future<int> applyCsvImport(CsvImportPreview preview, {bool owned = true}) async {
    final byKey = {for (final e in inventory) e.key: e};
    final changes = <String, InventoryEntry>{};
    for (final e in preview.entries) {
      final isNew = !byKey.containsKey(e.key);
      if (isNew && limits.maxInventory != null && byKey.length >= limits.maxInventory!) continue;
      final prev = byKey[e.key];
      final explicit = preview.explicitOwned.contains(e.key);
      byKey[e.key] = changes[e.key] = prev == null
          ? e.copyWith(owned: explicit ? e.owned : owned)
          : mergeCsvEntry(prev, e, owned: owned, explicitOwned: explicit, explicitSeparable: preview.explicitSeparable.contains(e.key));
    }
    await _applyBulk(changes);
    return changes.length;
  }

  /// [t] için listedeki kayıt; yoksa yenisi. Katalogda olmayan ipliğin rengi kayıtla saklanır.
  InventoryEntry entryFor(ThreadColor t) =>
      inventoryFor(t.key) ?? InventoryEntry(brand: t.brand, code: t.code, name: t.name, rgb: catalog.byKey(t.key) == null ? t.rgb : null);

  /// İpliklerin "elimde var" işaretini topluca değiştirir; dönen değer değişen iplik sayısıdır. Ücretsiz sınır
  /// aşılacaksa hiçbiri değişmez ve null döner. İşareti kalkan katalog ipliğinin başka bilgisi (stok, metraj, fiyat)
  /// yoksa kaydı da silinir; katalogda olmayan iplik, rengi yalnız burada durduğu için listede kalır.
  Future<int?> setOwned(Iterable<ThreadColor> threads, {required bool owned}) {
    // Art arda dokunuşlar sırayla işlenir: her biri sınırı öncekinin sonucuna göre sayar.
    final result = _bulkQueue.then((_) async {
      final changes = <String, InventoryEntry?>{};
      var added = 0;
      for (final t in threads) {
        final prev = inventoryFor(t.key);
        if (changes.containsKey(t.key) || (prev?.owned ?? false) == owned) continue;
        if (prev == null) added++;
        final e = entryFor(t).copyWith(owned: owned);
        final bare = e.stockMeters == null && e.skeinLengthM == null && e.skeinStrands == null && e.unitPrice == null && e.currency == null && e.separable;
        changes[t.key] = !owned && bare && catalog.byKey(t.key) != null ? null : e;
      }
      final max = limits.maxInventory;
      if (max != null && added > 0 && inventory.length + added > max) return null;
      if (changes.isNotEmpty) await _applyBulk(changes, undoable: changes.length > 1);
      return changes.length;
    });
    _bulkQueue = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  Future<void> _applyBulk(Map<String, InventoryEntry?> changes, {bool undoable = true}) async {
    final before = {for (final k in changes.keys) k: inventoryFor(k)};
    await repo.updateInventory(changes);
    if (undoable) _beforeBulk = before;
    inventory = await repo.listInventory();
    notifyListeners();
  }

  /// Toplu yedekten gelen iplikler: yalnız listede olmayanlar eklenir, var olan kayıt değişmez.
  /// Dönen değer: eklenen ve ücretsiz sınıra takılan iplik sayısı.
  Future<(int added, int skipped)> addMissingInventory(List<InventoryEntry> entries) async {
    final missing = missingInventory(entries);
    final max = limits.maxInventory;
    final room = max == null ? missing.length : (max - inventory.length).clamp(0, missing.length);
    if (room > 0) {
      await repo.updateInventory({for (final e in missing.take(room)) e.key: e});
      inventory = await repo.listInventory();
      notifyListeners();
    }
    return (room, missing.length - room);
  }

  List<InventoryEntry> missingInventory(List<InventoryEntry> entries) {
    final have = {for (final e in inventory) e.key};
    return [
      for (final e in entries)
        if (!have.contains(e.key)) e,
    ];
  }

  /// Son toplu değişikliği (CSV veya toplu işaretleme) geri alır; sonradan dokunulan başka iplikler değişmez.
  Future<void> undoBulkChange() async {
    final before = _beforeBulk;
    if (before == null) return;
    await repo.updateInventory(before);
    _beforeBulk = null;
    inventory = await repo.listInventory();
    notifyListeners();
  }

  // ---------------------------------------------------------------- yedek

  /// Yedeği doğrular ve yeni kopya olarak ekler. Mevcut projeler değişmez.
  /// Dönen değer: (proje, arşive mi alındı).
  Future<(Project, bool)> importBackupBytes(Uint8List bytes) async {
    final c = await importBackupInBackground(bytes);
    var archived = false;
    if (!canCreateActiveProject) {
      c.project.status = ProjectStatus.archived;
      archived = true;
    }
    await addImported(c);
    await refreshProjects();
    return (c.project, archived);
  }

  /// İçe aktarılan projeyi özetiyle birlikte yazar (tek işlem). Listeyi çağıran yeniler.
  Future<void> addImported(BackupContents c) async {
    final active = c.revisions.firstWhere((r) => r.id == c.project.activeRevisionId);
    c.project.totalStitches = active.grid.stitchCount;
    c.project.doneStitches = doneCount(active);
    c.project.colorCount = active.palette.length;
    c.project.doneAtBackup = c.project.doneStitches; // bu hâli zaten bir yedek dosyasında duruyor
    c.project.thumb = patternThumb(active.grid, [for (final p in active.palette) p.thread.rgb]);
    await repo.importProject(c.project, c.revisions, source: c.source, view: c.view);
  }

  static int doneCount(PatternRevision r) {
    var n = 0;
    for (var i = 0; i < r.grid.length; i++) {
      if (r.grid.cells[i] != kEmptyCell && r.progress[i]) n++;
    }
    return n;
  }
}
