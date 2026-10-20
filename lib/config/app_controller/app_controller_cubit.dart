import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/constant/storage_key.dart';
import '../../core/utils/functions/safe_cubit.dart';
import '../../core/utils/functions/shared_preferance_utils.dart';

part 'app_controller_state.dart';

/// App-wide settings that rebuild [MaterialApp] (currently the theme mode).
class AppControllerCubit extends SafeCubit<AppControllerState> {
  /// The saved theme is read synchronously (prefs are initialised before
  /// `runApp`), so the first frame already uses the right theme.
  AppControllerCubit() : super(AppControllerState(themeMode: readSavedTheme()));

  static AppControllerCubit get(BuildContext context) =>
      BlocProvider.of<AppControllerCubit>(context);

  static const String _light = 'light';
  static const String _dark = 'dark';
  static const String _system = 'system';

  /// Synchronous read of the saved theme stored under [StorageKey.theme]
  /// as 'light' | 'dark' | 'system' (default light).
  static ThemeMode readSavedTheme() =>
      switch (PreferenceUtils.getString(StorageKey.theme)) {
        _dark => ThemeMode.dark,
        _system => ThemeMode.system,
        _ => ThemeMode.light,
      };

  Future<void> setTheme(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await PreferenceUtils.setString(StorageKey.theme, switch (mode) {
      ThemeMode.dark => _dark,
      ThemeMode.system => _system,
      ThemeMode.light => _light,
    });
  }

  Future<void> toggleTheme() =>
      setTheme(state.isDark ? ThemeMode.light : ThemeMode.dark);
}
