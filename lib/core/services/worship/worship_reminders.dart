import 'package:flutter/foundation.dart';

import '../../utils/constant/storage_key.dart';
import '../../utils/functions/convert_to_arabic.dart';
import '../../utils/functions/shared_preferance_utils.dart';
import '../notification/notification_router.dart';
import '../notification/notification_services.dart';
import '../prayer/prayer_scheduler.dart';
import '../prayer/prayer_times_repository.dart';
import 'islamic_occasions.dart';
import 'khatma_service.dart';
import 'ramadan_calendar.dart';
import 'ramadan_records.dart';

/// Wird reminders (morning and evening, until the day's wird is marked
/// read) and, in Ramadan, a tarawih reminder after Isha (until the night is
/// marked prayed). Scheduled a few days ahead; the daily prayer refresh and
/// every change here schedule them again.
class WorshipReminders {
  WorshipReminders._();

  static const int defaultMorning = 8 * 60; // 08:00
  static const int defaultEvening = 21 * 60; // 21:00

  /// Minutes after Isha for the tarawih reminder.
  static const int tarawihAfterIsha = 30;

  static bool get wirdOn => PreferenceUtils.getBool(StorageKey.wirdRemindersOn);

  static Future<void> setWirdOn(bool on) =>
      PreferenceUtils.setBool(StorageKey.wirdRemindersOn, on);

  /// Minutes after midnight.
  static int get morningMinutes =>
      PreferenceUtils.getInt(StorageKey.wirdMorningMinutes, defaultMorning);

  static int get eveningMinutes =>
      PreferenceUtils.getInt(StorageKey.wirdEveningMinutes, defaultEvening);

  static Future<void> setTimes({int? morning, int? evening}) async {
    if (morning != null) {
      await PreferenceUtils.setInt(StorageKey.wirdMorningMinutes, morning);
    }
    if (evening != null) {
      await PreferenceUtils.setInt(StorageKey.wirdEveningMinutes, evening);
    }
  }

  static bool get tarawihOn =>
      PreferenceUtils.getBool(StorageKey.tarawihReminderOn, true);

  static Future<void> setTarawihOn(bool on) =>
      PreferenceUtils.setBool(StorageKey.tarawihReminderOn, on);

  static int _wirdId(int day, int slot) => kWirdIdBase + day * 2 + slot;

  /// Cancels and schedules every wird / tarawih reminder.
  static Future<void> reschedule({PrayerTimesRepository? repo}) async {
    try {
      final svc = NotificationService();
      for (var d = 0; d < kWorshipDays; d++) {
        await svc.cancelById(_wirdId(d, 0));
        await svc.cancelById(_wirdId(d, 1));
        await svc.cancelById(kTarawihIdBase + d);
        await svc.cancelById(kOccasionIdBase + d * 2);
        await svc.cancelById(kOccasionIdBase + d * 2 + 1);
      }
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final khatma = KhatmaService.instance;
      if (wirdOn) {
        for (var d = 0; d < kWorshipDays; d++) {
          final day = today.add(Duration(days: d));
          if (khatma.isDoneOn(day)) continue;
          await svc.scheduleReminder(
            id: _wirdId(d, 0),
            title: 'وردك من القرآن 📖',
            body: _morningBody(d),
            when: day.add(Duration(minutes: morningMinutes)),
            kind: NotificationKind.wird,
          );
          await svc.scheduleReminder(
            id: _wirdId(d, 1),
            title: 'لسه وردك مخلصش',
            body:
                'باقي على اليوم ساعات، اقرأ وردك قبل ما تنام ثم علّم عليه أنك أتممته.',
            when: day.add(Duration(minutes: eveningMinutes)),
            kind: NotificationKind.wird,
          );
        }
      }
      final r = repo ?? await PrayerTimesRepository.instance();
      await _scheduleOccasions(svc, r, today);
      if (tarawihOn) {
        final loc = PrayerScheduler.readLocation();
        for (var d = 0; d < kWorshipDays; d++) {
          final day = today.add(Duration(days: d));
          if (!RamadanCalendar.isRamadan(day)) continue;
          final night = RamadanCalendar.day(day);
          if (d == 0 && TarawihTracker.instance.prayed(night)) continue;
          final isha = r
              .timesFor(
                day,
                latitude: loc.$1,
                longitude: loc.$2,
                method: PrayerScheduler.readMethod(),
              )
              .isha;
          await svc.scheduleReminder(
            id: kTarawihIdBase + d,
            title: 'صلاة التراويح 🌙',
            body: tarawihBody(night),
            when: isha.add(const Duration(minutes: tarawihAfterIsha)),
            kind: NotificationKind.tarawih,
          );
        }
      }
    } catch (e) {
      debugPrint('WorshipReminders: $e');
    }
  }

