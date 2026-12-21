import 'package:flutter_test/flutter_test.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:quran_app/core/models/quran_models.dart';
import 'package:quran_app/core/services/worship/islamic_occasions.dart';
import 'package:quran_app/core/services/worship/khatma_service.dart';
import 'package:quran_app/core/services/worship/ramadan_calendar.dart';
import 'package:quran_app/core/services/worship/ramadan_records.dart';
import 'package:quran_app/core/utils/functions/device_kind.dart';
import 'package:quran_app/core/utils/functions/shared_preferance_utils.dart';
import 'package:quran_app/modules/pages/ramadan/view/widgets/juz_listen_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final khatma = KhatmaService.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferenceUtils.init();
    await PreferenceUtils.clear();
    khatma.reload();
  });

  group('KhatmaService', () {
    test('the first wird starts at page 1 with the default amount', () {
      expect(khatma.nextPage, 1);
      expect(khatma.nextRange, (1, 5));
      expect(khatma.doneToday, isFalse);
      expect(khatma.streak, 0);
    });

    test('completing advances the position and starts the streak', () async {
      final r = await khatma.complete();
      expect(r.pages, 5);
      expect(r.finishedKhatma, isFalse);
      expect(khatma.nextPage, 6);
      expect(khatma.doneToday, isTrue);
      expect(khatma.streak, 1);
      expect(khatma.lastRange, (1, 5));
      // An extra wird the same day moves on but counts the day once.
      await khatma.complete();
      expect(khatma.nextPage, 11);
      expect(khatma.streak, 1);
      expect(khatma.totalPagesRead, 10);
    });

    test('reading past page 604 completes a khatma and starts again', () async {
      await khatma.setDailyPages(20);
      await khatma.setNextPage(590);
      expect(khatma.nextRange, (590, 604));
      final r = await khatma.complete();
      expect(r.finishedKhatma, isTrue);
      expect(khatma.khatmas, 1);
      expect(khatma.nextPage, 1);
      // And again: as many khatmas as the reader finishes.
      await khatma.setNextPage(600);
      await khatma.complete();
      expect(khatma.khatmas, 2);
    });
  });

  group('Mushaf', () {
    test('juz pages and lookup', () {
      expect(Mushaf.juzPages(1), (1, 21));
      expect(Mushaf.juzPages(30), (582, 604));
      expect(Mushaf.juzOfPage(22), 2);
      expect(Mushaf.juzOfPage(604), 30);
    });

    test('juz ayahs follow the surah lengths', () async {
      final surahs = await FullQuranModelLoader.loadAll();
      final j1 = juzAyahs(1, surahs);
      expect(j1.first, (1, 1));
      expect(j1.last, (2, 141));
      expect(j1.length, 148);
      final j30 = juzAyahs(30, surahs);
      expect(j30.first, (78, 1));
      expect(j30.last, (114, 6));
      expect(j30.length, 564);
    });
  });

  group('Ramadan', () {
    test('the developer preview turns Ramadan on for any day', () async {
      await RamadanCalendar.setPreview(enabled: true, day: 25);
      expect(RamadanCalendar.isRamadan(), isTrue);
      expect(RamadanCalendar.day(), 25);
      expect(RamadanCalendar.isLastTen(25), isTrue);
      expect(RamadanCalendar.isOddLastTen(25), isTrue);
      expect(RamadanCalendar.daysLeft(), 6);
      await RamadanCalendar.setPreview(enabled: false);
    });

    test('the Ramadan goal sets the daily wird from what is left', () async {
      await RamadanCalendar.setPreview(enabled: true, day: 25);
      await khatma.setRamadanGoal(1);
      // 604 pages over the 6 days left.
      expect(khatma.ramadanDailyTarget, 101);
      expect(khatma.effectiveDailyPages, 101);
      expect(khatma.ramadanOnTrack, isFalse);
      await khatma.complete();
      expect(khatma.ramadanPages, 101);
      await RamadanCalendar.setPreview(enabled: false);
      expect(khatma.ramadanDailyTarget, 0);
    });

    test(
      'challenges add points; tarawih and the wird fill themselves',
      () async {
        await RamadanCalendar.setPreview(enabled: true, day: 3);
        final ch = RamadanChallenges.instance;
        final fast = RamadanChallenges.all.firstWhere((c) => c.id == 'fast');
        final tarawih = RamadanChallenges.all.firstWhere(
          (c) => c.id == 'tarawih',
        );
        expect(ch.pointsOn(3), 0);
        await ch.toggle(fast, 3);
        expect(ch.isDone(fast, 3), isTrue);
        await TarawihTracker.instance.mark(3, 8);
        expect(ch.isDone(tarawih, 3), isTrue);
        await khatma.complete();
        expect(ch.pointsOn(3), 30);
        expect(TarawihTracker.instance.nightsPrayed, 1);
        expect(TarawihTracker.instance.totalRakaat, 8);
        await RamadanCalendar.setPreview(enabled: false);
      },
    );
  });

  group('IslamicOccasions', () {
    test('occasions follow the Hijri calendar', () {
      // 1 Shawwal 1448 / 10 Dhul-Hijjah 1448 by Umm al-Qura.
      DateTime g(int y, int m, int d) =>
          HijriCalendarProbe.toGregorian(y, m, d);
      expect(IslamicOccasions.on(g(1448, 10, 1))?.occasion, Occasion.eidFitr);
      expect(IslamicOccasions.on(g(1448, 10, 3))?.day, 3);
      expect(IslamicOccasions.on(g(1448, 10, 4)), isNull);
      expect(IslamicOccasions.on(g(1448, 12, 9))?.occasion, Occasion.arafah);
      expect(
        IslamicOccasions.on(g(1448, 12, 5))?.occasion,
        Occasion.dhulHijjahTen,
      );
      final adha = IslamicOccasions.on(g(1448, 12, 10))!;
      expect((adha.occasion, adha.day), (Occasion.eidAdha, 1));
      expect(IslamicOccasions.on(g(1448, 12, 13))?.day, 4);
      expect(
        IslamicOccasions.on(g(1449, 1, 1))?.occasion,
        Occasion.hijriNewYear,
      );
      expect(IslamicOccasions.on(g(1449, 1, 10))?.occasion, Occasion.ashura);
      expect(IslamicOccasions.on(g(1448, 9, 15))?.occasion, Occasion.ramadan);
      // Mawlid, Isra and mid-Sha'ban: emulator only for now.
      DeviceKind.isEmulator = false;
      expect(IslamicOccasions.on(g(1449, 3, 12)), isNull);
      expect(Occasion.enabled, isNot(contains(Occasion.mawlid)));
      DeviceKind.isEmulator = true;
      addTearDown(() => DeviceKind.isEmulator = false);
      expect(IslamicOccasions.on(g(1449, 3, 12))?.occasion, Occasion.mawlid);
      expect(IslamicOccasions.on(g(1449, 3, 13)), isNull);
      expect(
        IslamicOccasions.on(g(1449, 7, 27))?.occasion,
        Occasion.israMiraj,
      );
      expect(IslamicOccasions.on(g(1449, 7, 26)), isNull);
      expect(
        IslamicOccasions.on(g(1449, 8, 15))?.occasion,
        Occasion.midShaban,
      );
      expect(IslamicOccasions.on(g(1449, 8, 14)), isNull);
    });

    test('upcoming lists each occasion once, soonest first', () {
      final list = IslamicOccasions.upcoming();
      expect(list.map((e) => e.$1).toSet().length, list.length);
      for (var i = 1; i < list.length; i++) {
        expect(list[i].$2.isAfter(list[i - 1].$2), isTrue);
      }
      expect(list.any((e) => e.$1 == Occasion.eidFitr), isTrue);
      expect(list.any((e) => e.$1 == Occasion.eidAdha), isTrue);
    });

    test('the developer preview shows an occasion today', () async {
      await RamadanCalendar.setPreviewOccasion('eidAdha');
      expect(IslamicOccasions.on()?.occasion, Occasion.eidAdha);
      expect(RamadanCalendar.isRamadan(), isFalse);
      await RamadanCalendar.setPreviewOccasion('');
      expect(IslamicOccasions.verse(Occasion.eidFitr), isNotNull);
      expect(
        IslamicOccasions.sections(Occasion.eidFitr).map((s) => s.title),
        contains('زكاة الفطر'),
      );
      expect(
        IslamicOccasions.sections(Occasion.eidAdha).map((s) => s.title),
        contains('الأضحية'),
      );
    });
  });
}

/// Gregorian date of a Hijri date (Umm al-Qura), for the tests.
class HijriCalendarProbe {
  static DateTime toGregorian(int y, int m, int d) =>
      HijriCalendar().hijriToGregorian(y, m, d);
}
