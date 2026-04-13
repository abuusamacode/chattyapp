import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';

import '../../../../core/logging/app_logger.dart';
import '../interfaces/analytics_provider.dart';

/// Firebase Analytics implementation of AnalyticsProvider
class FirebaseAnalyticsProvider implements AnalyticsProvider {
  late final FirebaseAnalytics _analytics;
  bool _isInitialized = false;

  /// Get the Firebase Analytics instance
  FirebaseAnalytics get analytics => _analytics;

  @override
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _analytics = FirebaseAnalytics.instance;
      _isInitialized = true;
      AppLogger.instance.i('Firebase Analytics provider initialized');
    } catch (e) {
      AppLogger.instance.e('Failed to initialize Firebase Analytics provider',
          {'error': e.toString()});
      rethrow;
    }
  }

  @override
  Future<void> setUserId(String? userId) async {
    if (!_isInitialized) return;

    try {
      await _analytics.setUserId(id: userId);
    } catch (e) {
      AppLogger.instance.w(
          'Firebase Analytics failed to set user ID', {'error': e.toString()});
      rethrow;
    }
  }

  @override
  Future<void> setUserProperties(Map<String, String> properties) async {
    if (!_isInitialized) return;

    try {
      for (final entry in properties.entries) {
        await _analytics.setUserProperty(
          name: entry.key,
          value: entry.value,
        );
      }
    } catch (e) {
      AppLogger.instance.w('Firebase Analytics failed to set user properties',
          {'error': e.toString()});
      rethrow;
    }
  }

  @override
  Future<void> logEvent(String eventName,
      {Map<String, Object?>? parameters}) async {
    if (!_isInitialized) return;

    try {
      // Filter out null values and coerce types to match Firebase Analytics expected types
      // Firebase Analytics expects values to be String or num. Convert bool -> int (1/0),
      // and other unexpected types to String via toString().
      final filteredParameters = parameters?.entries
              .where((entry) => entry.value != null)
              .fold<Map<String, Object>>({}, (map, entry) {
            final key = entry.key;
            final value = entry.value!;

            if (value is String || value is num) {
              map[key] = value;
            } else if (value is bool) {
              // Represent booleans as integers to satisfy native SDK expectations
              map[key] = value ? 1 : 0;
            } else {
              // Fallback: convert other types (e.g., enums, objects) to string
              map[key] = value.toString();
            }

            return map;
          }) ??
          {};

      await _analytics.logEvent(
        name: eventName,
        parameters: filteredParameters,
      );
    } catch (e) {
      AppLogger.instance.w('Firebase Analytics failed to log event $eventName',
          {'error': e.toString()});
      rethrow;
    }
  }

  @override
  void dispose() {
    _isInitialized = false;
    AppLogger.instance.d('Firebase Analytics provider disposed');
  }
}
