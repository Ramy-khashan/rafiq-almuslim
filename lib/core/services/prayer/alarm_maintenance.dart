import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../utils/constant/storage_key.dart';
import '../../utils/functions/shared_preferance_utils.dart';
import 'alarm_health_service.dart';
import 'prayer_scheduler.dart';
import 'prayer_times_repository.dart';

/// Self-healing for prayer alarms. Force-stop, OEM task killers and reboots
/// clear AlarmManager entries, so alarms are re-registered at every launch
/// and (throttled) every time the app returns to the foreground.
class AlarmMaintenance {
  AlarmMaintenance._();

  /// Foreground resumes closer together than this do nothing.
  static const Duration resumeGap = Duration(minutes: 30);

  /// Network refresh is skipped when the cache is younger than this.
  static const Duration refreshAge = Duration(hours: 6);

  static DateTime? _lastRun;
  static Future<void>? _running;

  /// Reload prefs (the background isolate may have written), re-register
  /// alarms from cache, refresh from the network when stale, then re-probe
  /// system health. Never throws.
  static Future<void> run({bool force = false}) {
    final now = DateTime.now();
    if (!force && _lastRun != null && now.difference(_lastRun!) < resumeGap) {
      return AlarmHealthService.instance.refresh();
    }
    return _running ??= _run().whenComplete(() => _running = null);
  }

  static Future<void> _run() async {
    _lastRun = DateTime.now();
    try {
      await PreferenceUtils.reload();
      final repo = await PrayerTimesRepository.instance();
      await PrayerScheduler.rescheduleAll(repo); // from cache, offline-safe
      final last = PreferenceUtils.getInt(StorageKey.lastPrayerRefresh);
      final age = DateTime.now().difference(
        DateTime.fromMillisecondsSinceEpoch(last * 1000),
      );
      if (last == 0 || age > refreshAge) {
        if (await PrayerScheduler.refresh(repo)) {
          await PrayerScheduler.rescheduleAll(repo);
        }
      }
    } catch (e, st) {
      debugPrint('AlarmMaintenance failed: $e\n$st');
    }
    await AlarmHealthService.instance.refresh();
  }
}
