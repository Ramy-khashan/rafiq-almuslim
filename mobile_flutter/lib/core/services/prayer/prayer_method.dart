import 'package:adhan_dart/adhan_dart.dart';

/// A prayer-time calculation method offered in Settings.
///
/// [id] is the Aladhan API `method` id; [params] is the matching `adhan_dart`
/// configuration used for the offline last-resort computation.
class PrayerMethod {
  final int id;
  final String arabicName;
  final CalculationParameters Function() params;

  const PrayerMethod(this.id, this.arabicName, this.params);

  /// Pseudo id: pick the method from the coordinates (see [forLocation]).
  /// Never sent to the API nor cached; [resolve] turns it into a real id.
  static const int autoId = -1;
  static const String autoName = 'تلقائي حسب الموقع';

  static final List<PrayerMethod> all = [
    PrayerMethod(
      5,
      'الهيئة المصرية العامة للمساحة',
      CalculationMethodParameters.egyptian,
    ),
    PrayerMethod(
      4,
      'أم القرى (مكة المكرمة)',
      CalculationMethodParameters.ummAlQura,
    ),
    PrayerMethod(
      3,
      'رابطة العالم الإسلامي',
      CalculationMethodParameters.muslimWorldLeague,
    ),
    PrayerMethod(
      1,
      'جامعة العلوم الإسلامية بكراتشي',
      CalculationMethodParameters.karachi,
    ),
    PrayerMethod(
      2,
      'الجمعية الإسلامية لأمريكا الشمالية',
      CalculationMethodParameters.northAmerica,
    ),
    PrayerMethod(16, 'دبي', CalculationMethodParameters.dubai),
    PrayerMethod(9, 'الكويت', CalculationMethodParameters.kuwait),
    PrayerMethod(10, 'قطر', CalculationMethodParameters.qatar),
    PrayerMethod(8, 'منطقة الخليج', CalculationMethodParameters.gulfRegion),
    PrayerMethod(23, 'الأردن', CalculationMethodParameters.jordan),
    PrayerMethod(
      13,
      'رئاسة الشؤون الدينية التركية',
      CalculationMethodParameters.turkiye,
    ),
    PrayerMethod(7, 'جامعة طهران', CalculationMethodParameters.tehran),
    PrayerMethod(21, 'المغرب', CalculationMethodParameters.morocco),
    PrayerMethod(19, 'الجزائر', CalculationMethodParameters.algerian),
    PrayerMethod(18, 'تونس', CalculationMethodParameters.tunisia),
    PrayerMethod(
      11,
      'سنغافورة وماليزيا',
      CalculationMethodParameters.singapore,
    ),
    PrayerMethod(20, 'إندونيسيا', CalculationMethodParameters.indonesian),
    PrayerMethod(12, 'فرنسا', CalculationMethodParameters.france),
    PrayerMethod(22, 'البرتغال', CalculationMethodParameters.portugal),
    PrayerMethod(14, 'روسيا', CalculationMethodParameters.russia),
  ];

  static PrayerMethod byId(int id) =>
      all.firstWhere((m) => m.id == id, orElse: () => all.first);

  /// [id] as a concrete method; [autoId] is resolved from the coordinates.
  static PrayerMethod resolve(int id, double lat, double lon) =>
      id == autoId ? forLocation(lat, lon) : byId(id);

  /// The authority used where ([lat], [lon]) is, from rough country boxes
  /// (first match wins, so smaller / overlapping countries come first).
  /// Anywhere not listed uses the Muslim World League.
  static PrayerMethod forLocation(double lat, double lon) {
    for (final r in _regions) {
      if (lat >= r.$1 && lat <= r.$2 && lon >= r.$3 && lon <= r.$4) {
        return byId(r.$5);
      }
    }
    return byId(3);
  }

  /// (minLat, maxLat, minLon, maxLon, method id).
  static const List<(double, double, double, double, int)> _regions = [
    (24.4, 26.2, 50.7, 51.7, 10), // Qatar
    (28.5, 30.1, 46.5, 48.5, 9), // Kuwait
    (25.5, 26.4, 50.3, 50.8, 8), // Bahrain
    (22.6, 26.1, 51.5, 56.4, 16), // UAE
    (16.6, 26.4, 52.0, 60.0, 8), // Oman
    (29.4, 33.3, 34.2, 35.5, 5), // Palestine
    (29.2, 33.4, 35.5, 39.3, 23), // Jordan
    (22.0, 31.7, 24.7, 35.0, 5), // Egypt
    (16.3, 32.2, 34.5, 55.7, 4), // Saudi Arabia
    (12.0, 19.0, 42.0, 54.0, 4), // Yemen
    (35.8, 42.1, 26.0, 35.5, 13), // Turkey (west)
    (36.9, 42.1, 35.5, 44.8, 13), // Turkey (east)
    (32.3, 37.3, 35.5, 42.4, 5), // Syria, Lebanon
    (29.0, 37.4, 38.8, 48.6, 5), // Iraq
    (25.0, 39.8, 44.0, 61.0, 7), // Iran
    (8.6, 22.3, 21.8, 38.6, 5), // Sudan
    (19.5, 33.2, 9.3, 25.2, 5), // Libya
    (30.2, 37.6, 7.5, 11.6, 18), // Tunisia
    (21.0, 35.95, -17.1, -1.8, 21), // Morocco
    (19.0, 37.1, -8.7, 12.0, 19), // Algeria
    (5.0, 37.1, 60.5, 97.4, 1), // Afghanistan, Pakistan, India, Bangladesh
    (1.2, 7.5, 99.5, 119.5, 11), // Malaysia, Singapore, Brunei
    (-11.0, 6.0, 95.0, 141.0, 20), // Indonesia
    (36.9, 42.2, -9.6, -6.2, 22), // Portugal
    (42.3, 51.1, -4.8, 8.2, 12), // France
    (50.0, 82.0, 36.0, 180.0, 14), // Russia
    (14.0, 72.0, -170.0, -50.0, 2), // North America
  ];
}
