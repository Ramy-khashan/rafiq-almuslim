part of '../settings_cubit.dart';

/// Battery prompt (Android, whenever an alert is switched on while the app
/// is not "Unrestricted") and alarm health refresh after every change.
mixin AlarmHealthMixin on SafeCubit<SettingsState>, SettingsRunnerMixin {
  @override
  void onChangeApplied() {
    unawaited(AlarmHealthService.instance.refresh(force: true));
  }

  /// Emits the battery prompt when an alert was enabled and Android may
  /// still stop the app in the background.
  Future<void> maybePromptBattery() async {
    if (!Platform.isAndroid) return;
    if (!await AlarmHealthService.instance.batteryLimited()) return;
    emit(state.copyWith(notice: SettingsNotice.batteryPrompt()));
  }
}
