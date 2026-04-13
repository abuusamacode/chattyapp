import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import '../core/call_types.dart';

/// Production-safe structured logging for call system
/// PII redaction and release-safe configuration
/// Reference: https://docs.flutter.dev/testing/debugging#logging
/// Log levels
enum LogLevel {
  debug,
  info,
  warning,
  error,
}

class CallLogger {
  static CallLogger? _instance;
  static CallLogger get instance => _instance ??= CallLogger._();
  CallLogger._();

  static const String _tag = 'CallSystem';
  static const int _maxLogLength = 1000;

  /// Log debug message (only in debug builds)
  void debug(String message, [Map<String, dynamic>? context]) {
    if (kDebugMode) {
      _log(LogLevel.debug, message, context);
    }
  }

  /// Log info message
  void info(String message, [Map<String, dynamic>? context]) {
    _log(LogLevel.info, message, context);
  }

  /// Log warning message
  void warning(String message, [Map<String, dynamic>? context]) {
    _log(LogLevel.warning, message, context);
  }

  /// Log error message with optional exception and stack trace
  void error(String message,
      [Object? exception,
      StackTrace? stackTrace,
      Map<String, dynamic>? context]) {
    final errorContext = <String, dynamic>{
      if (context != null) ...context,
      if (exception != null) 'exception': exception.toString(),
      if (stackTrace != null) 'stackTrace': _sanitizeStackTrace(stackTrace),
    };
    _log(LogLevel.error, message, errorContext);
  }

  /// Log call state transition
  void logStateTransition(CallState from, CallState to, CallEvent event,
      {String? callId}) {
    info('State transition: $from → $to', {
      'event': event.toString(),
      'callId': _sanitizeCallId(callId),
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  /// Log call metrics
  void logCallMetrics(CallMetrics metrics) {
    info('Call completed', {
      'callId': _sanitizeCallId(metrics.callId),
      'duration': metrics.duration,
      'callType': metrics.callType.toString(),
      'direction': metrics.direction.toString(),
      'endReason': metrics.endReason?.toString(),
      'quality': metrics.quality?.toString(),
      'participantCount': metrics.participantCount,
      'errorCount': metrics.errors.length,
    });
  }

  /// Log platform integration events
  void logPlatformEvent(String platform, String event,
      {Map<String, dynamic>? context}) {
    info('Platform event: $platform.$event', {
      if (context != null) ...context,
      'platform': platform,
      'event': event,
    });
  }

  /// Log media events
  void logMediaEvent(String event, MediaStreamType type,
      {Map<String, dynamic>? context}) {
    info('Media event: $event', {
      'mediaType': type.toString(),
      if (context != null) ...context,
    });
  }

  /// Log network events
  void logNetworkEvent(String event, NetworkState state,
      {Map<String, dynamic>? context}) {
    info('Network event: $event', {
      'networkState': state.toString(),
      if (context != null) ...context,
    });
  }

  /// Core logging method with structured output
  void _log(LogLevel level, String message, [Map<String, dynamic>? context]) {
    final timestamp = DateTime.now().toIso8601String();
    final levelStr = level.name.toUpperCase();
    final sanitizedMessage = _sanitizeMessage(message);
    final sanitizedContext = context != null ? _sanitizeContext(context) : null;

    // Format log entry
    final logEntry = '[$timestamp] [$_tag] [$levelStr] $sanitizedMessage';
    final contextStr =
        sanitizedContext != null ? ' | Context: $sanitizedContext' : '';
    final fullLog = (logEntry + contextStr).length > _maxLogLength
        ? '${(logEntry + contextStr).substring(0, _maxLogLength)}...'
        : logEntry + contextStr;

    // Output based on level and platform
    switch (level) {
      case LogLevel.debug:
        dev.log(fullLog, name: _tag, level: 500);
        break;
      case LogLevel.info:
        dev.log(fullLog, name: _tag, level: 800);
        break;
      case LogLevel.warning:
        dev.log(fullLog, name: _tag, level: 900);
        break;
      case LogLevel.error:
        dev.log(fullLog, name: _tag, level: 1000);
        if (!kDebugMode) {
          // In release builds, also send to crash reporting
          _reportToCrashlytics(level, sanitizedMessage, sanitizedContext);
        }
        break;
    }
  }

  /// Sanitize message to remove PII
  String _sanitizeMessage(String message) {
    // Remove phone numbers (basic pattern)
    String sanitized =
        message.replaceAll(RegExp(r'\+?[\d\s\-\(\)]{10,}'), '[PHONE]');

    // Remove email addresses
    sanitized =
        sanitized.replaceAll(RegExp(r'[\w\.-]+@[\w\.-]+\.\w+'), '[EMAIL]');

    // Remove potential user IDs (long alphanumeric strings)
    sanitized =
        sanitized.replaceAll(RegExp(r'\b[a-zA-Z0-9]{20,}\b'), '[USER_ID]');

    return sanitized;
  }

  /// Sanitize context map to remove PII
  Map<String, dynamic> _sanitizeContext(Map<String, dynamic> context) {
    final sanitized = <String, dynamic>{};

    for (final entry in context.entries) {
      final key = entry.key;
      final value = entry.value;

      // Skip sensitive keys entirely
      if (_isSensitiveKey(key)) {
        sanitized[key] = '[REDACTED]';
        continue;
      }

      // Sanitize string values
      if (value is String) {
        sanitized[key] = _sanitizeMessage(value);
      } else {
        sanitized[key] = value;
      }
    }

    return sanitized;
  }

  /// Check if key contains sensitive information
  bool _isSensitiveKey(String key) {
    final sensitiveKeys = [
      'phone',
      'phoneNumber',
      'email',
      'password',
      'token',
      'secret',
      'userId',
      'contactId',
      'profileUrl',
      'avatar',
      'name',
      'displayName'
    ];

    final lowerKey = key.toLowerCase();
    return sensitiveKeys.any((sensitive) => lowerKey.contains(sensitive));
  }

  /// Sanitize call ID to show only last 4 characters
  String? _sanitizeCallId(String? callId) {
    if (callId == null || callId.length <= 4) return callId;
    return '***${callId.substring(callId.length - 4)}';
  }

  /// Sanitize stack trace to remove file paths
  String _sanitizeStackTrace(StackTrace stackTrace) {
    final trace = stackTrace.toString();
    // Remove file paths, keep only method names and line numbers
    return trace.replaceAll(RegExp(r'file:///[^\s]+/'), '');
  }

  /// Report to crash reporting service (placeholder)
  void _reportToCrashlytics(
      LogLevel level, String message, Map<String, dynamic>? context) {
    // In a real implementation, this would send to Firebase Crashlytics or Sentry
    // FirebaseCrashlytics.instance.recordError(message, null, fatal: level == LogLevel.error);
  }

  /// Create breadcrumb for debugging
  void breadcrumb(String action, {Map<String, dynamic>? data}) {
    if (kDebugMode) {
      debug('Breadcrumb: $action', data);
    }
    // In production, this would add to crash reporting breadcrumbs
  }

  /// Log performance metrics
  void performance(String operation, Duration duration,
      {Map<String, dynamic>? context}) {
    info('Performance: $operation took ${duration.inMilliseconds}ms', {
      'operation': operation,
      'durationMs': duration.inMilliseconds,
      if (context != null) ...context,
    });
  }
}

/// Extension for easy logging from any class
extension CallLoggerExtension on Object {
  CallLogger get logger => CallLogger.instance;
}
