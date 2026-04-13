import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:chattik/app_data/service/message_delivery/message_delivery_service.dart';
import 'package:chattik/app_data/service/call/integrations/notification_integration.dart';
import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart' as fci;
import 'package:flutter_callkit_incoming/entities/call_kit_params.dart' as fci;
import 'package:flutter_callkit_incoming/entities/notification_params.dart'
    as fci;
import 'package:uuid/uuid.dart';

/// Background message handler for FCM
/// Handles delivery status marking when app is in background/terminated
/// Must be a top-level function for Android background processing
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase if not already initialized
  await Firebase.initializeApp();

  try {
    log('Background message received: ${message.messageId}');
    log('Message data: ${message.data}');

    final data = message.data;
    final messageType = data['type'] as String?;

    // Handle different message types
    switch (messageType) {
      case 'message':
        await _handleChatMessageDelivery(message);
        break;
      case 'group_message':
        await _handleGroupMessageDelivery(message);
        break;
      case 'delivery_confirmation':
        await _handleDeliveryConfirmation(message);
        break;
      case 'call':
      case 'group_call':
        await _handleCallInBackground(message);
        break;
      case 'call_sync':
        await _handleCallSyncInBackground(message);
        break;
      default:
        log('Unknown message type in background: $messageType');
    }
  } catch (e) {
    log('Error handling background message: $e');
  }
}

/// Handle chat message delivery in background
Future<void> _handleChatMessageDelivery(RemoteMessage message) async {
  try {
    final data = message.data;
    final messageId = data['messageId'] as String?;
    final chatId = data['chatId'] as String?;
    final senderId = data['senderId'] as String?;
    final recipientId = data['recipientId'] as String?;

    if (messageId == null ||
        chatId == null ||
        senderId == null ||
        recipientId == null) {
      log('Missing required fields for message delivery tracking');
      return;
    }

    // Mark message as delivered from background
    await MessageDeliveryService.markDeliveredFromBackground(
      messageId: messageId,
      chatId: chatId,
      recipientId: recipientId,
      messageData: {
        'senderId': senderId,
        'messageText': data['messageText'] ?? '',
        'timestamp': data['timestamp'] ?? DateTime.now().toIso8601String(),
        'backgroundProcessed': true,
      },
    );

    log('Chat message marked as delivered in background: $messageId');
  } catch (e) {
    log('Error handling chat message delivery in background: $e');
  }
}

/// Handle group message delivery in background
Future<void> _handleGroupMessageDelivery(RemoteMessage message) async {
  try {
    final data = message.data;
    final messageId = data['messageId'] as String?;
    final groupId = data['groupId'] as String?;
    final senderId = data['senderId'] as String?;
    final recipientId = data['recipientId'] as String?;

    if (messageId == null ||
        groupId == null ||
        senderId == null ||
        recipientId == null) {
      log('Missing required fields for group message delivery tracking');
      return;
    }

    // Mark group message as delivered from background
    await MessageDeliveryService.markDeliveredFromBackground(
      messageId: messageId,
      chatId: groupId, // Use groupId as chatId for consistency
      recipientId: recipientId,
      messageData: {
        'senderId': senderId,
        'messageText': data['messageText'] ?? '',
        'timestamp': data['timestamp'] ?? DateTime.now().toIso8601String(),
        'isGroupMessage': true,
        'groupId': groupId,
        'backgroundProcessed': true,
      },
    );

    log('Group message marked as delivered in background: $messageId');
  } catch (e) {
    log('Error handling group message delivery in background: $e');
  }
}

/// Handle delivery confirmation messages
Future<void> _handleDeliveryConfirmation(RemoteMessage message) async {
  try {
    final data = message.data;
    final originalMessageId = data['originalMessageId'] as String?;
    final deliveredBy = data['deliveredBy'] as String?;
    final deliveredAt = data['deliveredAt'] as String?;

    if (originalMessageId == null) {
      log('Missing originalMessageId for delivery confirmation');
      return;
    }

    log('Delivery confirmation received for message: $originalMessageId');
    log('Delivered by: $deliveredBy at: $deliveredAt');

    // This could trigger local notifications, analytics, or UI updates
    // For now, just log the confirmation
  } catch (e) {
    log('Error handling delivery confirmation in background: $e');
  }
}

/// Handle call_sync messages in background
Future<void> _handleCallSyncInBackground(RemoteMessage message) async {
  try {
    final data = message.data;
    final action = data['action'] as String?;
    final callId = data['callId'] as String?;
    final kitId = data['kitId'] as String?; // prefer kitId if provided

    if (callId == null || action == null) return;

    // Best-effort: initialize notifications and clear specific call
    await NotificationIntegration.instance.initialize();

    switch (action) {
      case 'stop_ringing':
      case 'call_ended':
      case 'call_canceled':
      case 'canceled':
        // Clear any local notifications for this call
        await NotificationIntegration.instance.clearCall(callId);
        // Also ensure system call UI is dismissed (Android ConnectionService / iOS CallKit)
        try {
          final idToEnd = (kitId?.isNotEmpty ?? false) ? kitId! : callId;
          await fci.FlutterCallkitIncoming.endCall(idToEnd);
        } catch (e) {
          // If specific end fails (due to id mismatch), try ending all
          try {
            await fci.FlutterCallkitIncoming.endAllCalls();
          } catch (_) {}
        }
        log('Cleared call notification and ended system UI in background for call: $callId');
        break;
      default:
        log('Unhandled call_sync action in background: $action');
    }
  } catch (e) {
    log('Error handling call_sync in background: $e');
  }
}

