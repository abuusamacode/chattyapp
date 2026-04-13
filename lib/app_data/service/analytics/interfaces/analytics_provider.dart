import 'dart:async';

/// Abstract interface for analytics providers
abstract class AnalyticsProvider {
  /// Initialize the analytics provider
  Future<void> initialize();

  /// Set the user ID for analytics
  Future<void> setUserId(String? userId);

  /// Set user properties
  Future<void> setUserProperties(Map<String, String> properties);

  /// Log an analytics event
  Future<void> logEvent(String eventName, {Map<String, Object?>? parameters});

  /// Dispose of the provider
  void dispose();
}
