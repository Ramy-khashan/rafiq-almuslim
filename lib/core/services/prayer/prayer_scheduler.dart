import 'dart:async';

import 'package:azan_alarm/azan_alarm.dart';
import 'package:flutter/foundation.dart';

import '../../data/azkar_data.dart';
import '../../utils/constant/storage_key.dart';
import '../../utils/functions/shared_preferance_utils.dart';
import '../notification/notification_services.dart';
import '../worship/worship_reminders.dart';
import 'azan_settings.dart';
import 'azan_voices.dart';
import 'prayer_method.dart';
import 'prayer_times_repository.dart';

/// One planned prayer notification.
class PrayerSlot {
  final int id;
  final int dayOffset;
  final PrayerKind prayer;
  final DateTime time;
  const PrayerSlot(this.id, this.dayOffset, this.prayer, this.time);
}

/// Schedules prayer, azkar and Friday notifications with the OS so they fire
/// with the app closed. See [rescheduleAll].
class PrayerScheduler {
  PrayerScheduler._();

  /// Days of prayer alerts scheduled ahead.
  static const int maxDays = 10;

  /// iOS keeps at most 64 pending local notifications.
  static const int iosPendingLimit = 64;

  static const int idBase = 1000;

  /// Bumped whenever fresh times were cached, so UI can recompute.
  static final ValueNotifier<int> cacheRevision = ValueNotifier<int>(0);

  /// Range of IDs owned by prayers (cancelled wholesale on reschedule). Wider
  /// than [maxDays] so leftovers from older builds are swept too.
  static const int idSweepDays = 30;

  static const List<String> prayerNames = [
    'الفجر',
    'الظهر',
    'العصر',
    'المغرب',
    'العشاء',
  ];

  /// `1000 + day*10 + prayer`.
  static int idFor(int dayOffset, int prayerIndex) =>
      idBase + dayOffset * 10 + prayerIndex;

  static bool isPrayerId(int id) =>
      id >= idBase && id < idBase + idSweepDays * 10 && (id - idBase) % 10 < 5;

  /// Reminder before a prayer: `1000 + day*10 + 5 + prayer`.
  static int preIdFor(int dayOffset, int prayerIndex) =>
      idFor(dayOffset, prayerIndex) + 5;

  static bool isPreAlertId(int id) =>
      id >= idBase && id < idBase + idSweepDays * 10 && (id - idBase) % 10 >= 5;

  static int dayOfId(int id) => (id - idBase) ~/ 10;
  static int prayerOfId(int id) => (id - idBase) % 10;

  /// Legacy per-prayer IDs from older builds.
  static const List<int> legacyIds = [200, 201, 202, 203, 204];

  /// How many days fit under the iOS pending cap given the enabled prayers
  /// and the azkar (6) / Friday (2) notifications that share it.
  static int daysToSchedule({
    required int enabledPrayers,
    required bool azkarEnabled,
    required bool fridayEnabled,
    int limit = iosPendingLimit,
    int maxDays = PrayerScheduler.maxDays,
  }) {
    if (enabledPrayers <= 0) return 0;
    final reserved =
        (azkarEnabled ? kAzkarSlots : 0) +
        (fridayEnabled ? kFridayIds.length : 0);
    final fit = (limit - reserved) ~/ enabledPrayers;
    return fit.clamp(0, maxDays);
  }

  /// Pure planning step: which notifications to register, given the clock and
  /// a times source. Past times are dropped.
  static List<PrayerSlot> buildPlan({
    required DateTime now,
    required List<bool> enabled,
    required int days,
    required DayPrayerTimes Function(DateTime day) timesFor,
  }) {
    final slots = <PrayerSlot>[];
    for (var d = 0; d < days; d++) {
      final day = DateTime(now.year, now.month, now.day + d);
      final times = timesFor(day);
      for (var p = 0; p < 5; p++) {
        if (!enabled[p]) continue;
        final t = times.timeFor(PrayerKind.values[p]);
        if (!t.isAfter(now)) continue;
        slots.add(PrayerSlot(idFor(d, p), d, PrayerKind.values[p], t));
      }
    }
    return slots;
  }

  static List<bool> readEnabled() => [
    PreferenceUtils.getBool(StorageKey.azanFajrNotification),
    PreferenceUtils.getBool(StorageKey.azanDhuhrNotification),
    PreferenceUtils.getBool(StorageKey.azanAsrNotification),
    PreferenceUtils.getBool(StorageKey.azanMaghribNotification),
    PreferenceUtils.getBool(StorageKey.azanIshaNotification),
  ];

