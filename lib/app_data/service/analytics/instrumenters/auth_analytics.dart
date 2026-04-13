import 'domain_analytics.dart';

/// Analytics instrumenter for authentication events
class AuthAnalytics extends DomainAnalytics {
  AuthAnalytics() : super(domain: 'auth');

  /// Log successful user login
  Future<void> logLoginSuccess({
    required String method,
    String? userType,
    int? attemptNumber,
    String? sessionId,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('login_success', parameters: {
      'method': method,
      if (userType != null) 'user_type': userType,
      if (attemptNumber != null) 'attempt_number': attemptNumber,
      if (sessionId != null) 'session_id': sessionId,
      ...?additionalParams,
    });
  }

  /// Log failed login attempt
  Future<void> logLoginFailed({
    required String method,
    required String errorCode,
    String? errorMessage,
    int? attemptNumber,
    String? sessionId,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('login_failed', parameters: {
      'method': method,
      'error_code': errorCode,
      if (errorMessage != null) 'error_message': errorMessage,
      if (attemptNumber != null) 'attempt_number': attemptNumber,
      if (sessionId != null) 'session_id': sessionId,
      ...?additionalParams,
    });
  }

  /// Log user signup
  Future<void> logSignup({
    required String method,
    String? userType,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('signup', parameters: {
      'method': method,
      if (userType != null) 'user_type': userType,
      ...?additionalParams,
    });
  }

  /// Log user logout
  Future<void> logLogout({
    int? sessionDurationSeconds,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('logout', parameters: {
      if (sessionDurationSeconds != null)
        'session_duration': sessionDurationSeconds,
      ...?additionalParams,
    });
  }

  /// Log 2FA enabled
  Future<void> log2faEnabled({
    required String method,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('2fa_enabled', parameters: {
      'method': method,
      ...?additionalParams,
    });
  }

  /// Log 2FA disabled
  Future<void> log2faDisabled({
    required String method,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('2fa_disabled', parameters: {
      'method': method,
      ...?additionalParams,
    });
  }

  /// Log account lockout
  Future<void> logAccountLockout({
    required String reason,
    int? lockoutDurationSeconds,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('account_lockout', parameters: {
      'reason': reason,
      if (lockoutDurationSeconds != null)
        'lockout_duration_seconds': lockoutDurationSeconds,
      ...?additionalParams,
    });
  }

  /// Log password reset requested
  Future<void> logPasswordResetRequested({
    required String requestMethod,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('password_reset_requested', parameters: {
      'request_method': requestMethod,
      ...?additionalParams,
    });
  }

  /// Log authentication screen views
  Future<void> logAuthScreenView(String screenName,
      {Map<String, Object?>? parameters}) async {
    await logScreenView(
      screenName,
      screenClass: 'AuthScreen',
      parameters: parameters,
    );
  }
}
