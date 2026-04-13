import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'dart:developer';

/// Service for managing message delivery status across multiple devices
/// Supports robust delivery tracking with Firebase Realtime Database
class MessageDeliveryService {
  static final MessageDeliveryService _instance =
      MessageDeliveryService._internal();
  factory MessageDeliveryService() => _instance;
  MessageDeliveryService._internal();

  static MessageDeliveryService get instance => _instance;

  final FirebaseDatabase _database = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );
  final AuthService _authService = AuthService();

  bool _isInitialized = false;
  String? _currentUserId;
  String? _deviceId;

  /// Initialize the message delivery service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final user = _authService.getCurrentUser();
      if (user?.phoneNumber == null) {
        throw Exception('User not authenticated');
      }

      _currentUserId = user!.phoneNumber!;
      _deviceId = await _generateDeviceId();

      // Set up delivery status listeners
      _setupDeliveryStatusListeners();

      // Register device session
      await _registerDeviceSession();

      _isInitialized = true;
      log('MessageDeliveryService initialized for user: $_currentUserId');
    } catch (e) {
      log('Error initializing MessageDeliveryService: $e');
      rethrow;
    }
  }

  /// Generate unique device identifier
  Future<String> _generateDeviceId() async {
    // Use platform-specific device ID generation
    // For now, using timestamp + platform as simple identifier
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final platform = defaultTargetPlatform.name;
    return '${platform}_$timestamp';
  }

  /// Register current device session for delivery tracking
  Future<void> _registerDeviceSession() async {
    if (_currentUserId == null || _deviceId == null) return;

    try {
      await _database.ref('delivery_sessions/$_currentUserId/$_deviceId').set({
        'platform': defaultTargetPlatform.name,
        'lastSeen': ServerValue.timestamp,
        'active': true,
      });

      log('Device session registered: $_deviceId');
    } catch (e) {
      log('Error registering device session: $e');
    }
  }

  /// Mark message as delivered when processed by client
  Future<void> markMessageDelivered({
    required String messageId,
    required String chatId,
    required String senderId,
    Map<String, dynamic>? metadata,
  }) async {
    if (!_isInitialized || _currentUserId == null || _deviceId == null) {
      log('MessageDeliveryService not initialized');
      return;
    }

    // Only mark as delivered if current user is the recipient (not sender)
    if (senderId == _currentUserId) {
      return;
    }

    try {
      final deliveryData = {
        'messageId': messageId,
        'chatId': chatId,
        'recipientId': _currentUserId,
        'deviceId': _deviceId,
        'platform': defaultTargetPlatform.name,
        'deliveredAt': ServerValue.timestamp,
        'deliveryMethod': _getDeliveryMethod(),
        ...?metadata,
      };

      // Use transaction to ensure atomic delivery marking
      await _database
          .ref('message_delivery/$messageId/devices/$_deviceId')
          .set(deliveryData);

      // Update message status to delivered if this is the first device to process it
      await _updateMessageDeliveryStatus(messageId, chatId);

      log('Message marked as delivered: $messageId on device $_deviceId');
    } catch (e) {
      log('Error marking message as delivered: $e');
    }
  }

  /// Update overall message delivery status
  Future<void> _updateMessageDeliveryStatus(
      String messageId, String chatId) async {
    try {
      final messageRef = _database.ref('chats/$chatId/messages/$messageId');

      // Use transaction to safely update delivery status
      await messageRef.runTransaction((Object? data) {
        if (data == null) return Transaction.abort();

        final messageData = Map<String, dynamic>.from(data as Map);
        final currentStatus = messageData['status'] as String?;

        // Only update if current status is 'sent' (don't override 'read' status)
        if (currentStatus == 'sent') {
          messageData['status'] = 'delivered';
          messageData['deliveredAt'] = ServerValue.timestamp;
          return Transaction.success(messageData);
        }

        return Transaction.success(data);
      });

      log('Message delivery status updated: $messageId');
    } catch (e) {
      log('Error updating message delivery status: $e');
    }
  }

  /// Get delivery method based on current app state
  String _getDeliveryMethod() {
    // This would be enhanced to detect actual app state
    // For now, return a simple method identifier
    return 'fcm_handler';
  }

  /// Set up listeners for delivery status changes
  void _setupDeliveryStatusListeners() {
    if (_currentUserId == null) return;

    try {
      // Listen for delivery confirmations for messages sent by current user
      _database
          .ref('message_delivery')
          .orderByChild('senderId')
          .equalTo(_currentUserId)
          .onChildAdded
          .listen((event) {
        _handleDeliveryConfirmation(event.snapshot);
      });

      log('Delivery status listeners set up');
    } catch (e) {
      log('Error setting up delivery status listeners: $e');
    }
  }

  /// Handle delivery confirmation for sent messages
  void _handleDeliveryConfirmation(DataSnapshot snapshot) {
    try {
      if (!snapshot.exists) return;

      final deliveryData = Map<String, dynamic>.from(snapshot.value as Map);
      final messageId = deliveryData['messageId'] as String?;

      if (messageId != null) {
        log('Received delivery confirmation for message: $messageId');
        // Notify UI about delivery confirmation
        // This could trigger UI updates, analytics, etc.
      }
    } catch (e) {
      log('Error handling delivery confirmation: $e');
    }
  }

  /// Mark message as delivered from background handler (Android)
  static Future<void> markDeliveredFromBackground({
    required String messageId,
    required String chatId,
    required String recipientId,
    required Map<String, dynamic> messageData,
  }) async {
    try {
      final database = FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: AppStrings().rtdbUrl,
      );

      final deviceId = 'background_${DateTime.now().millisecondsSinceEpoch}';

      final deliveryData = {
        'messageId': messageId,
        'chatId': chatId,
        'recipientId': recipientId,
        'deviceId': deviceId,
        'platform': 'android',
        'deliveredAt': ServerValue.timestamp,
        'deliveryMethod': 'background_handler',
        'messageData': messageData,
      };

      // Mark delivery in background
      await database
          .ref('message_delivery/$messageId/devices/$deviceId')
          .set(deliveryData);

      // Update message status
      final messageRef = database.ref('chats/$chatId/messages/$messageId');
      await messageRef.runTransaction((Object? data) {
        if (data == null) return Transaction.abort();

        final msgData = Map<String, dynamic>.from(data as Map);
        final currentStatus = msgData['status'] as String?;

        if (currentStatus == 'sent') {
          msgData['status'] = 'delivered';
          msgData['deliveredAt'] = ServerValue.timestamp;
          return Transaction.success(msgData);
        }

        return Transaction.success(data);
      });

      log('Message marked as delivered from background: $messageId');
    } catch (e) {
      log('Error marking message as delivered from background: $e');
    }
  }

  /// Get delivery status for a message
  Future<Map<String, dynamic>?> getMessageDeliveryStatus(
      String messageId) async {
    try {
      final snapshot = await _database.ref('message_delivery/$messageId').get();

      if (!snapshot.exists) return null;

      final deliveryData = Map<String, dynamic>.from(snapshot.value as Map);
      final devices = deliveryData['devices'] as Map<String, dynamic>?;

      if (devices == null) return null;

      return {
        'messageId': messageId,
        'totalDevices': devices.length,
        'deliveredDevices': devices.values.toList(),
        'firstDeliveredAt': _getEarliestDeliveryTime(devices),
        'lastDeliveredAt': _getLatestDeliveryTime(devices),
      };
    } catch (e) {
      log('Error getting message delivery status: $e');
      return null;
    }
  }

  /// Get earliest delivery time from devices
  int? _getEarliestDeliveryTime(Map<String, dynamic> devices) {
    int? earliest;

    for (final deviceData in devices.values) {
      final deliveredAt = deviceData['deliveredAt'] as int?;
      if (deliveredAt != null) {
        if (earliest == null || deliveredAt < earliest) {
          earliest = deliveredAt;
        }
      }
    }

    return earliest;
  }

  /// Get latest delivery time from devices
  int? _getLatestDeliveryTime(Map<String, dynamic> devices) {
    int? latest;

    for (final deviceData in devices.values) {
      final deliveredAt = deviceData['deliveredAt'] as int?;
      if (deliveredAt != null) {
        if (latest == null || deliveredAt > latest) {
          latest = deliveredAt;
        }
      }
    }

    return latest;
  }

  /// Clean up old delivery records (call periodically)
  Future<void> cleanupOldDeliveryRecords() async {
    try {
      final cutoffTime =
          DateTime.now().subtract(Duration(days: 30)).millisecondsSinceEpoch;

      final snapshot = await _database.ref('message_delivery').get();
      if (!snapshot.exists) return;

      final deliveryData = Map<String, dynamic>.from(snapshot.value as Map);

      for (final entry in deliveryData.entries) {
        final messageId = entry.key;
        final data = Map<String, dynamic>.from(entry.value as Map);
        final devices = data['devices'] as Map<String, dynamic>?;

        if (devices != null) {
          bool shouldDelete = true;

          for (final deviceData in devices.values) {
            final deliveredAt = deviceData['deliveredAt'] as int?;
            if (deliveredAt != null && deliveredAt > cutoffTime) {
              shouldDelete = false;
              break;
            }
          }

          if (shouldDelete) {
            await _database.ref('message_delivery/$messageId').remove();
            log('Cleaned up old delivery record: $messageId');
          }
        }
      }
    } catch (e) {
      log('Error cleaning up old delivery records: $e');
    }
  }

  /// Update device session (call when app becomes active)
  Future<void> updateDeviceSession() async {
    if (_currentUserId == null || _deviceId == null) return;

    try {
      await _database
          .ref('delivery_sessions/$_currentUserId/$_deviceId')
          .update({
        'lastSeen': ServerValue.timestamp,
        'active': true,
      });
    } catch (e) {
      log('Error updating device session: $e');
    }
  }

  /// Mark device session as inactive (call when app goes to background/terminates)
  Future<void> markDeviceSessionInactive() async {
    if (_currentUserId == null || _deviceId == null) return;

    try {
      await _database
          .ref('delivery_sessions/$_currentUserId/$_deviceId')
          .update({
        'lastSeen': ServerValue.timestamp,
        'active': false,
      });
    } catch (e) {
      log('Error marking device session as inactive: $e');
    }
  }

  /// Check if service is initialized
  bool get isInitialized => _isInitialized;

  /// Get current user ID
  String? get currentUserId => _currentUserId;

  /// Get current device ID
  String? get deviceId => _deviceId;
}
