import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  ConnectivityService() {
    _subscription = _connectivity.onConnectivityChanged.listen((result) {
      _controller.add(!_isOffline(result));
    });
  }

  final Connectivity _connectivity = Connectivity();
  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  Stream<bool> get status => _controller.stream;

  Future<bool> isOnline() async {
    final result = await _connectivity
        .checkConnectivity()
        .timeout(
          const Duration(seconds: 2),
          onTimeout: () => const [ConnectivityResult.none],
        );
    return !_isOffline(result);
  }

  bool _isOffline(List<ConnectivityResult> result) {
    return result.every((item) => item == ConnectivityResult.none);
  }

  void dispose() {
    _subscription?.cancel();
    _controller.close();
  }
}
