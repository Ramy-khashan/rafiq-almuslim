import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../utils/constant/storage_key.dart';
import '../../utils/functions/shared_preferance_utils.dart';
import '../notification/notification_services.dart';
import 'alarm_health.dart';
import 'prayer_scheduler.dart';
import 'system_channel.dart';

/// Probes the OS for everything that can silence prayer alarms and publishes
/// the evaluated [risks]. Every probe is individually guarded; a failing
/// probe reports "unknown" and never raises a warning.
class AlarmHealthService {
  AlarmHealthService._();
  static final AlarmHealthService instance = AlarmHealthService._();

  final ValueNotifier<AlarmHealthSnapshot?> snapshot = ValueNotifier(null);
  final ValueNotifier<List<AlarmRisk>> risks = ValueNotifier<List<AlarmRisk>>(
    const [],
  );

  Future<void>? _inflight;
  String? manufacturer;

  /// Re-reads system state. Concurrent calls share one run; [force] waits
  /// for a run in progress and then runs again (state may have changed).
  Future<void> refresh({bool force = false}) async {
    final running = _inflight;
    if (running != null) {
      await running;
      if (!force) return;
    }
    await (_inflight = _refresh().whenComplete(() => _inflight = null));
  }

  /// Whether the dismissible Home card should show right now.
  bool get showHomeWarning => shouldShowHomeWarning(
    risks: risks.value,
    dismissedSignature:
        PreferenceUtils.getString(StorageKey.alarmWarningDismissedSig).isEmpty
        ? null
        : PreferenceUtils.getString(StorageKey.alarmWarningDismissedSig),
    dismissedAt: _dismissedAt(),
    now: DateTime.now(),
  );

  DateTime? _dismissedAt() {
    final v = PreferenceUtils.getInt(StorageKey.alarmWarningDismissedAt);
    return v > 0 ? DateTime.fromMillisecondsSinceEpoch(v) : null;
  }

  /// Hides the Home card for the current set of risks (3 days; it returns
  /// sooner if a different risk appears).
  Future<void> dismissHomeWarning() async {
    try {
      await PreferenceUtils.setString(
        StorageKey.alarmWarningDismissedSig,
        alarmRiskSignature(risks.value),
      );
      await PreferenceUtils.setInt(
        StorageKey.alarmWarningDismissedAt,
        DateTime.now().millisecondsSinceEpoch,
      );
    } catch (e) {
      debugPrint('dismissHomeWarning: $e');
    }
    risks.value = List<AlarmRisk>.of(risks.value); // notify listeners
  }

  Future<void> _refresh() async {
    try {
      final s = await collect();
      snapshot.value = s;
      risks.value = evaluateAlarmHealth(s, DateTime.now());
    } catch (e) {
      debugPrint('AlarmHealthService.refresh: $e');
    }
  }

  static DateTime? _ms(String key) {
    final v = PreferenceUtils.getInt(key);
    return v > 0 ? DateTime.fromMillisecondsSinceEpoch(v) : null;
  }

  static bool get alertsEnabled =>
      PrayerScheduler.readEnabled().contains(true) ||
      PreferenceUtils.getBool(StorageKey.azkarNotification) ||
      PreferenceUtils.getBool(StorageKey.fridayAzkarNotification);

  /// Id of the Android channel prayer alerts currently use: the native azan
  /// plugin's channels on Android, the local-notification ones elsewhere.
  static String get prayerChannelId {
    final sound = PreferenceUtils.getBool(StorageKey.azanSoundEnabled, true);
    if (Platform.isAndroid) return sound ? 'azan_playing' : 'prayer_alert';
    return sound ? kPrayerAzanChannelId : kPrayerChannelId;
  }

