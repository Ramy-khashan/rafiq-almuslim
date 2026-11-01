part of '../settings_cubit.dart';

/// Azan voice / volume and the reminder before each prayer. Every change is
/// saved and the alarms are rescheduled so it applies to the next prayer.
mixin AzanOptionsMixin
    on SafeCubit<SettingsState>, SettingsRunnerMixin, NotificationTogglesMixin {
  Future<void> setAzanVoice(String id) => run(() async {
    emit(state.copyWith(azanVoice: id));
    await PreferenceUtils.setString(StorageKey.azanVoice, id);
    await applyAll();
  });

  /// [id] '' = same voice as the other prayers.
  Future<void> setFajrVoice(String id) => run(() async {
    emit(state.copyWith(fajrVoice: id));
    await PreferenceUtils.setString(StorageKey.azanFajrVoice, id);
    await applyAll();
  });

  /// While the slider moves: UI only.
  void previewVolume(double v) => emit(state.copyWith(azanVolume: v));

  /// When the slider is released: saved and applied to the alarms.
  Future<void> setAzanVolume(double v) => run(() async {
    emit(state.copyWith(azanVolume: v));
    await PreferenceUtils.setDouble(StorageKey.azanVolume, v);
    await applyAll();
  });

  Future<void> setPreAlert(bool value) => run(() async {
    if (value) await _ensureNotificationPermission();
    emit(state.copyWith(preAlert: value));
    await PreferenceUtils.setBool(StorageKey.preAlertEnabled, value);
    await applyAll();
  });

  Future<void> setPreMinutes(int minutes) => run(() async {
    emit(state.copyWith(preMinutes: minutes));
    await PreferenceUtils.setInt(StorageKey.preAlertMinutes, minutes);
    await applyAll();
  });

  Future<void> setPreVoice(bool value) => run(() async {
    emit(state.copyWith(preVoice: value));
    await PreferenceUtils.setBool(StorageKey.preAlertVoice, value);
    await applyAll();
  });
}
