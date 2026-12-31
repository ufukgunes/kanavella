import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../adapters/file_adapter.dart';
import '../../app/app_controller.dart';
import '../../app/project_controller.dart';
import '../../app/scope.dart';
import '../../app/theme.dart';
import '../../domain/access.dart';
import '../../domain/grid.dart';
import '../../domain/progress.dart';
import '../../domain/project.dart';
import '../../domain/thread.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../pattern_engine/cleanup.dart';
import '../../pattern_engine/sampler.dart';
import '../../renderer/pattern_view.dart';
import '../widgets/common.dart';
import '../widgets/paywall.dart';
import '../widgets/screen_awake.dart';
import 'crop_screen.dart';
import 'film_screen.dart';
import 'framed_screen.dart';
import 'materials_tab.dart';
import 'setup_screen.dart';
import 'share_tab.dart';

enum ProjectTab { preview, edit, stitch, materials, share }

/// İşle sekmesinde tek parmağın işi: kaydırma, hücre işaretleme veya alan işaretleme.
enum StitchMode { move, mark, area }

class ProjectScreen extends StatefulWidget {
  const ProjectScreen({super.key, required this.projectId, this.initialTab = ProjectTab.preview});
  final String projectId;
  final ProjectTab initialTab;

  @override
  State<ProjectScreen> createState() => _ProjectScreenState();
}

class _ProjectScreenState extends State<ProjectScreen> {
  ProjectController? _c;
  Object? _error;
  late ProjectTab _tab = widget.initialTab;
  final _viewport = PatternViewport();
  final _focus = FocusNode(debugLabel: 'pattern');
  AppLifecycleListener? _life;
  StitchMode _stitchMode = StitchMode.mark;

  /// Tam ekran işleme: başlık, gezinme ve panel gizlenir; altta tek satırlık araç çubuğu kalır.
  bool _full = false;
  bool _darkFabric = false;
  int? _cursor;

