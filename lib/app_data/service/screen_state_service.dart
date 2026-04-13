import 'package:flutter/services.dart';
import 'package:chattik/core/logging/app_logger.dart';

/// Service to detect screen-off events and trigger message clearing
/// Uses MethodChannel for native platform integration
class ScreenStateService {
  static final ScreenStateService _instance = ScreenStateService._internal();
  static ScreenStateService get instance => _instance;

  ScreenStateService._internal();

  static const MethodChannel _channel = MethodChannel('chattick/screen_state');

  bool _isInitialized = false;
  final List<Function()> _screenOffCallbacks = [];

  /// Initialize the service and set up method channel
  Future<void> initialize() async {
    if (_isInitialized) {
      AppLogger.instance.w('ScreenStateService already initialized');
      return;
    }

    try {
      AppLogger.instance.i('Initializing ScreenStateService');

      // Set up method call handler for native events
      _channel.setMethodCallHandler(_handleNativeCall);

      // Register with native side
      await _channel.invokeMethod('initialize');

      _isInitialized = true;
      AppLogger.instance.i('ScreenStateService initialized successfully');
    } catch (e, stackTrace) {
      AppLogger.instance.e(
        'Error initializing ScreenStateService',
        e,
        stackTrace,
      );
    }
  }

  /// Handle method calls from native platform
  Future<dynamic> _handleNativeCall(MethodCall call) async {
    switch (call.method) {
      case 'onScreenOff':
        AppLogger.instance.i('Screen off event received from native');
        _notifyScreenOff();
        break;
      case 'onScreenOn':
        AppLogger.instance.d('Screen on event received from native');
        break;
      default:
        AppLogger.instance.w('Unknown method call: ${call.method}');
    }
  }

  /// Register a callback to be called when screen turns off
  void registerScreenOffCallback(Function() callback) {
    if (!_screenOffCallbacks.contains(callback)) {
      _screenOffCallbacks.add(callback);
      AppLogger.instance.d('Registered screen-off callback');
    }
  }

  /// Unregister a screen-off callback
  void unregisterScreenOffCallback(Function() callback) {
    _screenOffCallbacks.remove(callback);
    AppLogger.instance.d('Unregistered screen-off callback');
  }

  /// Notify all registered callbacks that screen turned off
  void _notifyScreenOff() {
    AppLogger.instance.i(
      'Notifying ${_screenOffCallbacks.length} screen-off callbacks',
    );
    for (final callback in _screenOffCallbacks) {
      try {
        callback();
      } catch (e, stackTrace) {
        AppLogger.instance.e(
          'Error executing screen-off callback',
          e,
          stackTrace,
        );
      }
    }
  }

  /// Manual trigger for testing (simulates screen-off event)
  void triggerScreenOffForTesting() {
    AppLogger.instance.i('Manually triggering screen-off event (testing)');
    _notifyScreenOff();
  }

  /// Dispose the service
  void dispose() {
    _screenOffCallbacks.clear();
    _isInitialized = false;
    AppLogger.instance.i('ScreenStateService disposed');
  }
}
