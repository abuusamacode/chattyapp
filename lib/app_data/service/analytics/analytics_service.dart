import 'dart:async';
import 'dart:ui' as ui;

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

import '../../../core/logging/app_logger.dart';
import 'event_schema_registry.dart';
import 'interfaces/analytics_provider.dart';
import 'providers/firebase_analytics_provider.dart';

/// Central analytics service that provides a unified interface for logging events
/// and setting user properties. Supports multiple analytics providers and
/// respects user privacy preferences.
class AnalyticsService {
  AnalyticsService._internal();
  static final AnalyticsService instance = AnalyticsService._internal();

  final List<AnalyticsProvider> _providers = [];
  final EventSchemaRegistry _schemaRegistry = EventSchemaRegistry.instance;

  bool _isInitialized = false;
  bool _analyticsEnabled = true;

  /// Initialize the analytics service with default providers
  Future<void> initialize({bool enableAnalytics = true}) async {
    if (_isInitialized) return;

    try {
      _analyticsEnabled = enableAnalytics;

      // Initialize schema registry
      _schemaRegistry.initialize();

      // Add Firebase Analytics as the primary provider
      final firebaseProvider = FirebaseAnalyticsProvider();
      await firebaseProvider.initialize();
      _providers.add(firebaseProvider);

      _isInitialized = true;
      AppLogger.instance.i(
          'AnalyticsService initialized with ${_providers.length} providers');
    } catch (e) {
      AppLogger.instance
          .e('Failed to initialize AnalyticsService', {'error': e.toString()});
      rethrow;
    }
  }

  /// Add a custom analytics provider
  void addProvider(AnalyticsProvider provider) {
    if (!_providers.contains(provider)) {
      _providers.add(provider);
      AppLogger.instance.d('Added analytics provider: ${provider.runtimeType}');
    }
  }

  /// Remove an analytics provider
  void removeProvider(AnalyticsProvider provider) {
    _providers.remove(provider);
    AppLogger.instance.d('Removed analytics provider: ${provider.runtimeType}');
  }

  /// Enable or disable analytics tracking
  void setAnalyticsEnabled(bool enabled) {
    _analyticsEnabled = enabled;
    AppLogger.instance
        .i('Analytics tracking ${enabled ? 'enabled' : 'disabled'}');
  }

  /// Set the current user ID for analytics
  Future<void> setUserId(String? userId) async {
    if (!_isInitialized || !_analyticsEnabled) return;

    final futures = _providers.map((provider) async {
      try {
        await provider.setUserId(userId);
      } catch (e) {
        AppLogger.instance.w(
            'Provider ${provider.runtimeType} failed to set user ID',
            {'error': e.toString()});
      }
    });

    await Future.wait(futures);
    AppLogger.instance.d('User ID set to: $userId');
  }

  /// Set user properties
  Future<void> setUserProperties(Map<String, String> properties) async {
    if (!_isInitialized || !_analyticsEnabled) return;

    // Validate properties don't contain PII
    final sanitizedProperties = _sanitizeUserProperties(properties);

    final futures = _providers.map((provider) async {
      try {
        await provider.setUserProperties(sanitizedProperties);
      } catch (e) {
        AppLogger.instance.w(
            'Provider ${provider.runtimeType} failed to set user properties',
            {'error': e.toString()});
      }
    });

    await Future.wait(futures);
    AppLogger.instance.d('User properties set: ${sanitizedProperties.keys}');
  }

