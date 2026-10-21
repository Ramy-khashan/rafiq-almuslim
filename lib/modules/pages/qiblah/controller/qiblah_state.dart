part of 'qiblah_cubit.dart';

enum QiblahStatus {
  loading,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  sensorUnavailable,
  error,
  ready,
}

class QiblahState extends Equatable {
  const QiblahState({
    this.status = QiblahStatus.loading,
    this.heading,
    this.qiblah,
    this.distanceKm,
    this.compassAccuracy,
    this.locationAccuracy,
    this.declination,
    this.aligned = false,
  });

  final QiblahStatus status;

  /// Where the top of the phone points, degrees from true north (smoothed).
  final double? heading;

  /// Bearing to the Kaaba from the current position, degrees from true north.
  final double? qiblah;

  final double? distanceKm;

  /// Compass error in ± degrees; null when the sensor reports it unreliable.
  final double? compassAccuracy;

  /// Horizontal GPS accuracy in metres.
  final double? locationAccuracy;

  /// Magnetic declination applied to the heading (Android only).
  final double? declination;

  /// The phone points at the qiblah (with hysteresis, see the cubit).
  final bool aligned;

  bool get hasHeading => heading != null;
  bool get hasQiblah => qiblah != null;

  /// Signed turn to face the qiblah; positive = turn right.
  double? get offset => heading == null || qiblah == null
      ? null
      : QiblahMath.delta(heading!, qiblah!);

  bool get needsCalibration =>
      hasHeading && (compassAccuracy == null || compassAccuracy! > 30);

  QiblahState copyWith({
    QiblahStatus? status,
    double? heading,
    double? qiblah,
    double? distanceKm,
    double? Function()? compassAccuracy,
    double? locationAccuracy,
    double? declination,
    bool? aligned,
    bool clearHeading = false,
  }) => QiblahState(
    status: status ?? this.status,
    heading: clearHeading ? null : heading ?? this.heading,
    qiblah: qiblah ?? this.qiblah,
    distanceKm: distanceKm ?? this.distanceKm,
    compassAccuracy: compassAccuracy != null
        ? compassAccuracy()
        : this.compassAccuracy,
    locationAccuracy: locationAccuracy ?? this.locationAccuracy,
    declination: declination ?? this.declination,
    aligned: aligned ?? this.aligned,
  );

  @override
  List<Object?> get props => [
    status,
    heading,
    qiblah,
    distanceKm,
    compassAccuracy,
    locationAccuracy,
    declination,
    aligned,
  ];
}
