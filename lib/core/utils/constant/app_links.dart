/// Store / share links of the app. Fill [iosAppId] and [landingPage] once
/// they exist; until then shares fall back to the Play Store link.
class AppLinks {
  AppLinks._();

  static const String androidPackage = 'com.ramykhashan.quran_app';

  /// Numeric App Store id (the digits after `id` in the App Store URL).
  static const String iosAppId = '';

  /// Smart link page (see `share_landing/`): opens the app when installed
  /// (Android App Links / iOS Universal Links) or redirects to the right
  /// store. Example: 'https://rafiq-almuslim.web.app/app'.
  static const String landingPage = '';

  static const String playStore =
      'https://play.google.com/store/apps/details?id=$androidPackage';

  static String get appStore => 'https://apps.apple.com/app/id$iosAppId';

  /// The one link put in every share.
  static String get shareLink =>
      landingPage.isNotEmpty ? landingPage : playStore;
}
