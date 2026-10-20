part of '../settings_cubit.dart';

/// Runs one settings change at a time: sets [SettingsState.busy], maps
/// failures to an Arabic notice and reloads the persisted values on error.
///
/// Requires [load] and [onChangeApplied].
mixin SettingsRunnerMixin on SafeCubit<SettingsState> {
  /// Re-reads all settings from storage.
  void load();

  /// Called after every successful change.
  void onChangeApplied();

  Future<void> run(Future<void> Function() body) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true));
    try {
      await body();
      emit(state.copyWith(busy: false));
      onChangeApplied();
    } on SettingsException catch (e) {
      _fail(e.message);
    } catch (e) {
      debugPrint('SettingsCubit error: $e');
      _fail('حدث خطأ غير متوقع، حاول مرة أخرى');
    }
  }

  void _fail(String message) {
    emit(state.copyWith(busy: false));
    load();
    emit(state.copyWith(notice: SettingsNotice.error(message)));
  }

  /// Reschedules every alert from cache; with [refresh] also refetches the
  /// times from the API and reschedules again when they changed.
  Future<void> applyAll({bool refresh = false}) async {
    final repo = await PrayerTimesRepository.instance();
    await PrayerScheduler.rescheduleAll(repo);
    if (refresh && await PrayerScheduler.refresh(repo)) {
      await PrayerScheduler.rescheduleAll(repo);
    }
  }
}
