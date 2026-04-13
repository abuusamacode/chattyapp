import 'domain_analytics.dart';

/// Analytics instrumenter for app lifecycle events
class AppLifecycleAnalytics extends DomainAnalytics {
  AppLifecycleAnalytics() : super(domain: 'app_lifecycle');

  /// Log app opened (brought to foreground)
  Future<void> logAppOpened({
    required String userId,
    required String sessionId,
    String? previousState,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('app_opened', parameters: {
      'user_id': userId,
      'session_id': sessionId,
      'opened_at': DateTime.now().millisecondsSinceEpoch,
      if (previousState != null) 'previous_state': previousState,
      ...?additionalParams,
    });
  }

  /// Log app moved to background
  Future<void> logAppBackgrounded({
    required String userId,
    String? sessionId,
    int? sessionDurationSeconds,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('app_backgrounded', parameters: {
      'user_id': userId,
      'backgrounded_at': DateTime.now().millisecondsSinceEpoch,
      if (sessionId != null) 'session_id': sessionId,
      if (sessionDurationSeconds != null)
        'session_duration_seconds': sessionDurationSeconds,
      ...?additionalParams,
    });
  }

  /// Log app closed/terminated
  Future<void> logAppClosed({
    required String userId,
    String? sessionId,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('app_closed', parameters: {
      'user_id': userId,
      'closed_at': DateTime.now().millisecondsSinceEpoch,
      if (sessionId != null) 'session_id': sessionId,
      ...?additionalParams,
    });
  }
}
