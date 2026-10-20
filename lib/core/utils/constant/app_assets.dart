import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class AppAssets {
  static const String imageBaseUrl = "assets/images/";

  static Uri? _artUriCache;

  /// Returns a local file [Uri] for the app logo, suitable for use as
  /// [MediaItem.artUri] in just_audio_background. Copies the bundled asset
  /// to the temp directory on first call and caches the result.
  static Future<Uri?> getArtUri() async {
    if (_artUriCache != null) return _artUriCache;
    try {
      final byteData = await rootBundle.load('assets/images/logo.png');
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/quran_art.png');
      await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
      _artUriCache = Uri.file(file.path);
      return _artUriCache;
    } catch (_) {
      return null;
    }
  }

  static const String logo = "${imageBaseUrl}quran.png";
  static const String notFoundImage = "${imageBaseUrl}not_found.png";
  static const String errorNetwork = "${imageBaseUrl}no_internet.png";
  static const String mosqueImage = "${imageBaseUrl}mosque.png";
  static const String fajrImage = "${imageBaseUrl}fajr.png";
  static const String dhuhrImage = "${imageBaseUrl}dhuhr.png";
  static const String asrImage = "${imageBaseUrl}asr.png";
  static const String maghribImage = "${imageBaseUrl}maghrib.png";
  static const String ishaImage = "${imageBaseUrl}isha.png";
}
