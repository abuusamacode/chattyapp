import 'domain_analytics.dart';

class TutorialAnalytics extends DomainAnalytics {
  TutorialAnalytics() : super(domain: 'tutorial');

  Future<void> logTutorialOpened({
    required String tutorialId,
    String? tutorialName,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('tutorial_opened', parameters: {
      'tutorial_id': tutorialId,
      if (tutorialName != null) 'tutorial_name': tutorialName,
      ...?additionalParams,
    });
  }

  Future<void> logTutorialCompleted({
    required String tutorialId,
    required int stepCount,
    int? completionTimeSeconds,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('tutorial_completed', parameters: {
      'tutorial_id': tutorialId,
      'step_count': stepCount,
      if (completionTimeSeconds != null)
        'completion_time_seconds': completionTimeSeconds,
      ...?additionalParams,
    });
  }

  Future<void> logTutorialStepViewed({
    required String tutorialId,
    required int stepNumber,
    required String userId,
    String? stepName,
    int? previousStep,
    int? totalSteps,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('tutorial_step_viewed', parameters: {
      'tutorial_id': tutorialId,
      'step_number': stepNumber,
      'user_id': userId,
      'viewed_at': DateTime.now().millisecondsSinceEpoch,
      if (stepName != null) 'step_name': stepName,
      if (previousStep != null) 'previous_step': previousStep,
      if (totalSteps != null) 'total_steps': totalSteps,
      ...?additionalParams,
    });
  }

  Future<void> logTutorialAbandoned({
    required String tutorialId,
    required int lastStep,
    required String userId,
    int? timeSpentSeconds,
    int? totalSteps,
    double? completionPercentage,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('tutorial_abandoned', parameters: {
      'tutorial_id': tutorialId,
      'last_step': lastStep,
      'user_id': userId,
      'abandoned_at': DateTime.now().millisecondsSinceEpoch,
      if (timeSpentSeconds != null) 'time_spent_seconds': timeSpentSeconds,
      if (totalSteps != null) 'total_steps': totalSteps,
      if (completionPercentage != null)
        'completion_percentage': completionPercentage,
      ...?additionalParams,
    });
  }
}
