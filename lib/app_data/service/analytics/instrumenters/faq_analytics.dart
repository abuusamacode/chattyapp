import 'domain_analytics.dart';

class FaqAnalytics extends DomainAnalytics {
  FaqAnalytics() : super(domain: 'faq');

  Future<void> logFaqReaction({
    required String faqId,
    required String reaction,
    String? userId,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('faq_reaction', parameters: {
      'faq_id': faqId,
      'reaction': reaction,
      if (userId != null) 'user_id': userId,
      ...?additionalParams,
    });
  }
}
