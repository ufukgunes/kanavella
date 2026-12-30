import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../domain/grid.dart';
import '../domain/ids.dart';
import '../domain/progress.dart';
import '../domain/project.dart';
import '../domain/thread.dart';
import '../domain/work_log.dart';
import '../pattern_engine/cleanup.dart';
import '../pattern_engine/color_science.dart';
import '../pattern_engine/engine.dart';
import '../pattern_engine/stats.dart';
import '../pattern_engine/thumb.dart';
import 'app_controller.dart';

enum EditTool { paint, erase, pick, protect, unprotect }

enum ProjectNotice { revisionCreated, complete }

sealed class _Action {}

class _MarkAction extends _Action {
  _MarkAction(this.indices, this.value);
  final List<int> indices;
  final bool value;
}

class _CellEditAction extends _Action {
  _CellEditAction(this.indices, this.oldValues, this.newValues, this.oldEdited, this.oldProgress);
  final List<int> indices;
  final List<int> oldValues;
  final List<int> newValues;
  final List<bool> oldEdited;
  final List<bool> oldProgress;
}

class _MaskAction extends _Action {
  _MaskAction(this.indices, this.oldValues, this.value);
  final List<int> indices;
  final List<bool> oldValues;
  final bool value;
}

class _Snapshot {
  _Snapshot(PatternRevision r)
    : grid = r.grid.copy(),
      palette = [...r.palette],
      basePalette = r.basePalette,
      progress = r.progress.copy(),
      edited = r.edited.copy(),
      protect = r.protect.copy();
  final PatternGrid grid;
  final List<PaletteEntry> palette;
  final List<PaletteEntry>? basePalette;
  final BitMask progress;
  final BitMask edited;
  final BitMask protect;

  void applyTo(PatternRevision r) {
    r.grid = grid.copy();
    r.palette = [...palette];
    r.basePalette = basePalette;
    r.progress = progress.copy();
    r.edited = edited.copy();
    r.protect = protect.copy();
  }
}

class _ParkAction extends _Action {
  _ParkAction(this.index, this.old);
  final int index;

  /// Değişiklikten önceki iplik anahtarı; işaret yoksa null.
  final String? old;
}

class _SnapshotAction extends _Action {
  _SnapshotAction(this.before);
  final _Snapshot before;
}

/// Açık bir projenin durumu. Her onaylanan işaretleme hareketi günlüğe atomik yazılır.
class ProjectController extends ChangeNotifier {
  ProjectController._(this.app, this.project, this.rev, this.view);

  final AppController app;
  Project project;
  PatternRevision rev;
  ViewState view;

  /// Grid veya palet değiştiğinde artar (çizim önbellekleri için).
  int version = 0;

  /// İşaretler değiştiğinde artar.
  int marksVersion = 0;

  /// Son temizlemenin değiştirdiği hücreler (üst katmanda gösterilir).
  Set<int> highlight = {};
  bool showBase = false;
  EditTool tool = EditTool.paint;
  int selectedColor = 0;

  final ValueNotifier<ProjectNotice?> notice = ValueNotifier(null);
  final List<_Action> _undo = [];
  final List<_Action> _redo = [];
  MarkStroke? _stroke;
  Map<int, int>? _editStroke; // indeks → eski değer
  Map<int, bool>? _maskStroke;
  // Vuruş başlarken düzenlenebilirlik hazırlanırken (ilk değişiklik noktası, gerekirse yeni
  // revizyon) gelen dokunuşlar burada bekler; hazır olunca doğru revizyona uygulanır.
  List<int>? _pendingTouches;
  bool _commitWhenReady = false;
  int _carried = 0; // bekleyenlerin kaçı önceki, tamamlanmış vuruştan
  int _strokeGen = 0;
  int _eventsSinceCompact = 0;
  int _lastSeq = 0;
  bool _checkpointed = false;
  String? _editRevisionId;
  Timer? _saveTimer;
  Timer? _viewTimer;
  bool _disposed = false;
  bool _deleted = false;
  Future<void> _history = Future<void>.value();

  static Future<ProjectController> open(AppController app, String projectId) async {
    final p = await app.repo.getProject(projectId);
    if (p == null) throw StateError('Proje bulunamadı');
    final rev = await app.repo.getRevision(p.activeRevisionId);
    if (rev == null) throw StateError('Revizyon bulunamadı');
    final view = await app.repo.getView(projectId);
    final c = ProjectController._(app, p, rev, view);
    c._lastSeq = rev.progressSeq;
    // Önceki oturumda işlenen hücrelerin bırakma kaydı artık geri alınamaz; birikmesin.
    final parked = rev.parkedCells.toSet();
    rev.parked.removeWhere((i, _) => !parked.contains(i));
    if (view.focusColor != null && view.focusColor! >= rev.palette.length) {
      c.view = ViewState(scale: view.scale, dx: view.dx, dy: view.dy, lastX: view.lastX, lastY: view.lastY, viewMode: view.viewMode);
    }
    return c;
  }