  /// Reminders of the occasions in the next [kWorshipDays] days.
  static Future<void> _scheduleOccasions(
    NotificationService svc,
    PrayerTimesRepository repo,
    DateTime today,
  ) async {
    final loc = PrayerScheduler.readLocation();
    DayPrayerTimes timesOn(DateTime d) => repo.timesFor(
      d,
      latitude: loc.$1,
      longitude: loc.$2,
      method: PrayerScheduler.readMethod(),
    );
    for (var d = 0; d < kWorshipDays; d++) {
      final day = today.add(Duration(days: d));
      final now = IslamicOccasions.computedOn(day);
      final next = IslamicOccasions.computedOn(
        day.add(const Duration(days: 1)),
      );
      final reminders = <(DateTime, String, String)>[];
      // The eve: takbir and zakat al-fitr, from Maghrib.
      if (next?.occasion == Occasion.eidFitr && next!.day == 1) {
        reminders.add((
          timesOn(day).maghrib,
          'غدًا عيد الفطر إن ثبتت الرؤية 🌙',
          'ابدأ التكبير من الليلة، وأخرج زكاة الفطر قبل صلاة العيد.',
        ));
      }
      if (now != null && now.occasion.isEid && now.day == 1) {
        reminders.add((
          timesOn(day).sunrise.subtract(const Duration(minutes: 30)),
          'عيد ${now.occasion.label} مبارك 🎉',
          'صلاة العيد بعد الشروق بقليل. تقبّل الله منا ومنكم.',
        ));
      }
      if (next?.occasion == Occasion.arafah) {
        reminders.add((
          day.add(const Duration(hours: 21)),
          'غدًا يوم عرفة',
          '«صيام يوم عرفة أحتسب على الله أن يكفّر السنة التي قبله والسنة التي بعده»',
        ));
      }
      if (next?.occasion == Occasion.ashura) {
        reminders.add((
          day.add(const Duration(hours: 21)),
          next!.day == 9 ? 'غدًا تاسوعاء' : 'غدًا عاشوراء',
          'يُستحب صيام التاسع والعاشر من المحرّم.',
        ));
      }
      if (now?.occasion == Occasion.dhulHijjahTen && now!.day == 1) {
        reminders.add((
          day.add(const Duration(hours: 8)),
          'بدأت العشر من ذي الحجة',
          'أفضل أيام الدنيا: أكثر من التكبير والصيام والصدقة.',
        ));
      }
      if (now?.occasion == Occasion.hijriNewYear) {
        reminders.add((
          day.add(const Duration(hours: 9)),
          'عام هجري جديد',
          'كل عام وأنتم بخير، جدّد نيّتك لعام من الطاعة.',
        ));
      }
      if (now?.occasion == Occasion.mawlid) {
        reminders.add((
          day.add(const Duration(hours: 9)),
          'ذكرى المولد النبوي الشريف ﷺ',
          'أكثر اليوم من الصلاة على النبي ﷺ، واقرأ شيئًا من سيرته.',
        ));
      }
      if (next?.occasion == Occasion.israMiraj) {
        reminders.add((
          day.add(const Duration(hours: 20)),
          'الليلة ذكرى الإسراء والمعراج',
          'رحلة فُرضت فيها الصلاة، فحافظ على صلاتك في وقتها.',
        ));
      }
      if (next?.occasion == Occasion.midShaban) {
        reminders.add((
          day.add(const Duration(hours: 20)),
          'الليلة ليلة النصف من شعبان',
          'أكثر من الدعاء والاستغفار، وصالح من خاصمته.',
        ));
      }
      if (now?.occasion == Occasion.ramadan && now!.day == 27) {
        reminders.add((
          day.add(const Duration(hours: 20)),
          'زكاة الفطر',
          'اقترب العيد، أخرج زكاة الفطر عنك وعمّن تعول قبل صلاة العيد.',
        ));
      }
      for (var i = 0; i < reminders.length && i < 2; i++) {
        final (at, title, body) = reminders[i];
        await svc.scheduleReminder(
          id: kOccasionIdBase + d * 2 + i,
          title: title,
          body: body,
          when: at,
          kind: NotificationKind.occasion,
        );
      }
    }
  }

  /// Today's wird was read: no more reminders today.
  static Future<void> wirdDoneToday() async {
    final svc = NotificationService();
    await svc.cancelById(_wirdId(0, 0));
    await svc.cancelById(_wirdId(0, 1));
  }

  /// Tonight's tarawih was prayed.
  static Future<void> tarawihDoneTonight() =>
      NotificationService().cancelById(kTarawihIdBase);

  static String _morningBody(int dayOffset) {
    final k = KhatmaService.instance;
    if (dayOffset == 0) {
      final (a, b) = k.nextRange;
      return 'وردك اليوم من صفحة ${convertToArabic('$a')} إلى ${convertToArabic('$b')}. '
          '${KhatmaService.encouragementOfDay()}';
    }
    return KhatmaService.encouragementOfDay(
      DateTime.now().add(Duration(days: dayOffset)),
    );
  }

  static String tarawihBody(int night) {
    final juz = TarawihTracker.juzForNight(night);
    final lastTen = RamadanCalendar.isLastTen(night)
        ? ' من العشر الأواخر، تحرَّ فيها ليلة القدر.'
        : '.';
    return 'ليلة ${convertToArabic('$night')} من رمضان$lastTen '
        'ورد الليلة: الجزء ${convertToArabic('$juz')}.';
  }
}
