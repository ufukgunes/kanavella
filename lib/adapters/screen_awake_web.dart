import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

web.WakeLockSentinel? _lock;
bool _wanted = false;

/// Tarayıcının ekran kilidi. Desteklenmiyorsa ya da reddedilirse (düşük pil) sessizce geçilir.
/// Sekme gizlenince tarayıcı kilidi kendisi bırakır; geri gelince yeniden istenir.
Future<void> setScreenAwake(bool on) async {
  _wanted = on;
  final nav = web.window.navigator;
  if (!(nav as JSObject).has('wakeLock')) return;
  final held = _lock;
  if (!on) {
    _lock = null;
    if (held != null && !held.released) await held.release().toDart;
    return;
  }
  if (held != null && !held.released) return;
  try {
    final lock = await nav.wakeLock.request('screen').toDart;
    if (_wanted) {
      _lock = lock;
    } else {
      await lock.release().toDart; // istek sürerken vazgeçildi
    }
  } catch (_) {
    _lock = null;
  }
}