  /// Ücretsiz sürümde tek aktif proje vardır; arşivdeki ve tamamlanan projeler görüntülenir, PDF ve yedek alınır,
  /// ama aktif yapılmadan işaretlenmez ve düzenlenmez. Örnekler bu hakkı kullanmaz.
  bool get archiveLocked => app.limits.maxActiveProjects != null && !project.isSample && project.status != ProjectStatus.active;

  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;

  /// Proje silindi: bekleyen ve sonraki kayıtlar (ekran kapanışı dahil) hiçbir şey yazmaz.
  void markDeleted() {
    _deleted = true;
    _saveTimer?.cancel();
    _viewTimer?.cancel();
    _summaryTimer?.cancel();
    _retryTimer?.cancel();
  }

  PatternGrid get displayGrid => showBase ? rev.baseGrid : rev.grid;
  List<PaletteEntry> get displayPalette => showBase ? rev.effectiveBasePalette : rev.palette;
  ProgressSummary get progress => summarizeProgress(rev.grid, rev.progress);
  ProgressSummary progressFor(int color) => summarizeProgress(rev.grid, rev.progress, colorIndex: color);
  List<int> get counts => rev.grid.countsPerColor(rev.palette.length);

  /// Renk başına işlenmemiş ilmek.
  List<int> get remainingPerColor {
    final out = List<int>.filled(rev.palette.length, 0);
    for (var i = 0; i < rev.grid.length; i++) {
      final v = rev.grid.cells[i];
      if (v != kEmptyCell && !rev.progress[i]) out[v]++;
    }
    return out;
  }

  int get changedFromBase {
    if (!rev.grid.sameShape(rev.baseGrid)) return 0;
    var n = 0;
    final bp = rev.basePalette;
    if (bp == null) {
      for (var i = 0; i < rev.grid.length; i++) {
        if (rev.grid.cells[i] != rev.baseGrid.cells[i]) n++;
      }
      return n;
    }
    // Paletler farklıysa indeks değil iplik kimliği karşılaştırılır.
    final now = [for (final p in rev.palette) p.thread.key], was = [for (final p in bp) p.thread.key];
    for (var i = 0; i < rev.grid.length; i++) {
      final a = rev.grid.cells[i], b = rev.baseGrid.cells[i];
      if ((a == kEmptyCell) != (b == kEmptyCell) || (a != kEmptyCell && now[a] != was[b])) n++;
    }
    return n;
  }

  PatternStats get stats => computeStats(rev.grid);

  // ------------------------------------------------------------ kayıt hatası

  /// Son değişiklikler diske yazılamadı (ör. depolama dolu). Bellekte durur, yeniden denenir.
  bool get saveFailed => _saveFailed;
  bool _saveFailed = false;
  Timer? _retryTimer;

  /// Arka plan kaydı: hata fırlatmaz, ekranda uyarı açar. Önceki bir kayıt kaybolduysa yalnız
  /// yeni parçayı değil son durumun tamamını yazar.
  Future<void> _write(Future<void> Function() op) async {
    if (_saveFailed) {
      await retrySave();
      return;
    }
    try {
      await op();
    } catch (_) {
      _markSaveFailed();
    }
  }

  void _markSaveFailed() {
    if (_deleted || _disposed) return;
    _retryTimer?.cancel();
    _retryTimer = Timer(const Duration(seconds: 15), retrySave);
    if (_saveFailed) return;
    _saveFailed = true;
    _changed();
  }

  /// Bellekteki son durumun tamamını yazar. Başarılıysa uyarı kalkar.
  Future<bool> retrySave() async {
    if (_deleted) return true;
    _retryTimer?.cancel();
    try {
      await app.repo.repairAfterWriteError();
      rev.progressSeq = math.max(rev.progressSeq, _lastSeq);
      await app.repo.saveProject(_summarized());
      await app.repo.compactProgress(rev);
      await app.repo.saveView(project.id, view);
    } catch (_) {
      _markSaveFailed();
      return false;
    }
    _saveFailed = false;
    _changed();
    return true;
  }

  void _changed({bool grid = false, bool marks = false}) {
    if (grid) version++;
    if (marks) marksVersion++;
    if (!_disposed) notifyListeners();
  }

  // ------------------------------------------------------------ görünüm

