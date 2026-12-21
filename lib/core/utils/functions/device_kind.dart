import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Whether the app runs on an Android emulator or the iOS simulator.
/// Read once at startup ([init]); false until then and in background isolates.
class DeviceKind {
  DeviceKind._();

  static bool isEmulator = false;

  static Future<void> init() async {
    if (kIsWeb) return;
    try {
      if (Platform.isIOS) {
        isEmulator = Platform.environment.containsKey('SIMULATOR_DEVICE_NAME');
      } else if (Platform.isAndroid) {
        isEmulator =
            await const MethodChannel(
              'com.ramykhashan.quran_app/system',
            ).invokeMethod<bool>('isEmulator') ??
            false;
      }
    } catch (_) {
      isEmulator = false;
    }
  }
}
