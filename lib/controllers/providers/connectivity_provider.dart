import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../main.dart'; // for navigatorKey

class InternetProvider extends ChangeNotifier {
  bool _isConnected = true;
  bool get isConnected => _isConnected;

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _dialogShown = false;

  InternetProvider() {
    _startMonitoring();
  }

  void _startMonitoring() {
    _subscription = _connectivity.onConnectivityChanged.listen((results) async {
      final hasConnection = await _checkConnection(results);
      _isConnected = hasConnection;
      notifyListeners();

      if (!_isConnected) {
        _showDialog();
      } else {
        _hideDialog();
      }
    });
  }

  Future<bool> _checkConnection(List<ConnectivityResult> results) async {
    return results.any((r) => r != ConnectivityResult.none);
  }

  Future<void> _showDialog() async {
    if (_dialogShown) return;

    await Future.delayed(const Duration(milliseconds: 100));

    final context = navigatorKey.currentContext;
    if (context == null) return;

    _dialogShown = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('No Internet'),
        content: const Text('Please check your internet connection.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _dialogShown = false;
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _hideDialog() {
    if (_dialogShown) {
      final context = navigatorKey.currentContext;
      if (context != null && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      _dialogShown = false;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