  void updateView(ViewState v) {
    view = v;
    _viewTimer?.cancel();
    if (_deleted) return;
    _viewTimer = Timer(const Duration(milliseconds: 600), _saveView);
  }

  Future<void> _saveView() => _write(() => app.repo.saveView(project.id, view));

  void setFocusColor(int? c) {
    view = ViewState(scale: view.scale, dx: view.dx, dy: view.dy, focusColor: c, lastX: view.lastX, lastY: view.lastY, viewMode: view.viewMode);
    _saveView();
    _changed();
  }

  void setViewMode(String mode) {
    view = ViewState(scale: view.scale, dx: view.dx, dy: view.dy, focusColor: view.focusColor, lastX: view.lastX, lastY: view.lastY, viewMode: mode);
    _saveView();
    _changed();
  }

  void _setLastPosition(int index) {
    final x = index % rev.grid.width, y = index ~/ rev.grid.width;
    view = ViewState(scale: view.scale, dx: view.dx, dy: view.dy, focusColor: view.focusColor, lastX: x, lastY: y, viewMode: view.viewMode);
    updateView(view);
  }

  // ------------------------------------------------------------ işaretleme

  void beginMarkStroke() {
    _stroke?.cancel();
    _stroke = MarkStroke(grid: rev.grid, marks: rev.progress, focusColor: view.focusColor);
  }

  void markTouch(int index) {
    final s = _stroke;
    if (s == null) return;
    if (s.touch(index)) _changed(marks: true);
  }

  /// İki parmakla yakınlaştırma başladığında bekleyen işaretleme iptal edilir.
  void cancelMarkStroke() {
    final s = _stroke;
    _stroke = null;
    if (s == null) return;
    s.cancel();
    _changed(marks: true);
  }

  Future<void> commitMarkStroke() async {
    final s = _stroke;
    _stroke = null;
    if (s == null || s.changed.isEmpty) return;
    final idx = [...s.changed];
    await _recordMarks(idx, s.target!);
    _undo.add(_MarkAction(idx, s.target!));
    _redo.clear();
    _setLastPosition(idx.last);
    _afterMarks();
  }

  /// Satırı tek hareketle işaretler; satır zaten tamamsa işaretleri kaldırır.
  Future<void> markRow(int y) => _markAll(rowIndices(rev.grid, y, focusColor: view.focusColor));

  /// İki köşe arasındaki alanı satırla aynı kuralla işaretler: tek hareket, tek geri alma.
  Future<void> markRect(int a, int b) => _markAll(rectIndices(rev.grid, a, b, focusColor: view.focusColor), cursor: b);

  Future<void> _markAll(List<int> cells, {int? cursor}) async {
    if (cells.isEmpty) return;
    final value = cells.any((i) => !rev.progress[i]);
    final changed = [
      for (final i in cells)
        if (rev.progress[i] != value) i,
    ];
    for (final i in changed) {
      rev.progress[i] = value;
    }
    await _recordMarks(changed, value);
    _undo.add(_MarkAction(changed, value));
    _redo.clear();
    _setLastPosition(cursor ?? changed.last);
    _changed(marks: true);
    _afterMarks();
  }

  /// İmleci taşır (sonraki öbeğe geçiş); işaret değişmez.
  void moveCursor(int index) {
    _setLastPosition(index);
    _changed();
  }

  /// [from] hücresinden sonraki işlenmemiş öbek (renk odağına uyarak).
  RemainingCluster? nextCluster(int? from) => nextRemaining(rev.grid, rev.progress, from: from, focusColor: view.focusColor);

  // --------------------------------------------------------- iplik bırakma

  /// İpliği bırakılan yerler (renk odağına uyarak). İlmek işaretlenince kendiliğinden listeden çıkar.
  List<int> get parkedCells {
    final focus = view.focusColor;
    return [
      for (final i in rev.parkedCells)
        if (focus == null || rev.grid.cells[i] == focus) i,
    ];
  }

  /// Hücreye iplik bırakır, bırakılmışsa kaldırır. Boş, işlenmiş veya renk odağının dışındaki hücrede bir şey
  /// yapmaz ve false döner: işaret, ipliğin devam edeceği ilmektir.
  bool togglePark(int index) {
    if (index < 0 || index >= rev.grid.length) return false;
    final thread = rev.threadKeyAt(index);
    final focus = view.focusColor;
    if (thread == null || rev.progress[index] || (focus != null && rev.grid.cells[index] != focus)) return false;
    final old = rev.parked[index];
    _setPark(index, old == thread ? null : thread);
    _undo.add(_ParkAction(index, old));
    _redo.clear();
    _changed();
    return true;
  }

