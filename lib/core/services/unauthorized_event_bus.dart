import 'dart:async';

class UnauthorizedEventBus {
  UnauthorizedEventBus._();

  static final UnauthorizedEventBus instance = UnauthorizedEventBus._();

  final StreamController<void> _controller = StreamController<void>.broadcast();

  Stream<void> get stream => _controller.stream;

  void fire() {
    if (!_controller.isClosed) {
      _controller.add(null);
    }
  }

  void dispose() {
    _controller.close();
  }
}
