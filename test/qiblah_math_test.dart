import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/modules/pages/qiblah/controller/qiblah_math.dart';

void main() {
  // Reference bearings (true north) from standard qiblah tables.
  test('bearing to the Kaaba', () {
    expect(QiblahMath.bearing(30.0444, 31.2357), closeTo(136.1, 0.3)); // Cairo
    expect(
      QiblahMath.bearing(51.5074, -0.1278),
      closeTo(118.99, 0.3),
    ); // London
    expect(
      QiblahMath.bearing(40.7128, -74.0060),
      closeTo(58.48, 0.3),
    ); // New York
    expect(
      QiblahMath.bearing(-6.2088, 106.8456),
      closeTo(295.15, 0.3),
    ); // Jakarta
  });

  test('distance to the Kaaba', () {
    expect(QiblahMath.distanceKm(30.0444, 31.2357), closeTo(1286, 15));
  });

  test('angle helpers', () {
    expect(QiblahMath.delta(350, 10), 20);
    expect(QiblahMath.delta(10, 350), -20);
    expect(QiblahMath.normalize(-30), 330);
    expect(QiblahMath.cardinal(136), 'جنوب شرق');
    final s = CircularSmoother();
    s.add(359);
    expect(s.add(1), anyOf(greaterThan(359), lessThan(1.5)));
  });
}
