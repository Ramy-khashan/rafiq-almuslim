import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/services/prayer/alarm_health.dart';
import 'package:quran_app/core/services/prayer/prayer_file_store.dart';
import 'package:quran_app/core/services/prayer/prayer_times_repository.dart';

void main() {
  final now = DateTime(2026, 6, 10, 12);

  AlarmHealthSnapshot android({
    bool alerts = true,
    bool? notif = true,
    bool? exact = true,
    bool? battery = true,
    bool? restricted = false,
    int? bucket = 10,
    int? channel = 5,
    DateTime? first,
    DateTime? worker,
    DateTime? through,
  }) => AlarmHealthSnapshot(
    isAndroid: true,
    alertsEnabled: alerts,
    notificationsGranted: notif,
    exactAlarmAllowed: exact,
    batteryOptimizationIgnored: battery,
    backgroundRestricted: restricted,
    standbyBucket: bucket,
    channelImportance: channel,
    firstScheduleAt: first ?? now.subtract(const Duration(hours: 2)),
    lastWorkerRunAt: worker,
    scheduledThrough: through ?? now.add(const Duration(days: 9)),
  );

  group('evaluateAlarmHealth (Android)', () {
    test('healthy -> no risks', () {
      expect(evaluateAlarmHealth(android(), now), isEmpty);
    });

    test('nothing enabled -> never nags', () {
      final s = android(alerts: false, notif: false, battery: false);
      expect(evaluateAlarmHealth(s, now), isEmpty);
    });

    test('unknown (null) probes never warn', () {
      final s = android(
        notif: null,
        exact: null,
        battery: null,
        bucket: null,
        channel: null,
      );
      expect(evaluateAlarmHealth(s, now), isEmpty);
    });

    test('battery limits are critical; "Restricted" replaces the bucket', () {
      final optimized = evaluateAlarmHealth(android(battery: false), now);
      expect(optimized, [AlarmRisk.batteryOptimized]);
      expect(optimized.first.isCritical, isTrue);

      final restricted = evaluateAlarmHealth(
        android(restricted: true, bucket: 45, channel: 3),
        now,
      );
      expect(restricted, [
        AlarmRisk.backgroundRestricted,
        AlarmRisk.channelLowered,
      ]);
      expect(
        AlarmRisk.backgroundRestricted.action,
        AlarmAction.openAppBatterySettings,
      );
    });

    test('each condition maps to its risk', () {
      expect(evaluateAlarmHealth(android(notif: false), now), [
        AlarmRisk.notificationsDenied,
      ]);
      expect(evaluateAlarmHealth(android(exact: false), now), [
        AlarmRisk.exactAlarmDenied,
      ]);
      expect(evaluateAlarmHealth(android(battery: false), now), [
        AlarmRisk.batteryOptimized,
      ]);
      expect(evaluateAlarmHealth(android(bucket: 45), now), [
        AlarmRisk.restrictedBucket,
      ]);
      expect(evaluateAlarmHealth(android(bucket: 40), now), isEmpty);
      expect(evaluateAlarmHealth(android(channel: 0), now), [
        AlarmRisk.channelBlocked,
      ]);
      expect(evaluateAlarmHealth(android(channel: 3), now), [
        AlarmRisk.channelLowered,
      ]);
      expect(evaluateAlarmHealth(android(channel: 4), now), isEmpty);
    });

    test('critical risks come first', () {
      final r = evaluateAlarmHealth(
        android(battery: false, notif: false, exact: false),
        now,
      );
      expect(r.first.isCritical, isTrue);
      expect(r.last, AlarmRisk.batteryOptimized);
      expect(r.length, 3);
    });

    test('worker stale after 36 h', () {
      final fresh = android(worker: now.subtract(const Duration(hours: 35)));
      expect(evaluateAlarmHealth(fresh, now), isEmpty);
      final stale = android(worker: now.subtract(const Duration(hours: 37)));
      expect(evaluateAlarmHealth(stale, now), [AlarmRisk.workerStale]);
    });

    test('worker never ran: measured from first schedule', () {
      final s = android(first: now.subtract(const Duration(hours: 40)));
      expect(evaluateAlarmHealth(s, now), [AlarmRisk.workerStale]);
    });

    test('horizon short when < 2 days left', () {
      final s = android(through: now.add(const Duration(hours: 30)));
      expect(evaluateAlarmHealth(s, now), [AlarmRisk.horizonShort]);
    });
  });

  group('evaluateAlarmHealth (iOS)', () {
    AlarmHealthSnapshot ios({
      bool? notif = true,
      bool? ts = true,
      String? bg = 'available',
    }) => AlarmHealthSnapshot(
      isIos: true,
      notificationsGranted: notif,
      iosTimeSensitiveEnabled: ts,
      iosBackgroundRefresh: bg,
      scheduledThrough: now.add(const Duration(days: 8)),
    );

    test('healthy', () => expect(evaluateAlarmHealth(ios(), now), isEmpty));
    test('notifications denied', () {
      expect(evaluateAlarmHealth(ios(notif: false), now), [
        AlarmRisk.notificationsDenied,
      ]);
    });
    test('time sensitive off only matters when authorised', () {
      expect(evaluateAlarmHealth(ios(ts: false), now), [
        AlarmRisk.iosTimeSensitiveOff,
      ]);
      expect(evaluateAlarmHealth(ios(notif: false, ts: false), now), [
        AlarmRisk.notificationsDenied,
      ]);
    });
    test('background refresh denied / restricted', () {
      expect(evaluateAlarmHealth(ios(bg: 'denied'), now), [
        AlarmRisk.iosBackgroundRefreshOff,
      ]);
      expect(evaluateAlarmHealth(ios(bg: 'restricted'), now), [
        AlarmRisk.iosBackgroundRefreshOff,
      ]);
    });
  });

  group('shouldShowHomeWarning', () {
    const risks = [AlarmRisk.batteryOptimized];
    test('no risks -> hidden', () {
      expect(
        shouldShowHomeWarning(
          risks: const [],
          dismissedSignature: null,
          dismissedAt: null,
          now: now,
        ),
        isFalse,
      );
    });
    test('never dismissed -> shown', () {
      expect(
        shouldShowHomeWarning(
          risks: risks,
          dismissedSignature: null,
          dismissedAt: null,
          now: now,
        ),
        isTrue,
      );
    });
    test('dismissed recently for same risks -> hidden', () {
      expect(
        shouldShowHomeWarning(
          risks: risks,
          dismissedSignature: alarmRiskSignature(risks),
          dismissedAt: now.subtract(const Duration(days: 1)),
          now: now,
        ),
        isFalse,
      );
    });
    test('dismissal expires and new risks re-show', () {
      expect(
        shouldShowHomeWarning(
          risks: risks,
          dismissedSignature: alarmRiskSignature(risks),
          dismissedAt: now.subtract(const Duration(days: 4)),
          now: now,
        ),
        isTrue,
      );
      expect(
        shouldShowHomeWarning(
          risks: const [AlarmRisk.batteryOptimized, AlarmRisk.channelBlocked],
          dismissedSignature: alarmRiskSignature(risks),
          dismissedAt: now.subtract(const Duration(hours: 1)),
          now: now,
        ),
        isTrue,
      );
    });
  });

  test('OEM helpers', () {
    expect(isAggressiveOem('Xiaomi'), isTrue);
    expect(isAggressiveOem('google'), isFalse);
    expect(isAggressiveOem(null), isFalse);
    expect(oemTipText('huawei'), contains('هواوي'));
    expect(oemTipText('unknown'), isNotEmpty);
  });

  group('FilePrayerStore', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('prayer_store'));
    tearDown(() => dir.deleteSync(recursive: true));

    test(
      'persists and is visible to a second instance (two isolates)',
      () async {
        final f = File('${dir.path}/p.json');
        final a = await FilePrayerStore.open(file: f);
        await a.writeAll({
          '2026-06-10': {'f': 1, 'lat': 1.0},
          '2026-06-11': {'f': 2, 'lat': 1.0},
        });
        final b = await FilePrayerStore.open(file: f);
        expect(b.keys.toSet(), {'2026-06-10', '2026-06-11'});
        expect(b.read('2026-06-10')!['f'], 1);

        await b.deleteAll(['2026-06-10']);
        // a re-syncs from disk on the next forced write, merging b's delete.
        await a.write('2026-06-12', {'f': 3});
        expect(a.keys.toSet(), {'2026-06-11', '2026-06-12'});
      },
    );

    test('corrupt file is treated as empty', () async {
      final f = File('${dir.path}/p.json')..writeAsStringSync('{not json');
      final s = await FilePrayerStore.open(file: f);
      expect(s.keys, isEmpty);
      await s.write('k', {'a': 1});
      expect((await FilePrayerStore.open(file: f)).read('k'), {'a': 1});
    });

    test('is a PrayerStore', () async {
      final PrayerStore s = await FilePrayerStore.open(
        file: File('${dir.path}/q.json'),
      );
      expect(s.read('x'), isNull);
    });
  });
}
