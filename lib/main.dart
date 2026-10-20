import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';
import 'package:workmanager/workmanager.dart';

import 'core/services/data_init/data_init_service.dart';
import 'core/services/notification/notification_services.dart';
import 'core/services/prayer/alarm_maintenance.dart';
import 'core/services/prayer/prayer_background.dart';
import 'core/utils/functions/hive_init.dart';
import 'core/utils/functions/service_locator.dart';
import 'core/utils/functions/shared_preferance_utils.dart';
import 'quran_app.dart';

// ─── WorkManager / BGAppRefresh callback (background isolate) ───────────────
// The only background task is `prayerDailyRefresh`: re-register the next 10
// days of alarms from cache, then refetch times when online and register
// again. See [runPrayerBackgroundTask]; it never throws.
@pragma('vm:entry-point')
void callbackDispatcher() {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorHandlers();

  Workmanager().executeTask((taskName, inputData) async {
    if (taskName != prayerDailyRefreshTask &&
        taskName != Workmanager.iOSBackgroundTask) {
      return true; // leftover task from an older build
    }
    return runPrayerBackgroundTask();
  });
}

/// Logs framework and uncaught async errors instead of letting them crash
/// the app. Installed in both the app and the background isolate.
void _installErrorHandlers() {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    debugPrint('FlutterError: ${details.exceptionAsString()}');
    if (kDebugMode) previous?.call(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught error: $error\n$stack');
    return true; // handled: do not crash
  };
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorHandlers();

  // Let Flutter show the default red error screen in debug so real errors
  // are visible. Only override in release to show a user-friendly message.
  if (!kDebugMode) {
    ErrorWidget.builder = (details) => Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'حدث خطأ غير متوقع.\nيرجى إعادة تشغيل التطبيق.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }

  // Critical path only: audio session, locale data, prefs, DI, Hive.
  // Independent steps run concurrently.
  await Future.wait<void>([
    _initAudio(),
    initializeDateFormatting("ar", null),
    PreferenceUtils.init(),
  ]);
  await Future.wait<void>([
    serviceLocator(),
    HiveInit.ensureInitialized().then((_) => HiveInit.migrateIfNeeded()),
  ]);
  DataInitService.instance.refreshStatus();
  // Mushaf pages are large bitmaps: keep the decoded-image cache bounded.
  PaintingBinding.instance.imageCache
    ..maximumSize = 40
    ..maximumSizeBytes = 64 << 20;
  // The saved theme is read synchronously by AppControllerCubit on first
  // build (prefs are ready), so there is no light-mode flash.
  runApp(const QuranApp());

  // Everything else waits for the first frame.
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => unawaited(_postStartup()),
  );
}

/// Non-critical start-up work, run after the first frame.
Future<void> _postStartup() async {
  try {
    await Workmanager().initialize(callbackDispatcher);
    await NotificationService().initNotification();
    await registerPrayerDailyRefresh();
  } catch (e, st) {
    debugPrint('post-startup failed: $e\n$st');
  }
  // Re-register the next 10 days of alarms on every launch: force-stop and
  // OEM task killers wipe AlarmManager, and this heals it.
  await AlarmMaintenance.run(force: true);
}

/// Starts the background audio service. A hot restart (or any fresh Dart
/// isolate on a live process) leaves the previous run's native player
/// playing with nothing in the app controlling it, so stop it first.
Future<void> _initAudio() async {
  try {
    await JustAudioPlatform.instance.disposeAllPlayers(
      DisposeAllPlayersRequest(),
    );
  } catch (_) {}
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.ramykhashan.quran_app.audio',
    androidNotificationChannelName: 'Audio playback',
    androidNotificationOngoing: true,
    // Leave the foreground state (and drop the wake lock) on pause so an
    // idle player never keeps the app alive.
    androidStopForegroundOnPause: true,
    androidShowNotificationBadge: true,
    preloadArtwork: true,
  );
}
