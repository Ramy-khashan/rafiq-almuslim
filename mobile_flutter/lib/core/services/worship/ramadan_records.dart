import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../utils/constant/storage_key.dart';
import '../../utils/functions/shared_preferance_utils.dart';
import 'khatma_service.dart';
import 'ramadan_calendar.dart';

/// Tarawih nights of this Ramadan: night (1..30) -> rak'at prayed (0 = not
/// prayed). Night n is prayed on the evening of Ramadan day n.
class TarawihTracker {
  TarawihTracker._();

  static final TarawihTracker instance = TarawihTracker._();

  final ValueNotifier<int> revision = ValueNotifier(0);

  static const List<int> rakaatChoices = [8, 11, 20, 23];

  Map<String, dynamic> _read(int year) {
    try {
      final raw = PreferenceUtils.getString(StorageKey.tarawih(year));
      return raw.isEmpty ? {} : Map<String, dynamic>.from(jsonDecode(raw));
    } catch (_) {
      return {};
    }
  }

  int rakaat(int night, [int? year]) =>
      (_read(year ?? RamadanCalendar.year())['$night'] as num?)?.toInt() ?? 0;

  bool prayed(int night) => rakaat(night) > 0;

  /// Sets night [night] to [rakaat] (0 clears it).
  Future<void> mark(int night, int rakaat) async {
    final year = RamadanCalendar.year();
    final m = _read(year);
    if (rakaat <= 0) {
      m.remove('$night');
    } else {
      m['$night'] = rakaat;
    }
    await PreferenceUtils.setString(StorageKey.tarawih(year), jsonEncode(m));
    revision.value++;
  }

  int get nightsPrayed =>
      _read(RamadanCalendar.year()).values.where((v) => (v as num) > 0).length;

  int get totalRakaat => _read(
    RamadanCalendar.year(),
  ).values.fold<int>(0, (a, v) => a + (v as num).toInt());

  /// The rak'at count used most recently (default 8).
  int get usualRakaat {
    final values = _read(RamadanCalendar.year()).values;
    return values.isEmpty ? 8 : (values.last as num).toInt();
  }

  /// Juz suggested for night [night]: one juz a night finishes the Quran in
  /// the tarawih of the month.
  static int juzForNight(int night) => night.clamp(1, 30);
}

/// One daily Ramadan challenge.
class RamadanChallenge {
  const RamadanChallenge(this.id, this.title, this.points, {this.auto});

  final String id;
  final String title;
  final int points;

  /// Filled from elsewhere in the app (the wird, the tarawih tracker).
  final bool Function(int day)? auto;
}

/// Daily Ramadan challenges with points: a checklist per day, the day's
/// score, the month's total and full days in a row.
class RamadanChallenges {
  RamadanChallenges._();

  static final RamadanChallenges instance = RamadanChallenges._();

  final ValueNotifier<int> revision = ValueNotifier(0);

  static final List<RamadanChallenge> all = [
    const RamadanChallenge('fast', 'صيام اليوم', 10),
    const RamadanChallenge('prayers', 'الصلوات الخمس في وقتها', 10),
    RamadanChallenge(
      'tarawih',
      'صلاة التراويح',
      10,
      auto: (day) => TarawihTracker.instance.prayed(day),
    ),
    RamadanChallenge(
      'wird',
      'ورد القرآن',
      10,
      auto: (day) =>
          day == RamadanCalendar.day() && KhatmaService.instance.doneToday,
    ),
    const RamadanChallenge('morning', 'أذكار الصباح', 5),
    const RamadanChallenge('evening', 'أذكار المساء', 5),
    const RamadanChallenge('duha', 'صلاة الضحى', 5),
    const RamadanChallenge('sadaqa', 'صدقة ولو بالقليل', 5),
    const RamadanChallenge('dua', 'الدعاء قبل الإفطار', 5),
  ];

  static int get maxDailyPoints => all.fold(0, (a, c) => a + c.points);

  Map<String, dynamic> _read() {
    try {
      final raw = PreferenceUtils.getString(
        StorageKey.ramadanChallenges(RamadanCalendar.year()),
      );
      return raw.isEmpty ? {} : Map<String, dynamic>.from(jsonDecode(raw));
    } catch (_) {
      return {};
    }
  }

  Set<String> _done(Map<String, dynamic> m, int day) =>
      ((m['$day'] as List?) ?? const []).map((e) => e.toString()).toSet();

  bool isDone(RamadanChallenge c, int day) =>
      (c.auto?.call(day) ?? false) || _done(_read(), day).contains(c.id);

  Future<void> toggle(RamadanChallenge c, int day) async {
    final m = _read();
    final done = _done(m, day);
    if (!done.remove(c.id)) done.add(c.id);
    m['$day'] = done.toList();
    await PreferenceUtils.setString(
      StorageKey.ramadanChallenges(RamadanCalendar.year()),
      jsonEncode(m),
    );
    revision.value++;
  }

  int pointsOn(int day) =>
      all.where((c) => isDone(c, day)).fold(0, (a, c) => a + c.points);

  /// Points from day 1 to [upTo] (today by default).
  int totalPoints([int? upTo]) {
    final last = upTo ?? RamadanCalendar.day();
    var sum = 0;
    for (var d = 1; d <= last; d++) {
      sum += pointsOn(d);
    }
    return sum;
  }

  /// Days in a row, ending today or yesterday, with every challenge done.
  int get fullDaysStreak {
    var d = RamadanCalendar.day();
    if (d == 0) return 0;
    if (pointsOn(d) < maxDailyPoints) d--;
    var n = 0;
    while (d >= 1 && pointsOn(d) == maxDailyPoints) {
      n++;
      d--;
    }
    return n;
  }
}