  /// "İpliği bırak" seçildi: sıradaki dokunuş ilmek işaretlemez, ipliğin bırakıldığı yeri gösterir.
  bool _parking = false;
  bool _allParked = false;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onHide: _flush, onPause: _flush, onDetach: _flush);
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() async {
    final app = AppScope.read(context);
    try {
      final c = await ProjectController.open(app, widget.projectId);
      if (!mounted) {
        c.dispose();
        return;
      }
      c.notice.addListener(_onNotice);
      setState(() {
        _c = c;
        if (c.view.lastX != null && c.view.lastY != null) _cursor = c.view.lastY! * c.rev.grid.width + c.view.lastX!;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  void _onNotice() {
    final c = _c;
    if (c == null || !mounted) return;
    final n = c.notice.value;
    if (n == null) return;
    c.notice.value = null;
    final l = context.l;
    switch (n) {
      case ProjectNotice.revisionCreated:
        showSnack(context, l.revisionCreated);
      case ProjectNotice.complete:
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            scrollable: true,
            title: Text(l.projectComplete),
            content: Text(l.completeHint),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.close)),
              // Pencere arkada kalır: videodan dönünce sorusu yine yanıtlanabilir.
              TextButton(onPressed: () => FilmScreen.open(ctx, c), child: Text(l.filmWatch)),
              FilledButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await _setStatus(ProjectStatus.completed);
                },
                child: Text(l.markCompleted),
              ),
            ],
          ),
        );
    }
  }

  Future<void> _flush() async {
    final c = _c;
    if (c == null) return;
    try {
      await c.flush();
      await c.app.refreshProjects();
    } catch (_) {
      // Kayıt hatası bir sonraki denemede tekrar edilir.
    }
  }

  @override
  void dispose() {
    _life?.dispose();
    final c = _c;
    if (c != null) {
      c.notice.removeListener(_onNotice);
      final app = c.app;
      c.flush().whenComplete(() {
        c.dispose();
        app.refreshProjects();
      });
    }
    _viewport.dispose();
    _focus.dispose();
    super.dispose();
  }

  // -------------------------------------------------------------- eylemler

  Future<void> _setStatus(ProjectStatus s) async {
    final c = _c!;
    final app = c.app;
    // Örnekler aktif proje hakkını kullanmaz; yeniden etkinleştirmek ödeme ekranı açmaz.
    if (s == ProjectStatus.active && !c.project.isSample && !app.canCreateActiveProject && c.project.status != ProjectStatus.active) {
      final choice = await showPaywall(context, reasons: const [ProReason.activeProjects]);
      if (choice != PaywallChoice.purchased || !app.canCreateActiveProject) return;
    }
    await c.flush();
    await app.setStatus(c.project, s);
    c.project.status = s;
    if (mounted) setState(() {});
  }

  Future<void> _rename() async {
    final c = _c!;
    final l = context.l;
    final ctl = TextEditingController(text: c.project.name);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => DisposeWithDialog(
        controllers: [ctl],
        child: AlertDialog(
          title: Text(l.rename),
          content: TextField(controller: ctl, autofocus: true, maxLength: 80, onSubmitted: (v) => Navigator.pop(ctx, v)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, ctl.text), child: Text(l.save)),
          ],
        ),
      ),
    );
    if (name == null || name.trim().isEmpty) return;
    await c.app.renameProject(c.project, name.trim());
    c.project.name = name.trim();
    if (mounted) setState(() {});
  }

  Future<void> _delete() async {
    final c = _c!;
    final l = context.l;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(l.deleteProject),
        content: Text(l.deleteConfirm(c.project.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    c.markDeleted(); // ekran kapanırken yapılan kayıt projeyi geri getirmesin
    await c.app.deleteProject(c.project);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _regenerate() async {
    final c = _c!;
    if (c.archiveLocked) {
      showSnack(context, context.l.archivedReadOnly);
      return;
    }
    final app = c.app;
    final s = c.rev.settings;
    var bytes = await app.repo.getSource(c.project.id);
    final full = s.crop == null ? null : await app.repo.getFullSource(c.project.id);
    if (!mounted) return;
    if (bytes == null) {
      await _repickPhoto();
      return;
    }
    await c.flush();
    final RgbaImage img;
    if (full != null) {
      // Kırpma sonradan değişmiş olabilir: her revizyon kendi kadrajından yeniden üretilir.
      final norm = await app.engine.normalize((await app.engine.decodeWorking(full)).image, s.crop!);
      bytes = norm.encoded;
      img = norm.image;
    } else {
      img = await app.engine.decodeStored(bytes);
    }
    if (!mounted) return;
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SetupScreen(
          source: img,
          encodedSource: bytes!,
          focus: s.focus,
          portrait: s.portrait,
          frame: s.frame,
          recropped: full != null,
          crop: s.crop,
          transparentMode: s.transparentMode,
          backgroundRgb: s.backgroundRgb,
          suggestedName: c.project.name,
          existing: c,
          initial: s,
        ),
      ),
    );
    if (changed == true && mounted) {
      _viewport.scale = 0;
      setState(() => _cursor = null);
    }
  }

  Future<void> _recrop() async {
    final c = _c!;
    if (c.archiveLocked) {
      showSnack(context, context.l.archivedReadOnly);
      return;
    }
    final full = await c.app.repo.getFullSource(c.project.id);
    if (!mounted) return;
    if (full == null) {
      await _repickPhoto();
      return;
    }
    await _cropExisting(full, '');
  }

  /// Fotoğrafı saklanmayan proje (ör. fotoğrafsız yedekten geri yüklenen): kullanıcı fotoğrafı yeniden seçer,
  /// kadrajı onaylar ve desen bu projede yeni revizyon olarak yeniden üretilir.
  Future<void> _repickPhoto() async {
    final c = _c!;
    final l = context.l;
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        content: Text(l.noSourcePhoto),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.homeNewFromPhoto)),
        ],
      ),
    );
    if (go != true || !mounted) return;
    final PickedFile? f;
    try {
      f = await c.app.files.pickImage();
    } on FileTooLargeException catch (e) {
      if (mounted) showSnack(context, l.imageTooLarge('${e.bytes ~/ (1024 * 1024)} MB'));
      return;
    } catch (_) {
      if (mounted) showSnack(context, l.errorFileRead);
      return;
    }
    if (f == null || !mounted) return;
    await _cropExisting(f.bytes, f.name);
  }

  Future<void> _cropExisting(Uint8List bytes, String fileName) async {
    final c = _c!;
    await c.flush();
    if (!mounted) return;
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => CropScreen(bytes: bytes, fileName: fileName, existing: c),
      ),
    );
    if (changed == true && mounted) {
      _viewport.scale = 0;
      setState(() => _cursor = null);
    }
  }

  Future<void> _showRevisions() async {
    final c = _c!;
    final l = context.l;
    final revs = await c.listRevisions();
    final cps = await c.listCheckpoints();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          children: [
            ListTile(title: Text(l.revisions, style: Theme.of(ctx).textTheme.titleMedium)),
            for (final r in revs)
              ListTile(
                leading: Icon(r.id == c.rev.id ? Icons.radio_button_checked : Icons.history),
                title: Text(l.revisionReason(reasonText(l, r.reason), fmtDate(context, r.createdAt))),
                subtitle: Text('${l.sizeLabel(r.grid.width, r.grid.height)} · ${l.colorsLabel(r.palette.length)}'),
                trailing: r.id == c.rev.id
                    ? Text(l.currentLabel)
                    : TextButton(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          await c.switchRevision(r.id);
                          _viewport.scale = 0;
                          if (mounted) setState(() => _cursor = null); // desen ölçüsü farklı olabilir
                        },
                        child: Text(l.restoreThis),
                      ),
              ),
            const Divider(),
            ListTile(
              title: Text(l.checkpoints, style: Theme.of(ctx).textTheme.titleMedium),
              subtitle: Text(l.checkpointHint),
            ),
            for (final cp in cps)
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: Text(l.revisionReason(reasonText(l, cp.reason), fmtDate(context, cp.createdAt))),
                subtitle: Text(l.sizeLabel(cp.revision.grid.width, cp.revision.grid.height)),
                trailing: TextButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await c.restoreCheckpoint(cp);
                    _viewport.scale = 0;
                    if (mounted) setState(() => _cursor = null);
                  },
                  child: Text(l.restoreThis),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _saveFailedBar(ProjectController c, AppLocalizations l) => Semantics(
    liveRegion: true,
    container: true,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          NoticeBox(text: l.saveFailedBanner, warning: true, icon: Icons.sd_card_alert_outlined),
          TextButton(onPressed: c.retrySave, child: Text(l.retry)),
        ],
      ),
    ),
  );

  // -------------------------------------------------------- ekran okuyucu

  void _moveCursor(ProjectController c, int dx, int dy) {
    final g = c.rev.grid;
    final cur = (_cursor ?? 0).clamp(0, g.length - 1);
    final x = (cur % g.width + dx).clamp(0, g.width - 1), y = (cur ~/ g.width + dy).clamp(0, g.height - 1);
    setState(() => _cursor = y * g.width + x);
    _viewport.reveal(x, y);
  }

  /// İmlecin bulunduğu hücre: konum, iplik ve tamamlanma durumu.
  String? _cellDescription(ProjectController c, AppLocalizations l) {
    final g = c.displayGrid, cur = _cursor;
    if (cur == null || cur >= g.length) return null;
    final v = g.cells[cur];
    final pal = c.displayPalette;
    return [
      l.a11yCell(cur ~/ g.width + 1, cur % g.width + 1),
      if (v == kEmptyCell || v >= pal.length) l.a11yEmpty else '${pal[v].symbol}, ${demoLabel(pal[v].thread)}, ${context.threadName(pal[v].thread)}',
      if (v != kEmptyCell && !c.showBase && c.rev.progress[cur]) l.a11yDone,
      if (_tab == ProjectTab.stitch && c.parkedCells.contains(cur)) l.a11yParked,
    ].join(', ');
  }

  void _activateCursor(ProjectController c) {
    final cur = _cursor ?? 0;
    if (cur >= c.rev.grid.length) return;
    setState(() => _cursor = cur);
    if (_tab == ProjectTab.stitch && !c.archiveLocked && c.rev.grid.cells[cur] != kEmptyCell) c.toggleCell(cur);
    if (_tab == ProjectTab.edit && !_editLocked(c) && !c.showBase) c.editTap(cur);
  }

  /// Yakınlaştırma ve konumu kaydeder; düğme ve klavyeyle yapılan yakınlaştırma da yeniden açılışta korunur.
  void _saveViewport(ProjectController c) => c.updateView(
    ViewState(
      scale: _viewport.scale,
      dx: _viewport.offset.dx,
      dy: _viewport.offset.dy,
      focusColor: c.view.focusColor,
      lastX: c.view.lastX,
      lastY: c.view.lastY,
      viewMode: c.view.viewMode,
    ),
  );

  void _setFull(bool v) {
    if (_full != v) setState(() => _full = v);
  }

  /// İmleçten sonraki işlenmemiş öbeğe gider ve onu okunur boyda ortalar.
  void _nextCluster(ProjectController c) {
    final next = c.nextCluster(_cursor);
    if (next == null) return;
    setState(() => _cursor = next.first);
    c.moveCursor(next.first);
    _viewport.showCells(left: next.left, top: next.top, right: next.right, bottom: next.bottom, anchor: next.first);
    _saveViewport(c);
  }

  /// İpliğin bırakılacağı ilmeği seçtirir. Hücreler dokunulamayacak kadar küçükse son çalışılan yere yaklaşır.
  void _startParking(ProjectController c) {
    setState(() => _parking = true);
    // Yönerge desen alanını daraltabilir; yakınlaştırma yeni ölçüye göre yapılır.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_viewport.ready || _viewport.scale >= 14) return;
      final cur = _cursor;
      if (cur != null && cur < c.rev.grid.length) {
        _showCell(c, cur);
      } else {
        _zoomBy(c, 20 / _viewport.scale);
      }
    });
  }

  void _parkAt(ProjectController c, int cell) {
    setState(() => _cursor = cell);
    if (c.togglePark(cell)) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar(); // "işlenmemiş ilmek seç" uyarısı geçersiz kaldı
      setState(() => _parking = false);
    } else {
      final color = c.rev.grid.cells[cell], focus = c.view.focusColor;
      showSnack(context, focus != null && color != kEmptyCell && color != focus ? context.l.parkOnlyFocus : context.l.parkOnlyOpen);
    }
  }

  void _showCell(ProjectController c, int cell) {
    final x = cell % c.rev.grid.width, y = cell ~/ c.rev.grid.width;
    _viewport.showCells(left: x, top: y, right: x, bottom: y, anchor: cell);
    _saveViewport(c);
  }

  void _zoomBy(ProjectController c, double factor) {
    _viewport.zoomAt(_viewport.size.center(Offset.zero), factor);
    _saveViewport(c);
  }

  // -------------------------------------------------------------- klavye

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    final c = _c;
    if (c == null || e is KeyUpEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    final ctrl = HardwareKeyboard.instance.isControlPressed || HardwareKeyboard.instance.isMetaPressed;
    final shift = HardwareKeyboard.instance.isShiftPressed;
    final g = c.rev.grid;
    if (ctrl && c.archiveLocked && (k == LogicalKeyboardKey.keyZ || k == LogicalKeyboardKey.keyY)) return KeyEventResult.handled;
    if (ctrl && k == LogicalKeyboardKey.keyZ) {
      shift ? c.redo() : c.undo();
      return KeyEventResult.handled;
    }
    if (ctrl && k == LogicalKeyboardKey.keyY) {
      c.redo();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.equal || k == LogicalKeyboardKey.add || k == LogicalKeyboardKey.numpadAdd) {
      _zoomBy(c, 1.25);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.minus || k == LogicalKeyboardKey.numpadSubtract) {
      _zoomBy(c, 0.8);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.escape && _parking) {
      setState(() => _parking = false);
      return KeyEventResult.handled;
    }
    if (_tab == ProjectTab.stitch && !ctrl && k == LogicalKeyboardKey.keyP && _cursor != null) {
      if (!c.archiveLocked) _parkAt(c, _cursor!);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.escape && _full) {
      _setFull(false);
      return KeyEventResult.handled;
    }
    if (_tab == ProjectTab.stitch && !ctrl && k == LogicalKeyboardKey.keyF) {
      _setFull(!_full);
      return KeyEventResult.handled;
    }
    if (_tab == ProjectTab.stitch && !ctrl && k == LogicalKeyboardKey.keyN) {
      _nextCluster(c);
      return KeyEventResult.handled;
    }
    var cur = _cursor ?? 0;
    var x = cur % g.width, y = cur ~/ g.width;
    final step = shift ? 10 : 1;
    if (k == LogicalKeyboardKey.arrowLeft) {
      x = (x - step).clamp(0, g.width - 1);
    } else if (k == LogicalKeyboardKey.arrowRight) {
      x = (x + step).clamp(0, g.width - 1);
    } else if (k == LogicalKeyboardKey.arrowUp) {
      y = (y - step).clamp(0, g.height - 1);
    } else if (k == LogicalKeyboardKey.arrowDown) {
      y = (y + step).clamp(0, g.height - 1);
    } else if (k == LogicalKeyboardKey.space || k == LogicalKeyboardKey.enter) {
      // Desenin üzerindeki bir düğme odaktaysa tuş o düğmenindir.
      if (!_focus.hasPrimaryFocus) return KeyEventResult.ignored;
      if (_tab == ProjectTab.stitch) {
        if (c.archiveLocked) return KeyEventResult.handled;
        if (shift) {
          c.markRow(y);
        } else if (g.cells[cur] != kEmptyCell) {
          c.toggleCell(cur);
        }
      } else if (_tab == ProjectTab.edit && !_editLocked(c) && !c.showBase) {
        c.editTap(cur);
      }
      return KeyEventResult.handled;
    } else {
      return KeyEventResult.ignored;
    }
    cur = y * g.width + x;
    setState(() => _cursor = cur);
    _viewport.reveal(x, y);
    return KeyEventResult.handled;
  }

  // -------------------------------------------------------------- arayüz

  /// Kilit nedeni: arşivdeki proje (aktif yapılabilir) veya ücretsiz sınırı aşan proje.
  Widget _lockNotice(ProjectController c, AppLocalizations l) {
    if (!c.archiveLocked) return NoticeBox(text: l.readOnlyHint);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NoticeBox(text: l.archivedReadOnly, icon: Icons.inventory_2_outlined),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () => _setStatus(ProjectStatus.active), child: Text(l.makeActive)),
      ],
    );
  }

  bool _editLocked(ProjectController c) {
    final app = c.app;
    if (c.archiveLocked) return true;
    // Yazı eklenmiş tasarım 60 ilmeği aşabilir; paketi alan veya ücretsiz örneği kullanan Pro olmadan düzenler.
    if (app.isPro || c.project.kind == ProjectKind.design) return false;
    return proReasonsFor(limits: app.limits, width: c.rev.grid.width, height: c.rev.grid.height, colors: c.rev.palette.length).isNotEmpty;
  }

  void _selectTab(int i) {
    setState(() {
      _tab = ProjectTab.values[i];
      _parking = false;
    });
    final c = _c;
    if (c != null && c.showBase && _tab != ProjectTab.edit) _setShowBase(c, false);
  }

  /// "Önce" görünümü yalnız Düzenle sekmesinde geçerlidir; işaretleme her zaman güncel desende yapılır.
  void _setShowBase(ProjectController c, bool v) {
    setState(() {
      c.showBase = v;
      c.version++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = _c;
    if (c == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: _error == null ? const CircularProgressIndicator() : Padding(padding: const EdgeInsets.all(24), child: Text(l.errorGeneric('$_error'))),
        ),
      );
    }
    final wide = isWide(context);
    final destinations = [
      (ProjectTab.preview, Icons.image_outlined, l.tabPreview),
      (ProjectTab.edit, Icons.brush_outlined, l.tabEdit),
      (ProjectTab.stitch, Icons.check_box_outlined, l.tabStitch),
      (ProjectTab.materials, Icons.inventory_2_outlined, l.tabMaterials),
      (ProjectTab.share, Icons.ios_share, l.tabShare),
    ];
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final full = _full && _tab == ProjectTab.stitch;
        final body = full ? _fullBody(context, c, l) : _tabBody(context, c, l);
        final scaffold = Scaffold(
          appBar: full
              ? null
              : AppBar(
                  title: Text(c.project.name, overflow: TextOverflow.ellipsis),
                  actions: [
                    if (_tab == ProjectTab.edit || _tab == ProjectTab.stitch) ...[
                      IconButton(tooltip: l.undo, onPressed: c.canUndo && !c.archiveLocked ? c.undo : null, icon: const Icon(Icons.undo)),
                      IconButton(tooltip: l.redo, onPressed: c.canRedo && !c.archiveLocked ? c.redo : null, icon: const Icon(Icons.redo)),
                    ],
                    PopupMenuButton<String>(
                      onSelected: (v) {
                        switch (v) {
                          case 'rename':
                            _rename();
                          case 'regen':
                            _regenerate();
                          case 'recrop':
                            _recrop();
                          case 'revisions':
                            _showRevisions();
                          case 'complete':
                            _setStatus(ProjectStatus.completed);
                          case 'archive':
                            _setStatus(ProjectStatus.archived);
                          case 'active':
                            _setStatus(ProjectStatus.active);
                          case 'delete':
                            _delete();
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(value: 'rename', child: Text(l.rename)),
                        if (c.project.kind != ProjectKind.text && c.project.kind != ProjectKind.design)
                          PopupMenuItem(value: 'regen', child: Text(l.changeSizeOrColors)),
                        if (c.project.keepFullSource) PopupMenuItem(value: 'recrop', child: Text(l.recrop)),
                        PopupMenuItem(value: 'revisions', child: Text('${l.revisions} · ${l.checkpoints}')),
                        if (c.project.status != ProjectStatus.completed) PopupMenuItem(value: 'complete', child: Text(l.markCompleted)),
                        if (c.project.status != ProjectStatus.archived) PopupMenuItem(value: 'archive', child: Text(l.archive)),
                        if (c.project.status != ProjectStatus.active) PopupMenuItem(value: 'active', child: Text(l.makeActive)),
                        PopupMenuItem(value: 'delete', child: Text(l.deleteProject)),
                      ],
                    ),
                  ],
                ),
          body: SafeArea(
            child: Column(
              children: [
                if (c.saveFailed) _saveFailedBar(c, l),
                Expanded(
                  child: wide && !full
                      ? Row(
                          children: [
                            NavigationRail(
                              selectedIndex: _tab.index,
                              labelType: NavigationRailLabelType.all,
                              onDestinationSelected: _selectTab,
                              destinations: [for (final d in destinations) NavigationRailDestination(icon: Icon(d.$2), label: Text(d.$3))],
                            ),
                            const VerticalDivider(width: 1),
                            Expanded(child: body),
                          ],
                        )
                      : body,
                ),
              ],
            ),
          ),
          bottomNavigationBar: wide || full
              ? null
              : NavigationBar(
                  selectedIndex: _tab.index,
                  onDestinationSelected: _selectTab,
                  destinations: [for (final d in destinations) NavigationDestination(icon: Icon(d.$2), label: d.$3)],
                ),
        );
        return PurchaseNoticeListener(
          child: PopScope(
            canPop: !full && !_parking,
            onPopInvokedWithResult: (didPop, _) {
              if (didPop) return;
              _parking ? setState(() => _parking = false) : _setFull(false);
            },
            child: ScreenAwake(enabled: _tab == ProjectTab.stitch && AppScope.of(context).keepScreenOn && !c.archiveLocked, child: scaffold),
          ),
        );
      },
    );
  }

  /// Tam ekran: desen ve altında araç çubuğu; hiçbir düğme ilmeklerin üstünü örtmez.
  Widget _fullBody(BuildContext context, ProjectController c, AppLocalizations l) {
    final focus = c.view.focusColor;
    final p = focus == null ? c.progress : c.progressFor(focus);
    return Column(
      children: [
        Expanded(child: _patternView(c, l)),
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: p.fraction ?? 0,
            minHeight: 4,
            color: _doneColor(context),
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
        ),
        if (_parking)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
            child: Row(
              children: [
                Expanded(child: Semantics(liveRegion: true, child: Text(l.parkHint))),
                IconButton(tooltip: l.cancel, icon: const Icon(Icons.close), onPressed: () => setState(() => _parking = false)),
              ],
            ),
          )
        else
          LayoutBuilder(
            builder: (context, box) {
              // Yedi düğme tek satırda kalır: dar telefonda her biri biraz daralır (320'de 44), yüksekliği 48 kalır.
              // Dokunma payı kapatılmazsa düğme kendini 48'e geri büyütür ve satır taşar.
              final side = ((box.maxWidth - 8) / 7).clamp(40.0, 48.0);
              const tight = ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap);
              Widget button(String tip, Widget icon, VoidCallback? onPressed) => IconButton(
                tooltip: tip,
                constraints: BoxConstraints.tightFor(width: side, height: 48),
                padding: EdgeInsets.zero,
                style: tight,
                icon: icon,
                onPressed: onPressed,
              );
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!c.archiveLocked)
                      for (final (mode, icon, label) in _stitchModes(l))
                        Semantics(
                          selected: _stitchMode == mode,
                          inMutuallyExclusiveGroup: true,
                          child: IconButton(
                            tooltip: label,
                            isSelected: _stitchMode == mode,
                            constraints: BoxConstraints.tightFor(width: side, height: 48),
                            padding: EdgeInsets.zero,
                            style: _stitchMode == mode
                                ? IconButton.styleFrom(
                                    backgroundColor: Theme.of(context).colorScheme.secondary,
                                    foregroundColor: Theme.of(context).colorScheme.onSecondary,
                                  ).merge(tight)
                                : tight,
                            icon: Icon(icon),
                            onPressed: () => setState(() => _stitchMode = mode),
                          ),
                        ),
                    button(l.undo, const Icon(Icons.undo), c.canUndo && !c.archiveLocked ? c.undo : null),
                    button(l.nextCluster, const Icon(Icons.skip_next_outlined), p.complete || !p.hasWork ? null : () => _nextCluster(c)),
                    button(
                      l.focusColor,
                      focus == null
                          ? const Icon(Icons.palette_outlined)
                          : ColorBox(rgb: c.rev.palette[focus].thread.rgb, size: 28, symbol: c.rev.palette[focus].symbol),
                      () => _pickFocus(c),
                    ),
                    button(l.exitFullScreen, const Icon(Icons.fullscreen_exit), () => _setFull(false)),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  List<(StitchMode, IconData, String)> _stitchModes(AppLocalizations l) => [
    (StitchMode.move, Icons.pan_tool_outlined, l.modeMove),
    (StitchMode.mark, Icons.check, l.modeMark),
    (StitchMode.area, Icons.highlight_alt, l.modeArea),
  ];

  /// Tamamlanma rengi (adaçayı); açık ve koyu temada yeterli kontrast.
  Color _doneColor(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? KColors.sage : KColors.sageDark;

  Future<void> _pickFocus(ProjectController c) async {
    final l = context.l;
    final pick = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.focusColor, style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 12),
              _palette(c, l, selected: c.view.focusColor, onTap: (i) => Navigator.pop(ctx, i), remaining: c.remainingPerColor),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: () => Navigator.pop(ctx, -1), child: Text(l.allColors)),
              if (!c.archiveLocked) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(onPressed: () => Navigator.pop(ctx, -2), icon: const Icon(Icons.push_pin_outlined), label: Text(l.parkThread)),
              ],
            ],
          ),
        ),
      ),
    );
    if (pick == null || !mounted) return;
    pick == -2 ? _startParking(c) : c.setFocusColor(pick < 0 ? null : pick);
  }

  Widget _tabBody(BuildContext context, ProjectController c, AppLocalizations l) {
    switch (_tab) {
      case ProjectTab.materials:
        return MaterialsTab(controller: c);
      case ProjectTab.share:
        return ShareTab(controller: c);
      case ProjectTab.preview:
      case ProjectTab.edit:
      case ProjectTab.stitch:
        final wide = isWide(context);
        final panel = switch (_tab) {
          ProjectTab.preview => _previewPanel(c, l),
          ProjectTab.edit => _editPanel(c, l),
          _ => _stitchPanel(c, l),
        };
        final view = _patternView(c, l);
        if (wide) {
          // Geniş ekranda araçlar solda, desen sağda (kurulum ve ana ekranla aynı).
          return Row(
            children: [
              SizedBox(
                width: 340,
                // Araçlar üstten başlar; kısa panel dikeyde ortalanıp boşlukta asılı kalmaz.
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SingleChildScrollView(padding: const EdgeInsets.all(12), child: panel),
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: view),
            ],
          );
        }
        return Column(
          children: [
            Expanded(child: view),
            const Divider(height: 1),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.38),
              child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(12, 8, 12, 8), child: panel),
            ),
          ],
        );
    }
  }

  PatternViewMode _mode(ProjectController c) {
    if (_tab != ProjectTab.preview) return PatternViewMode.symbols;
    return switch (c.view.viewMode) {
      'photo' => PatternViewMode.photo,
      'fabric' => PatternViewMode.fabric,
      'hoop' => PatternViewMode.hoop,
      _ => PatternViewMode.symbols,
    };
  }

  Widget _patternView(ProjectController c, AppLocalizations l) {
    final rev = c.rev;
    final grid = c.displayGrid;
    final pal = c.displayPalette;
    // "Önce" görünümü salt okunurdur: görünmeyen güncel desen yanlışlıkla boyanmaz.
    final locked = _editLocked(c) || c.showBase;
    final pointer = switch (_tab) {
      ProjectTab.stitch when c.archiveLocked || _parking => PointerMode.move,
      ProjectTab.stitch => switch (_stitchMode) {
        StitchMode.move => PointerMode.move,
        StitchMode.mark => PointerMode.mark,
        StitchMode.area => PointerMode.select,
      },
      ProjectTab.edit => locked ? PointerMode.move : PointerMode.edit,
      _ => PointerMode.move,
    };
    final mode = _mode(c);
    final full = _full && _tab == ProjectTab.stitch;
    final data = PatternPaintData(
      grid: grid,
      colors: [for (final p in pal) p.thread.rgb],
      symbols: [for (final p in pal) p.symbol],
      gridVersion: c.version * 2 + (c.showBase ? 1 : 0),
      source: rev.sourceRgb8,
      progress: rev.progress,
      protect: rev.protect,
      highlight: _tab == ProjectTab.edit ? c.highlight : const {},
      focusColor: _tab == ProjectTab.stitch ? c.view.focusColor : null,
      marksVersion: c.marksVersion,
      // Önizleme bitmiş işi gerçek renkleriyle gösterir; işaretler yalnız İşle sekmesindedir.
      showProgress: _tab == ProjectTab.stitch,
      showProtect: _tab == ProjectTab.edit,
      // Bitmiş görünümde (işlenmiş, kasnak) imleç çerçevesi desenin üstünde leke gibi durur.
      cursor: mode == PatternViewMode.fabric || mode == PatternViewMode.hoop ? null : _cursor,
      parked: _tab == ProjectTab.stitch ? c.parkedCells : const [],
    );
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Stack(
        children: [
          Positioned.fill(
            child: PatternView(
              data: data,
              viewport: _viewport,
              mode: mode,
              showRulers: mode == PatternViewMode.symbols,
              pointerMode: pointer,
              darkFabric: _darkFabric,
              savedScale: c.view.scale,
              savedDx: c.view.dx,
              savedDy: c.view.dy,
              semanticsLabel: [c.project.name, l.sizeLabel(grid.width, grid.height), if (showKeyboardHint(context)) l.keyboardHint].join('. '),
              semanticsValue: _cellDescription(c, l),
              onSemanticsTap: _tab == ProjectTab.preview ? null : () => _activateCursor(c),
              semanticsActions: {
                CustomSemanticsAction(label: l.a11yRight): () => _moveCursor(c, 1, 0),
                CustomSemanticsAction(label: l.a11yLeft): () => _moveCursor(c, -1, 0),
                CustomSemanticsAction(label: l.a11yDown): () => _moveCursor(c, 0, 1),
                CustomSemanticsAction(label: l.a11yUp): () => _moveCursor(c, 0, -1),
                if (_tab == ProjectTab.stitch && !c.archiveLocked && _cursor != null)
                  CustomSemanticsAction(label: c.parkedCells.contains(_cursor) ? l.parkRemove : l.parkThread): () => _parkAt(c, _cursor!),
              },
              onViewportSettled: () => _saveViewport(c),
              onSelect: (a, b) {
                setState(() => _cursor = b);
                c.markRect(a, b);
              },
              onTap: (i) {
                _focus.requestFocus();
                if (_parking) return _parkAt(c, i);
                setState(() => _cursor = i);
                if (_tab == ProjectTab.stitch && _stitchMode != StitchMode.move && !c.archiveLocked && grid.cells[i] != kEmptyCell) c.toggleCell(i);
                if (_tab == ProjectTab.edit && !locked) c.editTap(i);
              },
              onStrokeStart: () {
                if (_tab == ProjectTab.stitch) c.beginMarkStroke();
                if (_tab == ProjectTab.edit) c.beginEditStroke();
              },
              onStrokeCell: (i) {
                if (_tab == ProjectTab.stitch) c.markTouch(i);
                if (_tab == ProjectTab.edit) c.editTouch(i);
              },
              onStrokeEnd: () {
                if (_tab == ProjectTab.stitch) c.commitMarkStroke();
                if (_tab == ProjectTab.edit) c.commitEditStroke();
              },
              onStrokeCancel: () {
                if (_tab == ProjectTab.stitch) c.cancelMarkStroke();
                if (_tab == ProjectTab.edit) c.cancelEditStroke();
              },
            ),
          ),
          if (!full)
            Positioned(
              right: 8,
              bottom: 8,
              child: Card(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_tab == ProjectTab.stitch) IconButton(tooltip: l.fullScreen, icon: const Icon(Icons.fullscreen), onPressed: () => _setFull(true)),
                    IconButton(tooltip: l.zoomOut, icon: const Icon(Icons.remove), onPressed: () => _zoomBy(c, 0.8)),
                    IconButton(
                      tooltip: l.fitView,
                      icon: const Icon(Icons.fit_screen),
                      onPressed: () {
                        _viewport.fit();
                        _saveViewport(c);
                      },
                    ),
                    IconButton(tooltip: l.zoomIn, icon: const Icon(Icons.add), onPressed: () => _zoomBy(c, 1.25)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------- önizleme

  Widget _previewPanel(ProjectController c, AppLocalizations l) {
    final g = c.rev.grid;
    final p = c.progress;
    final stats = c.stats;
    // Yazı ve hazır desenlerin fotoğrafı yoktur; aynı görünüm orada düz renkleri gösterir.
    final noPhoto = c.project.kind == ProjectKind.text || c.project.kind == ProjectKind.design;
    final modes = [('photo', noPhoto ? l.viewColors : l.viewPhoto), ('symbol', l.viewSymbols), ('fabric', l.viewFabric), ('hoop', l.viewHoop)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final m in modes)
              ChoiceChip(
                label: Text(m.$2),
                selected: c.view.viewMode == m.$1 || (m.$1 == 'symbol' && !['photo', 'fabric', 'hoop'].contains(c.view.viewMode)),
                onSelected: (_) => c.setViewMode(m.$1),
              ),
          ],
        ),
        if (c.view.viewMode == 'fabric' || c.view.viewMode == 'hoop')
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(l.fabricLight)),
                ButtonSegment(value: true, label: Text(l.fabricDark)),
              ],
              selected: {_darkFabric},
              onSelectionChanged: (s) => setState(() => _darkFabric = s.first),
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => FramedScreen.open(context, c, darkFabric: _darkFabric),
          icon: const Icon(Icons.filter_frames_outlined),
          label: Text(l.framedTitle),
        ),
        const SizedBox(height: 12),
        if (_editLocked(c)) _lockNotice(c, l),
        InfoRow(l.patternSizeLabel, l.sizeLabel(g.width, g.height)),
        InfoRow(l.pdfStitches, fmtNum(context, stats.stitches)),
        InfoRow(l.pdfColors, '${c.rev.palette.length}'),
        InfoRow(l.fabricCount, l.countValue(c.rev.settings.count % 1 == 0 ? c.rev.settings.count.toInt() : c.rev.settings.count)),
        if (p.fraction != null) InfoRow(l.tabStitch, progressLabel(context, p.fraction!)),
        if (_timeLeft(c) case final t?) Text(t),
        const SizedBox(height: 8),
        Text(
          c.project.lastBackupAt == null ? l.neverBackedUp : l.lastBackup(fmtDate(context, c.project.lastBackupAt!)),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (c.rev.palette.any((e) => e.thread.isDemo))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: NoticeBox(text: l.demoNotice),
          ),
      ],
    );
  }

  /// Kalan süre tahmini: elle yazılan ya da süre tutularak ölçülen hızla; ikisi de yoksa null.
  String? _timeLeft(ProjectController c) {
    final pace = c.app.effectivePace(c.project), left = c.progress.remaining;
    return pace == null || left == 0 ? null : context.l.timeEstimate(fmtNum(context, left / pace, decimals: 1));
  }

  // ------------------------------------------------------------- düzenleme

  /// [remaining] verilirse her rengin altında kalan ilmek sayısı, bitende onay işareti görünür.
  Widget _palette(
    ProjectController c,
    AppLocalizations l, {
    required int? selected,
    required void Function(int) onTap,
    void Function(int)? onLongPress,
    List<int>? remaining,
  }) {
    final counts = c.counts;
    String status(int i) =>
        remaining == null ? l.stitchesLabel(fmtNum(context, counts[i])) : (remaining[i] == 0 ? l.a11yDone : l.remainingLabel(fmtNum(context, remaining[i])));
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < c.rev.palette.length; i++)
          // Ekran okuyucu yalnız sembol harfini değil iplik kodunu, adını, ilmek sayısını ve seçimi okur.
          Semantics(
            button: true,
            selected: selected == i,
            label:
                '${l.pdfSymbol} ${c.rev.palette[i].symbol}, ${demoLabel(c.rev.palette[i].thread)}, ${context.threadName(c.rev.palette[i].thread)}, '
                '${status(i)}',
            excludeSemantics: true,
            onTap: () => onTap(i),
            child: Tooltip(
              message: '${demoLabel(c.rev.palette[i].thread)} · ${context.threadName(c.rev.palette[i].thread)} · ${status(i)}',
              excludeFromSemantics: true,
              child: InkWell(
                onTap: () => onTap(i),
                onLongPress: onLongPress == null ? null : () => onLongPress(i),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: selected == i ? Theme.of(context).colorScheme.primary : Colors.transparent, width: 2.5),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ColorBox(rgb: c.rev.palette[i].thread.rgb, size: 34, symbol: c.rev.palette[i].symbol),
                      if (remaining != null)
                        SizedBox(
                          width: 38,
                          height: 16,
                          child: remaining[i] == 0
                              ? Icon(Icons.check_circle, size: 15, color: _doneColor(context))
                              : FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(fmtNum(context, remaining[i]), style: Theme.of(context).textTheme.labelSmall),
                                ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _editPanel(ProjectController c, AppLocalizations l) {
    final app = c.app;
    if (_editLocked(c)) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_lockNotice(c, l)]);
    }
    final tools = [
      (EditTool.paint, Icons.brush, l.toolPaint, false),
      (EditTool.erase, Icons.cleaning_services_outlined, l.toolErase, false),
      (EditTool.pick, Icons.colorize, l.toolPick, false),
      (EditTool.protect, Icons.shield_outlined, l.toolProtect, true),
      (EditTool.unprotect, Icons.remove_moderator_outlined, l.toolUnprotect, true),
    ];
    final sel = c.selectedColor < c.rev.palette.length ? c.selectedColor : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final t in tools)
              ChoiceChip(
                avatar: Icon(t.$2, size: 18),
                label: Text(t.$4 && !app.limits.protectMask ? '${t.$3} · Pro' : t.$3),
                selected: c.tool == t.$1,
                onSelected: (_) async {
                  if (t.$4 && !app.limits.protectMask) {
                    final r = await showPaywall(context, reasons: const [ProReason.protectMask]);
                    if (r != PaywallChoice.purchased || !app.limits.protectMask) return;
                  }
                  c.tool = t.$1;
                  setState(() {});
                },
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(l.selectColor, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        _palette(
          c,
          l,
          selected: sel,
          onTap: (i) {
            c.selectedColor = i;
            if (c.tool == EditTool.erase || c.tool == EditTool.pick) c.tool = EditTool.paint;
            setState(() {});
          },
          onLongPress: (i) => _colorMenu(c, i),
        ),
        if (sel != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(
              spacing: 6,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _colorMenu(c, sel),
                  icon: const Icon(Icons.more_horiz),
                  label: Text('${demoLabel(c.rev.palette[sel].thread)} · ${l.stitchesLabel(fmtNum(context, c.counts[sel]))}'),
                ),
              ],
            ),
          ),
        const SizedBox(height: 10),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.beforeAfter),
          subtitle: Text(l.changedStitches(c.changedFromBase)),
          value: c.showBase,
          onChanged: (v) => _setShowBase(c, v),
        ),
        const SizedBox(height: 6),
        Text(l.runCleanup, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final lv in [CleanupLevel.balanced, CleanupLevel.easy])
              OutlinedButton(
                onPressed: () async {
                  if (lv == CleanupLevel.easy && !app.limits.advancedCleanup) {
                    final r = await showPaywall(context, reasons: const [ProReason.advancedCleanup]);
                    if (r != PaywallChoice.purchased || !app.limits.advancedCleanup) return;
                  }
                  final n = await c.runCleanup(lv);
                  if (mounted) showSnack(context, l.cleanupResult(n));
                },
                child: Text(lv == CleanupLevel.balanced ? l.cleanupBalanced : '${l.cleanupEasy}${app.limits.advancedCleanup ? '' : ' · Pro'}'),
              ),
          ],
        ),
        if (showKeyboardHint(context)) ...[const SizedBox(height: 10), Text(l.keyboardHint, style: Theme.of(context).textTheme.bodySmall)],
      ],
    );
  }

  Future<void> _colorMenu(ProjectController c, int idx) async {
    final l = context.l;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: ColorBox(rgb: c.rev.palette[idx].thread.rgb, symbol: c.rev.palette[idx].symbol),
              title: Text(demoLabel(c.rev.palette[idx].thread)),
              subtitle: Text(context.threadName(c.rev.palette[idx].thread)),
            ),
            ListTile(leading: const Icon(Icons.swap_horiz), title: Text(l.changeThread), onTap: () => Navigator.pop(ctx, 'change')),
            if (c.rev.palette.length > 1)
              ListTile(leading: const Icon(Icons.merge_type), title: Text(l.replaceColor), onTap: () => Navigator.pop(ctx, 'merge')),
            if (c.rev.palette.length > 1)
              ListTile(
                leading: const Icon(Icons.layers_clear_outlined),
                title: Text(l.clearColor),
                subtitle: Text(l.clearColorHint(fmtNum(ctx, c.counts[idx]))),
                onTap: () => Navigator.pop(ctx, 'clear'),
              ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'merge') {
      final to = await showModalBottomSheet<int>(
        context: context,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.replaceColor, style: Theme.of(ctx).textTheme.titleMedium),
                const SizedBox(height: 12),
                _palette(c, l, selected: idx, onTap: (i) => Navigator.pop(ctx, i)),
              ],
            ),
          ),
        ),
      );
      if (to != null && to != idx) await c.mergeColor(idx, to);
    } else if (action == 'clear') {
      await c.clearColor(idx);
    } else {
      final t = await pickThread(context, c.app, current: c.rev.palette[idx].thread);
      if (t != null) await c.changeThread(idx, t);
    }
  }

  // ------------------------------------------------------------- işleme

  /// "İpliği bırak" düğmesi; seçilince yerini yönerge alır.
  List<Widget> _parkButton(ProjectController c, AppLocalizations l) {
    return [
      if (_parking) ...[
        Semantics(
          liveRegion: true,
          child: NoticeBox(text: l.parkHint, icon: Icons.push_pin_outlined),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(onPressed: () => setState(() => _parking = false), child: Text(l.cancel)),
        ),
      ] else
        OutlinedButton.icon(
          onPressed: c.progress.complete || !c.progress.hasWork ? null : () => _startParking(c),
          icon: const Icon(Icons.push_pin_outlined),
          label: Text(l.parkThread),
        ),
    ];
  }

  /// Bırakılan iplikler: dokununca yerine gider.
  List<Widget> _parkList(ProjectController c, AppLocalizations l) {
    final cells = c.parkedCells, g = c.rev.grid;
    const few = 4;
    final shown = _allParked || cells.length <= few + 1 ? cells : cells.sublist(0, few);
    return [
      if (cells.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(l.parkedThreads, style: Theme.of(context).textTheme.titleSmall),
        Text(l.parkedHint, style: Theme.of(context).textTheme.bodySmall),
        for (final i in shown)
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() => _cursor = i);
                    _showCell(c, i);
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      children: [
                        ExcludeSemantics(
                          child: ColorBox(rgb: c.rev.palette[g.cells[i]].thread.rgb, size: 28, symbol: c.rev.palette[g.cells[i]].symbol),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text('${demoLabel(c.rev.palette[g.cells[i]].thread)}\n${l.a11yCell(i ~/ g.width + 1, i % g.width + 1)}')),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(tooltip: l.parkRemove, icon: const Icon(Icons.close), onPressed: () => c.togglePark(i)),
            ],
          ),
        if (shown.length < cells.length) TextButton(onPressed: () => setState(() => _allParked = true), child: Text(l.showAllCount(cells.length))),
      ],
    ];
  }

  Widget _stitchPanel(ProjectController c, AppLocalizations l) {
    final focus = c.view.focusColor;
    final p = focus == null ? c.progress : c.progressFor(focus);
    final g = c.rev.grid;
    final cur = _cursor;
    final cy = cur == null ? c.view.lastY : cur ~/ g.width;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (c.archiveLocked)
          _lockNotice(c, l)
        else
          LayoutBuilder(
            builder: (context, box) {
              final modes = _stitchModes(l);
              final scale = OneLineLabel.evenScale(context, box.maxWidth, [for (final (_, _, label) in modes) label]);
              return SegmentedButton<StitchMode>(
                showSelectedIcon: false,
                segments: [
                  for (final (mode, icon, label) in modes)
                    ButtonSegment(
                      value: mode,
                      icon: Icon(icon),
                      label: OneLineLabel(label, scale: scale),
                    ),
                ],
                selected: {_stitchMode},
                onSelectionChanged: (s) => setState(() => _stitchMode = s.first),
              );
            },
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            SizedBox(
              width: 44,
              height: 44,
              // Yüzde yanındaki metinde okunur; halka ekran okuyucuda tekrar edilmez.
              child: ExcludeSemantics(
                child: CircularProgressIndicator(
                  value: p.fraction ?? 0,
                  strokeWidth: 5,
                  color: _doneColor(context),
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.fraction == null ? l.noStitchesToDo : progressLabel(context, p.fraction!), style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(l.remainingLabel(fmtNum(context, p.remaining))),
                  if (c.view.lastX != null && c.view.lastY != null)
                    Text(l.lastPosition(c.view.lastX! + 1, c.view.lastY! + 1), style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        FilledButton.tonalIcon(
          onPressed: p.complete || !p.hasWork ? null : () => _nextCluster(c),
          icon: const Icon(Icons.skip_next_outlined),
          label: Text(l.nextCluster),
        ),
        if (cy != null && cy < g.height) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: c.archiveLocked || rowIndices(g, cy, focusColor: focus).isEmpty ? null : () => c.markRow(cy),
            icon: const Icon(Icons.table_rows_outlined),
            label: Text(
              rowIndices(g, cy, focusColor: focus).any((i) => !c.rev.progress[i]) || rowIndices(g, cy, focusColor: focus).isEmpty
                  ? l.markRowN(cy + 1)
                  : l.unmarkRowN(cy + 1),
            ),
          ),
        ],
        if (!c.archiveLocked) ...[const SizedBox(height: 8), ..._parkButton(c, l)],
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Text(
                focus == null ? l.focusColor : '${demoLabel(c.rev.palette[focus].thread)} · ${context.threadName(c.rev.palette[focus].thread)}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            if (focus != null) TextButton(onPressed: () => c.setFocusColor(null), child: Text(l.allColors)),
          ],
        ),
        const SizedBox(height: 6),
        _palette(c, l, selected: focus, onTap: (i) => c.setFocusColor(focus == i ? null : i), remaining: c.remainingPerColor),
        if (!c.archiveLocked) ..._parkList(c, l),
        const SizedBox(height: 10),
        if (!c.archiveLocked) _WorkLogBox(controller: c, timeLeft: _timeLeft(c)),
        if (showKeyboardHint(context)) ...[const SizedBox(height: 10), Text(l.keyboardHint, style: Theme.of(context).textTheme.bodySmall)],
      ],
    );
  }
}

