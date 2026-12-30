import 'package:flutter/services.dart';

/// Uygulamanın kendi küçük kanalı (Android FLAG_KEEP_SCREEN_ON, iOS isIdleTimerDisabled).
/// İzin istemez, yalnız uygulama öndeyken etkilidir.
const MethodChannel kScreenChannel = MethodChannel('kanavella/screen');

Future<void> setScreenAwake(bool on) async {
  try {
    await kScreenChannel.invokeMethod<void>('keepOn', on);
  } on MissingPluginException {
    // Masaüstü ve testler: ekran kendi ayarıyla çalışır.
  } on PlatformException {
    // Ekranı açık tutamamak işlemeyi engellemez.
  }
}
