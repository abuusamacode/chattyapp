import 'domain_analytics.dart';

class SessionAnalytics extends DomainAnalytics {
  SessionAnalytics() : super(domain: 'session');

  Future<void> logSessionStarted(
      {required String userId, Map<String, Object?>? additionalParams}) async {
    await logEvent('session_started', parameters: {
      'user_id': userId,
      ...?additionalParams,
    });
  }

  Future<void> logSessionEnded(
      {required String userId,
      int? durationSeconds,
      Map<String, Object?>? additionalParams}) async {
    await logEvent('session_ended', parameters: {
      'user_id': userId,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      ...?additionalParams,
    });
  }
}