  void _setPark(int index, String? thread) {
    thread == null ? rev.parked.remove(index) : rev.parked[index] = thread;
    _scheduleSave();
  }

  // ------------------------------------------------------------ süre tutma

  WorkLog get workLog => project.workLog;

  void startTimer([DateTime? now]) => _setLog(project.workLog.start(now ?? DateTime.now()));

  void stopTimer([DateTime? now]) => _setLog(project.workLog.stop(now ?? DateTime.now()));

  void _setLog(WorkLog next) {
    if (identical(next, project.workLog)) return;
    project.workLog = next;
    _saveProjectSummary();
    _changed();
  }

  Future<void> toggleCell(int index) async {
    beginMarkStroke();
    markTouch(index);
    await commitMarkStroke();
  }

  /// [undoing]: geri alma veya yineleme. İlmek yeni işlenmiş sayılmaz, işleme sırasındaki eski yerine döner.
  Future<void> _recordMarks(List<int> idx, bool value, {bool undoing = false}) async {
    if (idx.isEmpty) return;
    final now = DateTime.now();
    project.workLog = project.workLog.mark(value ? idx.length : -idx.length, now);
    if (value && !undoing) rev.order.mark(idx, now);
    final e = ProgressEvent(id: newId(), revisionId: rev.id, value: value, indices: idx, at: now.toUtc(), keepsOrder: undoing);
    await _write(() async => _lastSeq = await app.repo.appendProgress(project.id, e));
    if (!_checkpointed) {
      // Oturumun ilk değişikliğinden sonra geri dönüş noktası: yalnız işaretleyen kullanıcı için de (şartname §8).
      _checkpointed = true;
      try {
        await app.repo.addCheckpoint(project.id, rev, 'firstChange');
      } catch (_) {
        _checkpointed = false; // işaret günlükte; nokta sonraki harekette yeniden denenir
      }
    }
    _eventsSinceCompact++;
    if (_eventsSinceCompact >= 40) await compact();
  }

  void _afterMarks() {
    final p = progress;
    if (p.complete) notice.value = ProjectNotice.complete;
    _scheduleProjectSummary();
    _changed(); // "Geri al" düğmesi hemen açılsın
  }

  /// Günlüğü anlık görüntüye işler.
  Future<void> compact() async {
    if (_deleted) return;
    _eventsSinceCompact = 0;
    await _write(() {
      rev.progressSeq = math.max(rev.progressSeq, _lastSeq);
      return app.repo.compactProgress(rev);
    });
    await _saveProjectSummary();
  }

  // ------------------------------------------------------------ geri al

  // Hızlı art arda dokunuşlar sırayla işlenir: bir adım diske yazılırken sonraki adım
  // araya girip anlık görüntüyü bozmaz.
  Future<void> _serial(Future<void> Function() body) => _history = _history.then((_) => body(), onError: (_) => body());

  Future<void> undo() => _serial(() async {
    if (_undo.isEmpty) return;
    final a = _undo.removeLast();
    final inverse = await _apply(a, undo: true);
    _redo.add(inverse);
    _changed(grid: true, marks: true);
  });

  Future<void> redo() => _serial(() async {
    if (_redo.isEmpty) return;
    final a = _redo.removeLast();
    final inverse = await _apply(a, undo: false);
    _undo.add(inverse);
    _changed(grid: true, marks: true);
  });

  Future<_Action> _apply(_Action a, {required bool undo}) async {
    switch (a) {
      case _MarkAction():
        final v = !a.value;
        for (final i in a.indices) {
          rev.progress[i] = v;
        }
        await _recordMarks(a.indices, v, undoing: true);
        _scheduleProjectSummary();
        return _MarkAction(a.indices, v);
      case _CellEditAction():
        final curEdited = [for (final i in a.indices) rev.edited[i]];
        final curProgress = [for (final i in a.indices) rev.progress[i]];
        final curValues = [for (final i in a.indices) rev.grid.cells[i]];
        for (var k = 0; k < a.indices.length; k++) {
          final i = a.indices[k];
          rev.grid.cells[i] = a.oldValues[k];
          rev.edited[i] = a.oldEdited[k];
          rev.progress[i] = a.oldProgress[k];
        }
        _scheduleSave();
        return _CellEditAction(a.indices, curValues, a.oldValues, curEdited, curProgress);
      case _MaskAction():
        final cur = [for (final i in a.indices) rev.protect[i]];
        for (var k = 0; k < a.indices.length; k++) {
          rev.protect[a.indices[k]] = a.oldValues[k];
        }
        _scheduleSave();
        return _MaskAction(a.indices, cur, !a.value);
      case _ParkAction():
        final cur = _ParkAction(a.index, rev.parked[a.index]);
        _setPark(a.index, a.old);
        return cur;
      case _SnapshotAction():
        await compact();
        final after = _Snapshot(rev);
        a.before.applyTo(rev);
        highlight = {};
        await _saveNow();
        return _SnapshotAction(after);
    }
  }

