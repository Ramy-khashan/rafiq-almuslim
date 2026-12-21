import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../utils/constant/storage_key.dart';
import '../../utils/functions/shared_preferance_utils.dart';
import 'ramadan_calendar.dart';

/// Mushaf facts used by the wird and tarawih.
class Mushaf {
  Mushaf._();

  static const int pages = 604;

  /// First page of each juz in the Madinah mushaf (checked against the app's
  /// page data).
  static const List<int> juzStartPage = [
    1, 22, 42, 62, 82, 102, 121, 142, 162, 182, //
    201, 222, 242, 262, 282, 302, 322, 342, 362, 382,
    402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
  ];

  /// First ayah (surah, ayah) of each juz.
  static const List<(int, int)> juzStartAyah = [
    (1, 1), (2, 142), (2, 253), (3, 93), (4, 24), (4, 148), (5, 82), //
    (6, 111), (7, 88), (8, 41), (9, 93), (11, 6), (12, 53), (15, 1),
    (17, 1), (18, 75), (21, 1), (23, 1), (25, 21), (27, 56), (29, 46),
    (33, 31), (36, 28), (39, 32), (41, 47), (46, 1), (51, 31), (58, 1),
    (67, 1), (78, 1),
  ];

  /// Pages of juz [juz] (1..30).
  static (int, int) juzPages(int juz) {
    final j = juz.clamp(1, 30);
    final first = juzStartPage[j - 1];
    final last = j == 30 ? pages : juzStartPage[j] - 1;
    return (first, last);
  }

  /// Juz (1..30) that [page] belongs to.
  static int juzOfPage(int page) =>
      juzStartPage.lastIndexWhere((p) => p <= page) + 1;
}

/// The result of marking a wird as read.
class WirdResult {
  const WirdResult({
    required this.pages,
    required this.finishedKhatma,
    required this.khatmas,
    required this.streak,
  });

  final int pages;
  final bool finishedKhatma;
  final int khatmas;
  final int streak;
}

/// Daily Quran wird and khatma progress, stored as one JSON record.
///
/// The reader goes through the mushaf from [nextPage]; each confirmed wird
/// advances it, and passing page 604 completes a khatma and starts the next
/// one, as many times as the user reads. In Ramadan an optional goal
/// ([ramadanGoal] khatmas) sets the daily amount from what is left.
class KhatmaService {
  KhatmaService._();

  static final KhatmaService instance = KhatmaService._();

  /// Bumped on every change, so screens rebuild.
  final ValueNotifier<int> revision = ValueNotifier(0);

  /// Daily amounts offered, in pages (a hizb is 10, a juz 20).
  static const List<int> dailyChoices = [1, 2, 4, 5, 10, 20, 40];

  static const List<int> ramadanGoalChoices = [0, 1, 2, 3, 4];

  Map<String, dynamic> _s = {};

  Map<String, dynamic> get _state {
    if (_s.isEmpty) _load();
    return _s;
  }

  void _load() {
    try {
      final raw = PreferenceUtils.getString(StorageKey.khatma);
      _s = raw.isEmpty ? {} : Map<String, dynamic>.from(jsonDecode(raw));
    } catch (_) {
      _s = {};
    }
    _s.putIfAbsent('nextPage', () => 1);
    _s.putIfAbsent('khatmas', () => 0);
    _s.putIfAbsent('daily', () => 5);
  }

  Future<void> _save() async {
    await PreferenceUtils.setString(StorageKey.khatma, jsonEncode(_s));
    revision.value++;
  }

  /// Re-reads the record (e.g. after the background isolate changed it).
  void reload() {
    _s = {};
    _load();
    revision.value++;
  }

  int _int(String k, [int d = 0]) => (_state[k] as num?)?.toInt() ?? d;

  // ── Reading position ──────────────────────────────────────────────────────

  /// First page of the next wird (1..604).
  int get nextPage => _int('nextPage', 1).clamp(1, Mushaf.pages);

  /// Completed khatmas, all time.
  int get khatmas => _int('khatmas');

  /// Progress through the current khatma, 0..1.
  double get khatmaProgress => (nextPage - 1) / Mushaf.pages;

  int get totalPagesRead => _int('total');

  /// Pages per day chosen by the user.
  int get dailyPages => _int('daily', 5).clamp(1, Mushaf.pages);

  Future<void> setDailyPages(int pages) async {
    _state['daily'] = pages.clamp(1, Mushaf.pages);
    await _save();
  }

  /// Starts the current khatma from [page] (e.g. where the user already is).
  Future<void> setNextPage(int page) async {
    _state['nextPage'] = page.clamp(1, Mushaf.pages);
    await _save();
  }

  // ── Days ──────────────────────────────────────────────────────────────────

  static int dayKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  int get _lastDone => _int('lastDone');

  bool isDoneOn(DateTime day) => _lastDone == dayKey(day);

  bool get doneToday => isDoneOn(DateTime.now());

  /// Consecutive days with the wird read, counting today or yesterday.
  int get streak {
    final last = _lastDone;
    final now = DateTime.now();
    final today = dayKey(now);
    final yesterday = dayKey(now.subtract(const Duration(days: 1)));
    return last == today || last == yesterday ? _int('streak') : 0;
  }

