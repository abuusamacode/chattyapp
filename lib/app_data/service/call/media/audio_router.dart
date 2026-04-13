import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import '../core/call_types.dart';
import '../monitoring/call_logger.dart';
import '../core/call_engine.dart';

/// Deterministic audio routing with WhatsApp-level reliability
/// Reference: https://pub.dev/packages/audio_session
class AudioRouter {
  static AudioRouter? _instance;
  static AudioRouter get instance => _instance ??= AudioRouter._();
  AudioRouter._();

  static const MethodChannel _channel = MethodChannel('chattick/audio_router');

  AudioRoute _currentRoute = AudioRoute.earpiece;
  final CallLogger _logger = CallLogger.instance;
  final StreamController<AudioRoute> _routeController =
      StreamController.broadcast();

  // Fallback mode when native implementation is missing
  bool _fallbackMode = false;

  Stream<AudioRoute> get routeStream => _routeController.stream;
  AudioRoute get currentRoute => _currentRoute;

  Function(AudioRoute route)? onRouteChanged;

  Future<void> initialize() async {
    try {
      await _setupPlatformChannels();
      await _detectInitialRoute();
      _logger.info('AudioRouter initialized');
    } on MissingPluginException catch (e, stackTrace) {
      // Enter fallback mode and continue without platform channel
      _fallbackMode = true;
      _logger.error(
          'AudioRouter native plugin missing; using fallback', e, stackTrace);
      // Default to earpiece initially
      _updateRoute(AudioRoute.earpiece);
    } catch (e, stackTrace) {
      _logger.error('Failed to initialize AudioRouter', e, stackTrace);
      rethrow;
    }
  }

  /// Setup platform-specific audio routing
  Future<void> _setupPlatformChannels() async {
    _channel.setMethodCallHandler(_handlePlatformCall);

    try {
      if (Platform.isIOS) {
        await _channel.invokeMethod('setupAudioSession');
      } else if (Platform.isAndroid) {
        await _channel.invokeMethod('setupAudioManager');
      }
    } on MissingPluginException catch (_) {
      _fallbackMode = true;
    }
  }

  /// Handle platform callbacks for audio route changes
  Future<dynamic> _handlePlatformCall(MethodCall call) async {
    switch (call.method) {
      case 'onAudioRouteChanged':
        final routeName = call.arguments as String;
        final route = _parseAudioRoute(routeName);
        _updateRoute(route);
        break;
      case 'onBluetoothConnected':
        _updateRoute(AudioRoute.bluetooth);
        break;
      case 'onBluetoothDisconnected':
        await _detectInitialRoute();
        break;
      case 'onWiredHeadsetConnected':
        _updateRoute(AudioRoute.wiredHeadset);
        break;
      case 'onWiredHeadsetDisconnected':
        await _detectInitialRoute();
        break;
    }
  }

  /// Detect initial audio route on startup
  Future<void> _detectInitialRoute() async {
    if (_fallbackMode) {
      _updateRoute(AudioRoute.earpiece);
      return;
    }
    try {
      final routeName =
          await _channel.invokeMethod<String>('getCurrentAudioRoute');
      final route = _parseAudioRoute(routeName ?? 'earpiece');
      _updateRoute(route);
    } catch (e) {
      _logger.warning('Failed to detect initial audio route: $e');
      _updateRoute(AudioRoute.earpiece);
    }
  }

  /// Set optimal audio route based on call type and available devices
  Future<void> setOptimalRoute(CallType callType) async {
    if (_fallbackMode) {
      // Voice: prefer earpiece; Video: prefer speaker
      final useSpeaker = callType == CallType.video;
      await _setSpeakerFallback(useSpeaker);
      _updateRoute(useSpeaker ? AudioRoute.speaker : AudioRoute.earpiece);
      _logger.info('Fallback setOptimalRoute -> speaker=$useSpeaker');
      return;
    }
    try {
      final availableRoutes = await _getAvailableRoutes();
      final optimalRoute = _determineOptimalRoute(callType, availableRoutes);

      await setAudioRoute(optimalRoute);
      _logger.info('Set optimal audio route: $optimalRoute for $callType');
    } catch (e, stackTrace) {
      _logger.error('Failed to set optimal audio route', e, stackTrace);
    }
  }

  /// Determine optimal route based on call type and available devices
  AudioRoute _determineOptimalRoute(
      CallType callType, List<AudioRoute> available) {
    // Priority order for different call types
    final voicePriority = [
      AudioRoute.bluetooth,
      AudioRoute.wiredHeadset,
      AudioRoute.earpiece,
      AudioRoute.speaker,
    ];

    final videoPriority = [
      AudioRoute.bluetooth,
      AudioRoute.wiredHeadset,
      AudioRoute.speaker,
      AudioRoute.earpiece,
    ];

    final priority = callType == CallType.video ? videoPriority : voicePriority;

    for (final route in priority) {
      if (available.contains(route)) {
        return route;
      }
    }

    return AudioRoute.earpiece; // Fallback
  }