  // ------------------------------------------------------------ düzenleme

  /// İşleme başladıktan sonra renk/boyut değişiminden önce yeni revizyon oluşturur.
  Future<void> _ensureEditable() async {
    if (!_checkpointed) {
      _checkpointed = true;
      try {
        await app.repo.addCheckpoint(project.id, rev, 'firstChange');
      } catch (_) {
        _checkpointed = false;
        rethrow;
      }
    }
    if (rev.hasProgress && _editRevisionId != rev.id) {
      await compact();
      final next = rev.copyAsNew(reason: 'edit');
      await _activateRevision(next);
      _editRevisionId = next.id;
      notice.value = ProjectNotice.revisionCreated;
    }
  }

  /// Revizyon değişince renk sırası ve desen ölçüsü de değişebilir: seçili renk ve odak rengi
  /// aynı ipliğe taşınır (yoksa bırakılır), ölçü değiştiyse eski yakınlaştırma geçersizdir.
  void _adoptRevision(PatternRevision next) {
    final old = rev;
    int? same(int? i) {
      if (i == null || i < 0 || i >= old.palette.length) return null;
      final n = next.palette.indexWhere((p) => p.thread.key == old.palette[i].thread.key);
      return n < 0 ? null : n;
    }

    final selected = same(selectedColor) ?? 0, focus = same(view.focusColor);
    final keep = old.grid.sameShape(next.grid);
    if (!keep || focus != view.focusColor) {
      updateView(
        ViewState(
          scale: keep ? view.scale : null,
          dx: keep ? view.dx : null,
          dy: keep ? view.dy : null,
          focusColor: focus,
          lastX: keep ? view.lastX : null,
          lastY: keep ? view.lastY : null,
          viewMode: view.viewMode,
        ),
      );
    }
    selectedColor = selected;
    rev = next;
  }

  Future<void> _activateRevision(PatternRevision next) async {
    // Önce diske: yazılamazsa proje eski revizyonuyla aynen kalır.
    final oldActive = project.activeRevisionId, oldIds = project.revisionIds;
    project.activeRevisionId = next.id;
    if (!project.revisionIds.contains(next.id)) project.revisionIds = [...project.revisionIds, next.id];
    project.updatedAt = DateTime.now().toUtc();
    try {
      await app.repo.addRevision(project, next);
    } catch (_) {
      project.activeRevisionId = oldActive;
      project.revisionIds = oldIds;
      _markSaveFailed();
      rethrow;
    }
    _adoptRevision(next);
    _lastSeq = next.progressSeq;
    _undo.clear();
    _redo.clear();
    highlight = {};
    _changed(grid: true, marks: true);
  }

  Future<void> beginEditStroke() async {
    if (tool == EditTool.pick) return;
    if (tool == EditTool.protect || tool == EditTool.unprotect) {
      _maskStroke = {};
      return;
    }
    final gen = ++_strokeGen;
    _editStroke = null;
    // Önceki vuruş hazırlık bitmeden tamamlandıysa hücreleri kaybolmaz; bu vuruşla birlikte uygulanır.
    _pendingTouches = _commitWhenReady ? [...?_pendingTouches] : [];
    _carried = _pendingTouches!.length;
    _commitWhenReady = false;
    try {
      await _ensureEditable();
    } catch (_) {
      // Kontrol noktası yazılamadı: düzenleme başlamaz, desen olduğu gibi kalır.
      if (gen == _strokeGen) {
        _pendingTouches = null;
        _commitWhenReady = false;
      }
      _markSaveFailed();
      return;
    }
    if (gen != _strokeGen) return; // bu arada iptal edildi ya da yeni vuruş başladı
    final pending = _pendingTouches ?? const <int>[];
    _pendingTouches = null;
    _editStroke = {};
    for (final i in pending) {
      editTouch(i);
    }
    if (_commitWhenReady) {
      _commitWhenReady = false;
      commitEditStroke();
    }
  }