/// Bugün ve son yedi günde işaretlenen ilmek, süre tutma ve kalan süre tahmini.
class _WorkLogBox extends StatefulWidget {
  const _WorkLogBox({required this.controller, required this.timeLeft});
  final ProjectController controller;
  final String? timeLeft;

  @override
  State<_WorkLogBox> createState() => _WorkLogBoxState();
}

class _WorkLogBoxState extends State<_WorkLogBox> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _WorkLogBox old) {
    super.didUpdateWidget(old);
    _sync();
  }

  /// Süre yalnız sayaç çalışırken yenilenir.
  void _sync() {
    if (widget.controller.workLog.running) {
      _tick ??= Timer.periodic(const Duration(seconds: 20), (_) => setState(() {}));
    } else {
      _tick?.cancel();
      _tick = null;
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = widget.controller;
    final now = DateTime.now();
    final log = c.workLog;
    final pace = c.app.measuredPace(c.project);
    final small = Theme.of(context).textTheme.bodySmall;
    final e = log.elapsed(now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.workedToday(fmtNum(context, log.stitchesOn(now)), fmtNum(context, log.stitchesInLast(7, now)))),
        if (widget.timeLeft != null) Text(widget.timeLeft!),
        if (pace != null) Text(l.measuredPace(fmtNum(context, pace.round())), style: small) else if (widget.timeLeft == null) Text(l.timerHint, style: small),
        const SizedBox(height: 6),
        log.running
            ? FilledButton.tonalIcon(
                onPressed: c.stopTimer,
                icon: const Icon(Icons.stop_circle_outlined),
                label: Text(l.timerStop('${e.inHours}:${(e.inMinutes % 60).toString().padLeft(2, '0')}')),
              )
            : OutlinedButton.icon(onPressed: c.startTimer, icon: const Icon(Icons.timer_outlined), label: Text(l.timerStart)),
      ],
    );
  }
}

