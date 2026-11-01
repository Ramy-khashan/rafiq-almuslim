import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';

import '../../utils/constant/storage_key.dart';
import '../download/storage_paths.dart';
import '../../utils/functions/shared_preferance_utils.dart';
import '../notification/notification_services.dart';
import 'prayer_scheduler.dart';
import 'prayer_times_repository.dart';

/// The single WorkManager / BGAppRefresh task that keeps prayer alerts fresh.
/// Must match `BGTaskSchedulerPermittedIdentifiers` in Info.plist and the
/// identifier registered in AppDelegate.swift.
const String prayerDailyRefreshTask = 'prayerDailyRefresh';

/// Registers the 24 h periodic refresh (Android WorkManager / iOS
/// BGAppRefreshTask) and cancels the tasks used by older builds.
Future<void> registerPrayerDailyRefresh() async {
  final wm = Workmanager();
  try {
    for (final legacy in const [
      'azkar',
      'fridayAzkarRemider',
      'taskSchedulePrayers',
      'taskAzanFajr',
      'taskAzanDhuhr',
      'taskAzanAsr',
      'taskAzanMaghrib',
      'taskAzanIsha',
    ]) {
      await wm.cancelByUniqueName(legacy);
    }
    await wm.registerPeriodicTask(
      prayerDailyRefreshTask,
      prayerDailyRefreshTask,
      frequency: const Duration(hours: 24),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  } catch (e) {
    debugPrint('registerPrayerDailyRefresh failed: $e');
  }
}

/// Body of the WorkManager / BGAppRefresh task, run in the background isolate.
///
/// * No UI and no Activity-bound plugins: only prefs, timezone, local
///   notifications, Dio and a JSON file.
/// * Never throws. Returns false only when nothing could be scheduled, which
///   asks WorkManager to retry with backoff.
/// * Order matters: alarms are re-registered from the on-device cache first
///   (works offline), then the network refresh runs inside what is left of
///   the time [budget] (iOS gives BGAppRefresh roughly 30 s, Android 10 min),
///   and alarms are re-registered once more if fresh times arrived.
Future<bool> runPrayerBackgroundTask({Duration? budget}) async {
  final sw = Stopwatch()..start();
  budget ??= Platform.isIOS
      ? const Duration(seconds: 25)
      : const Duration(minutes: 3);
  try {
    await PreferenceUtils.init();
    await PreferenceUtils.reload(); // the app isolate may have written
    await AppStorage.init(); // downloaded azan voices live there
    await PreferenceUtils.setInt(
      StorageKey.lastWorkerRunAt,
      DateTime.now().millisecondsSinceEpoch,
    );
    await NotificationService().initNotification();
    final repo = await PrayerTimesRepository.instance();

    await PrayerScheduler.rescheduleAll(repo);

    var left = budget - sw.elapsed - const Duration(seconds: 3);
    if (left < const Duration(seconds: 5)) left = const Duration(seconds: 5);
    if (await PrayerScheduler.refresh(repo, timeout: left)) {
      await PrayerScheduler.rescheduleAll(repo);
    }
    return true;
  } catch (e, st) {
    debugPrint('prayerDailyRefresh failed: $e\n$st');
    return false;
  }
}