  /// Get list of available audio routes
  Future<List<AudioRoute>> _getAvailableRoutes() async {
    if (_fallbackMode) {
      return const [AudioRoute.earpiece, AudioRoute.speaker];
    }
    try {
      final routes =
          await _channel.invokeListMethod<String>('getAvailableAudioRoutes');
      return routes?.map(_parseAudioRoute).toList() ?? [AudioRoute.earpiece];
    } catch (e) {
      _logger.warning('Failed to get available audio routes: $e');
      return [AudioRoute.earpiece];
    }
  }

  /// Set specific audio route
  Future<void> setAudioRoute(AudioRoute route) async {
    if (_fallbackMode) {
      await _setSpeakerFallback(route == AudioRoute.speaker);
      _updateRoute(route);
      _logger.info('Fallback setAudioRoute to: $route');
      return;
    }
    try {
      final routeName = _audioRouteToString(route);
      await _channel.invokeMethod('setAudioRoute', routeName);
      _updateRoute(route);
      _logger.info('Audio route set to: $route');
    } catch (e, stackTrace) {
      _logger.error('Failed to set audio route to $route', e, stackTrace);
    }
  }

  Future<void> _setSpeakerFallback(bool enabled) async {
    try {
      await CallEngine.instance.setSpeakerEnabled(enabled);
    } catch (e) {
      _logger.warning('Fallback setSpeaker failed: $e');
    }
  }

  /// Toggle between speaker and earpiece/bluetooth
  Future<void> toggleSpeaker() async {
    if (_fallbackMode) {
      final enable = _currentRoute != AudioRoute.speaker;
      await _setSpeakerFallback(enable);
      _updateRoute(enable ? AudioRoute.speaker : AudioRoute.earpiece);
      return;
    }
    if (_currentRoute == AudioRoute.speaker) {
      // Switch to best available non-speaker route
      final available = await _getAvailableRoutes();
      final nonSpeaker =
          available.where((r) => r != AudioRoute.speaker).toList();

      if (nonSpeaker.contains(AudioRoute.bluetooth)) {
        await setAudioRoute(AudioRoute.bluetooth);
      } else if (nonSpeaker.contains(AudioRoute.wiredHeadset)) {
        await setAudioRoute(AudioRoute.wiredHeadset);
      } else {
        await setAudioRoute(AudioRoute.earpiece);
      }
    } else {
      await setAudioRoute(AudioRoute.speaker);
    }
  }

  /// Update current route and notify listeners
  void _updateRoute(AudioRoute route) {
    if (_currentRoute != route) {
      final previousRoute = _currentRoute;
      _currentRoute = route;

      _routeController.add(route);
      onRouteChanged?.call(route);

      _logger.info('Audio route changed: $previousRoute → $route');
    }
  }

  /// Parse audio route from platform string
  AudioRoute _parseAudioRoute(String routeName) {
    switch (routeName.toLowerCase()) {
      case 'speaker':
        return AudioRoute.speaker;
      case 'bluetooth':
        return AudioRoute.bluetooth;
      case 'wiredheadset':
      case 'headphones':
        return AudioRoute.wiredHeadset;
      case 'earpiece':
      case 'receiver':
      default:
        return AudioRoute.earpiece;
    }
  }

  /// Convert audio route to platform string
  String _audioRouteToString(AudioRoute route) {
    switch (route) {
      case AudioRoute.speaker:
        return 'speaker';
      case AudioRoute.bluetooth:
        return 'bluetooth';
      case AudioRoute.wiredHeadset:
        return 'wiredHeadset';
      case AudioRoute.earpiece:
        return 'earpiece';
    }
  }

  /// Configure audio session for call (iOS specific)
  Future<void> configureForCall() async {
    if (Platform.isIOS) {
      try {
        await _channel.invokeMethod('configureAudioSessionForCall');
        _logger.info('Audio session configured for call');
      } catch (e) {
        _logger.warning('Failed to configure audio session: $e');
      }
    }
  }

  /// Restore audio session after call (iOS specific)
  Future<void> restoreAfterCall() async {
    if (Platform.isIOS) {
      try {
        await _channel.invokeMethod('restoreAudioSessionAfterCall');
        _logger.info('Audio session restored after call');
      } catch (e) {
        _logger.warning('Failed to restore audio session: $e');
      }
    }
  }

  void dispose() {
    _routeController.close();
  }
}
