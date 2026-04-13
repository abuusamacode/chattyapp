import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import '../core/call_types.dart';
import '../monitoring/call_logger.dart';

/// Proximity-based screen control for calls
///
/// Behavior:
/// - When using earpiece (speaker off, no BT/wired headset): enable proximity lock
/// - When speaker is on, or Bluetooth/wired headset is used: disable proximity lock
/// - Always disable on call end/error
class ProximityService {
  static ProximityService? _instance;
  static ProximityService get instance => _instance ??= ProximityService._();
  ProximityService._();

  static const MethodChannel _channel = MethodChannel('chattick/proximity');

  final CallLogger _logger = CallLogger.instance;

  bool _initialized = false;
  bool _enabled = false;
  bool _missingPlugin = false;
  bool _hasProximitySensor = false;

  // Stream controller for proximity state changes
  final StreamController<bool> _proximityStateController =
      StreamController<bool>.broadcast();
  Stream<bool> get proximityStateStream => _proximityStateController.stream;

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      // Check if device has proximity sensor
      _hasProximitySensor =
          await _channel.invokeMethod('hasProximitySensor') ?? false;

      // Set up method call handler for proximity state changes
      _channel.setMethodCallHandler(_handleMethodCall);

      // Test connectivity
      await _channel.invokeMethod('ping');
      _logger.info('ProximityService initialized successfully', {
        'hasProximitySensor': _hasProximitySensor,
      });
    } on MissingPluginException {
      _missingPlugin = true;
      _logger.warning('ProximityService plugin missing; running in no-op mode');
    } catch (e) {
      _logger.warning('ProximityService initialization error: $e');
    }
    _initialized = true;
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onProximityChanged':
        if (call.arguments is Map) {
          final args = Map<String, dynamic>.from(call.arguments);
          final isNear = args['isNear'] as bool? ?? false;
          _proximityStateController.add(isNear);
          _logger.info('Proximity state changed: ${isNear ? 'near' : 'far'}');
        }
        break;
      default:
        break;
    }
  }

  Future<void> enable() async {
    if (_missingPlugin || !_hasProximitySensor) {
      _logger.info('Proximity sensor not available, skipping enable');
      return;
    }
    if (!Platform.isAndroid && !Platform.isIOS) return;
    if (_enabled) return;

    try {
      final result = await _channel.invokeMethod('enableProximity');
      if (result == true) {
        _enabled = true;
        _logger.info('Proximity lock enabled');
      } else {
        _logger.warning('Failed to enable proximity lock');
      }
    } catch (e) {
      _logger.error('Failed to enable proximity lock: $e');
    }
  }

  Future<void> disable() async {
    if (_missingPlugin || !_hasProximitySensor) return;
    if (!Platform.isAndroid && !Platform.isIOS) return;
    if (!_enabled) return;

    try {
      final result = await _channel.invokeMethod('disableProximity');
      if (result == true) {
        _enabled = false;
        _logger.info('Proximity lock disabled');
      } else {
        _logger.warning('Failed to disable proximity lock');
      }
    } catch (e) {
      _logger.error('Failed to disable proximity lock: $e');
    }
  }

  /// Call when the audio route changes or when entering call screens
  Future<void> updateForRoute(AudioRoute route, CallType callType) async {
    // Enable proximity whenever the route is earpiece (both voice and video)
    final shouldEnable = route == AudioRoute.earpiece;

    _logger.info('Updating proximity for route', {
      'route': route.toString(),
      'callType': callType.toString(),
      'shouldEnable': shouldEnable,
    });

    if (shouldEnable) {
      await enable();
    } else {
      await disable();
    }
  }

  /// Ensure correct state on call start
  Future<void> onCallStarted(CallType callType, AudioRoute currentRoute) async {
    await initialize();
    await updateForRoute(currentRoute, callType);
  }

  /// Ensure cleanup on call end
  Future<void> onCallEnded() async {
    await disable();
  }

  /// Check if proximity sensor is available
  bool get hasProximitySensor => _hasProximitySensor;

  /// Check if proximity is currently enabled
  bool get isEnabled => _enabled;

  /// Dispose resources
  void dispose() {
    _proximityStateController.close();
  }
}
