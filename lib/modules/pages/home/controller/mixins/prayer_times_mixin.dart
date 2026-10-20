part of '../home_cubit.dart';

/// Today's prayer times: computed from the cache / API / astronomy, refreshed
/// at midnight and whenever the background service updates the cache.
mixin PrayerTimesMixin
    on SafeCubit<HomeState>, PrayerLocationMixin, NextPrayerMixin {
  static const List<String> _images = [
    AppAssets.fajrImage,
    AppAssets.dhuhrImage,
    AppAssets.asrImage,
    AppAssets.maghribImage,
    AppAssets.ishaImage,
  ];

  // Built once; constructing a DateFormat parses its pattern.
  static final DateFormat _timeFormat = DateFormat.jm('ar');

  DayPrayerTimes? _today;
  Timer? _midnight;

  @override
  DayPrayerTimes? get today => _today;

  /// Starts listening to background cache updates and to locations saved
  /// elsewhere (e.g. from Settings). Call once.
  void listenToPrayerCache() {
    PrayerScheduler.cacheRevision.addListener(_onCacheUpdated);
    PrayerScheduler.locationRevision.addListener(_onLocationSaved);
  }

  void disposePrayerTimes() {
    _midnight?.cancel();
    PrayerScheduler.cacheRevision.removeListener(_onCacheUpdated);
    PrayerScheduler.locationRevision.removeListener(_onLocationSaved);
  }

  void _onLocationSaved() {
    if (isClosed) return;
    getSavedLocation();
    getPrayTime();
  }

  /// Recomputes the times a few seconds after every midnight.
  void startMidnightWatch() {
    _midnight?.cancel();
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1, 0, 0, 2);
    _midnight = Timer(next.difference(now), () async {
      if (isClosed) return;
      await getPrayTime();
      startMidnightWatch();
    });
  }

  void _onCacheUpdated() {
    if (!isClosed && hasLocation) getPrayTime();
  }

  @override
  Future<void> getPrayTime() async {
    final lat = latitude, lon = longitude;
    if (lat == null || lon == null) return;
    emit(state.copyWith(isLoading: true));
    var times = state.prayTimes;
    try {
      final repo = await PrayerTimesRepository.instance();
      final day = repo.timesFor(
        DateTime.now(),
        latitude: lat,
        longitude: lon,
        method: PrayerScheduler.readMethod(),
      );
      _today = day;
      final five = day.five;
      times = List.unmodifiable([
        for (var i = 0; i < 5; i++)
          PrayTimeModel(
            time: _timeFormat.format(five[i]),
            img: _images[i],
            prayTitle: kPrayerTitles[i],
          ),
      ]);
      computeNext();
    } catch (e) {
      debugPrint('getPrayTime error: $e');
      showMessage('تعذّر حساب مواقيت الصلاة');
    }
    emit(
      state.copyWith(
        isLoading: false,
        hasTimes: _today != null,
        prayTimes: times,
      ),
    );
  }
}