  int get bestStreak => _int('best');

  // ── Ramadan goal ──────────────────────────────────────────────────────────

  /// Khatmas to finish this Ramadan (0 = no goal).
  int get ramadanGoal =>
      _int('rYear') == RamadanCalendar.year() ? _int('rGoal') : 0;

  /// Pages read this Ramadan.
  int get ramadanPages =>
      _int('rYear') == RamadanCalendar.year() ? _int('rPages') : 0;

  /// Khatmas finished this Ramadan.
  int get ramadanKhatmas =>
      _int('rYear') == RamadanCalendar.year() ? _int('rKhatmas') : 0;

  Future<void> setRamadanGoal(int khatmas) async {
    _startRamadanRecord();
    _state['rGoal'] = khatmas.clamp(0, 10);
    await _save();
  }

  void _startRamadanRecord() {
    final y = RamadanCalendar.year();
    if (_int('rYear') != y) {
      _state
        ..['rYear'] = y
        ..['rPages'] = 0
        ..['rKhatmas'] = 0
        ..['rGoal'] = 0;
    }
  }

  /// Pages a day needed from today to reach the Ramadan goal, or 0.
  int get ramadanDailyTarget {
    final goal = ramadanGoal;
    if (goal == 0 || !RamadanCalendar.isRamadan()) return 0;
    final left = goal * Mushaf.pages - ramadanPages;
    if (left <= 0) return 0;
    return (left / RamadanCalendar.daysLeft()).ceil();
  }

  /// Whether the reader is on pace for the Ramadan goal.
  bool get ramadanOnTrack {
    final goal = ramadanGoal;
    if (goal == 0) return true;
    final expected =
        goal *
        Mushaf.pages *
        (RamadanCalendar.day() - 1) /
        RamadanCalendar.days;
    return ramadanPages >= expected;
  }

  /// Pages in today's wird.
  int get effectiveDailyPages {
    final target = ramadanDailyTarget;
    return target > 0 ? target : dailyPages;
  }

  // ── Today's wird ──────────────────────────────────────────────────────────

  /// Pages of the next wird. After today's is done this is an optional extra
  /// one; it stops at page 604 so a khatma ends on its own.
  (int, int) get nextRange {
    final start = nextPage;
    final end = math.min(start + effectiveDailyPages - 1, Mushaf.pages);
    return (start, end);
  }

  /// The range read most recently (shown once today's wird is done).
  (int, int)? get lastRange {
    final r = _state['lastRange'];
    if (r is List && r.length == 2) {
      return ((r[0] as num).toInt(), (r[1] as num).toInt());
    }
    return null;
  }

  /// Marks pages [range] (default [nextRange]) as read.
  Future<WirdResult> complete([(int, int)? range]) async {
    final (start, end) = range ?? nextRange;
    final pages = end - start + 1;
    final now = DateTime.now();
    final today = dayKey(now);
    final yesterday = dayKey(now.subtract(const Duration(days: 1)));

    // The streak grows once a day.
    if (_lastDone != today) {
      final s = _lastDone == yesterday ? _int('streak') + 1 : 1;
      _state['streak'] = s;
      if (s > bestStreak) _state['best'] = s;
    }
    _state
      ..['lastDone'] = today
      ..['lastRange'] = [start, end]
      ..['total'] = totalPagesRead + pages;

    var finished = false;
    var next = end + 1;
    if (next > Mushaf.pages) {
      finished = true;
      next = 1;
      _state['khatmas'] = khatmas + 1;
    }
    _state['nextPage'] = next;

    if (RamadanCalendar.isRamadan()) {
      _startRamadanRecord();
      _state['rPages'] = _int('rPages') + pages;
      if (finished) _state['rKhatmas'] = _int('rKhatmas') + 1;
    }
    await _save();
    return WirdResult(
      pages: pages,
      finishedKhatma: finished,
      khatmas: khatmas,
      streak: streak,
    );
  }

  /// Starts a new khatma from the first page (the count is kept).
  Future<void> restartKhatma() => setNextPage(1);

  // ── Encouragement ─────────────────────────────────────────────────────────

  static const List<String> encouragements = [
    '«اقرؤوا القرآن؛ فإنه يأتي يوم القيامة شفيعًا لأصحابه» رواه مسلم',
    '«من قرأ حرفًا من كتاب الله فله به حسنة، والحسنة بعشر أمثالها» رواه الترمذي',
    '«خيركم من تعلّم القرآن وعلّمه» رواه البخاري',
    '«الماهر بالقرآن مع السفرة الكرام البررة» متفق عليه',
    '«أحبّ الأعمال إلى الله أدومها وإن قلّ» متفق عليه',
    '﴿إِنَّ هَٰذَا الْقُرْآنَ يَهْدِي لِلَّتِي هِيَ أَقْوَمُ﴾',
    '﴿وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا﴾',
  ];

  /// A message for today (changes daily).
  static String encouragementOfDay([DateTime? now]) {
    final d = now ?? DateTime.now();
    return encouragements[dayKey(d) % encouragements.length];
  }
}
