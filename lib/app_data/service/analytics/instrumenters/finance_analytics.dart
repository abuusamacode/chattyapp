import 'domain_analytics.dart';

class FinanceAnalytics extends DomainAnalytics {
  FinanceAnalytics() : super(domain: 'finance');

  Future<void> logRevenueRecorded({
    required double amount,
    required String currency,
    String? source,
    String? planId,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('revenue_recorded', parameters: {
      'amount': amount,
      'currency': currency,
      if (source != null) 'source': source,
      if (planId != null) 'plan_id': planId,
      ...?additionalParams,
    });
  }

  Future<void> logProfitReported({
    required String period,
    double? netProfit,
    double? operatingCosts,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('profit_reported', parameters: {
      'period': period,
      if (netProfit != null) 'net_profit': netProfit,
      if (operatingCosts != null) 'operating_costs': operatingCosts,
      ...?additionalParams,
    });
  }
}
