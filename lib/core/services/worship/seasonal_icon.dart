import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../utils/constant/storage_key.dart';
import '../../utils/functions/shared_preferance_utils.dart';
import 'ramadan_calendar.dart';

/// Android launcher icon for Ramadan (lanterns on a night sky), switched by
/// enabling one of two activity aliases (see AndroidManifest.xml).
///
/// Opt-in: some launchers drop a home-screen shortcut when the icon's alias
/// changes, so the user turns it on. The switch happens when the app goes to
/// the background, never in front of the user.
class SeasonalIcon {
  SeasonalIcon._();

  static const MethodChannel _ch = MethodChannel(
    'com.ramykhashan.quran_app/system',
  );

  static bool get supported => !kIsWeb && Platform.isAndroid;

  static bool get enabled => PreferenceUtils.getBool(StorageKey.seasonalIcon);

  static Future<void> setEnabled(bool on) async {
    await PreferenceUtils.setBool(StorageKey.seasonalIcon, on);
    // A new choice applies the next time the app goes to the background.
  }

  static AppLifecycleListener? _listener;

  /// Starts applying the icon whenever the app is hidden.
  static void init() {
    if (!supported) return;
    _listener ??= AppLifecycleListener(onHide: sync);
  }

  /// The icon that should be showing now.
  static String get wanted =>
      enabled && RamadanCalendar.isRamadan() ? 'ramadan' : 'default';

  static Future<String?> current() async {
    if (!supported) return null;
    try {
      return await _ch.invokeMethod<String>('launcherIcon');
    } catch (_) {
      return null;
    }
  }

  /// Switches the launcher icon to [wanted] if it is not already.
  static Future<void> sync() async {
    if (!supported) return;
    try {
      final now = await current();
      if (now != null && now != wanted) {
        await _ch.invokeMethod<bool>('setLauncherIcon', {'name': wanted});
      }
    } catch (e) {
      debugPrint('SeasonalIcon: $e');
    }
  }
}