  void editTouch(int index) {
    if (tool == EditTool.pick) {
      final c = rev.grid.cells[index];
      if (c != kEmptyCell) {
        selectedColor = c;
        tool = EditTool.paint;
        _changed();
      }
      return;
    }
    final ms = _maskStroke;
    if (ms != null) {
      if (ms.containsKey(index)) return;
      ms[index] = rev.protect[index];
      rev.protect[index] = tool == EditTool.protect;
      _changed(marks: true);
      return;
    }
    final pending = _pendingTouches;
    if (pending != null) {
      pending.add(index);
      return;
    }
    final es = _editStroke;
    if (es == null || es.containsKey(index)) return;
    final newValue = tool == EditTool.erase ? kEmptyCell : selectedColor;
    if (newValue != kEmptyCell && newValue >= rev.palette.length) return;
    if (rev.grid.cells[index] == newValue) return;
    es[index] = rev.grid.cells[index];
    rev.grid.cells[index] = newValue;
    _changed(grid: true);
  }

  /// Tek hücreye dokunma: hazırlık sürerken de doğru revizyona uygulanır.
  Future<void> editTap(int index) {
    final ready = beginEditStroke();
    editTouch(index);
    commitEditStroke();
    return ready;
  }

  void cancelEditStroke() {
    if (_pendingTouches != null && _carried > 0) {
      // Yalnız bu vuruşun dokunuşları atılır; önceki tamamlanmış vuruş uygulanır.
      _pendingTouches = _pendingTouches!.sublist(0, _carried);
      _commitWhenReady = true;
      return;
    }
    _strokeGen++;
    _pendingTouches = null;
    _commitWhenReady = false;
    final es = _editStroke;
    _editStroke = null;
    if (es != null) {
      es.forEach((i, old) => rev.grid.cells[i] = old);
      _changed(grid: true);
    }
    final ms = _maskStroke;
    _maskStroke = null;
    if (ms != null) {
      ms.forEach((i, old) => rev.protect[i] = old);
      _changed(marks: true);
    }
  }

  void commitEditStroke() {
    final ms = _maskStroke;
    _maskStroke = null;
    if (ms != null && ms.isNotEmpty) {
      _undo.add(_MaskAction(ms.keys.toList(), ms.values.toList(), tool == EditTool.protect));
      _redo.clear();
      _scheduleSave();
      _changed();
    }
    if (_pendingTouches != null) {
      // Hazırlık bitmeden parmak kalktı: hazır olunca uygulanıp kaydedilir.
      _commitWhenReady = true;
      return;
    }
    final es = _editStroke;
    _editStroke = null;
    if (es == null || es.isEmpty) return;
    final idx = es.keys.toList();
    final oldValues = [for (final i in idx) es[i]!];
    final newValues = [for (final i in idx) rev.grid.cells[i]];
    final oldEdited = [for (final i in idx) rev.edited[i]];
    final oldProgress = [for (final i in idx) rev.progress[i]];
    for (final i in idx) {
      rev.edited[i] = true;
      // İplik kimliği değişen hücrenin işareti taşınmaz.
      rev.progress[i] = false;
    }
    _undo.add(_CellEditAction(idx, oldValues, newValues, oldEdited, oldProgress));
    _redo.clear();
    highlight = {}; // temizleme vurgusu yeni düzenlemede kalkar
    _scheduleSave();
    _changed(grid: true, marks: true);
  }

  /// Palet değişmeden önce ilk palet saklanır ("önce" görünümü ve değişen ilmek sayısı için).
  void _keepBasePalette() => rev.basePalette ??= rev.palette;

  Future<void> _snapshotEdit(Future<void> Function() body) => _serial(() => _snapshotEditNow(body));

  Future<void> _snapshotEditNow(Future<void> Function() body) async {
    try {
      await _ensureEditable();
      await compact();
      await app.repo.addCheckpoint(project.id, rev, 'edit');
    } catch (_) {
      _markSaveFailed(); // geri dönüş noktası yazılamadan toplu değişiklik yapılmaz
      return;
    }
    final before = _Snapshot(rev);
    await body();
    _undo.add(_SnapshotAction(before));
    _redo.clear();
    await _saveNow();
    _changed(grid: true, marks: true);
  }

  /// [from] rengindeki tüm ilmekleri [to] ile birleştirir ve paleti sıkıştırır.
  Future<void> mergeColor(int from, int to) async {
    if (from == to || from >= rev.palette.length || to >= rev.palette.length) return;
    await _snapshotEdit(() async {
      final g = rev.grid;
      for (var i = 0; i < g.length; i++) {
        if (g.cells[i] == from) {
          g.cells[i] = to;
          rev.edited[i] = true;
          rev.progress[i] = false;
        }
      }
      _removePaletteEntry(from);
    });
  }

