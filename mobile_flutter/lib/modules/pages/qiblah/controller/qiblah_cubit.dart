import 'dart:async';
import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_compass_v2/flutter_compass_v2.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/services/prayer/system_channel.dart';
import '../../../../core/utils/functions/safe_cubit.dart';
import 'qiblah_math.dart';

part 'qiblah_state.dart';

/// Qiblah compass.
///
/// Accuracy notes:
/// * The bearing is the great-circle bearing from the GPS fix to the centre
///   of the Kaaba, refined while the screen is open.
/// * iOS reports a true-north heading. Android reports magnetic north, so the
///   magnetic declination for the current place and date (the OS's World
///   Magnetic Model) is added to it.
/// * Headings are smoothed on the unit circle, and alignment uses hysteresis
///   so the "facing the qiblah" state does not flicker at the edge.
/// * Sensors and GPS stop while the app is in the background.
class QiblahCubit extends SafeCubit<QiblahState> {
  QiblahCubit() : super(const QiblahState()) {
    _lifecycle = AppLifecycleListener(onPause: _suspend, onResume: _resume);
  }

  static QiblahCubit get(BuildContext context) =>
      BlocProvider.of<QiblahCubit>(context);

  /// Facing the qiblah within this many degrees counts as aligned...
  static const double alignIn = 3;

  /// ...and stays aligned until the phone drifts past this.
  static const double alignOut = 5;

  late final AppLifecycleListener _lifecycle;
  StreamSubscription<CompassEvent>? _compassSub;
  StreamSubscription<Position>? _positionSub;
  final CircularSmoother _smoother = CircularSmoother();

  /// Android compass headings are magnetic; iOS ones are already true.
  final bool _magnetic = Platform.isAndroid;
  double _declination = 0;
  Position? _declinationAt;

  bool _starting = false;
  bool _suspended = false;

  Future<void> start() async {
    if (_starting) return;
    _starting = true;
    try {
      if (state.status != QiblahStatus.ready) {
        emit(state.copyWith(status: QiblahStatus.loading));
      }
      final sensor = await FlutterQiblah.androidDeviceSensorSupport();
      if (sensor != true || FlutterCompass.events == null) {
        emit(state.copyWith(status: QiblahStatus.sensorUnavailable));
        return;
      }
      if (!await Geolocator.isLocationServiceEnabled()) {
        emit(state.copyWith(status: QiblahStatus.serviceDisabled));
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      switch (permission) {
        case LocationPermission.denied:
          emit(state.copyWith(status: QiblahStatus.permissionDenied));
          return;
        case LocationPermission.deniedForever:
          emit(state.copyWith(status: QiblahStatus.permissionDeniedForever));
          return;
        case LocationPermission.unableToDetermine:
          emit(state.copyWith(status: QiblahStatus.error));
          return;
        case LocationPermission.whileInUse:
        case LocationPermission.always:
          break;
      }
      _listenCompass();
      await _listenLocation();
      emit(state.copyWith(status: QiblahStatus.ready));
    } catch (e) {
      debugPrint('QiblahCubit.start failed: $e');
      emit(state.copyWith(status: QiblahStatus.error));
    } finally {
      _starting = false;
    }
  }

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();

  Future<void> openAppSettings() => Geolocator.openAppSettings();

  // ── Compass ────────────────────────────────────────────────────────────────
  void _listenCompass() {
    _compassSub?.cancel();
    _smoother.reset();
    _compassSub = FlutterCompass.events!.listen(
      _onCompass,
      onError: (Object e) {
        debugPrint('QiblahCubit compass error: $e');
        emit(state.copyWith(status: QiblahStatus.error));
      },
    );
  }

  void _onCompass(CompassEvent event) {
    final raw = event.heading;
    // iOS sends -1 while it has no true heading yet; in landscape its valid
    // headings can be negative (trueHeading - 90), so only -1 is skipped.
    // Android headings are always in [0, 360).
    if (raw == null || raw.isNaN || raw == -1) return;
    final trueHeading = QiblahMath.normalize(
      _magnetic ? raw + _declination : raw,
    );
    final heading = _smoother.add(trueHeading);

    var aligned = state.aligned;
    if (state.qiblah != null) {
      final off = QiblahMath.delta(heading, state.qiblah!).abs();
      aligned = aligned ? off <= alignOut : off <= alignIn;
    }
    emit(
      state.copyWith(
        heading: heading,
        compassAccuracy: () => event.accuracy,
        aligned: aligned,
      ),
    );
  }

  // ── Location ───────────────────────────────────────────────────────────────
  Future<void> _listenLocation() async {
    await _positionSub?.cancel();
    // A cached fix gives a direction at once; the stream then refines it.
    // Keeping the stream open also keeps iOS's true heading valid.
    final last = await Geolocator.getLastKnownPosition();
    if (last != null) await _onPosition(last);
    _positionSub =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 5,
          ),
        ).listen(
          _onPosition,
          onError: (Object e) => debugPrint('QiblahCubit location error: $e'),
        );
  }

  Future<void> _onPosition(Position p) async {
    if (_magnetic && _needsDeclination(p)) {
      final d = await SystemChannel.magneticDeclination(
        lat: p.latitude,
        lng: p.longitude,
        alt: p.altitude,
      );
      if (d != null) {
        _declination = d;
        _declinationAt = p;
        // Older readings were corrected with the old value.
        _smoother.reset();
      }
    }
    emit(
      state.copyWith(
        qiblah: QiblahMath.bearing(p.latitude, p.longitude),
        distanceKm: QiblahMath.distanceKm(p.latitude, p.longitude),
        locationAccuracy: p.accuracy,
        declination: _magnetic ? _declination : null,
      ),
    );
  }

  /// Declination changes slowly over distance; refresh it every ~10 km.
  bool _needsDeclination(Position p) {
    final at = _declinationAt;
    if (at == null) return true;
    return Geolocator.distanceBetween(
          at.latitude,
          at.longitude,
          p.latitude,
          p.longitude,
        ) >
        10000;
  }

  // ── Lifecycle ──────────────────────────────────────────────────────────────
  void _stopSensors() {
    _compassSub?.cancel();
    _compassSub = null;
    _positionSub?.cancel();
    _positionSub = null;
  }

  void _suspend() {
    _suspended = true;
    _stopSensors();
  }

  /// Back from the background or from the settings app: re-check the
  /// location service / permission and restart the sensors.
  void _resume() {
    if (!_suspended && state.status == QiblahStatus.ready) return;
    _suspended = false;
    start();
  }

  @override
  Future<void> close() {
    _lifecycle.dispose();
    _stopSensors();
    return super.close();
  }
}
