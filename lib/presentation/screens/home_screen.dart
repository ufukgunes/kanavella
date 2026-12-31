import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../adapters/file_adapter.dart';
import '../../app/scope.dart';
import '../../app/theme.dart';
import '../../domain/project.dart';
import '../../storage/open_database.dart';
import '../widgets/common.dart';
import '../widgets/logo.dart';
import '../widgets/project_thumb.dart';
import '../widgets/restore_backup.dart';
import 'backup_screen.dart';
import 'crop_screen.dart';
import 'designs_screen.dart';
import 'inventory_screen.dart';
import 'project_screen.dart';
import 'settings_screen.dart';
import 'text_pattern_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _busy = false;
  bool _showArchive = false;

  Future<void> _open(Project p, {ProjectTab tab = ProjectTab.preview}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProjectScreen(projectId: p.id, initialTab: tab),
      ),
    );
    if (mounted) await AppScope.read(context).refreshProjects();
  }

  Future<void> _pickPhoto() async {
    final app = AppScope.read(context);
    final PickedFile? f;
    try {
      f = await app.files.pickImage();
    } on FileTooLargeException catch (e) {
      if (mounted) showSnack(context, context.l.imageTooLarge('${e.bytes ~/ (1024 * 1024)} MB'));
      return;
    } catch (_) {
      if (mounted) showSnack(context, context.l.errorFileRead);
      return;
    }
    if (f == null || !mounted) return;
    final photo = f;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CropScreen(bytes: photo.bytes, fileName: photo.name),
      ),
    );
    if (mounted) await app.refreshProjects();
  }

  Future<void> _sample(bool pro) async {
    final app = AppScope.read(context);
    final l = context.l;
    setState(() => _busy = true);
    try {
      final p = await app.createSample(pro: pro, name: '${l.sampleProjectName} ${pro ? '84 × 56' : '60 × 40'}');
      if (mounted) await _open(p);
    } catch (e) {
      if (mounted) showSnack(context, l.errorGeneric('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _backupAll() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BackupScreen()));

  Future<void> _restoreBackup() => pickAndRestoreBackup(
    context,
    setBusy: (v) {
      if (mounted) setState(() => _busy = v);
    },
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = AppScope.of(context);
    final last = app.lastProject;
    final due = app.backupsDue();
    final wide = isWide(context);
    final actions = _ActionsPanel(
      busy: _busy,
      onPhoto: _pickPhoto,
      onText: () async {
        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TextPatternScreen()));
        if (context.mounted) await app.refreshProjects();
      },
      onDesigns: () async {
        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DesignsScreen()));
        if (context.mounted) await app.refreshProjects();
      },
      onSample: _sample,
    );
    final list = _ProjectList(
      active: app.activeProjects,
      archived: app.archivedProjects,
      showArchive: _showArchive,
      onToggleArchive: () => setState(() => _showArchive = !_showArchive),
      onOpen: _open,
    );
    return PurchaseNoticeListener(
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              const KLogo(size: 32),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  l.appTitle,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: l.menuInventory,
              icon: const Icon(Icons.inventory_2_outlined),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const InventoryScreen())),
            ),
            IconButton(
              tooltip: l.menuSettings,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
            ),
            PopupMenuButton<int>(
              enabled: !_busy,
              onSelected: (v) => v == 0 ? _backupAll() : _restoreBackup(),
              itemBuilder: (_) => [PopupMenuItem(value: 0, child: Text(l.menuBackupAll)), PopupMenuItem(value: 1, child: Text(l.menuRestoreBackup))],
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_busy) const LinearProgressIndicator(),
              Text(l.tagline, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              if (app.dataSetAside) ...[
                NoticeBox(text: l.dataSetAside, icon: Icons.error_outline, warning: true),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(onPressed: app.dismissDataNotice, child: Text(l.close)),
                ),
                const SizedBox(height: 4),
              ],
              if (kIsBrowserStorage || kIsWeb) ...[NoticeBox(text: l.webStorageWarning, icon: Icons.warning_amber_outlined), const SizedBox(height: 12)],
              if (due.isNotEmpty) ...[
                _BackupNotice(
                  projects: due,
                  onBackup: () => due.length == 1 ? _open(due.first, tab: ProjectTab.share) : _backupAll(),
                  onLater: app.snoozeBackupSuggestion,
                ),
                const SizedBox(height: 12),
              ],
              // İşlemeye başlanmış proje doğrudan İşle sekmesinde, kaldığı yerde açılır.
              if (last != null) ...[
                _ContinueCard(
                  project: last,
                  onOpen: () => _open(last, tab: last.doneStitches > 0 ? ProjectTab.stitch : ProjectTab.preview),
                ),
                const SizedBox(height: 16),
              ],
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 360, child: actions),
                    const SizedBox(width: 24),
                    Expanded(child: list),
                  ],
                )
              else ...[
                actions,
                const SizedBox(height: 20),
                list,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionsPanel extends StatelessWidget {
  const _ActionsPanel({required this.busy, required this.onPhoto, required this.onText, required this.onDesigns, required this.onSample});
  final bool busy;
  final VoidCallback onPhoto;
  final VoidCallback onText;
  final VoidCallback onDesigns;
  final void Function(bool pro) onSample;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(onPressed: busy ? null : onPhoto, icon: const Icon(Icons.photo_outlined), label: Text(l.homeNewFromPhoto)),
        const SizedBox(height: 10),
        OutlinedButton.icon(onPressed: busy ? null : onText, icon: const Icon(Icons.text_fields), label: Text(l.homeNewText)),
        const SizedBox(height: 10),
        OutlinedButton.icon(onPressed: busy ? null : onDesigns, icon: const Icon(Icons.local_florist_outlined), label: Text(l.designsTitle)),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome_outlined, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(l.homeTrySample, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    if (busy) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                  ],
                ),
                const SizedBox(height: 8),
                OutlinedButton(onPressed: busy ? null : () => onSample(false), child: Text(l.homeSampleFree)),
                const SizedBox(height: 6),
                OutlinedButton(onPressed: busy ? null : () => onSample(true), child: Text(l.homeSamplePro)),
                const SizedBox(height: 6),
                Text(l.homeSampleNote, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Bir haftadır yedeklenmemiş ve en az 300 yeni ilmek birikmiş projeler (şartname §8). Engellemez, ertelenebilir.
/// Birden çok proje varsa hepsini tek dosyada yedeklemeyi önerir.
class _BackupNotice extends StatelessWidget {
  const _BackupNotice({required this.projects, required this.onBackup, required this.onLater});
  final List<Project> projects;
  final VoidCallback onBackup;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final first = projects.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NoticeBox(
          text: projects.length == 1
              ? l.backupSuggest(fmtNum(context, first.doneStitches - (first.doneAtBackup ?? 0)), first.name)
              : l.backupSuggestMany(projects.length),
          icon: Icons.backup_outlined,
        ),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          children: [
            TextButton(onPressed: onLater, child: Text(l.backupLater)),
            FilledButton.tonal(onPressed: onBackup, child: Text(l.backupNow)),
          ],
        ),
      ],
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.project, required this.onOpen});
  final Project project;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final f = project.fraction;
    return Card(
      color: Theme.of(context).brightness == Brightness.dark ? null : const Color(0xFFFDEFF2),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ProjectThumb(project: project, size: 72),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.homeContinue, style: Theme.of(context).textTheme.labelLarge),
                    Text(project.name, style: Theme.of(context).textTheme.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(f == null ? l.noStitchesToDo : progressLabel(context, f)),
                    const SizedBox(height: 4),
                    _ProgressBar(fraction: f),
                    const SizedBox(height: 4),
                    Text(
                      project.lastBackupAt == null ? l.neverBackedUp : l.lastBackup(fmtDate(context, project.lastBackupAt!)),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

/// Yüzde yanındaki metinde okunur; çubuk ekran okuyucuda tekrar edilmez.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.fraction});
  final double? fraction;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: LinearProgressIndicator(
        value: fraction ?? 0,
        minHeight: 6,
        borderRadius: BorderRadius.circular(3),
        color: dark ? KColors.sage : KColors.sageDark,
        backgroundColor: KColors.sage.withValues(alpha: 0.3),
      ),
    );
  }
}