/// Handle call invite in background (1:1 and group)
Future<void> _handleCallInBackground(RemoteMessage message) async {
  try {
    final data = message.data;

    final originalId =
        ((data['callId'] as String?) ?? (data['channelName'] as String?) ?? '')
            .toString();
    final callType = (data['callType'] as String?) ?? 'voice';
    final isGroup = data['type'] == 'group_call' ||
        data['isGroupCall'] == 'true' ||
        data['isGroupCall'] == true;
    final callerName = (data['callerName'] as String?) ??
        (data['contactName'] as String?) ??
        'Unknown';
    final callerId =
        (data['callerId'] as String?) ?? (data['contactId'] as String?);
    final callerProfileUrl = (data['callerProfileUrl'] as String?) ?? '';

    if (originalId.isEmpty) {
      log('Background call handler: missing callId, ignoring');
      return;
    }

    // Normalize to a UUID for CallKit if needed
    final uuidRegex = RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}?');
    final kitId = uuidRegex.hasMatch(originalId)
        ? originalId
        : const Uuid().v5(Uuid.NAMESPACE_URL, originalId);

    // Show native CallKit/ConnectionService UI immediately
    try {
      final params = fci.CallKitParams(
        id: kitId,
        nameCaller: isGroup
            ? (data['groupName']?.toString() ?? callerName)
            : callerName,
        appName: 'Chattick',
        avatar: callerProfileUrl,
        type: callType.toLowerCase() == 'video' ? 1 : 0,
        duration: 60,
        textAccept: 'Accept',
        textDecline: 'Decline',
        missedCallNotification: const fci.NotificationParams(
          showNotification: true,
          isShowCallback: false,
          subtitle: 'Missed call',
          callbackText: 'Call back',
        ),
        extra: {
          ...data.map((k, v) => MapEntry(k, v.toString())),
          'originalCallId': originalId,
          'kitId': kitId,
        },
      );
      await fci.FlutterCallkitIncoming.showCallkitIncoming(params);
      log('CallKit/ConnectionService UI requested for background call: $originalId');
    } catch (e) {
      log('Failed to present CallKit/ConnectionService in background: $e');
    }

    // Build a normalized payload used by NotificationIntegration and foreground FSM
    final payload = <String, dynamic>{
      'type': isGroup ? 'group_call' : 'call',
      'callId': originalId,
      'channelName': originalId,
      'callType': callType,
      'callerName': callerName,
      if (callerId != null) 'callerId': callerId,
      'callerProfileUrl': callerProfileUrl,
      'isGroupCall': isGroup,
      if (data['groupId'] != null) 'groupId': data['groupId'],
      if (data['participants'] != null) 'participants': data['participants'],
      'kitId': kitId,
      'timestamp': DateTime.now().toIso8601String(),
    };

    // Initialize notifications and show local fallback (kept for older Android/iOS)
    await NotificationIntegration.instance.initialize();
    await NotificationIntegration.instance.processIncomingCallPayload(payload);
    log('Background call notification displayed for call: $originalId');

    // Persist payload for main isolate handoff (to transition FSM and show UI)
    await _persistPendingBackgroundCall(payload);
    log('Persisted pending background call payload for call: $originalId');
  } catch (e) {
    log('Error handling call in background: $e');
  }
}

Future<void> _persistPendingBackgroundCall(Map<String, dynamic> payload) async {
  try {
    final callId = payload['callId'] as String?;
    if (callId == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pending_call_$callId', messageDataToString(payload));
    await prefs.setString('last_background_call', callId);
  } catch (e) {
    log('Error persisting pending background call: $e');
  }
}

String messageDataToString(Map<String, dynamic> data) {
  dynamic normalize(dynamic v) {
    if (v == null || v is String || v is num || v is bool) return v;
    if (v is List) return v.map(normalize).toList();
    if (v is Map) {
      return v.map((k, val) => MapEntry(k.toString(), normalize(val)));
    }
    return v.toString();
  }

  try {
    final normalized = data.map((k, v) => MapEntry(k, normalize(v)));
    return jsonEncode(normalized);
  } catch (_) {
    return jsonEncode({});
  }
}

/// Enhanced background handler with retry logic and error handling
@pragma('vm:entry-point')
Future<void> enhancedBackgroundMessageHandler(RemoteMessage message) async {
  const maxRetries = 3;
  int retryCount = 0;

  while (retryCount < maxRetries) {
    try {
      await firebaseMessagingBackgroundHandler(message);
      return; // Success, exit retry loop
    } catch (e) {
      retryCount++;
      log('Background handler attempt $retryCount failed: $e');

      if (retryCount < maxRetries) {
        // Wait before retrying (exponential backoff)
        await Future.delayed(Duration(seconds: retryCount * 2));
      } else {
        log('Background handler failed after $maxRetries attempts');
        // Could send error report or fallback handling here
      }
    }
  }
}

/// Process delivery status for silent notifications (iOS)
@pragma('vm:entry-point')
Future<void> processSilentNotificationDelivery(
    Map<String, dynamic> data) async {
  try {
    await Firebase.initializeApp();

    final messageType = data['type'] as String?;

    if (messageType == 'message' || messageType == 'group_message') {
      final messageId = data['messageId'] as String?;
      final chatId = data['chatId'] as String? ?? data['groupId'] as String?;
      final recipientId = data['recipientId'] as String?;

      if (messageId != null && chatId != null && recipientId != null) {
        await MessageDeliveryService.markDeliveredFromBackground(
          messageId: messageId,
          chatId: chatId,
          recipientId: recipientId,
          messageData: {
            ...data,
            'silentNotificationProcessed': true,
            'platform': 'ios',
          },
        );

        log('Silent notification processed for message: $messageId');
      }
    }
  } catch (e) {
    log('Error processing silent notification delivery: $e');
  }
}