  /// [idx] renginin bütün ilmeklerini boşaltır ve rengi paletten çıkarır (ör. zemin işlenmeyecekse).
  Future<void> clearColor(int idx) async {
    if (idx < 0 || idx >= rev.palette.length || rev.palette.length < 2) return;
    await _snapshotEdit(() async {
      final g = rev.grid;
      for (var i = 0; i < g.length; i++) {
        if (g.cells[i] != idx) continue;
        g.cells[i] = kEmptyCell;
        rev.edited[i] = true;
        rev.progress[i] = false;
      }
      _removePaletteEntry(idx);
    });
  }

  void _removePaletteEntry(int idx) {
    final g = rev.grid;
    for (var i = 0; i < g.length; i++) {
      final c = g.cells[i];
      if (c != kEmptyCell && c > idx) g.cells[i] = c - 1;
    }
    _keepBasePalette();
    rev.palette = [...rev.palette]..removeAt(idx);
    if (selectedColor == idx) {
      selectedColor = 0;
    } else if (selectedColor > idx) {
      selectedColor--;
    }
    if (view.focusColor != null) setFocusColor(null);
  }

  /// Paletteki bir rengin ipliğini değiştirir. İplik paletteyse birleştirir.
  Future<void> changeThread(int idx, ThreadColor t) async {
    final existing = rev.palette.indexWhere((p) => p.thread.key == t.key);
    if (existing >= 0 && existing != idx) {
      await mergeColor(idx, existing);
      return;
    }
    await _snapshotEdit(() async {
      _keepBasePalette();
      rev.palette = [...rev.palette]..[idx] = rev.palette[idx].withThread(t);
      for (var i = 0; i < rev.grid.length; i++) {
        if (rev.grid.cells[i] == idx) rev.progress[i] = false;
      }
    });
  }

  Float64List? _sourceLab() {
    final src = rev.sourceRgb8;
    if (src == null) return null;
    final n = rev.grid.length;
    final out = Float64List(n * 3);
    final cache = <int, Lab>{};
    for (var i = 0; i < n; i++) {
      final rgb = (src[i * 3] << 16) | (src[i * 3 + 1] << 8) | src[i * 3 + 2];
      final l = cache.putIfAbsent(rgb, () => rgbIntToLab(rgb));
      out[i * 3] = l.l;
      out[i * 3 + 1] = l.a;
      out[i * 3 + 2] = l.b;
    }
    return out;
  }

  Float64List _paletteLab() {
    final out = Float64List(rev.palette.length * 3);
    for (var j = 0; j < rev.palette.length; j++) {
      final l = rgbIntToLab(rev.palette[j].thread.rgb);
      out[j * 3] = l.l;
      out[j * 3 + 1] = l.a;
      out[j * 3 + 2] = l.b;
    }
    return out;
  }

  /// Dağınık ilmek temizliği (korunan ve elle düzenlenen hücreler değişmez). Tek geri alma hareketi.
  /// Var olan koruma maskesi Pro olmasa da geçerlidir: Pro yalnız maskeyi düzenlemeyi açar.
  Future<int> runCleanup(CleanupLevel level) async {
    var count = 0;
    await _snapshotEdit(() async {
      final res = cleanupIsolated(grid: rev.grid, level: level, sourceLab: _sourceLab(), paletteLab: _paletteLab(), protect: rev.protect, edited: rev.edited);
      for (final i in res.changedIndices) {
        rev.grid.cells[i] = res.grid.cells[i];
        rev.progress[i] = false;
      }
      highlight = res.changedIndices.toSet();
      count = res.changedCount;
    });
    return count;
  }

  /// Yeniden üretilmiş deseni yeni revizyon olarak etkinleştirir. Aynı boyutta yalnız
  /// koordinatı ve iplik anahtarı değişmeyen hücrelerin işareti taşınır.
  /// [newSource] kırpma değiştiyse yeni kadrajdır.
  Future<void> applyRegenerated(PatternResult res, GenerationSettings settings, {Uint8List? newSource}) async {
    await compact();
    await app.repo.addCheckpoint(project.id, rev, 'regenerate');
    final old = rev;
    final palette = app.paletteFor(res.palette);
    final next = PatternRevision(
      id: newId(),
      projectId: project.id,
      createdAt: DateTime.now().toUtc(),
      parentId: old.id,
      reason: old.grid.width == res.cols && old.grid.height == res.rows ? 'regenerate' : 'resize',
      settings: settings,
      grid: res.grid,
      baseGrid: res.grid.copy(),
      palette: palette,
      sourceRgb8: res.sourceRgb8,
      protect: res.protect?.copy(),
      order: old.grid.width == res.cols && old.grid.height == res.rows ? old.order.copy() : null,
    );
    if (old.grid.sameShape(next.grid) && old.hasProgress) {
      for (var i = 0; i < next.grid.length; i++) {
        final a = old.grid.cells[i], b = next.grid.cells[i];
        if (a == kEmptyCell || b == kEmptyCell || !old.progress[i]) continue;
        if (old.palette[a].thread.key == next.palette[b].thread.key) next.progress[i] = true;
      }
    }
    if (old.grid.sameShape(next.grid)) next.parked.addAll(old.parked);
    if (newSource != null) await app.repo.replaceNormalizedSource(project.id, newSource);
    await _activateRevision(next);
    await _saveProjectSummary();
  }

