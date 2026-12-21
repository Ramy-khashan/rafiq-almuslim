part of '../settings_cubit.dart';

/// Theme choice. The theme itself lives in the app-wide [AppControllerCubit]
/// (it rebuilds MaterialApp); this forwards the settings screen to it.
mixin SettingsThemeMixin on SafeCubit<SettingsState> {
  AppControllerCubit get appController => sl<AppControllerCubit>();

  ThemeMode get themeMode => appController.state.themeMode;

  Future<void> setTheme(ThemeMode mode) => appController.setTheme(mode);
}
