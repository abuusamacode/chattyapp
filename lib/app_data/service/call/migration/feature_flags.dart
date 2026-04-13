import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../monitoring/call_logger.dart';

/// Feature flag system for gradual rollout of new call system
/// Enables safe migration with rollback capabilities
class CallFeatureFlags {
  static CallFeatureFlags? _instance;
  static CallFeatureFlags get instance => _instance ??= CallFeatureFlags._();
  CallFeatureFlags._();

  final CallLogger _logger = CallLogger.instance;
  SharedPreferences? _prefs;
  final Map<String, bool> _cache = {};
  final StreamController<Map<String, bool>> _flagsController = StreamController.broadcast();

  // Feature flag keys
  static const String useNewCallSystem = 'use_new_call_system';
  static const String useNewCallUI = 'use_new_call_ui';
  static const String useNewAudioRouting = 'use_new_audio_routing';
  static const String useNewCallKitIntegration = 'use_new_callkit_integration';
  static const String useNewNotificationSystem = 'use_new_notification_system';
  static const String useNewRecoverySystem = 'use_new_recovery_system';
  static const String useNewLoggingSystem = 'use_new_logging_system';
  static const String enableCallAnalytics = 'enable_call_analytics';
  static const String enableAdvancedDebugging = 'enable_advanced_debugging';
  static const String enablePerformanceMonitoring = 'enable_performance_monitoring';

  // Default flag values (conservative defaults for safety)
  static const Map<String, bool> _defaultFlags = {
    useNewCallSystem: false,
    useNewCallUI: false,
    useNewAudioRouting: false,
    useNewCallKitIntegration: false,
    useNewNotificationSystem: false,
    useNewRecoverySystem: false,
    useNewLoggingSystem: true, // Safe to enable logging first
    enableCallAnalytics: false,
    enableAdvancedDebugging: false,
    enablePerformanceMonitoring: true, // Safe to enable monitoring
  };