String reasonText(AppLocalizations l, String reason) => switch (reason) {
  'create' => l.reasonCreate,
  'edit' => l.reasonEdit,
  'regenerate' => l.reasonRegenerate,
  'resize' => l.reasonResize,
  'cleanup' => l.reasonCleanup,
  'restore' => l.reasonRestore,
  'import' => l.reasonImport,
  'firstChange' => l.reasonFirstChange,
  _ => reason,
};

/// Katalog + kullanıcı iplikleri arasından iplik seçimi.
Future<ThreadColor?> pickThread(BuildContext context, AppController app, {ThreadColor? current}) {
  final all = <String, ThreadColor>{for (final t in app.catalog.threads) t.key: t, for (final t in app.userThreads) t.key: t};
  // Desenler kendi listesinden üretiliyorsa o renkler başta gelir.
  final own = app.ownColors ? {for (final t in app.userThreads) t.key} : const <String>{};
  final list = all.values.toList()
    ..sort((a, b) {
      final oa = own.contains(a.key), ob = own.contains(b.key);
      return oa == ob ? compareThreads(a, b) : (oa ? -1 : 1);
    });
  return showModalBottomSheet<ThreadColor>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => _ThreadPicker(threads: list, current: current, owned: app.ownedKeys),
  );
}

