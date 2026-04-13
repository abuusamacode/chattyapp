import 'domain_analytics.dart';

class PointsAnalytics extends DomainAnalytics {
  PointsAnalytics() : super(domain: 'points');

  Future<void> logPointsPurchased({
    required String userId,
    required double amount,
    String? currency,
    int? points,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('points_purchased', parameters: {
      'user_id': userId,
      'amount': amount,
      if (currency != null) 'currency': currency,
      if (points != null) 'points': points,
      ...?additionalParams,
    });
  }

  Future<void> logPointsWithdrawn({
    required String userId,
    required double amount,
    String? status,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('points_withdrawn', parameters: {
      'user_id': userId,
      'amount': amount,
      if (status != null) 'status': status,
      ...?additionalParams,
    });
  }

  Future<void> logPointsTransaction({
    required String userId,
    required String transactionType,
    required double amount,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('points_transaction', parameters: {
      'user_id': userId,
      'transaction_type': transactionType,
      'amount': amount,
      ...?additionalParams,
    });
  }
}