  Stream<Map<String, bool>> get flagsStream => _flagsController.stream;

  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      await _loadFlags();
      _logger.info('Feature flags initialized');
    } catch (e, stackTrace) {
      _logger.error('Failed to initialize feature flags', e, stackTrace);
      // Use default flags if initialization fails
      _cache.addAll(_defaultFlags);
    }
  }

  /// Load flags from persistent storage
  Future<void> _loadFlags() async {
    if (_prefs == null) return;

    for (final entry in _defaultFlags.entries) {
      final key = entry.key;
      final defaultValue = entry.value;
      
      // Load from SharedPreferences or use default
      final value = _prefs!.getBool(key) ?? defaultValue;
      _cache[key] = value;
    }

    _notifyFlagChanges();
    _logger.info('Loaded feature flags: $_cache');
  }

  /// Get flag value with fallback to default
  bool getFlag(String key) {
    return _cache[key] ?? _defaultFlags[key] ?? false;
  }

  /// Set flag value and persist
  Future<void> setFlag(String key, bool value) async {
    try {
      _cache[key] = value;
      await _prefs?.setBool(key, value);
      _notifyFlagChanges();
      _logger.info('Updated feature flag: $key = $value');
    } catch (e, stackTrace) {
      _logger.error('Failed to set feature flag $key', e, stackTrace);
    }
  }

  /// Enable multiple flags at once (for rollout phases)
  Future<void> enableFlags(List<String> keys) async {
    for (final key in keys) {
      await setFlag(key, true);
    }
    _logger.info('Enabled feature flags: $keys');
  }

  /// Disable multiple flags at once (for rollback)
  Future<void> disableFlags(List<String> keys) async {
    for (final key in keys) {
      await setFlag(key, false);
    }
    _logger.info('Disabled feature flags: $keys');
  }

  /// Reset all flags to defaults
  Future<void> resetToDefaults() async {
    try {
      _cache.clear();
      _cache.addAll(_defaultFlags);
      
      for (final entry in _defaultFlags.entries) {
        await _prefs?.setBool(entry.key, entry.value);
      }
      
      _notifyFlagChanges();
      _logger.info('Reset all feature flags to defaults');
    } catch (e, stackTrace) {
      _logger.error('Failed to reset feature flags', e, stackTrace);
    }
  }

  /// Get all current flag values
  Map<String, bool> getAllFlags() {
    return Map.unmodifiable(_cache);
  }

  /// Check if new call system is enabled
  bool get isNewCallSystemEnabled => getFlag(useNewCallSystem);

  /// Check if new call UI is enabled
  bool get isNewCallUIEnabled => getFlag(useNewCallUI);

  /// Check if new audio routing is enabled
  bool get isNewAudioRoutingEnabled => getFlag(useNewAudioRouting);

  /// Check if new CallKit integration is enabled
  bool get isNewCallKitEnabled => getFlag(useNewCallKitIntegration);

  /// Check if new notification system is enabled
  bool get isNewNotificationSystemEnabled => getFlag(useNewNotificationSystem);

  /// Check if new recovery system is enabled
  bool get isNewRecoverySystemEnabled => getFlag(useNewRecoverySystem);

  /// Check if new logging system is enabled
  bool get isNewLoggingSystemEnabled => getFlag(useNewLoggingSystem);

  /// Check if call analytics is enabled
  bool get isCallAnalyticsEnabled => getFlag(enableCallAnalytics);

  /// Check if advanced debugging is enabled
  bool get isAdvancedDebuggingEnabled => getFlag(enableAdvancedDebugging);

  /// Check if performance monitoring is enabled
  bool get isPerformanceMonitoringEnabled => getFlag(enablePerformanceMonitoring);

  /// Predefined rollout phases for safe migration
  Future<void> enablePhase1() async {
    // Phase 1: Enable logging and monitoring only
    await enableFlags([
      useNewLoggingSystem,
      enablePerformanceMonitoring,
    ]);
    _logger.info('Enabled Phase 1: Logging and Monitoring');
  }

  Future<void> enablePhase2() async {
    // Phase 2: Add audio routing and recovery
    await enableFlags([
      useNewLoggingSystem,
      enablePerformanceMonitoring,
      useNewAudioRouting,
      useNewRecoverySystem,
    ]);
    _logger.info('Enabled Phase 2: Audio Routing and Recovery');
  }

  Future<void> enablePhase3() async {
    // Phase 3: Add notifications and CallKit
    await enableFlags([
      useNewLoggingSystem,
      enablePerformanceMonitoring,
      useNewAudioRouting,
      useNewRecoverySystem,
      useNewNotificationSystem,
      useNewCallKitIntegration,
    ]);
    _logger.info('Enabled Phase 3: Notifications and CallKit');
  }

  Future<void> enablePhase4() async {
    // Phase 4: Enable new UI
    await enableFlags([
      useNewLoggingSystem,
      enablePerformanceMonitoring,
      useNewAudioRouting,
      useNewRecoverySystem,
      useNewNotificationSystem,
      useNewCallKitIntegration,
      useNewCallUI,
    ]);
    _logger.info('Enabled Phase 4: New UI');
  }

  Future<void> enablePhase5() async {
    // Phase 5: Full new system with analytics
    await enableFlags([
      useNewCallSystem,
      useNewCallUI,
      useNewAudioRouting,
      useNewCallKitIntegration,
      useNewNotificationSystem,
      useNewRecoverySystem,
      useNewLoggingSystem,
      enableCallAnalytics,
      enablePerformanceMonitoring,
    ]);
    _logger.info('Enabled Phase 5: Full New System');
  }

  /// Emergency rollback to legacy system
  Future<void> emergencyRollback() async {
    await disableFlags([
      useNewCallSystem,
      useNewCallUI,
      useNewAudioRouting,
      useNewCallKitIntegration,
      useNewNotificationSystem,
      useNewRecoverySystem,
    ]);
    
    // Keep monitoring and logging enabled for debugging
    await enableFlags([
      useNewLoggingSystem,
      enablePerformanceMonitoring,
      enableAdvancedDebugging,
    ]);
    
    _logger.warning('Emergency rollback executed - reverted to legacy system');
  }

  /// Check if system is in rollback state
  bool get isInRollbackState {
    return !isNewCallSystemEnabled && 
           !isNewCallUIEnabled && 
           isNewLoggingSystemEnabled;
  }

  /// Get current rollout phase
  int getCurrentPhase() {
    if (isNewCallSystemEnabled) return 5;
    if (isNewCallUIEnabled) return 4;
    if (isNewCallKitEnabled || isNewNotificationSystemEnabled) return 3;
    if (isNewAudioRoutingEnabled || isNewRecoverySystemEnabled) return 2;
    if (isNewLoggingSystemEnabled) return 1;
    return 0;
  }

  /// Validate flag configuration for safety
  bool validateConfiguration() {
    // New call system requires all components
    if (isNewCallSystemEnabled) {
      final requiredFlags = [
        useNewCallUI,
        useNewAudioRouting,
        useNewCallKitIntegration,
        useNewNotificationSystem,
        useNewRecoverySystem,
        useNewLoggingSystem,
      ];
      
      for (final flag in requiredFlags) {
        if (!getFlag(flag)) {
          _logger.warning('Invalid configuration: $useNewCallSystem enabled but $flag disabled');
          return false;
        }
      }
    }
    
    return true;
  }

  /// Get flag configuration summary for debugging
  String getConfigurationSummary() {
    final phase = getCurrentPhase();
    final flags = getAllFlags();
    final enabled = flags.entries.where((e) => e.value).map((e) => e.key).toList();
    
    return '''
Feature Flags Configuration:
Phase: $phase/5
Enabled Flags: ${enabled.join(', ')}
Is Valid: ${validateConfiguration()}
Is Rollback State: $isInRollbackState
''';
  }

  void _notifyFlagChanges() {
    _flagsController.add(Map.unmodifiable(_cache));
  }

  void dispose() {
    _flagsController.close();
    _logger.info('Feature flags disposed');
  }
}
