class AppLinks {
  AppLinks._();

  static const String androidPackage = 'com.ramykhashan.rafiqalmuslim';

  /// Numeric App Store id (the digits after `id` in the App Store URL).
  static const String iosAppId = '';
  static const String landingPage = '';

  static const String playStore =
      'https://play.google.com/store/apps/details?id=$androidPackage';

  static String get appStore => 'https://apps.apple.com/app/id$iosAppId';

  static String get shareLink =>
      landingPage.isNotEmpty ? landingPage : playStore;
}
