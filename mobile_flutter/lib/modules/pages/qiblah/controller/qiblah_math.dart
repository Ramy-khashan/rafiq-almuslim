import 'dart:math' as math;

/// Spherical geometry for the qiblah: everything is in degrees, bearings
/// clockwise from true north in [0, 360).
class QiblahMath {
  QiblahMath._();

  /// Centre of the Kaaba.
  static const double kaabaLat = 21.422487;
  static const double kaabaLng = 39.826206;

  /// Mean Earth radius (IUGG).
  static const double _earthRadiusKm = 6371.0088;

  static double _rad(double d) => d * math.pi / 180;
  static double _deg(double r) => r * 180 / math.pi;

  /// Wraps any angle into [0, 360). Dart's `%` is Euclidean, so negatives
  /// wrap correctly.
  static double normalize(double degrees) => degrees % 360;

  /// Signed shortest turn from [from] to [to], in (-180, 180]. Positive means
  /// clockwise (turn right).
  static double delta(double from, double to) {
    final d = normalize(to - from);
    return d > 180 ? d - 360 : d;
  }

  /// Initial great-circle bearing from the given point to the Kaaba: the
  /// direction you face to pray, measured from true north.
  static double bearing(double lat, double lng) {
    final p1 = _rad(lat);
    final p2 = _rad(kaabaLat);
    final dl = _rad(kaabaLng - lng);
    final y = math.sin(dl) * math.cos(p2);
    final x =
        math.cos(p1) * math.sin(p2) -
        math.sin(p1) * math.cos(p2) * math.cos(dl);
    return normalize(_deg(math.atan2(y, x)));
  }

  /// Great-circle (haversine) distance to the Kaaba in kilometres.
  static double distanceKm(double lat, double lng) {
    final dp = _rad(kaabaLat - lat);
    final dl = _rad(kaabaLng - lng);
    final a =
        math.pow(math.sin(dp / 2), 2) +
        math.cos(_rad(lat)) *
            math.cos(_rad(kaabaLat)) *
            math.pow(math.sin(dl / 2), 2);
    return 2 * _earthRadiusKm * math.asin(math.min(1, math.sqrt(a)));
  }

  /// Eight-point Arabic compass name for a bearing.
  static String cardinal(double bearing) {
    const names = [
      'شمال',
      'شمال شرق',
      'شرق',
      'جنوب شرق',
      'جنوب',
      'جنوب غرب',
      'غرب',
      'شمال غرب',
    ];
    return names[((normalize(bearing) + 22.5) ~/ 45) % 8];
  }
}

/// Low-pass filter for angles. Averages the unit vector rather than the
/// degrees so 359° → 1° does not swing through 180°. The weight grows with
/// the size of the jump, so slow drift is smoothed hard while a real turn of
/// the phone is followed without lag.
class CircularSmoother {
  double? _sin;
  double? _cos;

  double add(double degrees) {
    final r = degrees * math.pi / 180;
    final s = math.sin(r);
    final c = math.cos(r);
    if (_sin == null || _cos == null) {
      _sin = s;
      _cos = c;
    } else {
      final current = value!;
      final jump = QiblahMath.delta(current, degrees).abs();
      final alpha = (0.08 + jump / 60).clamp(0.08, 0.6);
      _sin = _sin! + alpha * (s - _sin!);
      _cos = _cos! + alpha * (c - _cos!);
    }
    return value!;
  }

  double? get value => _sin == null
      ? null
      : QiblahMath.normalize(math.atan2(_sin!, _cos!) * 180 / math.pi);

  void reset() {
    _sin = null;
    _cos = null;
  }
}
