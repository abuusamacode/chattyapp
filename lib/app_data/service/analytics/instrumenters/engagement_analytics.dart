import 'domain_analytics.dart';

/// Analytics instrumenter for user engagement events (Phase 5)
class EngagementAnalytics extends DomainAnalytics {
  EngagementAnalytics() : super(domain: 'engagement');

  /// Log screen view started
  Future<void> logScreenViewStarted({
    required String screenName,
    required int startedAt,
    String? screenClass,
    String? sessionId,
    String? previousScreen,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('screen_view_started', parameters: {
      'screen_name': screenName,
      'started_at': startedAt,
      if (screenClass != null) 'screen_class': screenClass,
      if (sessionId != null) 'session_id': sessionId,
      if (previousScreen != null) 'previous_screen': previousScreen,
      ...?additionalParams,
    });
  }

  /// Log screen view ended with duration
  Future<void> logScreenViewEnded({
    required String screenName,
    required int endedAt,
    required int durationSeconds,
    String? screenClass,
    String? sessionId,
    String? nextScreen,
    int? interactionCount,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('screen_view_ended', parameters: {
      'screen_name': screenName,
      'ended_at': endedAt,
      'duration_seconds': durationSeconds,
      if (screenClass != null) 'screen_class': screenClass,
      if (sessionId != null) 'session_id': sessionId,
      if (nextScreen != null) 'next_screen': nextScreen,
      if (interactionCount != null) 'interaction_count': interactionCount,
      ...?additionalParams,
    });
  }

  /// Log feature interaction
  Future<void> logFeatureInteraction({
    required String featureName,
    required String interactionType, // 'tap', 'swipe', 'long_press', etc.
    required int interactedAt,
    String? screenName,
    String? sessionId,
    String? featureContext,
    String? interactionValue,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('feature_interaction', parameters: {
      'feature_name': featureName,
      'interaction_type': interactionType,
      'interacted_at': interactedAt,
      if (screenName != null) 'screen_name': screenName,
      if (sessionId != null) 'session_id': sessionId,
      if (featureContext != null) 'feature_context': featureContext,
      if (interactionValue != null) 'interaction_value': interactionValue,
      ...?additionalParams,
    });
  }

  /// Log session quality metrics
  Future<void> logSessionQuality({
    required String sessionId,
    required int durationSeconds,
    required int screenViewsCount,
    required int interactionsCount,
    required int recordedAt,
    int? uniqueScreensCount,
    int? errorCount,
    bool? crashOccurred,
    double? qualityScore,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('session_quality', parameters: {
      'session_id': sessionId,
      'duration_seconds': durationSeconds,
      'screen_views_count': screenViewsCount,
      'interactions_count': interactionsCount,
      'recorded_at': recordedAt,
      if (uniqueScreensCount != null)
        'unique_screens_count': uniqueScreensCount,
      if (errorCount != null) 'error_count': errorCount,
      if (crashOccurred != null) 'crash_occurred': crashOccurred,
      if (qualityScore != null) 'quality_score': qualityScore,
      ...?additionalParams,
    });
  }

  /// Log daily active user ping
  Future<void> logDauPing({
    required String date, // Format: YYYY-MM-DD
    required int pingTimestamp,
    int? sessionCount,
    bool? firstSessionToday,
    String? userType,
    String? platform,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('dau_ping', parameters: {
      'date': date,
      'ping_timestamp': pingTimestamp,
      if (sessionCount != null) 'session_count': sessionCount,
      if (firstSessionToday != null) 'first_session_today': firstSessionToday,
      if (userType != null) 'user_type': userType,
      if (platform != null) 'platform': platform,
      ...?additionalParams,
    });
  }

  /// Log engagement screen views (for backward compatibility)
  Future<void> logEngagementScreenView(String screenName,
      {Map<String, Object?>? parameters}) async {
    await logScreenView(
      screenName,
      screenClass: 'EngagementScreen',
      parameters: parameters,
    );
  }
}
