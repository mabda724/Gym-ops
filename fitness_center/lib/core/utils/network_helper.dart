import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkHelper {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<ConnectivityResult>? _subscription;
  
  static final NetworkHelper _instance = NetworkHelper._internal();
  factory NetworkHelper() => _instance;
  NetworkHelper._internal();
  
  Stream<ConnectivityResult> get connectivityStream => _connectivity.onConnectivityChanged;
  
  Future<bool> get isConnected async {
    try {
      final result = await _connectivity.checkConnectivity();
      return result != ConnectivityResult.none;
    } catch (e) {
      return false;
    }
  }
  
  Future<bool> get isWifi async {
    try {
      final result = await _connectivity.checkConnectivity();
      return result == ConnectivityResult.wifi;
    } catch (e) {
      return false;
    }
  }
  
  Future<bool> get isMobile async {
    try {
      final result = await _connectivity.checkConnectivity();
      return result == ConnectivityResult.mobile;
    } catch (e) {
      return false;
    }
  }
  
  void onConnectivityChanged(Function(bool isConnected) callback) {
    _subscription?.cancel();
    _subscription = _connectivity.onConnectivityChanged.listen((result) {
      callback(result != ConnectivityResult.none);
    });
  }
  
  void dispose() {
    _subscription?.cancel();
  }
}

final networkHelper = NetworkHelper();
