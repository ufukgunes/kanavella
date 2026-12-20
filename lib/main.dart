import 'dart:ui';

import 'package:flutter/widgets.dart';

import 'adapters/engine/engine_runner.dart';
import 'app/app.dart';
import 'app/app_controller.dart';
import 'storage/open_database.dart';
import 'storage/repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Hiçbir ekranın yakalamadığı depolama hatası sessiz kalmaz.
  PlatformDispatcher.instance.onError = (e, st) {
    if (!isStorageError(e)) return false;
    showStorageError();
    return true;
  };
  await _start();
}

/// Veritabanı açılamazsa (dolu depolama, daha yeni sürümün verisi) boş ekran yerine
/// açıklama ve yeniden deneme gösterilir; mevcut veriye dokunulmaz.
Future<void> _start() async {
  try {
    final (db, setAside) = await openAppDatabase();
    final controller = AppController(repo: Repository(db), engine: EngineRunner());
    try {
      await controller.init();
    } catch (_) {
      controller.dispose();
      await db.close();
      rethrow;
    }
    controller.dataSetAside = setAside;
    runApp(KanavellaApp(controller: controller));
  } catch (e) {
    runApp(StartupErrorApp(detail: '$e', onRetry: _start));
  }
}