class _ThreadPicker extends StatefulWidget {
  const _ThreadPicker({required this.threads, required this.current, required this.owned});
  final List<ThreadColor> threads;
  final ThreadColor? current;
  final Set<String> owned;

  @override
  State<_ThreadPicker> createState() => _ThreadPickerState();
}

class _ThreadPickerState extends State<_ThreadPicker> {
  String _q = '';
  bool _ownedOnly = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final q = _q.toLowerCase();
    final items = widget.threads
        .where(
          (t) =>
              (!_ownedOnly || widget.owned.contains(t.key)) &&
              (q.isEmpty || t.code.toLowerCase().contains(q) || context.threadName(t).toLowerCase().contains(q)),
        )
        .toList();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      builder: (ctx, scroll) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.searchHint, border: const OutlineInputBorder()),
              onChanged: (v) => setState(() => _q = v),
            ),
          ),
          SwitchListTile(title: Text(l.ownedLabel), value: _ownedOnly, onChanged: (v) => setState(() => _ownedOnly = v)),
          Expanded(
            child: ListView.builder(
              controller: scroll,
              itemCount: items.length,
              itemBuilder: (_, i) {
                final t = items[i];
                return ListTile(
                  leading: ColorBox(rgb: t.rgb),
                  title: Text(demoLabel(t)),
                  subtitle: Text(context.threadName(t)),
                  selected: widget.current?.key == t.key,
                  trailing: widget.owned.contains(t.key) ? const Icon(Icons.check_circle_outline) : null,
                  onTap: () => Navigator.pop(context, t),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
