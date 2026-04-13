import 'dart:io';
import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Enhanced logger configuration with file output and release-safe settings
/// Integrates with existing CallLogger for consistent logging across the app
class AppLogger {
  static AppLogger? _instance;
  static AppLogger get instance => _instance ??= AppLogger._();
  AppLogger._();

  static const String _tag = 'Chattick';
  static const int _maxLogLength = 1000;
  static bool _isInitialized = false;
  static Directory? _logDirectory;

  /// Initialize logger with file output configuration
  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Set up log directory for error file output in release
      if (!kDebugMode) {
        final appDir = await getApplicationDocumentsDirectory();
        _logDirectory = Directory('${appDir.path}/logs');
        if (!await _logDirectory!.exists()) {
          await _logDirectory!.create(recursive: true);
        }
      }
      _isInitialized = true;
    } catch (e) {
      // Fallback if directory creation fails
      dev.log('Failed to initialize logger: $e', name: _tag);
    }
  }

  /// Debug logging (only in debug builds)
  void d(String message, [Map<String, dynamic>? context]) {
    if (kDebugMode) {
      _log(LogLevel.debug, message, context);
    }
  }

  /// Info logging
  void i(String message, [Map<String, dynamic>? context]) {
    _log(LogLevel.info, message, context);
  }

  /// Warning logging
  void w(String message, [Map<String, dynamic>? context]) {
    _log(LogLevel.warning, message, context);
  }

  /// Error logging with optional exception and file output
  void e(String message,
      [Object? exception,
      StackTrace? stackTrace,
      Map<String, dynamic>? context]) {
    final errorContext = <String, dynamic>{
      if (context != null) ...context,
      if (exception != null) 'exception': exception.toString(),
      if (stackTrace != null) 'stackTrace': _sanitizeStackTrace(stackTrace),
    };
    _log(LogLevel.error, message, errorContext);

    // Write errors to file in release builds
    if (!kDebugMode && _logDirectory != null) {
      _writeErrorToFile(message, exception, stackTrace, errorContext);
    }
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

    // Output based on level and build mode
    switch (level) {
      case LogLevel.debug:
        if (kDebugMode) {
          dev.log(fullLog, name: _tag, level: 500);
        }
        break;
      case LogLevel.info:
        if (kDebugMode) {
          dev.log(fullLog, name: _tag, level: 800);
        }
        break;
      case LogLevel.warning:
        if (kDebugMode) {
          dev.log(fullLog, name: _tag, level: 900);
        }
        break;
      case LogLevel.error:
        dev.log(fullLog, name: _tag, level: 1000);
        break;
    }
  }

  /// Write error logs to file in release builds
  Future<void> _writeErrorToFile(String message, Object? exception,
      StackTrace? stackTrace, Map<String, dynamic>? context) async {
    try {
      if (_logDirectory == null) return;

      final now = DateTime.now();
      final dateStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final logFile = File('${_logDirectory!.path}/errors_$dateStr.log');

      final logEntry = [
        '${now.toIso8601String()} [ERROR] $message',
        if (exception != null) 'Exception: $exception',
        if (stackTrace != null)
          'StackTrace: ${_sanitizeStackTrace(stackTrace)}',
        if (context != null) 'Context: $context',
        '---',
      ].join('\n');

      await logFile.writeAsString('$logEntry\n', mode: FileMode.append);

      // Cleanup old log files (keep last 7 days)
      _cleanupOldLogs();
    } catch (e) {
      // Don't throw on log file errors
      dev.log('Failed to write error to file: $e', name: _tag);
    }
  }

  /// Clean up log files older than 7 days
  void _cleanupOldLogs() async {
    try {
      if (_logDirectory == null) return;

      final cutoffDate = DateTime.now().subtract(const Duration(days: 7));
      final files = await _logDirectory!.list().toList();

      for (final file in files) {
        if (file is File && file.path.contains('errors_')) {
          final stat = await file.stat();
          if (stat.modified.isBefore(cutoffDate)) {
            await file.delete();
          }
        }
      }
    } catch (e) {
      // Ignore cleanup errors
    }
  }

  /// Sanitize message to remove PII
  String _sanitizeMessage(String message) {
    String sanitized = message
        .replaceAll(RegExp(r'\+?[\d\s\-\(\)]{10,}'), '[PHONE]')
        .replaceAll(RegExp(r'[\w\.-]+@[\w\.-]+\.\w+'), '[EMAIL]')
        .replaceAll(RegExp(r'\b[a-zA-Z0-9]{20,}\b'), '[USER_ID]');
    return sanitized;
  }

  /// Sanitize context map to remove PII
  Map<String, dynamic> _sanitizeContext(Map<String, dynamic> context) {
    final sanitized = <String, dynamic>{};

    for (final entry in context.entries) {
      final key = entry.key;
      final value = entry.value;

      if (_isSensitiveKey(key)) {
        sanitized[key] = '[REDACTED]';
        continue;
      }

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

  /// Sanitize stack trace to remove file paths
  String _sanitizeStackTrace(StackTrace stackTrace) {
    final trace = stackTrace.toString();
    return trace.replaceAll(RegExp(r'file:///[^\s]+/'), '');
  }
}

/// Log levels for consistency
enum LogLevel {
  debug,
  info,
  warning,
  error,
}

/// Extension for easy logging from any class
extension AppLoggerExtension on Object {
  AppLogger get logger => AppLogger.instance;
}
