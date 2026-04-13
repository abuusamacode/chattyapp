import 'domain_analytics.dart';

class NotificationAnalytics extends DomainAnalytics {
  NotificationAnalytics() : super(domain: 'notification');

  Future<void> logNotificationSent({
    required String notificationType,
    required int targetCount,
    String? plan,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('notification_sent', parameters: {
      'notification_type': notificationType,
      'target_count': targetCount,
      if (plan != null) 'plan': plan,
      ...?additionalParams,
    });
  }

  Future<void> logNotificationOpened({
    required String notificationId,
    String? userId,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('notification_opened', parameters: {
      'notification_id': notificationId,
      if (userId != null) 'user_id': userId,
      ...?additionalParams,
    });
  }
}
