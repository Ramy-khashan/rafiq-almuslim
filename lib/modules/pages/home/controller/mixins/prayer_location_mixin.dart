part of '../home_cubit.dart';

/// Location used to compute prayer times: the one the user shared, or Cairo
/// ([PrayerScheduler.defaultLocation]) until they do.
///
/// Requires [getPrayTime] (recompute after a new fix) and [showMessage].
mixin PrayerLocationMixin on SafeCubit<HomeState> {
  double? latitude;
  double? longitude;

  bool get hasLocation => latitude != null && longitude != null;

  Future<void> getPrayTime();
  void showMessage(String text);

  /// Reads the saved location (no GPS), falling back to Cairo.
  void getSavedLocation() {
    final loc = PrayerScheduler.readLocation();
    latitude = loc.$1;
    longitude = loc.$2;
    emit(
      state.copyWith(usingDefaultLocation: PrayerScheduler.usesDefaultLocation),
    );
  }

  /// Re-reads the GPS position, saves it, recomputes and reschedules alerts.
  /// [quiet] skips the failure message (first launch, where the Cairo hint
  /// already explains what happened).
  Future<void> updateLocation({bool quiet = false}) async {
    try {
      final loc = await PrayerLocation.acquireAndSave();
      latitude = loc.$1;
      longitude = loc.$2;
      emit(state.copyWith(usingDefaultLocation: false));
      await getPrayTime();
      final repo = await PrayerTimesRepository.instance();
      // Network + reschedule in the background; times refresh via cacheRevision.
      unawaited(PrayerScheduler.refreshAndReschedule(repo));
    } on LocationFailure catch (e) {
      if (!quiet) showMessage(e.message);
    } catch (e) {
      debugPrint('updateLocation error: $e');
      if (!quiet) showMessage('تعذّر تحديث الموقع');
    }
  }

  /// Asks for the location once when none was shared; if refused the times
  /// stay on Cairo (with a hint on the home header).
  Future<void> getLocationAndPrayTime() async {
    getSavedLocation();
    if (PrayerScheduler.usesDefaultLocation) {
      await updateLocation(quiet: true);
      if (!PrayerScheduler.usesDefaultLocation) return;
    }
    await getPrayTime();
  }
}