  Future<AlarmHealthSnapshot> collect() async {
    final refreshSec = PreferenceUtils.getInt(StorageKey.lastPrayerRefresh);
    final common = (
      lastScheduleAt: _ms(StorageKey.lastScheduleAt),
      firstScheduleAt: _ms(StorageKey.firstScheduleAt),
      lastWorkerRunAt: _ms(StorageKey.lastWorkerRunAt),
      lastRefreshAt: refreshSec > 0
          ? DateTime.fromMillisecondsSinceEpoch(refreshSec * 1000)
          : null,
      scheduledThrough: PrayerScheduler.scheduledThrough,
    );

    if (Platform.isAndroid) {
      final svc = NotificationService();
      final results = await Future.wait<Object?>([
        svc.notificationsEnabled(),
        svc.exactAlarmsAllowed(),
        _batteryIgnored(),
        SystemChannel.standbyBucket(),
        svc.channelImportance(prayerChannelId),
        SystemChannel.manufacturer(),
        SystemChannel.backgroundRestricted(),
      ]);
      manufacturer = results[5] as String?;
      return AlarmHealthSnapshot(
        isAndroid: true,
        alertsEnabled: alertsEnabled,
        notificationsGranted: results[0] as bool?,
        exactAlarmAllowed: results[1] as bool?,
        batteryOptimizationIgnored: results[2] as bool?,
        backgroundRestricted: results[6] as bool?,
        standbyBucket: results[3] as int?,
        channelImportance: results[4] as int?,
        lastScheduleAt: common.lastScheduleAt,
        firstScheduleAt: common.firstScheduleAt,
        lastWorkerRunAt: common.lastWorkerRunAt,
        lastRefreshAt: common.lastRefreshAt,
        scheduledThrough: common.scheduledThrough,
      );
    }

    if (Platform.isIOS) {
      final st = await SystemChannel.iosStatus();
      final auth = st?['authorization'];
      bool? granted;
      if (auth == 'authorized' ||
          auth == 'provisional' ||
          auth == 'ephemeral') {
        granted = true;
      } else if (auth == 'denied') {
        granted = false;
      }
      final ts = st?['timeSensitive'];
      return AlarmHealthSnapshot(
        isIos: true,
        alertsEnabled: alertsEnabled,
        notificationsGranted: granted,
        iosTimeSensitiveEnabled: ts == 'enabled'
            ? true
            : (ts == 'disabled' ? false : null),
        iosBackgroundRefresh: st?['backgroundRefresh'],
        lastScheduleAt: common.lastScheduleAt,
        firstScheduleAt: common.firstScheduleAt,
        lastWorkerRunAt: common.lastWorkerRunAt,
        lastRefreshAt: common.lastRefreshAt,
        scheduledThrough: common.scheduledThrough,
      );
    }

    return AlarmHealthSnapshot(alertsEnabled: false);
  }

  Future<bool?> _batteryIgnored() async {
    try {
      return await Permission.ignoreBatteryOptimizations.isGranted;
    } catch (e) {
      debugPrint('ignoreBatteryOptimizations probe: $e');
      return null;
    }
  }

  /// True when Android may stop the background service / alarms: battery
  /// optimisation is on or battery usage is "Restricted". Reads live state.
  Future<bool> batteryLimited() async {
    if (!Platform.isAndroid) return false;
    final restricted = await SystemChannel.backgroundRestricted();
    final ignored = await _batteryIgnored();
    return restricted == true || ignored == false;
  }

  /// Asks for "Unrestricted" battery usage: the system exemption dialog
  /// first; when that is refused (or the app is "Restricted", which the
  /// dialog cannot lift) opens the app's battery page.
  Future<void> requestUnrestricted() async {
    if (!Platform.isAndroid) return;
    try {
      if (await SystemChannel.backgroundRestricted() != true) {
        final st = await Permission.ignoreBatteryOptimizations.request();
        if (st.isGranted) return;
      }
      await SystemChannel.openAppBatterySettings();
    } catch (e) {
      debugPrint('requestUnrestricted: $e');
    }
  }

  /// Runs the button action for [risk] (deep link / permission request).
  Future<void> perform(AlarmRisk risk) async {
    try {
      switch (risk.action) {
        case AlarmAction.openAppNotificationSettings:
          if (Platform.isAndroid) {
            // Android 13+ shows the system prompt once; after that only the
            // settings screen can help.
            final st = await Permission.notification.request();
            if (st.isGranted) break;
            await SystemChannel.openAppNotificationSettings();
          } else {
            await openAppSettings();
          }
        case AlarmAction.openExactAlarmSettings:
          await SystemChannel.openExactAlarmSettings();
        case AlarmAction.requestBatteryExemption:
          await requestUnrestricted();
        case AlarmAction.openChannelSettings:
          await SystemChannel.openChannelSettings(prayerChannelId);
        case AlarmAction.openBatterySettings:
          await SystemChannel.openBatterySettings();
        case AlarmAction.openAppBatterySettings:
          await SystemChannel.openAppBatterySettings();
        case AlarmAction.openAppSettings:
          await openAppSettings();
        case AlarmAction.none:
          break;
      }
    } catch (e) {
      debugPrint('AlarmHealthService.perform(${risk.name}): $e');
    }
    await refresh();
  }
}
