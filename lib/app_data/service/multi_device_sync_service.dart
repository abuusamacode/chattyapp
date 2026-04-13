import 'dart:async';
import 'dart:developer';
import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:chattik/app_data/service/fcm/fcm_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:chattik/app_data/service/call/integrations/notification_integration.dart';

/// Service to handle multi-device synchronization for calls
/// Ensures that when a user answers/declines a call on one device,
/// all other devices stop ringing immediately
class MultiDeviceSyncService {
  static final MultiDeviceSyncService _instance =
      MultiDeviceSyncService._internal();
  factory MultiDeviceSyncService() => _instance;
  MultiDeviceSyncService._internal();

  static MultiDeviceSyncService get instance => _instance;

  final FirebaseDatabase _realTimeDb = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );
  final FCMService _fcmService = FCMService.instance;

  // Device session management
  String? _currentDeviceId;
  final Map<String, StreamSubscription> _syncListeners = {};
  Timer? _heartbeatTimer;
  Timer? _cleanupTimer;

  // Production monitoring
  int _syncEventsProcessed = 0;
  int _syncEventsFailed = 0;
  DateTime? _lastSyncEventTime;
  bool _isHealthy = true;

  /// Initialize multi-device sync service with production error handling
  Future<void> initialize() async {
    try {
      _currentDeviceId = await _generateDeviceId();
      await _registerDeviceSession();
      _startHeartbeat();
      _setupSyncListeners();
      _startPeriodicCleanup();

      // Subscribe to FCM call sync messages
      _fcmService.setMultiDeviceSyncCallback(handleFCMSyncMessage);

      _isHealthy = true;
      log('MultiDeviceSyncService initialized with device ID: $_currentDeviceId');
    } catch (e) {
      _isHealthy = false;
      log('Error initializing MultiDeviceSyncService: $e');
      throw Exception('Failed to initialize MultiDeviceSyncService: $e');
    }
  }

  /// Generate unique device identifier
  Future<String> _generateDeviceId() async {
    try {
      // Use a combination of platform info and timestamp for uniqueness
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final platform = defaultTargetPlatform.name;
      final randomComponent = (timestamp % 10000).toString();
      return '${platform}_${randomComponent}_$timestamp';
    } catch (e) {
      log('Error generating device ID: $e');
      // Fallback to timestamp-based ID
      return 'device_${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  /// Register current device session for the user
  Future<void> _registerDeviceSession() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || _currentDeviceId == null) return;

      final uid = user!.uid;
      final sessionData = {
        'deviceId': _currentDeviceId,
        'platform': defaultTargetPlatform.name,
        'lastSeen': ServerValue.timestamp,
        'active': true,
        'currentFcmToken': _fcmService.currentToken,
      };

      await _realTimeDb
          .ref('userSessions/$uid/devices/$_currentDeviceId')
          .set(sessionData);

      log('Device session registered for user: $uid, device: $_currentDeviceId');
    } catch (e) {
      log('Error registering device session: $e');
    }
  }

  /// Start heartbeat to keep device session alive
  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _updateHeartbeat();
    });
  }

  /// Update device heartbeat
  Future<void> _updateHeartbeat() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || _currentDeviceId == null) return;

      final uid = user!.uid;
      await _realTimeDb
          .ref('userSessions/$uid/devices/$_currentDeviceId/lastSeen')
          .set(ServerValue.timestamp);
    } catch (e) {
      log('Error updating heartbeat: $e');
    }
  }

  /// Setup listeners for call state synchronization
  void _setupSyncListeners() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final uid = user!.uid;

    // Listen for call state changes that need multi-device sync
    _syncListeners['callSync'] =
        _realTimeDb.ref('callSync/$uid').onValue.listen((event) {
      if (event.snapshot.exists) {
        _processSyncEvent(event.snapshot);
      }
    });

    log('Sync listeners setup for user: $uid');
  }

  /// Process incoming sync events with production monitoring
  void _processSyncEvent(DataSnapshot snapshot) async {
    try {
      final syncData = Map<String, dynamic>.from(snapshot.value as Map);
      final callId = syncData['callId'] as String?;
      final action = syncData['action'] as String?;
      final sourceDevice = syncData['sourceDevice'] as String?;
      final timestamp = syncData['timestamp'] as int?;

      // Ignore events from this device to prevent loops
      if (sourceDevice == _currentDeviceId) return;

      // Check if event is recent (within last 30 seconds)
      if (timestamp != null) {
        final eventTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
        final now = DateTime.now();
        if (now.difference(eventTime).inSeconds > 30) {
          log('Ignoring old sync event: ${now.difference(eventTime).inSeconds} seconds old');
          return;
        }
      }

      log('Processing sync event: $action for call $callId from device $sourceDevice');
      _lastSyncEventTime = DateTime.now();

      switch (action) {
        case 'call_answered':
          await _handleCallAnsweredSync(callId!, syncData);
          break;
        case 'call_declined':
          await _handleCallDeclinedSync(callId!, syncData);
          break;
        case 'call_ended':
          await _handleCallEndedSync(callId!, syncData);
          break;
        case 'group_call_answered':
          await _handleGroupCallAnsweredSync(callId!, syncData);
          break;
        case 'group_call_declined':
          await _handleGroupCallDeclinedSync(callId!, syncData);
          break;
        default:
          log('Unknown sync action: $action');
      }

      // Update monitoring stats
      _syncEventsProcessed++;

      // Clean up the sync event after processing
      await _cleanupSyncEvent(snapshot.ref);
    } catch (e) {
      _syncEventsFailed++;
      log('Error processing sync event: $e');
    }
  }

  /// Handle call answered synchronization
  Future<void> _handleCallAnsweredSync(
      String callId, Map<String, dynamic> syncData) async {
    try {
      // Stop any local ringing/notifications for this call
      await _stopLocalCallNotifications(callId);

      // Send FCM message to all other devices to stop ringing
      await _broadcastCallStateChange(
        callId: callId,
        action: 'stop_ringing',
        reason: 'answered_on_other_device',
        excludeCurrentDevice: true,
      );

      log('Processed call answered sync for call: $callId');
    } catch (e) {
      log('Error handling call answered sync: $e');
    }
  }

  /// Handle call declined synchronization
  Future<void> _handleCallDeclinedSync(
      String callId, Map<String, dynamic> syncData) async {
    try {
      // Stop any local ringing/notifications for this call
      await _stopLocalCallNotifications(callId);

      // Send FCM message to all other devices to stop ringing
      await _broadcastCallStateChange(
        callId: callId,
        action: 'stop_ringing',
        reason: 'declined_on_other_device',
        excludeCurrentDevice: true,
      );

      log('Processed call declined sync for call: $callId');
    } catch (e) {
      log('Error handling call declined sync: $e');
    }
  }

  /// Handle call ended synchronization
  Future<void> _handleCallEndedSync(
      String callId, Map<String, dynamic> syncData) async {
    try {
      // Stop any local ringing/notifications for this call
      await _stopLocalCallNotifications(callId);

      // Send FCM message to all devices to stop ringing and clean up
      await _broadcastCallStateChange(
        callId: callId,
        action: 'call_ended',
        reason: 'ended_on_other_device',
        excludeCurrentDevice: true,
      );

      log('Processed call ended sync for call: $callId');
    } catch (e) {
      log('Error handling call ended sync: $e');
    }
  }

  /// Handle group call answered synchronization
  Future<void> _handleGroupCallAnsweredSync(
      String callId, Map<String, dynamic> syncData) async {
    try {
      final answeredByUserId = syncData['answeredByUserId'] as String?;
      final currentUserId = FirebaseAuth.instance.currentUser?.uid;

      // If another user answered, this user's devices should stop ringing
      if (answeredByUserId != null && answeredByUserId != currentUserId) {
        await _stopLocalCallNotifications(callId);

        await _broadcastCallStateChange(
          callId: callId,
          action: 'stop_ringing',
          reason: 'answered_by_other_user',
          excludeCurrentDevice: false, // Notify all devices for this user
        );
      }

      log('Processed group call answered sync for call: $callId');
    } catch (e) {
      log('Error handling group call answered sync: $e');
    }
  }

  /// Handle group call declined synchronization
  Future<void> _handleGroupCallDeclinedSync(
      String callId, Map<String, dynamic> syncData) async {
    try {
      final declinedByUserId = syncData['declinedByUserId'] as String?;
      final currentUserId = FirebaseAuth.instance.currentUser?.uid;

      // If this user declined on another device, stop ringing on all their devices
      if (declinedByUserId != null && declinedByUserId == currentUserId) {
        await _stopLocalCallNotifications(callId);

        await _broadcastCallStateChange(
          callId: callId,
          action: 'stop_ringing',
          reason: 'declined_on_other_device',
          excludeCurrentDevice: true,
        );
      }

      log('Processed group call declined sync for call: $callId');
    } catch (e) {
      log('Error handling group call declined sync: $e');
    }
  }

  /// Stop local call notifications and ringing
  Future<void> _stopLocalCallNotifications(String callId) async {
    try {
      // Clear the specific call notification via NotificationIntegration
      await NotificationIntegration.instance.clearCall(callId);

      // Attempt to stop any platform-specific VoIP/CallKit notifications if available (best-effort)
      await _stopCallKitAndVoIPNotifications(callId);

      log('Stopped local call notifications for call: $callId');
    } catch (e) {
      log('Error stopping local call notifications: $e');
    }
  }

  /// Stop CallKit and VoIP notifications for a specific call
  Future<void> _stopCallKitAndVoIPNotifications(String callId) async {
    try {
      // Optional: integrate with platform-specific services if present.
      final productionCallManager = _getProductionCallManager();
      if (productionCallManager != null) {
        if (await productionCallManager.callKitService.isCallKitSupported()) {
          await productionCallManager.callKitService.endCall(callId);
        }
        await productionCallManager.voipService.endCall(callId);
      }
    } catch (e) {
      log('Error stopping CallKit/VoIP notifications: $e');
    }
  }

  /// Call manager instance for handling call operations
  dynamic _callManager;

  /// Set call manager instance to avoid circular dependencies
  void setCallManager(dynamic callManager) {
    _callManager = callManager;
  }

  /// Get ProductionCallManager instance
  dynamic _getProductionCallManager() {
    return _callManager;
  }

  /// Broadcast call state change to all user devices
  Future<void> _broadcastCallStateChange({
    required String callId,
    required String action,
    required String reason,
    bool excludeCurrentDevice = true,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final uid = user!.uid;

      // Send silent FCM message to trigger call state change on other devices
      final notificationData = {
        'type': 'call_sync',
        'action': action,
        'callId': callId,
        'reason': reason,
        'timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
        'sourceDevice': _currentDeviceId ?? 'unknown',
      };

      await _fcmService.sendDataMessage(
        recipientUid: uid,
        data: notificationData,
        collapseKey: 'call_sync_$callId',
        ttl: const Duration(seconds: 30),
        androidPriority: 'high',
        excludeToken:
            excludeCurrentDevice ? _fcmService.currentToken : null,
      );

      log('Broadcasted call state change to other devices');
    } catch (e) {
      log('Error broadcasting call state change: $e');
    }
  }

  /// Publish sync event when call state changes on this device
  Future<void> publishCallStateChange({
    required String callId,
    required String action,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || _currentDeviceId == null) return;

      final uid = user!.uid;

      final syncEvent = {
        'callId': callId,
        'action': action,
        'sourceDevice': _currentDeviceId,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'userId': uid,
        ...?additionalData,
      };

      // Write to sync path with auto-generated key
      await _realTimeDb.ref('callSync/$uid').push().set(syncEvent);

      log('Published sync event: $action for call $callId');
    } catch (e) {
      log('Error publishing sync event: $e');
    }
  }

  /// Clean up processed sync event
  Future<void> _cleanupSyncEvent(DatabaseReference syncRef) async {
    try {
      // Remove the event after a short delay to ensure all devices process it
      Timer(const Duration(seconds: 5), () async {
        try {
          await syncRef.remove();
        } catch (e) {
          log('Error removing sync event: $e');
        }
      });
    } catch (e) {
      log('Error scheduling sync event cleanup: $e');
    }
  }

  /// Clean up old sync events (called periodically)
  Future<void> cleanupOldSyncEvents() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final uid = user!.uid;
      final cutoffTime = DateTime.now().subtract(const Duration(minutes: 5));

      final snapshot = await _realTimeDb.ref('callSync/$uid').get();
      if (!snapshot.exists) return;

      final syncEvents = Map<String, dynamic>.from(snapshot.value as Map);
      final batch = <Future<void>>[];

      for (final entry in syncEvents.entries) {
        try {
          final eventData = Map<String, dynamic>.from(entry.value as Map);
          final timestamp = eventData['timestamp'] as int?;

          if (timestamp != null) {
            final eventTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
            if (eventTime.isBefore(cutoffTime)) {
              batch.add(_realTimeDb
                  .ref('callSync/$uid/${entry.key}')
                  .remove());
            }
          }
        } catch (e) {
          log('Error processing sync event for cleanup: $e');
        }
      }

      if (batch.isNotEmpty) {
        await Future.wait(batch);
        log('Cleaned up ${batch.length} old sync events');
      }
    } catch (e) {
      log('Error cleaning up old sync events: $e');
    }
  }

  /// Remove device session when user logs out or app closes
  Future<void> removeDeviceSession() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || _currentDeviceId == null) return;

      final uid = user!.uid;

      // Mark device as inactive
      await _realTimeDb
          .ref('userSessions/$uid/devices/$_currentDeviceId/active')
          .set(false);

      // Stop heartbeat
      _heartbeatTimer?.cancel();

      log('Device session removed for device: $_currentDeviceId');
    } catch (e) {
      log('Error removing device session: $e');
    }
  }

  /// Handle FCM sync message from other devices
  Future<void> handleFCMSyncMessage(Map<String, dynamic> data) async {
    try {
      final action = data['action'] as String?;
      final callId = data['callId'] as String?;
      final reason = data['reason'] as String?;
      final sourceDevice = data['sourceDevice'] as String?;

      // Ignore messages from this device
      if (sourceDevice == _currentDeviceId) return;

      if (callId == null || action == null) {
        log('Invalid FCM sync message: missing callId or action');
        return;
      }

      log('Handling FCM sync message: $action for call $callId, reason: $reason');

      switch (action) {
        case 'stop_ringing':
          await _stopLocalCallNotifications(callId);
          break;
        case 'call_ended':
          await _stopLocalCallNotifications(callId);
          break;
        default:
          log('Unknown FCM sync action: $action');
      }
    } catch (e) {
      log('Error handling FCM sync message: $e');
    }
  }

  /// Start periodic cleanup of old sync events
  void _startPeriodicCleanup() {
    _cleanupTimer?.cancel();
    _cleanupTimer = Timer.periodic(const Duration(minutes: 10), (timer) {
      cleanupOldSyncEvents();
    });
  }

  /// Get health status for monitoring
  Map<String, dynamic> getHealthStatus() {
    return {
      'isHealthy': _isHealthy,
      'deviceId': _currentDeviceId,
      'syncEventsProcessed': _syncEventsProcessed,
      'syncEventsFailed': _syncEventsFailed,
      'lastSyncEventTime': _lastSyncEventTime?.toIso8601String(),
      'failureRate': _syncEventsProcessed > 0
          ? _syncEventsFailed / _syncEventsProcessed
          : 0.0,
    };
  }

  /// Reset monitoring stats
  void resetStats() {
    _syncEventsProcessed = 0;
    _syncEventsFailed = 0;
    _lastSyncEventTime = null;
  }

  /// Dispose and cleanup
  void dispose() {
    _heartbeatTimer?.cancel();
    _cleanupTimer?.cancel();
    for (final subscription in _syncListeners.values) {
      subscription.cancel();
    }
    _syncListeners.clear();

    // Unsubscribe FCM callback
    _fcmService.clearMultiDeviceSyncCallback();

    removeDeviceSession();
  }

  /// Get current device ID
  String? get currentDeviceId => _currentDeviceId;
}
