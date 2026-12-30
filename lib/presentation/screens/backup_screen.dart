import 'package:material_ui/material_ui.dart';

import '../../app/app_controller.dart';
import '../../app/backup_all.dart';
import '../../app/scope.dart';
import '../../storage/backup.dart';
import '../widgets/common.dart';
import '../widgets/restore_backup.dart';

/// Bütün projeleri tek dosyada yedekleme ve yedekten geri yükleme (şartname §13 E15).
class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});
  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _photos = false;
  bool _busy = false;
  bool _cancelled = false;

  /// Yedek hazırlanırken (biten, toplam).
  (int, int)? _progress;
  BackupAllResult? _saved;

  Future<void> _backupAll(AppController app) async {
    final l = context.l;
    setState(() {
      _busy = true;
      _cancelled = false;
      _saved = null;
      _progress = (0, app.backupCandidates.length);
    });
    try {
      final r = await app.exportAllProjects(
        includePhotos: _photos,
        cancelled: () => _cancelled || !mounted,
        onProgress: (done, total) {
          if (mounted) setState(() => _progress = (done, total));
        },
      );
      if (r == null || !mounted) return;
      final day = DateTime.now().toIso8601String().substring(0, 10);
      if (!await app.files.save(r.bytes, 'kanavella-$day.kanavella', 'application/zip')) return;
      await app.markAllBackedUp(r);
      if (mounted) setState(() => _saved = r);
    } on BackupException catch (e) {
      if (mounted) showSnack(context, e.error == BackupError.tooLarge ? l.backupAllTooLarge : backupErrorText(l, e));
    } catch (e) {
      if (mounted) showSnack(context, l.errorGeneric('$e'));
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    final count = app.backupCandidates.length, threads = app.inventory.length;
    final saved = _saved;
    return Scaffold(
      appBar: AppBar(title: Text(l.backupScreenTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l.backupAllTitle, style: text.titleLarge),
            const SizedBox(height: 4),
            Text(l.backupAllIntro),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.backupAllPhotos),
              subtitle: Text(_photos ? l.backupAllPhotosOn : l.backupAllPhotosOff),
              value: _photos,
              onChanged: _busy ? null : (v) => setState(() => _photos = v),
            ),
            Text(count + threads == 0 ? l.backupAllEmpty : l.backupAllContents(count, threads)),
            const SizedBox(height: 4),
            Text('${l.deviceOnlyNote} ${l.noEntitlementFromBackup}', style: text.bodySmall),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _busy || count + threads == 0 ? null : () => _backupAll(app),
              icon: const Icon(Icons.save_alt),
              label: Text(l.backupAllRun),
            ),
            if (_progress case (final done, final total)) ...[
              const SizedBox(height: 12),
              ExcludeSemantics(child: LinearProgressIndicator(value: total == 0 || done == total ? null : done / total)),
              Row(
                children: [
                  Expanded(child: Text(l.backupAllPreparing(done, total), style: text.bodySmall)),
                  IconButton(tooltip: l.cancel, icon: const Icon(Icons.close), onPressed: () => setState(() => _cancelled = true)),
                ],
              ),
            ],
            if (saved != null) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: NoticeBox(text: l.backupAllSaved(saved.projects.length, fmtFileSize(context, saved.bytes.length)), icon: Icons.check_circle_outline),
              ),
              for (final t in [
                if (saved.failed.isNotEmpty) l.backupAllFailed(saved.failed.join(', ')),
                if (saved.omittedPhotos > 0) l.backupAllPhotosOmitted(saved.omittedPhotos),
                if (saved.omittedRevisions > 0) l.backupOmitted(saved.omittedRevisions),
              ]) ...[const SizedBox(height: 8), NoticeBox(text: t, warning: true)],
            ],
            const Divider(height: 40),
            Text(l.menuRestoreBackup, style: text.titleLarge),
            const SizedBox(height: 4),
            Text(l.restoreIntro),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () => pickAndRestoreBackup(
                      context,
                      setBusy: (v) {
                        if (mounted) setState(() => _busy = v);
                      },
                    ),
              icon: const Icon(Icons.settings_backup_restore),
              label: Text(l.menuRestoreBackup),
            ),
            if (_busy && _progress == null) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
