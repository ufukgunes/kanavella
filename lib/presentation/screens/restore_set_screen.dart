import 'package:material_ui/material_ui.dart';

import '../../app/app_controller.dart';
import '../../app/backup_all.dart';
import '../../app/scope.dart';
import '../../domain/project.dart';
import '../../storage/backup_set.dart';
import '../widgets/common.dart';

/// Toplu yedekten geri yüklenecekleri seçtirir. Cihazda zaten bulunan projeler seçili gelmez:
/// aynı dosya ikinci kez açılınca hepsi yeniden kopyalanmaz.
class RestoreSetScreen extends StatefulWidget {
  const RestoreSetScreen({super.key, required this.contents});
  final BackupSetContents contents;
  @override
  State<RestoreSetScreen> createState() => _RestoreSetScreenState();
}

class _RestoreSetScreenState extends State<RestoreSetScreen> {
  BackupSetContents get _set => widget.contents;

  /// Seçilen projelerin dosyadaki sırası; ilk çizimde doldurulur.
  Set<int>? _selected;
  bool _threads = false;
  (int, int)? _progress;
  RestoreAllResult? _result;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_selected != null) return;
    final app = AppScope.read(context);
    _selected = {
      for (final (i, p) in _set.items.indexed)
        if (!p.damaged && app.onDevice(p) == null) i,
    };
    _threads = app.missingInventory(_set.threads).isNotEmpty;
  }

  Future<void> _run(AppController app) async {
    final l = context.l;
    final items = [for (final i in _selected!) _set.items[i]];
    setState(() => _progress = (0, items.length));
    try {
      final r = await app.restoreFromSet(
        _set,
        items: items,
        threads: _threads,
        onProgress: (done, total) {
          if (mounted) setState(() => _progress = (done, total));
        },
      );
      if (mounted) setState(() => _result = r);
    } catch (e) {
      if (mounted) showSnack(context, l.errorGeneric('$e'));
    } finally {
      if (mounted) setState(() => _progress = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = AppScope.of(context);
    final busy = _progress != null;
    return PurchaseNoticeListener(
      // Yarıda çıkılırsa ne geri yüklendi bilinmez; birkaç saniye beklenir.
      child: PopScope(
        canPop: !busy,
        child: Scaffold(
          appBar: AppBar(title: Text(l.menuRestoreBackup)),
          body: SafeArea(
            child: ListView(padding: const EdgeInsets.all(16), children: _result == null ? _choices(app, busy) : _summary(_result!)),
          ),
        ),
      ),
    );
  }

  List<Widget> _choices(AppController app, bool busy) {
    final l = context.l;
    final text = Theme.of(context).textTheme;
    final selected = _selected!;
    final usable = [
      for (final (i, p) in _set.items.indexed)
        if (!p.damaged) i,
    ];
    final missing = app.missingInventory(_set.threads).length;
    final maxProjects = app.limits.maxActiveProjects, maxThreads = app.limits.maxInventory;
    final overProjects =
        maxProjects != null &&
        selected.where((i) => _set.items[i].status == ProjectStatus.active).length + app.activeCount > maxProjects &&
        selected.any((i) => _set.items[i].status == ProjectStatus.active);
    final overThreads = _threads && maxThreads != null && app.inventory.length + missing > maxThreads;
    return [
      Text(l.restoreSetDate(fmtDate(context, _set.createdAt)), style: text.titleMedium),
      const SizedBox(height: 4),
      Text(l.restoreSetIntro),
      const SizedBox(height: 8),
      if (usable.length > 1)
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(l.restoreSelectAll, style: const TextStyle(fontWeight: FontWeight.w700)),
          tristate: true,
          value: selected.isEmpty ? false : (selected.length == usable.length ? true : null),
          onChanged: busy ? null : (_) => setState(() => selected.length == usable.length ? selected.clear() : selected.addAll(usable)),
        ),
      for (final (i, p) in _set.items.indexed)
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text(_describe(app, p)),
          value: selected.contains(i),
          onChanged: busy || p.damaged ? null : (v) => setState(() => v! ? selected.add(i) : selected.remove(i)),
        ),
      if (_set.threads.isNotEmpty || _set.threadsDamaged)
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(l.restoreThreads),
          subtitle: Text(_set.threadsDamaged ? l.restoreDamaged : (missing == 0 ? l.restoreThreadsNone : l.restoreThreadsNew(missing))),
          value: _threads && missing > 0,
          onChanged: busy || missing == 0 ? null : (v) => setState(() => _threads = v!),
        ),
      if (overProjects || overThreads) ...[
        const SizedBox(height: 8),
        NoticeBox(
          text: [
            if (overProjects) l.restoreLimitProjects,
            if (overThreads) l.restoreLimitThreads(maxThreads),
            if (app.canPurchaseHere) l.restoreProFirst,
          ].join(' '),
        ),
        if (app.canPurchaseHere)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(onPressed: busy ? null : app.restorePurchases, child: Text(l.restorePurchases)),
          ),
      ],
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: busy || (selected.isEmpty && !(_threads && missing > 0)) ? null : () => _run(app),
        icon: const Icon(Icons.settings_backup_restore),
        label: Text(l.restoreRun),
      ),
      if (_progress case (final done, final total)) ...[
        const SizedBox(height: 12),
        ExcludeSemantics(child: LinearProgressIndicator(value: total == 0 ? null : done / total)),
        const SizedBox(height: 4),
        Text(l.restoreRunning(done, total), style: text.bodySmall),
      ],
    ];
  }

  String _describe(AppController app, BackupSetItem p) {
    final l = context.l;
    String progress(double? f) => f == null ? l.noStitchesToDo : progressLabel(context, f);
    final here = app.onDevice(p);
    final facts = [
      progress(p.fraction),
      l.colorsLabel(p.colorCount),
      if (p.status == ProjectStatus.completed) l.completedBadge,
      if (p.status == ProjectStatus.archived) l.archivedBadge,
    ].join(' · ');
    return [facts, if (p.damaged) l.restoreDamaged else if (here != null) l.restoreOnDevice(progress(here.fraction))].join('\n');
  }

  List<Widget> _summary(RestoreAllResult r) {
    final l = context.l;
    final failed = [...r.failed, if (r.threadsFailed) l.restoreThreads];
    return [
      Semantics(
        liveRegion: true,
        child: NoticeBox(
          text: [
            l.restoreDone(r.restored),
            if (r.archived > 0) l.restoreDoneArchived(r.archived),
            if (r.threadsAdded > 0) l.restoreDoneThreads(r.threadsAdded),
          ].join('\n'),
          icon: Icons.check_circle_outline,
        ),
      ),
      for (final t in [if (r.threadsSkipped > 0) l.restoreThreadsSkipped(r.threadsSkipped), if (failed.isNotEmpty) l.restoreFailed(failed.join(', '))]) ...[
        const SizedBox(height: 8),
        NoticeBox(text: t, warning: true),
      ],
      const SizedBox(height: 16),
      FilledButton(onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst), child: Text(l.homeProjects)),
    ];
  }
}
