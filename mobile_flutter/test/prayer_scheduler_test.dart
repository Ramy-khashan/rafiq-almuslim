import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/services/prayer/prayer_scheduler.dart';
import 'package:quran_app/core/services/prayer/prayer_times_repository.dart';

DayPrayerTimes fixed(DateTime d) => DayPrayerTimes(
  date: d,
  fajr: DateTime(d.year, d.month, d.day, 4, 30),
  sunrise: DateTime(d.year, d.month, d.day, 6),
  dhuhr: DateTime(d.year, d.month, d.day, 12),
  asr: DateTime(d.year, d.month, d.day, 15, 30),
  maghrib: DateTime(d.year, d.month, d.day, 18),
  isha: DateTime(d.year, d.month, d.day, 19, 30),
  source: PrayerSource.cache,
);

void main() {
  test('IDs are 1000 + day*10 + prayer and round-trip', () {
    expect(PrayerScheduler.idFor(0, 0), 1000);
    expect(PrayerScheduler.idFor(0, 4), 1004);
    expect(PrayerScheduler.idFor(3, 2), 1032);
    expect(PrayerScheduler.idFor(9, 4), 1094);
    for (var d = 0; d < 10; d++) {
      for (var p = 0; p < 5; p++) {
        final id = PrayerScheduler.idFor(d, p);
        expect(PrayerScheduler.isPrayerId(id), isTrue);
        expect(PrayerScheduler.dayOfId(id), d);
        expect(PrayerScheduler.prayerOfId(id), p);
      }
    }
  });

  test('prayer id range does not collide with azkar/friday/legacy ids', () {
    for (final id in [100, 105, 200, 204, 300, 301, 999, 1005, 1009, 1300]) {
      expect(PrayerScheduler.isPrayerId(id), isFalse, reason: '$id');
    }
  });

  test('iOS budget: 50 prayers + 6 azkar + 2 Friday = 58 <= 64', () {
    final days = PrayerScheduler.daysToSchedule(
      enabledPrayers: 5,
      azkarEnabled: true,
      fridayEnabled: true,
    );
    expect(days, 10);
    expect(days * 5 + 6 + 2, lessThanOrEqualTo(64));
  });

  test('daysToSchedule never exceeds the cap or 10 days', () {
    for (var n = 1; n <= 5; n++) {
      for (final az in [false, true]) {
        for (final fr in [false, true]) {
          final d = PrayerScheduler.daysToSchedule(
            enabledPrayers: n,
            azkarEnabled: az,
            fridayEnabled: fr,
          );
          expect(d, lessThanOrEqualTo(10));
          expect(
            d * n + (az ? 6 : 0) + (fr ? 2 : 0),
            lessThanOrEqualTo(PrayerScheduler.iosPendingLimit),
          );
        }
      }
    }
    expect(
      PrayerScheduler.daysToSchedule(
        enabledPrayers: 0,
        azkarEnabled: true,
        fridayEnabled: true,
      ),
      0,
    );
    // Tiny cap shrinks the horizon.
    expect(
      PrayerScheduler.daysToSchedule(
        enabledPrayers: 5,
        azkarEnabled: true,
        fridayEnabled: true,
        limit: 30,
      ),
      4,
    );
  });

  test('buildPlan: 10 days x 5 prayers, skips past times and disabled', () {
    final now = DateTime(2026, 10, 19, 13); // after Fajr + Dhuhr today
    final plan = PrayerScheduler.buildPlan(
      now: now,
      enabled: [true, true, true, true, true],
      days: 10,
      timesFor: fixed,
    );
    expect(plan.length, 10 * 5 - 2);
    expect(plan.first.id, PrayerScheduler.idFor(0, 2)); // Asr today
    expect(plan.last.id, PrayerScheduler.idFor(9, 4));
    expect(plan.map((s) => s.id).toSet().length, plan.length); // unique
    expect(plan.every((s) => s.time.isAfter(now)), isTrue);
    // Day rollover across the month boundary.
    final d9 = plan.where((s) => s.dayOffset == 9).first;
    expect(d9.time.day, 28);

    final onlyFajr = PrayerScheduler.buildPlan(
      now: now,
      enabled: [true, false, false, false, false],
      days: 3,
      timesFor: fixed,
    );
    expect(onlyFajr.map((s) => s.id), [
      PrayerScheduler.idFor(1, 0),
      PrayerScheduler.idFor(2, 0),
    ]);
  });
}
