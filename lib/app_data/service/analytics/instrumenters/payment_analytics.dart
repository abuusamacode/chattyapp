import 'domain_analytics.dart';

/// Analytics instrumenter for payment events
class PaymentAnalytics extends DomainAnalytics {
  PaymentAnalytics() : super(domain: 'payment');

  /// Log payment initiation
  Future<void> logPaymentInitiated({
    required double amount,
    required String currency,
    required String paymentMethod,
    String? transactionId,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('payment_initiated', parameters: {
      'amount': amount,
      'currency': currency,
      'payment_method': paymentMethod,
      if (transactionId != null) 'transaction_id': transactionId,
      ...?additionalParams,
    });
  }

  /// Log successful payment
  Future<void> logPaymentSuccess({
    required double amount,
    required String currency,
    required String paymentMethod,
    required String transactionId,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('payment_success', parameters: {
      'amount': amount,
      'currency': currency,
      'payment_method': paymentMethod,
      'transaction_id': transactionId,
      ...?additionalParams,
    });
  }

  /// Log failed payment
  Future<void> logPaymentFailed({
    required double amount,
    required String currency,
    required String paymentMethod,
    required String errorCode,
    String? errorMessage,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('payment_failed', parameters: {
      'amount': amount,
      'currency': currency,
      'payment_method': paymentMethod,
      'error_code': errorCode,
      if (errorMessage != null) 'error_message': errorMessage,
      ...?additionalParams,
    });
  }

  /// Log refund issued
  Future<void> logRefundIssued({
    required double amount,
    required String currency,
    required String transactionId,
    String? reason,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('refund_issued', parameters: {
      'amount': amount,
      'currency': currency,
      'transaction_id': transactionId,
      if (reason != null) 'reason': reason,
      ...?additionalParams,
    });
  }

  /// Log payment method added
  Future<void> logPaymentMethodAdded({
    required String paymentMethodType,
    bool? isPrimary,
    String? accountProvider,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('payment_method_added', parameters: {
      'payment_method_type': paymentMethodType,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (accountProvider != null) 'account_provider': accountProvider,
      ...?additionalParams,
    });
  }

  /// Log payment method updated
  Future<void> logPaymentMethodUpdated({
    required String paymentMethodType,
    bool? isPrimary,
    String? accountProvider,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('payment_method_updated', parameters: {
      'payment_method_type': paymentMethodType,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (accountProvider != null) 'account_provider': accountProvider,
      ...?additionalParams,
    });
  }

  /// Log payment method deleted
  Future<void> logPaymentMethodDeleted({
    required String paymentMethodType,
    bool? wasPrimary,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('payment_method_deleted', parameters: {
      'payment_method_type': paymentMethodType,
      if (wasPrimary != null) 'was_primary': wasPrimary,
      ...?additionalParams,
    });
  }

  /// Log payment screen views
  Future<void> logPaymentScreenView(String screenName,
      {Map<String, Object?>? parameters}) async {
    await logScreenView(
      screenName,
      screenClass: 'PaymentScreen',
      parameters: parameters,
    );
  }
}