class _ProjectList extends StatelessWidget {
  const _ProjectList({required this.active, required this.archived, required this.showArchive, required this.onToggleArchive, required this.onOpen});
  final List<Project> active;
  final List<Project> archived;
  final bool showArchive;
  final VoidCallback onToggleArchive;
  final void Function(Project) onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.homeProjects, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (active.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(l.homeEmpty)),
        for (final p in active) _ProjectTile(project: p, onTap: () => onOpen(p)),
        if (archived.isNotEmpty) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onToggleArchive,
            icon: Icon(showArchive ? Icons.expand_less : Icons.expand_more),
            label: Text('${l.homeArchive} (${archived.length})'),
          ),
          if (showArchive)
            for (final p in archived) _ProjectTile(project: p, onTap: () => onOpen(p)),
        ],
      ],
    );
  }
}

class _ProjectTile extends StatelessWidget {
  const _ProjectTile({required this.project, required this.onTap});
  final Project project;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final badges = <String>[
      if (project.isSample) l.sampleBadge,
      if (project.status == ProjectStatus.completed) l.completedBadge,
      if (project.status == ProjectStatus.archived) l.archivedBadge,
    ];
    final f = project.fraction;
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: ProjectThumb(project: project, size: 52),
        title: Text(project.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text([f == null ? l.noStitchesToDo : progressLabel(context, f), l.colorsLabel(project.colorCount), ...badges].join(' · ')),
            const SizedBox(height: 4),
            _ProgressBar(fraction: f),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
