import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/services/prayer/prayer_method.dart';

void main() {
  int auto(double lat, double lon) =>
      PrayerMethod.resolve(PrayerMethod.autoId, lat, lon).id;

  test('automatic method follows the location', () {
    expect(auto(30.04, 31.24), 5); // Cairo
    expect(auto(21.42, 39.83), 4); // Makkah
    expect(auto(24.71, 46.68), 4); // Riyadh
    expect(auto(25.20, 55.27), 16); // Dubai
    expect(auto(29.37, 47.98), 9); // Kuwait
    expect(auto(25.29, 51.53), 10); // Doha
    expect(auto(31.95, 35.93), 23); // Amman
    expect(auto(41.01, 28.98), 13); // Istanbul
    expect(auto(33.57, -7.59), 21); // Casablanca
    expect(auto(36.75, 3.06), 19); // Algiers
    expect(auto(36.81, 10.18), 18); // Tunis
    expect(auto(24.86, 67.01), 1); // Karachi
    expect(auto(-6.21, 106.85), 20); // Jakarta
    expect(auto(3.14, 101.69), 11); // Kuala Lumpur
    expect(auto(48.86, 2.35), 12); // Paris
    expect(auto(40.71, -74.01), 2); // New York
    expect(auto(51.51, -0.13), 3); // London
  });

  test('a manual choice is kept whatever the location', () {
    expect(PrayerMethod.resolve(3, 30.04, 31.24).id, 3);
  });
}
