part of 'app_controller_cubit.dart';

class AppControllerState extends Equatable {
  const AppControllerState({this.themeMode = ThemeMode.light});

  final ThemeMode themeMode;

  /// True only when dark is explicitly chosen.
  bool get isDark => themeMode == ThemeMode.dark;

  @override
  List<Object?> get props => [themeMode];

  AppControllerState copyWith({ThemeMode? themeMode}) =>
      AppControllerState(themeMode: themeMode ?? this.themeMode);
}
