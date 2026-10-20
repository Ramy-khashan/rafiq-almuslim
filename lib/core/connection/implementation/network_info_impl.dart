import 'package:connectivity_plus/connectivity_plus.dart';

import '../interfaces/network_info.dart';

class NetworkInfoImpl implements NetworkInfo {
  final Connectivity connectivity;

  NetworkInfoImpl(this.connectivity);

  Future<List<ConnectivityResult>> _check() async {
    try {
      return await connectivity.checkConnectivity();
    } catch (_) {
      return const [ConnectivityResult.other];
    }
  }

  @override
  Future<bool> get isOffline async {
    final r = await _check();
    return r.isEmpty || r.every((e) => e == ConnectivityResult.none);
  }

  @override
  Future<bool> get hasConnection async => !(await isOffline);

  @override
  Future<bool> get isMobileOnly async {
    final r = await _check();
    final hasWifi =
        r.contains(ConnectivityResult.wifi) ||
        r.contains(ConnectivityResult.ethernet);
    return r.contains(ConnectivityResult.mobile) && !hasWifi;
  }

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      connectivity.onConnectivityChanged;
}