  // ------------------------------------------------------- revizyon / kontrol

  Future<List<PatternRevision>> listRevisions() async {
    final out = <PatternRevision>[];
    for (final id in project.revisionIds) {
      final r = id == rev.id ? rev : await app.repo.getRevision(id);
      if (r != null) out.add(r);
    }
    out.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return out;
  }

  /// Önceki revizyona döner; o revizyonun ilerlemesi kayıpsız geri gelir.
  Future<void> switchRevision(String id) async {
    if (id == rev.id) return;
    await compact();
    await _saveNow();
    final r = await app.repo.getRevision(id);
    if (r == null) return;
    _adoptRevision(r);
    _lastSeq = r.progressSeq;
    project.activeRevisionId = id;
    project.updatedAt = DateTime.now().toUtc();
    _undo.clear();
    _redo.clear();
    highlight = {};
    _editRevisionId = null;
    await _saveProjectSummary();
    _changed(grid: true, marks: true);
  }

  Future<List<Checkpoint>> listCheckpoints() => app.repo.listCheckpoints(project.id);

  /// Kontrol noktasını yeni revizyon olarak geri yükler (mevcut revizyon korunur).
  Future<void> restoreCheckpoint(Checkpoint cp) async {
    await compact();
    final r = cp.revision.copyAsNew(reason: 'restore');
    await _activateRevision(r);
    await _saveProjectSummary();
  }

  // ------------------------------------------------------------ kaydetme

  void _scheduleSave() {
    _saveTimer?.cancel();
    if (_deleted) return;
    _saveTimer = Timer(const Duration(milliseconds: 700), _saveNow);
  }

  Future<void> _saveNow() async {
    _saveTimer?.cancel();
    if (_deleted) return;
    await _write(() {
      rev.progressSeq = math.max(rev.progressSeq, _lastSeq);
      return app.repo.saveRevision(rev);
    });
    await _saveProjectSummary();
  }

  Timer? _summaryTimer;
  void _scheduleProjectSummary() {
    _summaryTimer?.cancel();
    if (_deleted) return;
    _summaryTimer = Timer(const Duration(seconds: 2), _saveProjectSummary);
  }

  int? _thumbKey;

  /// Küçük resim yalnız desen veya palet değişince yeniden üretilir. Karşılaştırma içerikledir:
  /// toplu düzenleme ve geri alma, sürüm numarası artmadan önce kaydedilir.
  void _refreshThumb() {
    var key = rev.grid.width;
    for (final v in rev.grid.cells) {
      key = (key * 31 + v) & 0x1FFFFFFF;
    }
    key = Object.hash(key, Object.hashAll([for (final p in rev.palette) p.thread.rgb]));
    if (project.thumb != null && _thumbKey == key) return;
    _thumbKey = key;
    project.thumb = patternThumb(rev.grid, [for (final p in rev.palette) p.thread.rgb]);
  }

  Project _summarized() {
    final p = progress;
    _refreshThumb();
    project.totalStitches = p.total;
    project.doneStitches = p.done;
    project.colorCount = rev.palette.length;
    project.updatedAt = DateTime.now().toUtc();
    return project;
  }

  Future<void> _saveProjectSummary() async {
    if (_deleted) return;
    await _write(() => app.repo.saveProject(_summarized()));
  }

  /// Uygulama arka plana geçerken veya ekran kapanırken çağrılır.
  Future<void> flush() async {
    if (_deleted) return;
    _viewTimer?.cancel();
    _summaryTimer?.cancel();
    final pendingSave = _saveTimer?.isActive ?? false;
    await _saveView();
    await compact();
    if (pendingSave) await _saveNow();
  }

  Future<void> markBackedUp() async {
    project.lastBackupAt = DateTime.now().toUtc();
    project.doneAtBackup = progress.done;
    await app.repo.saveProject(project);
    await app.refreshProjects();
  }

  @override
  void dispose() {
    _disposed = true;
    _retryTimer?.cancel();
    _saveTimer?.cancel();
    _viewTimer?.cancel();
    _summaryTimer?.cancel();
    notice.dispose();
    super.dispose();
  }
}
