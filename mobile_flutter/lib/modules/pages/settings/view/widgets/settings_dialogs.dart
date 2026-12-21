import '../../../../../core/services/prayer/prayer_method.dart';
import '../../../../../core/services/prayer/prayer_scheduler.dart';

String prayerMethodLabel() {
  final loc = PrayerScheduler.readLocation();
  final m = PrayerMethod.forLocation(loc.$1, loc.$2);
  return '${PrayerMethod.autoName} (${m.arabicName})';
}
