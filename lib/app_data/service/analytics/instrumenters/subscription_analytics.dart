import 'domain_analytics.dart';

/// Analytics instrumenter for subscription events
class SubscriptionAnalytics extends DomainAnalytics {
  SubscriptionAnalytics() : super(domain: 'subscription');

  /// Log subscription started
  Future<void> logSubscriptionStarted({
    required String planId,
    required int durationMonths,
    required double amount,
    required String currency,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('subscription_started', parameters: {
      'plan_id': planId,
      'duration_months': durationMonths,
      'amount': amount,
      'currency': currency,
      ...?additionalParams,
    });
  }

  /// Log subscription renewed
  Future<void> logSubscriptionRenewed({
    required String planId,
    required int durationMonths,
    required double amount,
    required String currency,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('subscription_renewed', parameters: {
      'plan_id': planId,
      'duration_months': durationMonths,
      'amount': amount,
      'currency': currency,
      ...?additionalParams,
    });
  }

  /// Log subscription canceled
  Future<void> logSubscriptionCanceled({
    required String planId,
    String? reason,
    String? cancellationMethod,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('subscription_canceled', parameters: {
      'plan_id': planId,
      if (reason != null) 'reason': reason,
      if (cancellationMethod != null) 'cancellation_method': cancellationMethod,
      ...?additionalParams,
    });
  }

  /// Log subscription upgrade
  Future<void> logSubscriptionUpgraded({
    required String fromPlanId,
    required String toPlanId,
    required double priceDifference,
    required String currency,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent(
      'subscription_upgraded',
      parameters: {
        'from_plan_id': fromPlanId,
        'to_plan_id': toPlanId,
        'price_difference': priceDifference,
        'currency': currency,
        ...?additionalParams,
      },
    );
  }

  /// Log subscription downgrade
  Future<void> logSubscriptionDowngraded({
    required String fromPlanId,
    required String toPlanId,
    required double priceDifference,
    required String currency,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent(
      'subscription_downgraded',
      parameters: {
        'from_plan_id': fromPlanId,
        'to_plan_id': toPlanId,
        'price_difference': priceDifference,
        'currency': currency,
        ...?additionalParams,
      },
    );
  }

  /// Log subscription screen views
  Future<void> logSubscriptionScreenView(String screenName,
      {Map<String, Object?>? parameters}) async {
    await logScreenView(
      screenName,
      screenClass: 'SubscriptionScreen',
      parameters: parameters,
    );
  }
}
