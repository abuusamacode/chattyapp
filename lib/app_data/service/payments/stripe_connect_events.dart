import 'dart:async';

class StripeConnectEvents {
  StripeConnectEvents._internal();
  static final StripeConnectEvents instance = StripeConnectEvents._internal();

  final StreamController<void> _returnedCtrl =
      StreamController<void>.broadcast();

  Stream<void> get onReturned => _returnedCtrl.stream;

  void notifyReturned() {
    if (!_returnedCtrl.isClosed) {
      _returnedCtrl.add(null);
    }
  }

  void dispose() {
    _returnedCtrl.close();
  }
}
