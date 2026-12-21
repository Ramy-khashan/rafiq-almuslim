import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';
import 'package:workmanager/workmanager.dart';

import 'core/services/data_init/data_init_service.dart';
import 'core/services/notification/notification_router.dart';
import 'core/services/worship/seasonal_icon.dart';
import 'core/services/notification/notification_services.dart';
import 'core/services/prayer/alarm_maintenance.dart';
import 'core/services/prayer/prayer_background.dart';
import 'core/utils/functions/device_kind.dart';
import 'core/utils/functions/hive_init.dart';
import 'core/utils/functions/service_locator.dart';
import 'core/utils/functions/shared_preferance_utils.dart';
import 'quran_app.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorHandlers();

  Workmanager().executeTask((taskName, inputData) async {
    if (taskName != prayerDailyRefreshTask &&
        taskName != Workmanager.iOSBackgroundTask) {
      return true;
    }
    return runPrayerBackgroundTask();
  });
}

void _installErrorHandlers() {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    debugPrint('FlutterError: ${details.exceptionAsString()}');
    if (kDebugMode) previous?.call(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught error: $error\n$stack');
    return true;
  };
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorHandlers();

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

  await Future.wait<void>([
    _initAudio(),
    initializeDateFormatting("ar", null),
    PreferenceUtils.init(),
    DeviceKind.init(),
  ]);
  await Future.wait<void>([
    serviceLocator(),
    HiveInit.ensureInitialized().then((_) => HiveInit.migrateIfNeeded()),
  ]);
  DataInitService.instance.refreshStatus();

  PaintingBinding.instance.imageCache
    ..maximumSize = 40
    ..maximumSizeBytes = 64 << 20;

  runApp(const QuranApp());

  WidgetsBinding.instance.addPostFrameCallback(
    (_) => unawaited(_postStartup()),
  );
}

Future<void> _postStartup() async {
  try {
    await Workmanager().initialize(callbackDispatcher);
    await NotificationService().initNotification();
    await NotificationRouter.listenToAzanTaps();
    SeasonalIcon.init();
    await registerPrayerDailyRefresh();
  } catch (e, st) {
    debugPrint('post-startup failed: $e\n$st');
  }

  await AlarmMaintenance.run(force: true);
}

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

    androidStopForegroundOnPause: true,
    androidShowNotificationBadge: true,
    preloadArtwork: true,
  );
}
