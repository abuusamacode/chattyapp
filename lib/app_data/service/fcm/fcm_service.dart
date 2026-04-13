import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/app_data/service/message_delivery/message_delivery_service.dart';
import 'package:chattik/app_data/service/message_delivery/ios_delivery_handler.dart';
import 'package:chattik/app_data/service/call/core/call_coordinator.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';

class FCMService {
  static final FCMService _instance = FCMService._internal();
  factory FCMService() => _instance;
  FCMService._internal();

  static FCMService get instance => _instance;

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseDatabase _database = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );
  final AuthService _authService = AuthService();
  final MessageDeliveryService _deliveryService =
      MessageDeliveryService.instance;
  IOSDeliveryHandler? _iosDeliveryHandler;

  String? _fcmToken;
  bool _isInitialized = false;

  // Multi-device sync callback
  Function(Map<String, dynamic>)? _onMultiDeviceSyncMessage;

  /// Initialize FCM service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Request permission for notifications
      await _requestPermission();

      // Get FCM token and check if it changed
      await _getFCMTokenAndCheckChange();

      // Set up token refresh listener
      _setupTokenRefreshListener();

      // Set up foreground message handling
      _setupForegroundMessageHandling();

      // Set up multi-device sync message handling
      _setupMultiDeviceSyncHandling();

      // Initialize delivery status services
      await _initializeDeliveryServices();

      _isInitialized = true;
      debugPrint('FCM service initialized successfully');
    } catch (e) {
      debugPrint('Error initializing FCM service: $e');
    }
  }

  /// Request notification permissions
  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    debugPrint(
        'Notification permission status: ${settings.authorizationStatus}');

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('User granted permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      debugPrint('User granted provisional permission');
    } else {
      debugPrint('User declined or has not accepted permission');
    }
  }

  /// Get FCM token, check if it changed, and update backend if needed
  Future<void> _getFCMTokenAndCheckChange() async {
    try {
      final token = await _messaging.getToken();
      if (token != null) {
        final user = _authService.getCurrentUser();
        if (user != null) {
          final uid = user!.uid;

          // Get the last stored token from database
          final lastTokenSnapshot = await _database
              .ref('users/$uid/fcm_tokens')
              .orderByChild('timestamp')
              .limitToLast(1)
              .get();

          String? lastStoredToken;
          if (lastTokenSnapshot.exists) {
            final tokensData =
                Map<String, dynamic>.from(lastTokenSnapshot.value as Map);
            for (final entry in tokensData.entries) {
              final tokenData = Map<String, dynamic>.from(entry.value);
              if (tokenData['active'] == true) {
                lastStoredToken = tokenData['token'] as String?;
                break;
              }
            }
          }

          // Check if token changed
          if (lastStoredToken != token) {
            // Mark old token as inactive if it exists
            if (lastStoredToken != null) {
              await _database
                  .ref('users/$uid/fcm_tokens/$lastStoredToken')
                  .update({
                'active': false,
                'deactivated_at': DateTime.now().toIso8601String(),
                'reason': 'token_changed',
              });
            }

            // Store new token
            await _storeTokenInDatabase(token);
            debugPrint('Updated backend with new FCM token');
          } else {
            debugPrint('FCM Token unchanged');
          }

          _fcmToken = token;
        } else {
          _fcmToken = token;
          debugPrint('FCM Token obtained but user not authenticated: $token');
        }
      }
    } catch (e) {
      debugPrint('Error getting FCM token and checking change: $e');
    }
  }

  /// Store FCM token in database
  Future<void> _storeTokenInDatabase(String token) async {
    try {
      final user = _authService.getCurrentUser();
      if (user == null) return;

      final uid = user.uid;

      // Enforce allowed concurrent devices from subscription
      try {
        final userDoc = await FirebaseFirestore.instance
            .collection('Users')
            .doc(uid)
            .get();
        final userData = userDoc.data();
        final subscription =
            userData?['subscriptionPlan'] as Map<String, dynamic>?;
        final allowedDevices =
            subscription?['allowedConcurrentDevices'] as int? ?? 5;

        final tokensSnap =
            await _database.ref('users/$uid/fcm_tokens').get();
        final Map existing = tokensSnap.value as Map? ?? {};

        // Count active tokens and build list of entries with timestamps
        final activeEntries = <MapEntry<String, dynamic>>[];
        existing.forEach((k, v) {
          try {
            final entry = Map<String, dynamic>.from(v as Map);
            if (entry['active'] == true) {
              activeEntries.add(MapEntry(k as String, entry));
            }
          } catch (_) {}
        });

        if (activeEntries.length >= allowedDevices) {
          // Sort by timestamp ascending (oldest first)
          activeEntries.sort((a, b) {
            final ta = DateTime.tryParse(a.value['timestamp'] ?? '') ??
                DateTime.fromMillisecondsSinceEpoch(0);
            final tb = DateTime.tryParse(b.value['timestamp'] ?? '') ??
                DateTime.fromMillisecondsSinceEpoch(0);
            return ta.compareTo(tb);
          });

          // Remove oldest entries until we are below the limit
          final removeCount = (activeEntries.length - allowedDevices + 1);
          for (var i = 0; i < removeCount; i++) {
            final keyToRemove = activeEntries[i].key;
            await _database
                .ref('users/$uid/fcm_tokens/$keyToRemove')
                .update({
              'active': false,
              'deactivated_at': DateTime.now().toIso8601String(),
              'reason': 'reached_device_limit',
            });
            debugPrint(
                'Deactivated old FCM token due to device limit: $keyToRemove');
          }
        }
      } catch (e) {
        debugPrint(
            'Error enforcing device limit, proceeding to store token: $e');
      }

      // Store token with timestamp and device info
      await _database.ref('users/$uid/fcm_tokens/$token').set({
        'token': token,
        'timestamp': DateTime.now().toIso8601String(),
        'platform': defaultTargetPlatform.name,
        'active': true,
      });

      debugPrint('FCM token stored in database');
    } catch (e) {
      debugPrint('Error storing FCM token: $e');
    }
  }

  /// Store VoIP token in database
  Future<void> storeVoIPToken(String uid, String voipToken) async {
    try {
      await _database.ref('users/$uid/voip_tokens/$voipToken').set({
        'token': voipToken,
        'timestamp': DateTime.now().toIso8601String(),
        'platform': defaultTargetPlatform.name,
        'active': true,
      });

      debugPrint('VoIP token stored in database');
    } catch (e) {
      debugPrint('Error storing VoIP token: $e');
    }
  }

  /// Setup token refresh listener
  void _setupTokenRefreshListener() {
    _messaging.onTokenRefresh.listen((newToken) {
      _fcmToken = newToken;
      _storeTokenInDatabase(newToken);
      debugPrint('FCM token refreshed: $newToken');
    });
  }

  /// Setup foreground message handling
  void _setupForegroundMessageHandling() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Received foreground message: ${message.notification?.title}');

      // Handle the message based on type
      _handleForegroundMessage(message);
    });
  }

  /// Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    final data = message.data;
    final type = data['type'];

    switch (type) {
      case 'message':
        _handleMessageInForeground(message);
        break;
      case 'call':
        _handleCallInForeground(message);
        break;
      case 'group_message':
        _handleGroupMessageInForeground(message);
        break;
      case 'group_call':
        _handleGroupCallInForeground(message);
        break;
      case 'contact_request':
        _handleContactRequestInForeground(message);
        break;
      case 'call_ended':
        _handleCallEndedInForeground(message);
        break;
      case 'call_sync':
        _handleCallSyncInForeground(message);
        break;
    }
  }

  /// Initialize delivery status services
  Future<void> _initializeDeliveryServices() async {
    try {
      // Initialize message delivery service
      await _deliveryService.initialize();

      // Initialize iOS delivery handler if on iOS
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        _iosDeliveryHandler = IOSDeliveryHandler.instance;
        await _iosDeliveryHandler!.initialize();
      }

      debugPrint('Delivery services initialized');
    } catch (e) {
      debugPrint('Error initializing delivery services: $e');
    }
  }

  /// Handle message in foreground
  void _handleMessageInForeground(RemoteMessage message) {
    debugPrint('Handling message in foreground');

    // Mark message as delivered when processed in foreground
    _markMessageDeliveredInForeground(message);
  }

  /// Mark message as delivered when processed in foreground
  void _markMessageDeliveredInForeground(RemoteMessage message) {
    try {
      final data = message.data;
      final messageType = data['type'] as String?;

      if (messageType == 'message' || messageType == 'group_message') {
        final messageId = data['messageId'] as String?;
        final chatId = data['chatId'] as String? ?? data['groupId'] as String?;
        final senderId = data['senderId'] as String?;

        if (messageId != null && chatId != null && senderId != null) {
          _deliveryService.markMessageDelivered(
            messageId: messageId,
            chatId: chatId,
            senderId: senderId,
            metadata: {
              'processedInForeground': true,
              'platform': defaultTargetPlatform.name,
            },
          );
        }
      }
    } catch (e) {
      debugPrint('Error marking message as delivered in foreground: $e');
    }
  }

  /// Handle call in foreground
  void _handleCallInForeground(RemoteMessage message) {
    try {
      final data = message.data;
      debugPrint('Handling FCM call in foreground; forwarding to coordinator');
      CallCoordinator.instance.handleIncomingCallPayload(data);
    } catch (e) {
      debugPrint('Error handling FCM call in foreground: $e');
    }
  }

  /// Handle group message in foreground
  void _handleGroupMessageInForeground(RemoteMessage message) {
    debugPrint('Handling group message in foreground');

    // Mark group message as delivered when processed in foreground
    _markMessageDeliveredInForeground(message);
  }

  /// Handle call sync message in foreground
  void _handleCallSyncInForeground(RemoteMessage message) {
    try {
      final data = message.data;
      debugPrint(
          'Handling call sync message in foreground: ${data['action']} for call ${data['callId']}');

      // Forward to production call manager for processing
      _handleMultiDeviceSyncMessage(data);
    } catch (e) {
      debugPrint('Error handling call sync in foreground: $e');
    }
  }

  /// Handle group call in foreground
  void _handleGroupCallInForeground(RemoteMessage message) {
    try {
      final data = message.data;
      debugPrint(
          'Handling FCM group_call in foreground; forwarding to coordinator');
      CallCoordinator.instance.handleIncomingCallPayload(data);
    } catch (e) {
      debugPrint('Error handling FCM group_call in foreground: $e');
    }
  }

  /// Handle contact request in foreground
  void _handleContactRequestInForeground(RemoteMessage message) {
    debugPrint('Handling contact request in foreground');
  }

  /// Handle call ended in foreground
  void _handleCallEndedInForeground(RemoteMessage message) {
    debugPrint('Handling call ended in foreground');
  }

  /// Setup multi-device sync message handling for production
  void _setupMultiDeviceSyncHandling() {
    try {
      // Handle background messages when app is in background but not terminated
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        final type = message.data['type'];
        if (type == 'call_sync') {
          _handleMultiDeviceSyncMessage(message.data);
        } else if (type == 'call' || type == 'group_call') {
          // Bring up incoming call UI when user taps the system notification
          CallCoordinator.instance.handleIncomingCallPayload(message.data);
        }
      });

      // Cold-start initialMessage is handled in main.dart after initialization

      log('Multi-device sync FCM handling setup complete');
    } catch (e) {
      log('Error setting up multi-device sync FCM handling: $e');
    }
  }

  /// Handle multi-device sync message with production error handling
  void _handleMultiDeviceSyncMessage(Map<String, dynamic> data) {
    try {
      final action = data['action'] as String?;
      final callId = data['callId'] as String?;
      final reason = data['reason'] as String?;
      final sourceDevice = data['sourceDevice'] as String?;
      final timestamp = data['timestamp'] as String?;

      // Validate required fields
      if (callId == null || action == null) {
        log('Invalid multi-device sync message: missing required fields');
        return;
      }

      // Check message age to prevent processing stale messages
      if (timestamp != null) {
        final messageTime = DateTime.tryParse(timestamp);
        if (messageTime != null) {
          final age = DateTime.now().difference(messageTime);
          if (age.inMinutes > 5) {
            log('Ignoring stale sync message: ${age.inMinutes} minutes old');
            return;
          }
        }
      }

      log('Processing multi-device sync: $action for call $callId from device $sourceDevice (reason: $reason)');

      // Forward to registered callback (typically ProductionCallManager)
      _onMultiDeviceSyncMessage?.call(data);
    } catch (e) {
      log('Error handling multi-device sync message: $e');
    }
  }

  /// Register callback for multi-device sync messages
  void setMultiDeviceSyncCallback(Function(Map<String, dynamic>) callback) {
    _onMultiDeviceSyncMessage = callback;
    log('Multi-device sync callback registered');
  }

  /// Clear multi-device sync callback
  void clearMultiDeviceSyncCallback() {
    _onMultiDeviceSyncMessage = null;
    log('Multi-device sync callback cleared');
  }

  /// Send notification via the server-side Cloud Function
  Future<void> sendNotification({
    required String recipientUid,
    required String title,
    required String body,
    required Map<String, dynamic> data,
    String? imageUrl,
    bool isCall = false,
  }) async {
    try {
      final callable =
          FirebaseFunctions.instance.httpsCallable('sendFCMMessage');
      await callable.call({
        'recipientUid': recipientUid,
        'type': 'notification',
        'title': title,
        'body': body,
        'imageUrl': imageUrl,
        'isCall': isCall,
        'data': data.map((k, v) => MapEntry(k, v.toString())),
      });
    } catch (e) {
      debugPrint('Error sending notification via Cloud Function: $e');
    }
  }

  /// Send data-only message via the server-side Cloud Function
  Future<void> sendDataMessage({
    required String recipientUid,
    required Map<String, dynamic> data,
    String? collapseKey,
    Duration ttl = const Duration(seconds: 30),
    String androidPriority = 'high',
    String? excludeToken,
  }) async {
    try {
      final callable =
          FirebaseFunctions.instance.httpsCallable('sendFCMMessage');
      await callable.call({
        'recipientUid': recipientUid,
        'type': 'data',
        'data': data.map((k, v) => MapEntry(k, v.toString())),
        if (collapseKey != null) 'collapseKey': collapseKey,
        'ttlSeconds': ttl.inSeconds,
        'androidPriority': androidPriority,
        if (excludeToken != null) 'excludeToken': excludeToken,
      });
    } catch (e) {
      debugPrint('Error sending data message via Cloud Function: $e');
    }
  }

  /// Send VoIP push notification via the server-side Cloud Function
  Future<void> sendVoIPNotification({
    required String recipientUid,
    required String title,
    required String body,
    required Map<String, dynamic> data,
  }) async {
    try {
      final callable =
          FirebaseFunctions.instance.httpsCallable('sendFCMMessage');
      await callable.call({
        'recipientUid': recipientUid,
        'type': 'voip',
        'title': title,
        'body': body,
        'data': data.map((k, v) => MapEntry(k, v.toString())),
      });
    } catch (e) {
      debugPrint('Error sending VoIP notification via Cloud Function: $e');
    }
  }

  /// Enhanced call notification with VoIP support
  Future<void> sendEnhancedCallNotification({
    required String receiverUid,
    required String callerName,
    required String callId,
    required String callType,
    String? callerProfileUrl,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final callData = {
        'type': 'call',
        'callId': callId,
        'channelName': callId, // receiver-side alias
        'callType': callType,
        'callerName': callerName,
        'callerProfileUrl': callerProfileUrl ?? '',
        'timestamp': DateTime.now().toIso8601String(),
        ...?additionalData,
      };

      // Send data-only FCM so background isolate can show system incoming UI
      await sendDataMessage(
        recipientUid: receiverUid,
        data: callData,
        collapseKey: 'call_$callId',
        ttl: const Duration(seconds: 60),
        androidPriority: 'high',
      );

      // Send VoIP notification for iOS ringing (APNs VoIP via Cloud Function)
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        try {
          await sendVoIPNotification(
            recipientUid: receiverUid,
            title: 'Incoming call',
            body: '$callerName is calling you',
            data: callData,
          );
        } catch (e) {
          debugPrint('VoIP send attempt failed: $e');
        }
      }

      debugPrint('Enhanced call notification sent');
    } catch (e) {
      debugPrint('Error sending enhanced call notification: $e');
    }
  }

  /// Get user's VoIP tokens
  Future<List<String>> getUserVoIPTokens(String uid) async {
    try {
      final snapshot =
          await _database.ref('users/$uid/voip_tokens').get();

      if (!snapshot.exists) {
        debugPrint('No VoIP tokens found for user');
        return [];
      }

      final tokensData = Map<String, dynamic>.from(snapshot.value as Map);
      final List<String> validTokens = [];

      // Filter out expired tokens
      final now = DateTime.now();
      for (final entry in tokensData.entries) {
        final tokenData = Map<String, dynamic>.from(entry.value as Map);
        final tokenTimestamp = DateTime.tryParse(tokenData['timestamp'] ?? '');

        // Keep tokens that are less than 60 days old
        if (tokenTimestamp != null &&
            now.difference(tokenTimestamp).inDays < 60) {
          validTokens.add(tokenData['token'] as String);
        }
      }

      debugPrint('Found ${validTokens.length} valid VoIP tokens for user');
      return validTokens;
    } catch (e) {
      debugPrint('Error getting VoIP tokens: $e');
      return [];
    }
  }

  /// Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      debugPrint('Subscribed to topic: $topic');
    } catch (e) {
      debugPrint('Error subscribing to topic: $e');
    }
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      debugPrint('Unsubscribed from topic: $topic');
    } catch (e) {
      debugPrint('Error unsubscribing from topic: $e');
    }
  }

  /// Clear all notifications
  Future<void> clearAllNotifications() async {
    debugPrint('Clearing all notifications');
  }

  /// Get current FCM token
  String? get currentToken => _fcmToken;

  /// Check if FCM is initialized
  bool get isInitialized => _isInitialized;

  /// Clean up old tokens for current user
  Future<void> cleanupOldTokens() async {
    try {
      final user = _authService.getCurrentUser();
      if (user == null) return;

      final uid = user.uid;
      final snapshot =
          await _database.ref('users/$uid/fcm_tokens').get();

      if (!snapshot.exists) return;

      final tokensData = Map<String, dynamic>.from(snapshot.value as Map);
      final now = DateTime.now();
      final cutoffTime = now.subtract(const Duration(days: 30));

      for (final entry in tokensData.entries) {
        final tokenData = Map<String, dynamic>.from(entry.value);
        final timestamp = DateTime.parse(tokenData['timestamp']);

        if (timestamp.isBefore(cutoffTime)) {
          await _database
              .ref('users/$uid/fcm_tokens/${entry.key}')
              .remove();
          debugPrint('Removed old token: ${entry.key}');
        }
      }
    } catch (e) {
      debugPrint('Error cleaning up old tokens: $e');
    }
  }

  /// Mark token as inactive (for logout)
  Future<void> markTokenInactive() async {
    try {
      if (_fcmToken == null) return;

      final user = _authService.getCurrentUser();
      if (user == null) return;

      final uid = user.uid;

      await _database.ref('users/$uid/fcm_tokens/$_fcmToken').update({
        'active': false,
        'deactivated_at': DateTime.now().toIso8601String(),
      });

      debugPrint('Marked FCM token as inactive');
    } catch (e) {
      debugPrint('Error marking token as inactive: $e');
    }
  }

  /// Mark VoIP token as inactive
  Future<void> markVoIPTokenInactive(String uid, String voipToken) async {
    try {
      await _database.ref('users/$uid/voip_tokens/$voipToken').update({
        'active': false,
        'deactivated_at': DateTime.now().toIso8601String(),
      });

      debugPrint('Marked VoIP token as inactive');
    } catch (e) {
      debugPrint('Error marking VoIP token as inactive: $e');
    }
  }
}
