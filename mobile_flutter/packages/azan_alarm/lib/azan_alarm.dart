import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// What an [AzanAlarmEntry] does when it fires.
enum AzanAlarmKind {
  /// The azan at prayer time.
  azan,

  /// The reminder a few minutes before the prayer.
  pre,
}

/// One alarm handed to the native side.
class AzanAlarmEntry {
  const AzanAlarmEntry({
    required this.id,
    required this.at,
    required this.kind,
    required this.title,
    required this.body,
    this.sound,
    this.volume = 1,
    this.voice = false,
    this.speech,
  });

  final int id;
  final DateTime at;
  final AzanAlarmKind kind;
  final String title;
  final String body;

  /// `raw:<name>`, `file:<path>`, or null for the default notification sound.
  final String? sound;

  /// 0..1 of the alarm stream while it plays.
  final double volume;

  /// Pre-alert only: speak [speech] with the Arabic text-to-speech voice.
  final bool voice;
  final String? speech;

  Map<String, Object?> toMap() => {
    'id': id,
    'at': at.millisecondsSinceEpoch,
    'kind': kind.name,
    'title': title,
    'body': body,
    'sound': sound,
    'volume': volume,
    'voice': voice,
    'speech': speech,
  };
}

/// Android-only native azan alarms (chosen voice, own volume, spoken
/// reminder). Every call is a no-op elsewhere and never throws.
class AzanAlarm {
  AzanAlarm._();

  static const MethodChannel _ch = MethodChannel('azan_alarm');

  static bool get supported => !kIsWeb && Platform.isAndroid;

  static Future<T?> _call<T>(String method, [Object? args]) async {
    if (!supported) return null;
    try {
      return await _ch.invokeMethod<T>(method, args);
    } catch (e) {
      debugPrint('AzanAlarm.$method failed: $e');
      return null;
    }
  }

  /// Replaces every scheduled alarm. Returns how many are pending.
  static Future<int> schedule(List<AzanAlarmEntry> alarms) async =>
      await _call<int>('schedule', {
        'alarms': [for (final a in alarms) a.toMap()],
      }) ??
      0;

  static Future<void> cancelAll() => _call<void>('cancelAll');

  static Future<int> pendingCount() async =>
      await _call<int>('pendingCount') ?? 0;

  /// Plays [sound] at [volume] (0..1) now, as the real alarm would.
  static Future<void> preview({
    required String sound,
    required double volume,
  }) => _call<void>('preview', {'sound': sound, 'volume': volume});

  /// Speaks [text] with the Arabic voice. False when no Arabic voice exists.
  static Future<bool> speak({
    required String text,
    required double volume,
  }) async =>
      await _call<bool>('speak', {'text': text, 'volume': volume}) ?? false;

  static Future<void> stopPreview() => _call<void>('stopPreview');

  static Future<bool> isPreviewPlaying() async =>
      await _call<bool>('isPreviewPlaying') ?? false;

  /// True when the device has an Arabic text-to-speech voice.
  static Future<bool> arabicVoiceAvailable() async =>
      await _call<bool>('arabicVoiceAvailable') ?? false;

  static StreamController<Map<dynamic, dynamic>>? _taps;

  /// Taps on an alarm's notification while the app is running:
  /// `{kind, title, body}`.
  static Stream<Map<dynamic, dynamic>> get taps {
    final existing = _taps;
    if (existing != null) return existing.stream;
    final c = StreamController<Map<dynamic, dynamic>>.broadcast();
    _taps = c;
    if (supported) {
      _ch.setMethodCallHandler((call) async {
        if (call.method == 'tapped' && call.arguments is Map) {
          c.add(call.arguments as Map);
        }
      });
    }
    return c.stream;
  }

  /// The alarm notification tap that launched the app, once; else null.
  static Future<Map<dynamic, dynamic>?> takeLaunchTap() =>
      _call<Map<dynamic, dynamic>>('takeLaunchTap');
}
