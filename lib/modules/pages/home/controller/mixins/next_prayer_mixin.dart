part of '../home_cubit.dart';

/// The upcoming prayer and when it starts.
class NextPrayerInfo {
  final PrayerKind kind;
  final String name;
  final DateTime time;
  const NextPrayerInfo(this.kind, this.name, this.time);
}

/// Arabic names indexed by [PrayerKind].
const List<String> kPrayerTitles = [
  'الفجر',
  'الظهر',
  'العصر',
  'المغرب',
  'العشاء',
];

/// Tracks the next prayer for the countdown.
///
/// [nextPrayer] is a [ValueNotifier] so only the countdown widget rebuilds;
/// the cubit state is not touched every second. Requires [today].
mixin NextPrayerMixin on SafeCubit<HomeState>, PrayerLocationMixin {
  /// Next prayer; the countdown widget listens to this.
  final ValueNotifier<NextPrayerInfo?> nextPrayer = ValueNotifier(null);

  /// Today's times, null until a location is known.
  DayPrayerTimes? get today;

  void computeNext() {
    final lat = latitude, lon = longitude;
    final t = today;
    if (t == null || lat == null || lon == null) {
      nextPrayer.value = null;
      return;
    }
    final now = DateTime.now();
    for (final k in PrayerKind.values) {
      if (t.timeFor(k).isAfter(now)) {
        nextPrayer.value = NextPrayerInfo(
          k,
          kPrayerTitles[k.index],
          t.timeFor(k),
        );
        return;
      }
    }
    // After Isha: tomorrow's Fajr, from the same cache.
    final repo = PrayerTimesRepository.instanceOrNull;
    if (repo == null) return;
    final tomorrow = repo.timesFor(
      DateTime(now.year, now.month, now.day + 1),
      latitude: lat,
      longitude: lon,
      method: PrayerScheduler.readMethod(),
    );
    nextPrayer.value = NextPrayerInfo(
      PrayerKind.fajr,
      kPrayerTitles[0],
      tomorrow.fajr,
    );
  }

  /// Called by the countdown each second: moves to the following prayer when
  /// the current one starts, and reloads everything after midnight.
  void tick() {
    final now = DateTime.now();
    final t = today;
    if (t == null) return;
    if (t.date.day != now.day || t.date.month != now.month) {
      getPrayTime();
      return;
    }
    final n = nextPrayer.value;
    if (n == null || !n.time.isAfter(now)) computeNext();
  }
}
