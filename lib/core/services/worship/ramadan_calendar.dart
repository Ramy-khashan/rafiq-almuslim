import 'package:flutter/foundation.dart';
import 'package:hijri/hijri_calendar.dart';

import '../../utils/constant/storage_key.dart';
import '../../utils/functions/shared_preferance_utils.dart';

/// Today's Hijri date and whether it is Ramadan.
///
/// The computed (Umm al-Qura) date can differ from the announced one by a
/// day, so the user can shift it ([hijriAdjust], -2..+2). A developer
/// preview ([previewEnabled] / [previewDay]) shows Ramadan on any day.
class RamadanCalendar {
  RamadanCalendar._();

  static const int ramadanMonth = 9;
  static const int days = 30;

  /// Bumped when the adjustment or the preview changes, so screens rebuild.
  static final ValueNotifier<int> revision = ValueNotifier(0);

  static int get hijriAdjust =>
      PreferenceUtils.getInt(StorageKey.hijriAdjust).clamp(-2, 2);

  static Future<void> setHijriAdjust(int days) async {
    await PreferenceUtils.setInt(StorageKey.hijriAdjust, days.clamp(-2, 2));
    revision.value++;
  }

  /// Hijri date of [now] (today by default) after the user's adjustment.
  static HijriCalendar hijri([DateTime? now]) => HijriCalendar.fromDate(
    (now ?? DateTime.now()).add(Duration(days: hijriAdjust)),
  );

  // ── Developer preview ─────────────────────────────────────────────────────

  /// Occasion shown instead of today's (an [Occasion] name, see
  /// `islamic_occasions.dart`), or empty for the real date.
  static String get previewOccasion =>
      PreferenceUtils.getString(StorageKey.devOccasion);

  static bool get previewEnabled => previewOccasion == 'ramadan';

  static int get previewDay =>
      PreferenceUtils.getInt(StorageKey.devRamadanDay, 1).clamp(1, days);

  /// [enabled] previews Ramadan (or turns any preview off).
  static Future<void> setPreview({bool? enabled, int? day}) async {
    if (enabled != null) await setPreviewOccasion(enabled ? 'ramadan' : '');
    if (day != null) {
      await PreferenceUtils.setInt(
        StorageKey.devRamadanDay,
        day.clamp(1, days),
      );
    }
    revision.value++;
  }

  static Future<void> setPreviewOccasion(String name) async {
    await PreferenceUtils.setString(StorageKey.devOccasion, name);
    revision.value++;
  }

  // ── Ramadan ───────────────────────────────────────────────────────────────

  static bool isRamadan([DateTime? now]) {
    final preview = previewOccasion;
    if (preview.isNotEmpty) return preview == 'ramadan';
    return hijri(now).hMonth == ramadanMonth;
  }

  /// Day of Ramadan (1..30), or 0 outside Ramadan.
  static int day([DateTime? now]) {
    if (previewEnabled) return previewDay;
    if (previewOccasion.isNotEmpty) return 0;
    final h = hijri(now);
    return h.hMonth == ramadanMonth ? h.hDay : 0;
  }

  /// Hijri year of this (or the coming) Ramadan; keys per-Ramadan records.
  static int year([DateTime? now]) => hijri(now).hYear;

  /// Days left including today (30 - day + 1), at least 1.
  static int daysLeft([DateTime? now]) => (days - day(now) + 1).clamp(1, days);

  /// The last ten nights (21..30).
  static bool isLastTen(int day) => day >= 21;

  /// Odd nights of the last ten, when Laylat al-Qadr is sought.
  static bool isOddLastTen(int day) => day >= 21 && day.isOdd;
}