  /// The method always follows the location (see [PrayerMethod.forLocation]).
  static int readMethod() => PrayerMethod.autoId;

  /// Cairo; used until the user shares a location.
  static const (double, double) defaultLocation = (30.0444, 31.2357);

  /// Bumped whenever a new location is saved, so screens showing the
  /// location-based method / hint can refresh.
  static final ValueNotifier<int> locationRevision = ValueNotifier<int>(0);

  /// The saved location, or [defaultLocation] when none was shared.
  static (double, double) readLocation() =>
      readSavedLocation() ?? defaultLocation;

  /// True while prayer times use [defaultLocation].
  static bool get usesDefaultLocation => readSavedLocation() == null;

  /// The location the user shared, if any.
  static (double, double)? readSavedLocation() {
    final lat = double.tryParse(PreferenceUtils.getString(StorageKey.latuitde));
    final lon = double.tryParse(
      PreferenceUtils.getString(StorageKey.longitude),
    );
    if (lat == null || lon == null || (lat == 0 && lon == 0)) return null;
    return (lat, lon);
  }

  /// Fetches fresh times for the saved location/method (best effort, silent
  /// when offline). Returns true when the cache was updated.
  static Future<bool> refresh(
    PrayerTimesRepository repo, {
    Duration timeout = const Duration(seconds: 45),
  }) async {
    final loc = readLocation();
    bool ok;
    try {
      ok = await repo
          .refresh(latitude: loc.$1, longitude: loc.$2, method: readMethod())
          .timeout(timeout);
    } on TimeoutException {
      debugPrint('PrayerScheduler.refresh timed out');
      return false;
    }
    if (ok) {
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      await PreferenceUtils.setInt(StorageKey.lastPrayerRefresh, nowMs ~/ 1000);
      cacheRevision.value++;
    }
    return ok;
  }

  /// [rescheduleAll] from cache FIRST (so alarms exist even when offline or
  /// the network hangs), then [refresh] and reschedule again if new times
  /// arrived. This is what the background task and app start run.
  static Future<void> refreshAndReschedule(
    PrayerTimesRepository repo, {
    Duration refreshTimeout = const Duration(seconds: 45),
  }) async {
    try {
      await rescheduleAll(repo);
    } catch (e) {
      debugPrint('PrayerScheduler: first reschedule failed: $e');
    }
    if (await refresh(repo, timeout: refreshTimeout)) {
      await rescheduleAll(repo);
    }
  }

  static Future<void> _tail = Future<void>.value();

  /// Serialised: concurrent callers (app start, resume, settings change) run
  /// one after another so a cancel can never interleave with another run's
  /// schedule calls.
  static Future<void> rescheduleAll(PrayerTimesRepository repo) {
    final run = _tail.then((_) => _rescheduleAll(repo));
    _tail = run.then((_) {}, onError: (_) {});
    return run;
  }

