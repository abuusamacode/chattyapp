import 'domain_analytics.dart';

class SupportAnalytics extends DomainAnalytics {
  SupportAnalytics() : super(domain: 'support');

  Future<void> logSupportTicketCreated({
    required String ticketId,
    required String category,
    String? priority,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('support_ticket_created', parameters: {
      'ticket_id': ticketId,
      'category': category,
      if (priority != null) 'priority': priority,
      ...?additionalParams,
    });
  }

  Future<void> logSupportTicketResolved({
    required String ticketId,
    required int responseTimeHours,
    int? satisfactionRating,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('support_ticket_resolved', parameters: {
      'ticket_id': ticketId,
      'response_time_hours': responseTimeHours,
      if (satisfactionRating != null) 'satisfaction_rating': satisfactionRating,
      ...?additionalParams,
    });
  }
}