  /// Log an analytics event with validation and location data
  Future<void> logEvent(
    String eventName, {
    Map<String, Object?>? parameters,
    bool bypassValidation = false,
    bool includeLocation = true,
  }) async {
    if (!_isInitialized || !_analyticsEnabled) return;

    try {
      // Create a mutable copy of parameters
      final Map<String, Object?> eventParams = Map.from(parameters ?? {});

      if (includeLocation) {
        eventParams['timezone'] = DateTime.now().timeZoneName;
      }

      // Add a weak region hint derived from client locale if not already present.
      // PlatformDispatcher.locale is used as a lightweight proxy for region.
      try {
        final existingRegion = eventParams['region'];
        if (existingRegion == null) {
          final locale = ui.PlatformDispatcher.instance.locale;
          // locale.countryCode may be nullable; use it if present, otherwise fallback to languageCode.
          final region = (locale.countryCode?.isNotEmpty == true)
              ? locale.countryCode!
              : locale.languageCode;
          if (region.isNotEmpty) {
            eventParams['region'] = region;
          }
        }
      } catch (e) {
        // Non-fatal: platform might not expose locale in some test environments
        AppLogger.instance.d('Could not determine client locale for region',
            {'error': e.toString()});
      }

      // Add timestamp for all events
      eventParams['event_timestamp'] = DateTime.now().millisecondsSinceEpoch;

      // Validate event schema unless bypassed
      if (!bypassValidation) {
        final validation =
            _schemaRegistry.validateEvent(eventName, eventParams);
        if (!validation.isValid) {
          AppLogger.instance.w(
              'Event validation failed for $eventName: ${validation.errors.join(', ')}');
          // Continue with sanitized parameters
        }
      }

      // Sanitize parameters to remove PII
      final sanitizedParams = _sanitizeEventParameters(eventParams);

      // Log to all providers
      final futures = _providers.map((provider) async {
        try {
          await provider.logEvent(eventName, parameters: sanitizedParams);
        } catch (e) {
          AppLogger.instance.w(
              'Provider ${provider.runtimeType} failed to log event $eventName',
              {'error': e.toString()});
        }
      });

      await Future.wait(futures);

      if (kDebugMode) {
        AppLogger.instance.d(
            'Event logged: $eventName with ${sanitizedParams?.length ?? 0} parameters');
      }
    } catch (e) {
      AppLogger.instance
          .e('Failed to log event $eventName', {'error': e.toString()});
    }
  }

  /// Log a screen view event
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
    Map<String, Object?>? parameters,
  }) async {
    if (!_isInitialized || !_analyticsEnabled) return;

    final eventParams = <String, Object?>{
      'screen_name': screenName,
      if (screenClass != null) 'screen_class': screenClass,
      ...?parameters,
    };

    await logEvent('screen_view', parameters: eventParams);
  }

  /// Get Firebase Analytics instance for direct access when needed
  FirebaseAnalytics? get firebaseAnalytics {
    final firebaseProvider =
        _providers.whereType<FirebaseAnalyticsProvider>().firstOrNull;
    return firebaseProvider?.analytics;
  }

  /// Sanitize event parameters to remove potential PII
  Map<String, Object?>? _sanitizeEventParameters(
      Map<String, Object?>? parameters) {
    if (parameters == null) return null;

    final sanitized = <String, Object?>{};

    for (final entry in parameters.entries) {
      final key = entry.key.toLowerCase();
      final value = entry.value;

      // Skip parameters that might contain PII
      if (_isPotentiallyPII(key)) {
        AppLogger.instance.w('Skipping parameter that might contain PII: $key');
        continue;
      }

      // Sanitize string values
      if (value is String) {
        sanitized[entry.key] = _sanitizeStringValue(value);
      } else {
        sanitized[entry.key] = value;
      }
    }

    return sanitized;
  }

  /// Sanitize user properties to remove potential PII
  Map<String, String> _sanitizeUserProperties(Map<String, String> properties) {
    final sanitized = <String, String>{};

    for (final entry in properties.entries) {
      final key = entry.key.toLowerCase();

      // Skip properties that might contain PII
      if (_isPotentiallyPII(key)) {
        AppLogger.instance
            .w('Skipping user property that might contain PII: $key');
        continue;
      }

      sanitized[entry.key] = _sanitizeStringValue(entry.value);
    }

    return sanitized;
  }

  /// Check if a parameter name might contain PII
  bool _isPotentiallyPII(String key) {
    const piiKeywords = [
      'email',
      'phone',
      'name',
      'address',
      'ip',
      'ssn',
      'credit_card',
      'password',
      'token',
      'secret',
      'private',
      'personal',
      'id_number',
      'passport',
      'license',
      'birth',
      'age'
    ];

    return piiKeywords.any((keyword) => key.contains(keyword));
  }

  /// Sanitize string values to remove potential PII patterns
  String _sanitizeStringValue(String value) {
    // Remove potential email patterns
    String sanitized = value.replaceAll(
        RegExp(r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b'),
        '[EMAIL_REDACTED]');

    // Remove potential phone number patterns
    sanitized = sanitized.replaceAll(
        RegExp(r'\b\d{3}[-.]?\d{3}[-.]?\d{4}\b'), '[PHONE_REDACTED]');

    return sanitized;
  }

  /// Dispose of the analytics service
  void dispose() {
    _providers.clear();
    _isInitialized = false;
    AppLogger.instance.d('AnalyticsService disposed');
  }
}
