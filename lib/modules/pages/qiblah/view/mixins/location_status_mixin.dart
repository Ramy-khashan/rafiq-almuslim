import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:geolocator/geolocator.dart';

/// Location service / permission status for the qiblah compass.
///
/// Publishes [LocationStatus] on [locationStatus]; asks for the permission
/// once when it is merely denied. Releases the sensor stream on dispose.
mixin LocationStatusMixin<T extends StatefulWidget> on State<T> {
  final StreamController<LocationStatus> _status =
      StreamController<LocationStatus>.broadcast();

  Stream<LocationStatus> get locationStatus => _status.stream;

  @override
  void initState() {
    super.initState();
    checkLocationStatus();
  }

  Future<void> checkLocationStatus() async {
    try {
      final status = await FlutterQiblah.checkLocationStatus();
      if (_status.isClosed) return;
      if (status.enabled && status.status == LocationPermission.denied) {
        await FlutterQiblah.requestPermissions();
        final again = await FlutterQiblah.checkLocationStatus();
        if (_status.isClosed) return;
        _status.add(again);
      } else {
        _status.add(status);
      }
    } catch (e) {
      if (!_status.isClosed) _status.addError(e);
    }
  }

  Future<void> openAppSettingsAndRecheck() async {
    await Geolocator.openAppSettings();
    await checkLocationStatus();
  }

  @override
  void dispose() {
    _status.close();
    FlutterQiblah().dispose();
    super.dispose();
  }
}
