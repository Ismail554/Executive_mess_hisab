import 'package:connectivity_plus/connectivity_plus.dart';

/// Contract for checking and observing device network connectivity.
abstract interface class IConnectivityService {
  Future<bool> get isConnected;
  Stream<bool> get onConnectivityChanged;
}

/// Connectivity monitor backed by [Connectivity].
class ConnectivityService implements IConnectivityService {
  ConnectivityService([Connectivity? connectivity]) : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> get isConnected async {
    final results = await _connectivity.checkConnectivity();
    return _hasConnection(results);
  }

  @override
  Stream<bool> get onConnectivityChanged => _connectivity.onConnectivityChanged.map(_hasConnection);

  bool _hasConnection(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }
}
