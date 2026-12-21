import 'package:connectivity_plus/connectivity_plus.dart';

abstract class NetworkInfo {
  /// True when no network interface is up.
  Future<bool> get isOffline;

  /// True when some network interface is up.
  Future<bool> get hasConnection;

  /// True when the device is online but only through mobile data.
  Future<bool> get isMobileOnly;

  Stream<List<ConnectivityResult>> get onConnectivityChanged;
}
