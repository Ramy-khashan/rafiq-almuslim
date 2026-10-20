import 'dart:io';

/// Central font-family registry for the entire app.
///
/// Use [AppFonts.quran] anywhere Quran scripture text is needed — it
/// automatically returns the correct typeface for the running platform.
class AppFonts {
  AppFonts._();

  /// Aldhabi – used for all Arabic UI labels, headings, and navigation.
  static const String arabic = 'Aldhabi';

  /// Platform-adaptive Quran recitation font.
  /// Returns `'iosQuran'` on iOS and `'quran'` on Android / other platforms.
  static String get quran => 'Kitab';

  /// Kitab – long-form Arabic body text (hadith details, tafseer).
  static const String kitab = 'Kitab';

  /// Head – decorative display / section-heading font.
  static const String head = 'head';
}
