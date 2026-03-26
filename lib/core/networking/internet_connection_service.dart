import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';

class InternetConnectionService {
  static final InternetConnectionService _instance =
      InternetConnectionService._internal();
  factory InternetConnectionService() => _instance;

  final Connectivity _connectivity = Connectivity();
  final StreamController<bool> _connectionChangeController =
      StreamController<bool>.broadcast();

  bool _hasConnection = true;

  InternetConnectionService._internal() {
    _initialize();
  }

  void _initialize() async {
    // Initial check
    final results = await _connectivity.checkConnectivity();
    _hasConnection = await _checkStatus(results);
    _connectionChangeController.add(_hasConnection);

    // Listen to changes
    _connectivity.onConnectivityChanged.listen((results) async {
      final isNowConnected = await _checkStatus(results);
      if (_hasConnection != isNowConnected) {
        _hasConnection = isNowConnected;
        _connectionChangeController.add(_hasConnection);
      }
    });
  }

  Future<bool> _checkStatus(List<ConnectivityResult> results) async {
    if (results.isEmpty || results.contains(ConnectivityResult.none)) {
      return false;
    }
    return await _hasInternetAccess();
  }

  Stream<bool> get connectionChange => _connectionChangeController.stream;
  bool get hasConnection => _hasConnection;

  /// Verification by DNS Lookup to ensure actual internet access
  Future<bool> _hasInternetAccess() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  void dispose() {
    _connectionChangeController.close();
  }
}
