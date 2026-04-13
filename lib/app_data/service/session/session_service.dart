import 'dart:developer';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chattik/app_data/service/multi_device_sync_service.dart';
import 'package:chattik/app_data/service/unique_id_generator/unique_id_generator_service.dart';

/// Exception thrown when session registration fails due to device limit reached.
class SessionLimitExceededException implements Exception {
  final String message;
  SessionLimitExceededException(this.message);

  @override
  String toString() => message;
}

/// SessionService calls server callables to register/end sessions so the backend
/// can enforce allowed concurrent devices.
///
/// Enhanced with:
/// - Persistent session IDs across app restarts
/// - Robust session ending with success/failure reporting
/// - Retry queue for failed session endings
class SessionService {
  SessionService._internal();
  static final SessionService _instance = SessionService._internal();
  static SessionService get instance => _instance;

  final FirebaseFunctions _functions =
      FirebaseFunctions.instanceFor(region: 'us-central1');

  String _sessionId = '';

  // SharedPreferences keys
  static const String _sessionIdKey = 'sessionId';
  static const String _failedSessionsKey = 'failedSessions';

  /// Ensure there is a stable session id for this device.
  /// Session ID is persisted and reused across app restarts.
  Future<String> _ensureSessionId() async {
    if (_sessionId.isNotEmpty) return _sessionId;

    // Try to load persisted session ID first
    try {
      final prefs = await SharedPreferences.getInstance();
      final persistedId = prefs.getString(_sessionIdKey);
      if (persistedId != null && persistedId.isNotEmpty) {
        _sessionId = persistedId;
        log('Loaded persisted session ID: $_sessionId');
        return _sessionId;
      }
    } catch (e) {
      log('⚠️ Failed to load persisted session ID: $e');
    }

    // Generate new session ID
    // Prefer MultiDeviceSyncService device id if available for consistency
    final deviceId = MultiDeviceSyncService.instance.currentDeviceId;
    if (deviceId != null && deviceId.isNotEmpty) {
      _sessionId = deviceId;
    } else {
      // Fallback to a generated short id
      _sessionId = UniqueIdGeneratorService().generateId(length: 12);
    }

    // Persist the new session ID
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_sessionIdKey, _sessionId);
      log('Generated and persisted new session ID: $_sessionId');
    } catch (e) {
      log('⚠️ Failed to persist session ID: $e');
    }

    return _sessionId;
  }

  /// Clear the persisted session ID. Call this during logout.
  Future<void> clearSessionId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_sessionIdKey);
      _sessionId = '';
      log('✓ Cleared persisted session ID');
    } catch (e) {
      log('⚠️ Failed to clear persisted session ID: $e');
    }
  }

  /// Persist a session ID that failed to end for later retry.
  Future<void> persistFailedSessionEnd(String sessionId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final failed = prefs.getStringList(_failedSessionsKey) ?? [];
      if (!failed.contains(sessionId)) {
        failed.add(sessionId);
        await prefs.setStringList(_failedSessionsKey, failed);
        log('⚠️ Queued failed session for retry: $sessionId');
      }
    } catch (e) {
      log('⚠️ Failed to persist failed session: $e');
    }
  }

  /// Retry ending sessions that previously failed.
  /// Call this on app startup or when network becomes available.
  Future<void> retryFailedSessionEndings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final failed = prefs.getStringList(_failedSessionsKey) ?? [];

      if (failed.isEmpty) return;

      log('Retrying ${failed.length} failed session endings...');
      final stillFailed = <String>[];

      for (final sessionId in failed) {
        final success = await _endSession(sessionId);
        if (!success) {
          stillFailed.add(sessionId);
        }
      }

      // Update the failed list with only those that still failed
      await prefs.setStringList(_failedSessionsKey, stillFailed);

      if (stillFailed.isEmpty) {
        log('✓ All failed sessions successfully ended');
      } else {
        log('⚠️ ${stillFailed.length} sessions still failed to end');
      }
    } catch (e) {
      log('⚠️ Error during retry of failed sessions: $e');
    }
  }

  /// Check if an exception is a session limit exceeded error.
  static bool _isSessionLimitError(dynamic error) {
    if (error is FirebaseFunctionsException) {
      return error.code == 'resource-exhausted' &&
          error.message?.contains('session limit') == true;
    }
    return error.toString().contains('resource-exhausted') &&
        error.toString().contains('session limit');
  }

  /// Call the registerSession callable. Throws SessionLimitExceededException if session limit reached.
  Future<void> registerSessionIfNeeded() async {
    try {
      final sessionId = await _ensureSessionId();
      final callable = _functions.httpsCallable('registerSession');
      // Increased timeout for better reliability on slow networks
      await callable.call({
        'sessionId': sessionId,
        'deviceInfo': {
          'deviceId': sessionId,
          'platform': defaultTargetPlatform.name,
        }
      }).timeout(const Duration(seconds: 10));
      log('✓ Session registered: $sessionId');
    } on FirebaseFunctionsException catch (e) {
      // Check if this is a session limit error
      if (_isSessionLimitError(e)) {
        log('❌ Session limit reached: ${e.toString()}');
        throw SessionLimitExceededException(
          'Device/session limit reached. Sign out from another device first.',
        );
      }
      // Other Cloud Functions errors are non-fatal, just log them
      log('⚠️ Failed to register session: ${e.toString()}');
    } catch (e) {
      // Keep logs concise and avoid printing the full stack for other errors
      log('⚠️ Failed to register session: ${e.toString()}');
    }
  }

  /// Internal method to end a specific session.
  /// Returns true if successful, false otherwise.
  Future<bool> _endSession(String sessionId) async {
    try {
      final callable = _functions.httpsCallable('endSession');
      // Increased timeout for better reliability
      await callable
          .call({'sessionId': sessionId}).timeout(const Duration(seconds: 10));
      log('✓ Session ended: $sessionId');
      return true;
    } catch (e) {
      log('⚠️ Failed to end session $sessionId: ${e.toString()}');
      return false;
    }
  }

  /// End the current session on the server.
  /// Returns true if successful, false if failed (should be retried later).
  Future<bool> endSessionIfNeeded() async {
    try {
      final sessionId = await _ensureSessionId();
      return await _endSession(sessionId);
    } catch (e) {
      log('⚠️ Failed to end session: ${e.toString()}');
      return false;
    }
  }
}
