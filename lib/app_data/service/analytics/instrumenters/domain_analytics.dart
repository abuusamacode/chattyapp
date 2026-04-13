import '../analytics_service.dart';

/// Base class for domain-specific analytics instrumenters
abstract class DomainAnalytics {
  final AnalyticsService _analyticsService;
  final String domain;

  DomainAnalytics({
    required this.domain,
    AnalyticsService? analyticsService,
  }) : _analyticsService = analyticsService ?? AnalyticsService.instance;

  /// Log an event within this domain
  Future<void> logEvent(
    String eventName, {
    Map<String, Object?>? parameters,
    bool bypassValidation = false,
  }) async {
    await _analyticsService.logEvent(
      eventName,
      parameters: parameters,
      bypassValidation: bypassValidation,
    );
  }

  /// Log a screen view within this domain
  Future<void> logScreenView(
    String screenName, {
    String? screenClass,
    Map<String, Object?>? parameters,
  }) async {
    await _analyticsService.logScreenView(
      screenName: screenName,
      screenClass: screenClass,
      parameters: {
        'domain': domain,
        ...?parameters,
      },
    );
  }
}