  /// Cancels every prayer notification, then schedules the next
  /// [maxDays] days of enabled prayers (IDs `1000 + day*10 + prayer`), plus
  /// the repeating azkar and Friday reminders when enabled. Records
  /// `lastScheduleAt` and `scheduledThrough` (last prayer registered).
  static Future<void> _rescheduleAll(PrayerTimesRepository repo) async {
    final svc = NotificationService();
    await svc.initNotification();

    // 1. Cancel: pending prayer IDs + legacy IDs.
    final pending = await svc.pendingIds();
    for (final id in pending) {
      if (isPrayerId(id) || isPreAlertId(id) || legacyIds.contains(id)) {
        await svc.cancelById(id);
      }
    }

    final azkarOn = PreferenceUtils.getBool(StorageKey.azkarNotification);
    final fridayOn = PreferenceUtils.getBool(
      StorageKey.fridayAzkarNotification,
    );

    // 2. Prayers. Android: the native azan plugin plays the chosen voice at
    // its own volume and speaks the reminder. Elsewhere: local notifications.
    final enabled = readEnabled();
    final loc = readLocation();
    final native = AzanAlarm.supported;
    DateTime? through;
    if (enabled.contains(true)) {
      final cfg = AzanSettings.read();
      final method = readMethod();
      final perDay = enabled.where((e) => e).length;
      final days = native
          ? maxDays
          : daysToSchedule(
              enabledPrayers: perDay * (cfg.preAlert ? 2 : 1),
              azkarEnabled: azkarOn,
              fridayEnabled: fridayOn,
            );
      final now = DateTime.now();
      final plan = buildPlan(
        now: now,
        enabled: enabled,
        days: days,
        timesFor: (day) => repo.timesFor(
          day,
          latitude: loc.$1,
          longitude: loc.$2,
          method: method,
        ),
      );
      final nativeAlarms = <AzanAlarmEntry>[];
      for (final s in plan) {
        final short = prayerNames[s.prayer.index];
        final name = 'صلاة $short';
        final body = 'حان وقت $name — حيَّ على الصلاة';
        final preAt = s.time.subtract(Duration(minutes: cfg.preMinutes));
        final pre = cfg.preAlert && preAt.isAfter(now);
        final preTitle = 'اقتربت $name';
        final preBody =
            'بعد ${AzanSettings.spokenMinutes(cfg.preMinutes)} — استعد للصلاة';
        if (native) {
          nativeAlarms.add(
            AzanAlarmEntry(
              id: s.id,
              at: s.time,
              kind: AzanAlarmKind.azan,
              title: name,
              body: body,
              sound: cfg.sound
                  ? AzanVoices.instance.soundFor(cfg.voiceFor(s.prayer))
                  : null,
              volume: cfg.volume,
            ),
          );
          if (pre) {
            nativeAlarms.add(
              AzanAlarmEntry(
                id: preIdFor(s.dayOffset, s.prayer.index),
                at: preAt,
                kind: AzanAlarmKind.pre,
                title: preTitle,
                body: preBody,
                volume: cfg.volume,
                voice: cfg.preVoice,
                speech:
                    'اقترب موعد $name، بعد ${AzanSettings.spokenMinutes(cfg.preMinutes)}',
              ),
            );
          }
          if (through == null || s.time.isAfter(through)) through = s.time;
          continue;
        }
        try {
          await svc.schedulePrayer(
            id: s.id,
            title: name,
            body: body,
            when: s.time,
            azanSound: cfg.sound,
          );
          if (pre) {
            await svc.schedulePreAlert(
              id: preIdFor(s.dayOffset, s.prayer.index),
              title: preTitle,
              body: preBody,
              when: preAt,
            );
          }
          if (through == null || s.time.isAfter(through)) through = s.time;
        } catch (e) {
          debugPrint('PrayerScheduler: schedule ${s.id} failed: $e');
        }
      }
      if (native) await AzanAlarm.schedule(nativeAlarms);
    } else if (native) {
      await AzanAlarm.cancelAll();
    }

    // 3. Azkar (re-rolled each run so the text varies) and Friday.
    try {
      if (azkarOn) {
        final list = List<String>.of(AzkarData.azkar)..shuffle();
        await svc.scheduleDailyAzkar(list);
      } else {
        await svc.cancelAzkar();
      }
      if (fridayOn) {
        await svc.scheduleFridayAzkar();
      } else {
        await svc.cancelFriday();
      }
    } catch (e) {
      debugPrint('PrayerScheduler: azkar/friday failed: $e');
    }

    // 4. Daily wird and Ramadan reminders.
    await WorshipReminders.reschedule(repo: repo);

    await _recordSchedule(through);
  }

  static Future<void> _recordSchedule(DateTime? through) async {
    try {
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      await PreferenceUtils.setInt(StorageKey.lastScheduleAt, nowMs);
      if (PreferenceUtils.getInt(StorageKey.firstScheduleAt) == 0) {
        await PreferenceUtils.setInt(StorageKey.firstScheduleAt, nowMs);
      }
      await PreferenceUtils.setInt(
        StorageKey.scheduledThrough,
        through?.millisecondsSinceEpoch ?? 0,
      );
    } catch (e) {
      debugPrint('PrayerScheduler: record failed: $e');
    }
  }

  /// Last scheduled prayer, or null when nothing is scheduled.
  static DateTime? get scheduledThrough {
    final ms = PreferenceUtils.getInt(StorageKey.scheduledThrough);
    return ms > 0 ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }

  static DateTime? get lastScheduleAt {
    final ms = PreferenceUtils.getInt(StorageKey.lastScheduleAt);
    return ms > 0 ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }
}
