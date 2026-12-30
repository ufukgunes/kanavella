import 'package:material_ui/material_ui.dart';

import '../../adapters/background_tasks.dart';
import '../../adapters/file_adapter.dart';
import '../../app/scope.dart';
import '../screens/restore_set_screen.dart';
import 'common.dart';

/// Yedek dosyası seçtirir. Tek proje yedeği hemen yeni kopya olarak eklenir; toplu yedekte neyin
/// geri yükleneceği ayrı ekranda seçilir. [setBusy] dosya okunurken çağıran ekranı kilitler.
Future<void> pickAndRestoreBackup(BuildContext context, {required void Function(bool busy) setBusy}) async {
  final app = AppScope.read(context);
  final l = context.l;
  final PickedFile? f;
  try {
    f = await app.files.pickBackup();
  } on FileTooLargeException {
    if (context.mounted) showSnack(context, l.backupErrTooLarge);
    return;
  } catch (_) {
    if (context.mounted) showSnack(context, l.errorFileRead);
    return;
  }
  if (f == null || !context.mounted) return;
  setBusy(true);
  try {
    final set = await readBackupSetInBackground(f.bytes);
    if (!context.mounted) return;
    if (set != null) {
      setBusy(false);
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RestoreSetScreen(contents: set)));
      return;
    }
    final (p, archived) = await app.importBackupBytes(f.bytes);
    if (!context.mounted) return;
    showSnack(context, '${l.backupImported(p.name)} ${archived ? l.backupImportedArchived : ''} ${l.noEntitlementFromBackup}');
  } catch (e) {
    if (context.mounted) showSnack(context, backupErrorText(l, e));
  } finally {
    if (context.mounted) setBusy(false);
  }
}
