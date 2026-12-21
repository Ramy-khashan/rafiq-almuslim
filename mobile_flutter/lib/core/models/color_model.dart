import 'package:flutter/material.dart';

import '../utils/constant/app_colors.dart';

/// Theme-aware palette attached to [ThemeData.extensions] by
/// `config/theme/light_mode.dart` and `dark_mode.dart`.
///
/// Read it with `context.palette` (or `AppPalette.of(context)`); it resolves
/// to the right light/dark values without `isDark` branching at call sites.
/// The static [AppColors] constants stay the single source of the raw values.
class AppPalette extends ThemeExtension<AppPalette> {
  final Color primary;
  final Color primaryDark;
  final Color primaryLight;
  final Color secondary;
  final Color scaffold;
  final Color surface;
  final Color card;
  final Color text;
  final Color textSub;
  final Color primaryBg;
  final Color divider;
  final Color error;
  final Color success;
  final LinearGradient header;
  final LinearGradient verse;

  const AppPalette({
    required this.primary,
    required this.primaryDark,
    required this.primaryLight,
    required this.secondary,
    required this.scaffold,
    required this.surface,
    required this.card,
    required this.text,
    required this.textSub,
    required this.primaryBg,
    required this.divider,
    required this.error,
    required this.success,
    required this.header,
    required this.verse,
  });

  static const AppPalette light = AppPalette(
    primary: AppColors.primary,
    primaryDark: AppColors.primaryDark,
    primaryLight: AppColors.primaryLight,
    secondary: AppColors.secondary,
    scaffold: AppColors.backgroundLight,
    surface: AppColors.surfaceLight,
    card: AppColors.cardLight,
    text: AppColors.textPrimary,
    textSub: AppColors.textSecondary,
    primaryBg: AppColors.primarySurface,
    divider: AppColors.divider,
    error: AppColors.error,
    success: AppColors.success,
    header: AppColors.headerGradient,
    verse: AppColors.verseGradientLight,
  );

  static const AppPalette dark = AppPalette(
    // The lighter teal: #045C5D is too dark to read on the dark cards.
    primary: AppColors.primaryLight,
    primaryDark: AppColors.primaryDark,
    primaryLight: AppColors.primaryLight,
    secondary: AppColors.secondary,
    scaffold: AppColors.backgroundDark,
    surface: AppColors.surfaceDark,
    card: AppColors.cardDark,
    text: AppColors.textPrimaryDark,
    textSub: AppColors.textSecondaryDark,
    primaryBg: AppColors.primarySurfaceDark,
    divider: AppColors.dividerDark,
    error: AppColors.error,
    success: AppColors.success,
    header: AppColors.headerGradientDark,
    verse: AppColors.verseGradientDark,
  );

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  @override
  AppPalette copyWith({
    Color? primary,
    Color? primaryDark,
    Color? primaryLight,
    Color? secondary,
    Color? scaffold,
    Color? surface,
    Color? card,
    Color? text,
    Color? textSub,
    Color? primaryBg,
    Color? divider,
    Color? error,
    Color? success,
    LinearGradient? header,
    LinearGradient? verse,
  }) => AppPalette(
    primary: primary ?? this.primary,
    primaryDark: primaryDark ?? this.primaryDark,
    primaryLight: primaryLight ?? this.primaryLight,
    secondary: secondary ?? this.secondary,
    scaffold: scaffold ?? this.scaffold,
    surface: surface ?? this.surface,
    card: card ?? this.card,
    text: text ?? this.text,
    textSub: textSub ?? this.textSub,
    primaryBg: primaryBg ?? this.primaryBg,
    divider: divider ?? this.divider,
    error: error ?? this.error,
    success: success ?? this.success,
    header: header ?? this.header,
    verse: verse ?? this.verse,
  );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    LinearGradient g(LinearGradient a, LinearGradient b) =>
        LinearGradient.lerp(a, b, t)!;
    return AppPalette(
      primary: l(primary, other.primary),
      primaryDark: l(primaryDark, other.primaryDark),
      primaryLight: l(primaryLight, other.primaryLight),
      secondary: l(secondary, other.secondary),
      scaffold: l(scaffold, other.scaffold),
      surface: l(surface, other.surface),
      card: l(card, other.card),
      text: l(text, other.text),
      textSub: l(textSub, other.textSub),
      primaryBg: l(primaryBg, other.primaryBg),
      divider: l(divider, other.divider),
      error: l(error, other.error),
      success: l(success, other.success),
      header: g(header, other.header),
      verse: g(verse, other.verse),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => AppPalette.of(this);

  /// True when the active theme is dark.
  bool get isDarkTheme => Theme.of(this).brightness == Brightness.dark;
}
