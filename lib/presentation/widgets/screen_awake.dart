import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../adapters/screen_awake.dart' as platform;

/// [enabled] iken ekranı açık tutar. Son dokunuştan [idle] kadar sonra bırakır: masada unutulan
/// telefonun pili bitmez; yeniden dokununca kaldığı yerden sürer.
class ScreenAwake extends StatefulWidget {
  const ScreenAwake({super.key, required this.enabled, required this.child, this.idle = const Duration(minutes: 15), this.apply = platform.setScreenAwake});

  final bool enabled;
  final Widget child;
  final Duration idle;
  final Future<void> Function(bool on) apply;

  @override
  State<ScreenAwake> createState() => _ScreenAwakeState();
}

class _ScreenAwakeState extends State<ScreenAwake> with WidgetsBindingObserver {
  bool _on = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.enabled) _touch();
  }

  @override
  void didUpdateWidget(covariant ScreenAwake old) {
    super.didUpdateWidget(old);
    if (widget.enabled == old.enabled) return;
    widget.enabled ? _touch() : _release();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.enabled) return;
    state == AppLifecycleState.resumed ? _touch() : _release();
  }

  void _touch() {
    if (!widget.enabled) return;
    _timer?.cancel();
    _timer = Timer(widget.idle, _release);
    _set(true);
  }

  void _release() {
    _timer?.cancel();
    _timer = null;
    _set(false);
  }

  void _set(bool v) {
    if (_on == v) return;
    _on = v;
    unawaited(widget.apply(v));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(behavior: HitTestBehavior.translucent, onPointerDown: (_) => _touch(), child: widget.child);
}
