import 'package:geolocator/geolocator.dart';

import '../../utils/constant/storage_key.dart';
import '../../utils/functions/shared_preferance_utils.dart';
import 'prayer_scheduler.dart';

/// A location failure carrying an Arabic message safe to show to the user.
class LocationFailure implements Exception {
  final String message;
  const LocationFailure(this.message);
  @override
  String toString() => message;
}

/// Gets and persists the device location used for prayer times.
class PrayerLocation {
  PrayerLocation._();

  /// Requests permission if needed, reads the position, saves it to prefs and
  /// returns (lat, lon). Throws [LocationFailure] with an Arabic message.
  static Future<(double, double)> acquireAndSave() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const LocationFailure('خدمات الموقع غير مفعّلة');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        throw const LocationFailure('لم يتم السماح بالوصول إلى الموقع');
      }
      if (permission == LocationPermission.deniedForever) {
        throw const LocationFailure(
          'إذن الموقع مرفوض نهائيًا. فعّله من إعدادات الجهاز.',
        );
      }
      Position? pos;
      try {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 20),
          ),
        );
      } catch (_) {
        pos = await Geolocator.getLastKnownPosition();
      }
      if (pos == null) {
        throw const LocationFailure('تعذّر تحديد موقعك، حاول مرة أخرى');
      }
      await PreferenceUtils.setString(
        StorageKey.latuitde,
        pos.latitude.toString(),
      );
      await PreferenceUtils.setString(
        StorageKey.longitude,
        pos.longitude.toString(),
      );
      PrayerScheduler.locationRevision.value++;
      return (pos.latitude, pos.longitude);
    } on LocationFailure {
      rethrow;
    } catch (_) {
      throw const LocationFailure('تعذّر تحديد موقعك، حاول مرة أخرى');
    }
  }
}
