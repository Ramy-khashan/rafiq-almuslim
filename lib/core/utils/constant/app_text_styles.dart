import 'package:flutter/material.dart';

import '../functions/responsive.dart';
import 'app_fonts.dart';

class AppTextStyles {
  AppTextStyles._();

  /// Responsive font size for [base] (design px on the 390x844 frame).
  ///
  /// Scales with the ScreenUtil design frame (see `responsive.dart`); the
  /// user's accessibility text size is applied on top by [Text] itself.
  /// [context] is kept for call-site compatibility.
  static double fs(BuildContext context, double base) => base.fontSize;

  static TextStyle displayLarge(
    BuildContext context, {
    Color? color,
    double letterSpacing = 1.5,
  }) => TextStyle(
    fontSize: fs(context, 40),
    fontWeight: FontWeight.w700,
    fontFamily: AppFonts.head,
    letterSpacing: letterSpacing,
    color: color,
  );

  static TextStyle headlineLarge(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 28),
        fontWeight: FontWeight.w700,
        fontFamily: AppFonts.head,
        color: color,
      );

  static TextStyle headlineMedium(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 24),
        fontWeight: FontWeight.w700,
        fontFamily: AppFonts.head,
        color: color,
      );

  static TextStyle titleLarge(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 20),
        fontWeight: FontWeight.w700,
        fontFamily: AppFonts.arabic,
        color: color,
      );

  static TextStyle titleMedium(
    BuildContext context, {
    Color? color,
    FontWeight fontWeight = FontWeight.w600,
  }) => TextStyle(
    fontSize: fs(context, 17),
    fontWeight: fontWeight,
    fontFamily: AppFonts.kitab,
    color: color,
  );

  static TextStyle titleSmall(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 15),
        fontWeight: FontWeight.w600,
        fontFamily: AppFonts.head,
        color: color,
      );

  static TextStyle bodyLarge(
    BuildContext context, {
    Color? color,
    String? fontFamily,
    FontWeight fontWeight = FontWeight.w500,
  }) => TextStyle(
    fontSize: fs(context, 16),
    fontWeight: fontWeight,
    fontFamily: fontFamily ?? AppFonts.kitab,
    color: color,
  );

  static TextStyle bodyMedium(
    BuildContext context, {
    Color? color,
    String? fontFamily,
  }) => TextStyle(
    fontSize: fs(context, 14),
    fontWeight: FontWeight.w400,
    fontFamily: fontFamily ?? AppFonts.arabic,
    color: color,
  );

  static TextStyle bodySmall(BuildContext context, {Color? color}) => TextStyle(
    fontSize: fs(context, 12),
    fontWeight: FontWeight.w400,
    fontFamily: AppFonts.kitab,
    color: color,
  );

  static TextStyle quranTitle(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 20),
        fontWeight: FontWeight.w600,
        fontFamily: AppFonts.quran,
        color: color,
      );

  static TextStyle quranText(
    BuildContext context, {
    Color? color,
    double base = 22,
    double height = 2.2,
  }) => TextStyle(
    fontSize: fs(context, base),
    fontFamily: AppFonts.quran,
    color: color,
    height: height,
  );

  static TextStyle arabicVerse(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 18),
        fontFamily: AppFonts.quran,
        letterSpacing: 1.5,
        color: color,
      );

  static TextStyle azkarTitle(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 22),
        fontWeight: FontWeight.w600,
        fontFamily: AppFonts.quran,
        color: color,
      );

  static TextStyle clockDisplay(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 48),
        fontWeight: FontWeight.w900,
        fontFamily: AppFonts.arabic,
        height: 1.1,
        color: color,
      );

  static TextStyle navLabel(
    BuildContext context, {
    bool selected = false,
    Color? color,
  }) => TextStyle(
    fontSize: fs(context, 11),
    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
    fontFamily: AppFonts.kitab,
    color: color,
  );

  static TextStyle button(BuildContext context, {Color? color}) => TextStyle(
    fontSize: fs(context, 20),
    fontWeight: FontWeight.w700,
    fontFamily: AppFonts.arabic,
    color: color,
  );

  static TextStyle settingsGroup(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 15),
        fontWeight: FontWeight.w700,
        fontFamily: AppFonts.head,
        letterSpacing: 0.5,
        color: color,
      );

  static TextStyle settingsTile(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 16),
        fontWeight: FontWeight.w600,
        fontFamily: AppFonts.arabic,
        color: color,
      );

  static TextStyle settingsSubtitle(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 13),
        fontWeight: FontWeight.w400,
        fontFamily: AppFonts.kitab,
        color: color,
      );

  static TextStyle prayerName(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 13),
        fontWeight: FontWeight.w600,
        fontFamily: AppFonts.arabic,
        color: color,
      );

  static TextStyle prayerTime(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 18),
        fontWeight: FontWeight.w800,
        color: color,
      );

  static TextStyle tasbihButton(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 22),
        fontWeight: FontWeight.w700,
        fontFamily: AppFonts.quran,
        color: color,
      );

  static TextStyle milestone(BuildContext context, {Color? color}) => TextStyle(
    fontSize: fs(context, 18),
    fontFamily: AppFonts.quran,
    fontStyle: FontStyle.italic,
    color: color,
  );

  static TextStyle countLabel(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 13),
        fontFamily: AppFonts.arabic,
        color: color,
      );

  static TextStyle dateCaption(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 16),
        color: color,
        fontFamily: AppFonts.kitab,
      );

  static TextStyle reciterName(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 18),
        fontWeight: FontWeight.w600,
        color: color,
        fontFamily: AppFonts.quran,
      );

  static TextStyle moshafItem(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 16),
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle playerTitle(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: fs(context, 22),
        fontWeight: FontWeight.w700,
        fontFamily: AppFonts.quran,
        color: color,
      );

  static TextStyle playerCounter(BuildContext context, {Color? color}) =>
      TextStyle(fontSize: fs(context, 16), color: color);
}
