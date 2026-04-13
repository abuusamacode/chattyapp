import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/app_data/service/message_delivery/message_delivery_service.dart';
import 'dart:async';
import 'dart:developer';

/// Multi-device delivery tracking manager
/// Coordinates delivery status across multiple user devices
class MultiDeviceDeliveryManager {
  static final MultiDeviceDeliveryManager _instance =
      MultiDeviceDeliveryManager._internal();
  factory MultiDeviceDeliveryManager() => _instance;
  MultiDeviceDeliveryManager._internal();

  static MultiDeviceDeliveryManager get instance => _instance;

  final FirebaseDatabase _database = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );
  final AuthService _authService = AuthService();
  final MessageDeliveryService _deliveryService =
      MessageDeliveryService.instance;

  bool _isInitialized = false;
  String? _currentUserId;
  final Map<String, StreamSubscription<DatabaseEvent>> _deliveryListeners = {};

  /// Initialize multi-device delivery manager
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final user = _authService.getCurrentUser();
      if (user?.phoneNumber == null) {
        throw Exception('User not authenticated');
      }

      _currentUserId = user!.phoneNumber!;

      // Set up delivery status listeners for user's messages
      await _setupDeliveryListeners();

      _isInitialized = true;
      log('MultiDeviceDeliveryManager initialized for user: $_currentUserId');
    } catch (e) {
      log('Error initializing MultiDeviceDeliveryManager: $e');
      rethrow;
    }
  }

  /// Set up listeners for delivery status changes
  Future<void> _setupDeliveryListeners() async {
    if (_currentUserId == null) return;

    try {
      // Listen for delivery confirmations on messages sent by current user
      final deliveryRef = _database.ref('message_delivery');

      final listener = deliveryRef.onChildChanged.listen((event) {
        _handleDeliveryStatusChange(event.snapshot);
      });

      _deliveryListeners['delivery_changes'] = listener;

      // Listen for new delivery confirmations
      final newDeliveryListener = deliveryRef.onChildAdded.listen((event) {
        _handleNewDeliveryConfirmation(event.snapshot);
      });

      _deliveryListeners['new_deliveries'] = newDeliveryListener;

      log('Multi-device delivery listeners set up');
    } catch (e) {
      log('Error setting up delivery listeners: $e');
    }
  }

  /// Handle delivery status changes
  void _handleDeliveryStatusChange(DataSnapshot snapshot) {
    try {
      if (!snapshot.exists) return;

      final messageId = snapshot.key;
      final deliveryData = Map<String, dynamic>.from(snapshot.value as Map);

      log('Delivery status changed for message: $messageId');

      // Notify about delivery status change
      _notifyDeliveryStatusChange(messageId!, deliveryData);
    } catch (e) {
      log('Error handling delivery status change: $e');
    }
  }

  /// Handle new delivery confirmations
  void _handleNewDeliveryConfirmation(DataSnapshot snapshot) {
    try {
      if (!snapshot.exists) return;

      final messageId = snapshot.key;
      final deliveryData = Map<String, dynamic>.from(snapshot.value as Map);

      // Check if this delivery is for a message sent by current user
      final devices = deliveryData['devices'] as Map<String, dynamic>?;
      if (devices != null) {
        for (final deviceData in devices.values) {
          final deviceInfo = Map<String, dynamic>.from(deviceData as Map);
          final recipientId = deviceInfo['recipientId'] as String?;

          if (recipientId != null && recipientId != _currentUserId) {
            log('New delivery confirmation for message: $messageId');
            _notifyNewDeliveryConfirmation(messageId!, deviceInfo);
            break;
          }
        }
      }
    } catch (e) {
      log('Error handling new delivery confirmation: $e');
    }
  }

  /// Notify about delivery status change
  void _notifyDeliveryStatusChange(
      String messageId, Map<String, dynamic> deliveryData) {
    // This could trigger UI updates, analytics, or other notifications
    log('Delivery status notification for message: $messageId');

    // Calculate delivery statistics
    final stats = _calculateDeliveryStats(deliveryData);
    log('Delivery stats: $stats');
  }

  /// Notify about new delivery confirmation
  void _notifyNewDeliveryConfirmation(
      String messageId, Map<String, dynamic> deviceInfo) {
    // This could trigger UI updates showing message was delivered
    log('New delivery confirmation: $messageId delivered to device ${deviceInfo['deviceId']}');
  }

  /// Calculate delivery statistics for a message
  Map<String, dynamic> _calculateDeliveryStats(
      Map<String, dynamic> deliveryData) {
    final devices = deliveryData['devices'] as Map<String, dynamic>?;

    if (devices == null) {
      return {
        'totalDevices': 0,
        'deliveredDevices': 0,
        'deliveryRate': 0.0,
        'averageDeliveryTime': null,
      };
    }

    final deviceList = devices.values.toList();
    final deliveredDevices = deviceList.where((device) {
      final deviceData = Map<String, dynamic>.from(device as Map);
      return deviceData['deliveredAt'] != null;
    }).toList();

    // Calculate average delivery time
    double? averageDeliveryTime;
    if (deliveredDevices.isNotEmpty) {
      final deliveryTimes = deliveredDevices.map((device) {
        final deviceData = Map<String, dynamic>.from(device as Map);
        return deviceData['deliveredAt'] as int;
      }).toList();

      final minTime = deliveryTimes.reduce((a, b) => a < b ? a : b);
      final totalTime =
          deliveryTimes.fold<int>(0, (sum, time) => sum + (time - minTime));
      averageDeliveryTime = totalTime / deliveredDevices.length;
    }

    return {
      'totalDevices': deviceList.length,
      'deliveredDevices': deliveredDevices.length,
      'deliveryRate': deliveredDevices.length / deviceList.length,
      'averageDeliveryTime': averageDeliveryTime,
    };
  }

  /// Get delivery status for multiple messages
  Future<Map<String, Map<String, dynamic>>> getMultipleMessageDeliveryStatus(
    List<String> messageIds,
  ) async {
    final results = <String, Map<String, dynamic>>{};

    try {
      for (final messageId in messageIds) {
        final status =
            await _deliveryService.getMessageDeliveryStatus(messageId);
        if (status != null) {
          results[messageId] = status;
        }
      }
    } catch (e) {
      log('Error getting multiple message delivery status: $e');
    }

    return results;
  }

  /// Check if message is delivered to all user devices
  Future<bool> isMessageDeliveredToAllDevices(
      String messageId, String recipientId) async {
    try {
      // Get all active devices for recipient
      final devicesSnapshot =
          await _database.ref('delivery_sessions/$recipientId').get();

      if (!devicesSnapshot.exists) return false;

      final devices = Map<String, dynamic>.from(devicesSnapshot.value as Map);
      final activeDevices = devices.entries.where((entry) {
        final deviceData = Map<String, dynamic>.from(entry.value as Map);
        return deviceData['active'] == true;
      }).toList();

      if (activeDevices.isEmpty) return false;

      // Check delivery status for this message
      final deliverySnapshot =
          await _database.ref('message_delivery/$messageId/devices').get();

      if (!deliverySnapshot.exists) return false;

      final deliveredDevices =
          Map<String, dynamic>.from(deliverySnapshot.value as Map);

      // Check if message is delivered to at least one active device
      for (final activeDevice in activeDevices) {
        final deviceId = activeDevice.key;
        if (deliveredDevices.containsKey(deviceId)) {
          return true; // Message delivered to at least one active device
        }
      }

      return false;
    } catch (e) {
      log('Error checking if message delivered to all devices: $e');
      return false;
    }
  }

  /// Get delivery summary for a chat
  Future<Map<String, dynamic>> getChatDeliverySummary(String chatId) async {
    try {
      final snapshot = await _database
          .ref('message_delivery')
          .orderByChild('chatId')
          .equalTo(chatId)
          .get();

      if (!snapshot.exists) {
        return {
          'totalMessages': 0,
          'deliveredMessages': 0,
          'deliveryRate': 0.0,
          'averageDeliveryTime': null,
        };
      }

      final deliveryData = Map<String, dynamic>.from(snapshot.value as Map);
      final messages = deliveryData.values.toList();

      int deliveredCount = 0;
      final deliveryTimes = <int>[];

      for (final messageData in messages) {
        final msgData = Map<String, dynamic>.from(messageData as Map);
        final devices = msgData['devices'] as Map<String, dynamic>?;

        if (devices != null && devices.isNotEmpty) {
          deliveredCount++;

          // Get earliest delivery time for this message
          int? earliestTime;
          for (final deviceData in devices.values) {
            final deviceInfo = Map<String, dynamic>.from(deviceData as Map);
            final deliveredAt = deviceInfo['deliveredAt'] as int?;

            if (deliveredAt != null) {
              if (earliestTime == null || deliveredAt < earliestTime) {
                earliestTime = deliveredAt;
              }
            }
          }

          if (earliestTime != null) {
            deliveryTimes.add(earliestTime);
          }
        }
      }

      // Calculate average delivery time
      double? averageDeliveryTime;
      if (deliveryTimes.isNotEmpty) {
        final minTime = deliveryTimes.reduce((a, b) => a < b ? a : b);
        final totalTime =
            deliveryTimes.fold<int>(0, (sum, time) => sum + (time - minTime));
        averageDeliveryTime = totalTime / deliveryTimes.length;
      }

      return {
        'totalMessages': messages.length,
        'deliveredMessages': deliveredCount,
        'deliveryRate':
            messages.isNotEmpty ? deliveredCount / messages.length : 0.0,
        'averageDeliveryTime': averageDeliveryTime,
      };
    } catch (e) {
      log('Error getting chat delivery summary: $e');
      return {
        'totalMessages': 0,
        'deliveredMessages': 0,
        'deliveryRate': 0.0,
        'averageDeliveryTime': null,
      };
    }
  }

  /// Cleanup and dispose
  Future<void> dispose() async {
    try {
      // Cancel all listeners
      for (final listener in _deliveryListeners.values) {
        await listener.cancel();
      }
      _deliveryListeners.clear();

      _isInitialized = false;
      log('MultiDeviceDeliveryManager disposed');
    } catch (e) {
      log('Error disposing MultiDeviceDeliveryManager: $e');
    }
  }

  /// Check if manager is initialized
  bool get isInitialized => _isInitialized;

  /// Get current user ID
  String? get currentUserId => _currentUserId;
}
