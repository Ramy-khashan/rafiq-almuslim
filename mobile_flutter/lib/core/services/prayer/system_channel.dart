import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Thin wrapper over the app's own native channel (MainActivity.kt /
/// AppDelegate.swift). Every call is guarded: a missing implementation or a
/// platform error yields `null` / `false`, never an exception.
class SystemChannel {
  SystemChannel._();

  static const MethodChannel _ch = MethodChannel(
    'com.ramykhashan.quran_app/system',
  );

  static Future<T?> _call<T>(String method, [Object? args]) async {
    if (!Platform.isAndroid && !Platform.isIOS) return null;
    try {
      return await _ch.invokeMethod<T>(method, args);
    } catch (e) {
      debugPrint('SystemChannel.$method failed: $e');
      return null;
    }
  }

  // ── Android ───────────────────────────────────────────────────────────────
  /// Magnetic declination (degrees, east positive) from the OS's World
  /// Magnetic Model, used to turn a magnetic compass heading into a true one.
  static Future<double?> magneticDeclination({
    required double lat,
    required double lng,
    double alt = 0,
  }) async => Platform.isAndroid
      ? _call<double>('magneticDeclination', {
          'lat': lat,
          'lng': lng,
          'alt': alt,
        })
      : null;

  static Future<String?> manufacturer() async =>
      Platform.isAndroid ? _call<String>('manufacturer') : null;

  /// `UsageStatsManager.getAppStandbyBucket()` (10 active .. 45 restricted),
  /// or null below API 28.
  static Future<int?> standbyBucket() async =>
      Platform.isAndroid ? _call<int>('standbyBucket') : null;

  /// `ActivityManager.isBackgroundRestricted()`: the user set battery usage
  /// to "Restricted", which stops alarms and background work. Null below
  /// API 28.
  static Future<bool?> backgroundRestricted() async =>
      Platform.isAndroid ? _call<bool>('backgroundRestricted') : null;

  /// The app's battery usage page (Unrestricted / Optimized / Restricted).
  static Future<bool> openAppBatterySettings() async =>
      await _call<bool>('openAppBatterySettings') ?? false;

  static Future<bool> openAppNotificationSettings() async =>
      await _call<bool>('openAppNotificationSettings') ?? false;

  static Future<bool> openChannelSettings(String channelId) async =>
      await _call<bool>('openChannelSettings', {'channelId': channelId}) ??
      false;

  static Future<bool> openExactAlarmSettings() async =>
      await _call<bool>('openExactAlarmSettings') ?? false;

  static Future<bool> openBatterySettings() async =>
      await _call<bool>('openBatterySettings') ?? false;

  /// Best-effort jump to the vendor autostart / protected-apps screen; falls
  /// back to the app details page.
  static Future<bool> openAutostartSettings() async =>
      await _call<bool>('openAutostartSettings') ?? false;

  // ── iOS ───────────────────────────────────────────────────────────────────
  /// `{backgroundRefresh: available|denied|restricted,
  ///   timeSensitive: enabled|disabled|notSupported,
  ///   authorization: authorized|denied|notDetermined|provisional|ephemeral}`
  static Future<Map<String, String>?> iosStatus() async {
    if (!Platform.isIOS) return null;
    final m = await _call<Map<Object?, Object?>>('iosStatus');
    return m?.map((k, v) => MapEntry('$k', '$v'));
  }
}
