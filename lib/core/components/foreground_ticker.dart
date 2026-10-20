import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Calls [onTick] every [interval] only while the app is in the foreground
/// AND the owning widget is actually on screen (an off-stage tab inside an
/// IndexedStack has its tickers disabled). Nothing wakes the CPU in the
/// background: the timer is cancelled on pause and restarted, with an
/// immediate catch-up tick, on resume.
///
/// Usage from a State: create in `initState`, call [bind] from
/// `didChangeDependencies`, call [dispose] from `dispose`.
class ForegroundTicker with WidgetsBindingObserver {
  ForegroundTicker({
    required this.onTick,
    this.interval = const Duration(seconds: 1),
  }) {
    WidgetsBinding.instance.addObserver(this);
    final s = WidgetsBinding.instance.lifecycleState;
    _appActive = s == null || s == AppLifecycleState.resumed;
  }

  final VoidCallback onTick;
  final Duration interval;

  Timer? _timer;
  bool _appActive = true;
  ValueListenable<TickerModeData>? _mode;
  bool _disposed = false;

  bool get isRunning => _timer != null;

  /// (Re)subscribes to the enclosing [TickerMode] and starts/stops ticking.
  void bind(BuildContext context) {
    final next = TickerMode.getValuesNotifier(context);
    if (!identical(next, _mode)) {
      _mode?.removeListener(_sync);
      _mode = next..addListener(_sync);
    }
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appActive = state == AppLifecycleState.resumed;
    _sync();
  }

  void _sync() {
    if (_disposed) return;
    final run = _appActive && (_mode?.value.enabled ?? true);
    if (run && _timer == null) {
      _timer = Timer.periodic(interval, (_) => onTick());
      onTick(); // catch up immediately
    } else if (!run && _timer != null) {
      _timer!.cancel();
      _timer = null;
    }
  }

  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _mode?.removeListener(_sync);
    _timer?.cancel();
    _timer = null;
  }
}

/// Wires a [ForegroundTicker] into a [State]'s lifecycle.
///
/// Implement [onForegroundTick]; override [tickInterval] for another period.
/// The timer only runs while the app is resumed and the widget is visible.
mixin ForegroundTickerMixin<T extends StatefulWidget> on State<T> {
  late final ForegroundTicker _foregroundTicker = ForegroundTicker(
    onTick: _handleTick,
    interval: tickInterval,
  );

  Duration get tickInterval => const Duration(seconds: 1);

  /// Called on every tick while mounted.
  void onForegroundTick();

  void _handleTick() {
    if (mounted) onForegroundTick();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _foregroundTicker.bind(context);
  }

  @override
  void dispose() {
    _foregroundTicker.dispose();
    super.dispose();
  }
}
