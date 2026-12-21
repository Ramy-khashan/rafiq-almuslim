import 'dart:async';
import 'dart:convert';

import 'package:azan_alarm/azan_alarm.dart';
import 'package:flutter/foundation.dart';

/// What a notification was about; picks the action on the details screen.
enum NotificationKind {
  azkar,
  friday,
  kahf,
  prayer,
  pre,
  wird,
  tarawih,
  occasion,
}

/// The content of a tapped notification, carried as its JSON payload.
class NotificationPayload {
  const NotificationPayload({
    required this.kind,
    required this.title,
    required this.body,
  });

  final NotificationKind kind;
  final String title;
  final String body;

  String encode() =>
      jsonEncode({'type': kind.name, 'title': title, 'body': body});

  /// Null for a missing or foreign payload (e.g. an old notification).
  static NotificationPayload? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final m = jsonDecode(raw);
      if (m is! Map) return null;
      return fromMap(m);
    } catch (_) {
      return null;
    }
  }

  static NotificationPayload? fromMap(Map<dynamic, dynamic> m) {
    final kind = NotificationKind.values.asNameMap()[m['type']];
    final title = m['title'];
    final body = m['body'];
    if (kind == null || title is! String || body is! String) return null;
    return NotificationPayload(kind: kind, title: title, body: body);
  }
}

/// Holds the last tapped notification until the home screen opens it.
///
/// Taps come from flutter_local_notifications (azkar, Friday, iOS prayers)
/// and from the native azan plugin (Android prayers and reminders).
class NotificationRouter {
  NotificationRouter._();

  static final ValueNotifier<NotificationPayload?> pending = ValueNotifier(
    null,
  );

  static StreamSubscription<Map<dynamic, dynamic>>? _azanTaps;

  static void handle(String? raw) {
    final p = NotificationPayload.decode(raw);
    if (p != null) pending.value = p;
  }

  /// Listens to native azan taps, including the one that launched the app.
  static Future<void> listenToAzanTaps() async {
    _azanTaps ??= AzanAlarm.taps.listen(_onAzanTap);
    final launch = await AzanAlarm.takeLaunchTap();
    if (launch != null) _onAzanTap(launch);
  }

  static void _onAzanTap(Map<dynamic, dynamic> m) {
    final kind = m['kind'] == 'pre'
        ? NotificationKind.pre
        : NotificationKind.prayer;
    final p = NotificationPayload.fromMap({...m, 'type': kind.name});
    if (p != null) pending.value = p;
  }

  /// Returns the pending tap once and clears it.
  static NotificationPayload? take() {
    final p = pending.value;
    pending.value = null;
    return p;
  }
}
