import 'package:chattik/app_data/model/firestore_notification_model.dart';
import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:chattik/app_data/service/firestore_notification_service.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'fcm/fcm_service.dart';

class NotificationService {
  final FirebaseDatabase _realTimeDb = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );
  final _authService = AuthService();
  final _fcmService = FCMService.instance;
  final FirestoreNotificationService _firestoreService =
      FirestoreNotificationService.instance;

  static NotificationService? _instance;
  static NotificationService get instance =>
      _instance ??= NotificationService._();

  NotificationService._();

  /// Send message notification to user
  Future<void> sendMessageNotification({
    required String receiverUid,
    required String senderName,
    required String messageText,
    required String chatRoomId,
    required MessageType messageType,
    required String messageId,
    String? senderProfileUrl,
    bool isMedia = false,
  }) async {
    try {
      // Check if chat is muted in user's conversation settings
      final isMuted = await _isChatMuted(chatRoomId, receiverUid);
      if (isMuted) {
        debugPrint(
            'Chat is muted, skipping notification for chat: $chatRoomId');
        return;
      }

      // Check if receiver has notifications enabled for this chat
      final notificationSettings =
          await _getChatNotificationSettings(chatRoomId, receiverUid);

      if (!_shouldSendNotification(notificationSettings, 'newConversation')) {
        debugPrint('Notifications disabled for chat: $chatRoomId');
        return;
      }

      final messageBody = messageType == MessageType.text
          ? messageText
          : _getMediaMessageText(messageType);

      final notificationData = {
        'type': 'message',
        'chatRoomId': chatRoomId,
        'messageId': messageId,
        'senderId': _authService.getCurrentUser()?.uid ?? '',
        'senderName': senderName,
        'messageText': messageBody,
        'messageType': messageType.toShortString(),
        'timestamp': DateTime.now().toIso8601String(),
        'senderProfileUrl': senderProfileUrl ?? '',
        'isMedia': isMedia.toString(),
      };

      await _firestoreService.sendNotification(
        recipientUid: receiverUid,
        title: senderName,
        body: messageBody,
        type: FirestoreNotificationType.message,
        category: FirestoreNotificationCategory.all,
        imageUrl: senderProfileUrl,
        senderName: senderName,
        senderImageUrl: senderProfileUrl,
        payload: {
          'chatRoomId': chatRoomId,
          'messageId': messageId,
          'messageType': messageType.toShortString(),
          'isMedia': isMedia,
        },
      );

      await _fcmService.sendNotification(
        recipientUid: receiverUid,
        title: senderName,
        body: messageBody,
        data: notificationData,
        imageUrl: senderProfileUrl,
      );

      // Also send a lightweight data-only message for delivery tracking in background
      await _fcmService.sendDataMessage(
        recipientUid: receiverUid,
        data: {
          'type': 'message',
          'chatId': chatRoomId, // alias used by background handler
          'messageId': messageId,
          'senderId': _authService.getCurrentUser()?.uid ?? '',
          'recipientId': receiverUid,
          'timestamp': DateTime.now().toIso8601String(),
        },
        collapseKey: 'msg_$messageId',
        ttl: const Duration(seconds: 30),
        androidPriority: 'high',
      );

      debugPrint('Message notification sent to: $receiverUid');
    } catch (e) {
      debugPrint('Error sending message notification: $e');
    }
  }

  /// Send group message notification to all members
  Future<void> sendGroupMessageNotification({
    required String groupId,
    required String senderName,
    required String messageText,
    required MessageType messageType,
    required List<String> memberUids,
    required String groupName,
    required String messageId,
    String? senderProfileUrl,
  }) async {
    try {
      final senderUid = _authService.getCurrentUser()?.uid;
      if (senderUid == null) return;

      final messageBody = messageType == MessageType.text
          ? messageText
          : _getMediaMessageText(messageType);

      final List<String> recipients = [];

      // Send notification to each member (excluding sender) with token pruning
      for (final memberUid in memberUids) {
        if (memberUid == senderUid) continue; // Skip sender

        // Check if member has group notifications enabled
        final notificationStatus =
            await _getGroupNotificationSettings(groupId, memberUid);

        if (notificationStatus == 'muted' || notificationStatus == 'none') {
          debugPrint('Group notifications disabled for member: $memberUid');
          continue;
        }

        final notificationData = {
          'type': 'group_message',
          'groupId': groupId,
          'messageId': messageId,
          'senderId': senderUid,
          'senderName': senderName,
          'groupName': groupName,
          'messageText': messageBody,
          'messageType': messageType.toShortString(),
          'timestamp': DateTime.now().toIso8601String(),
          'senderProfileUrl': senderProfileUrl ?? '',
        };

        await _fcmService.sendNotification(
          recipientUid: memberUid,
          title: groupName,
          body: '$senderName: $messageBody',
          data: notificationData,
          imageUrl: senderProfileUrl,
        );

        // Also send a lightweight data-only message per member for delivery tracking
        await _fcmService.sendDataMessage(
          recipientUid: memberUid,
          data: {
            'type': 'group_message',
            'groupId': groupId,
            'messageId': messageId,
            'senderId': senderUid,
            'recipientId': memberUid,
            'timestamp': DateTime.now().toIso8601String(),
          },
          collapseKey: 'group_msg_$messageId',
          ttl: const Duration(seconds: 30),
          androidPriority: 'high',
        );

        recipients.add(memberUid);
      }

      // Record a single Firestore notification for all recipients (excluding sender)
      if (recipients.isNotEmpty) {
        await _firestoreService.sendNotificationToMultiple(
          recipientUids: recipients,
          title: groupName,
          body: '$senderName: $messageBody',
          type: FirestoreNotificationType.groupMessage,
          category: FirestoreNotificationCategory.all,
          imageUrl: senderProfileUrl,
          senderName: senderName,
          senderImageUrl: senderProfileUrl,
          payload: {
            'groupId': groupId,
            'messageId': messageId,
            'messageType': messageType.toShortString(),
          },
        );
      }

      debugPrint('Group message notifications sent for group: $groupId');
    } catch (e) {
      debugPrint('Error sending group message notification: $e');
    }
  }

  /// Send call notification
  Future<void> sendCallNotification({
    required String receiverUid,
    required String callerName,
    required String callId,
    required String callType, // 'voice' or 'video'
    String? callerProfileUrl,
  }) async {
    try {
      // Check if receiver has call notifications enabled
      final notificationSettings =
          await _getUserNotificationSettings(receiverUid, 'calls');
      if (!_shouldSendNotification(notificationSettings, 'calls')) {
        debugPrint(
            'Call notifications disabled for user: $receiverUid');
        return;
      }

      final notificationData = {
        'type': 'call',
        'callId': callId,
        'callType': callType,
        'callerId': _authService.getCurrentUser()?.uid ?? '',
        'callerName': callerName,
        'timestamp': DateTime.now().toIso8601String(),
        'callerProfileUrl': callerProfileUrl ?? '',
        // Added for consistency with handlers/UI fallbacks
        'channelName': callId,
        'contactId': _authService.getCurrentUser()?.uid ?? '',
        'contactName': callerName,
        'isGroupCall': 'false',
      };

      // Use data-only push to ensure background handler runs to show incoming UI
      await _fcmService.sendDataMessage(
        recipientUid: receiverUid,
        data: notificationData,
        collapseKey: 'call_$callId',
        ttl: const Duration(seconds: 60),
        androidPriority: 'high',
      );

      // Record Firestore notification
      await _firestoreService.sendNotification(
        recipientUid: receiverUid,
        title: 'Incoming ${_capitalizeFirst(callType)} Call',
        body: '$callerName is calling you',
        type: FirestoreNotificationType.call,
        category: FirestoreNotificationCategory.all,
        imageUrl: callerProfileUrl,
        senderName: callerName,
        senderImageUrl: callerProfileUrl,
        payload: {
          'callId': callId,
          'callType': callType,
        },
      );

      debugPrint('Call notification sent to: $receiverUid');
    } catch (e) {
      debugPrint('Error sending call notification: $e');
    }
  }

  /// Send group call notification
  Future<void> sendGroupCallNotification({
    required String groupId,
    required String groupName,
    required List<String> memberUids,
    required String callerUid,
    required String callId,
    required String callType,
    String? callerName,
    String? callerProfileUrl,
  }) async {
    try {
      for (final memberUid in memberUids) {
        final notificationData = {
          'type': 'group_call',
          'groupId': groupId,
          'groupName': groupName,
          'callId': callId,
          'callType': callType,
          'callerId': callerUid,
          'callerName': callerName ?? callerUid,
          'timestamp': DateTime.now().toIso8601String(),
          'callerProfileUrl': callerProfileUrl ?? '',
        };

        // Use data-only push to ensure background handler runs to show incoming UI
        await _fcmService.sendDataMessage(
          recipientUid: memberUid,
          data: notificationData,
          collapseKey: 'group_call_$callId',
          ttl: const Duration(seconds: 60),
          androidPriority: 'high',
        );
      }

      debugPrint('Group call notifications sent for group: $groupId');
    } catch (e) {
      debugPrint('Error sending group call notifications: $e');
    }
  }

  /// Send group invitation notification
  Future<void> sendGroupInvitationNotification({
    required String receiverUid,
    required String inviterName,
    required String groupId,
    required String groupName,
    String? inviterProfileUrl,
  }) async {
    try {
      final notificationData = {
        'type': 'group_invitation',
        'groupId': groupId,
        'groupName': groupName,
        'inviterId': _authService.getCurrentUser()?.uid ?? '',
        'inviterName': inviterName,
        'timestamp': DateTime.now().toIso8601String(),
        'inviterProfileUrl': inviterProfileUrl ?? '',
      };

      await _fcmService.sendNotification(
        recipientUid: receiverUid,
        title: 'Group Invitation',
        body: '$inviterName invited you to join "$groupName"',
        data: notificationData,
        imageUrl: inviterProfileUrl,
        isCall: false,
      );

      // Record Firestore notification
      await _firestoreService.sendNotification(
        recipientUid: receiverUid,
        title: 'Group Invitation',
        body: '$inviterName invited you to join "$groupName"',
        type: FirestoreNotificationType.groupInvitation,
        category: FirestoreNotificationCategory.groupInvitations,
        imageUrl: inviterProfileUrl,
        senderId: groupId,
        senderName: groupName,
        senderImageUrl: inviterProfileUrl,
        payload: {
          'groupId': groupId,
          'groupName': groupName,
        },
      );

      debugPrint('Group invitation notification sent to: $receiverUid');
    } catch (e) {
      debugPrint('Error sending group invitation notification: $e');
    }
  }

  /// Send contact request notification
  Future<void> sendContactRequestNotification({
    required String receiverUid,
    required String requesterName,
    required String chatRoomId,
    String? requesterProfileUrl,
  }) async {
    try {
      final notificationData = {
        'type': 'contact_request',
        'chatRoomId': chatRoomId,
        'requesterId': _authService.getCurrentUser()?.uid ?? '',
        'requesterName': requesterName,
        'timestamp': DateTime.now().toIso8601String(),
        'requesterProfileUrl': requesterProfileUrl ?? '',
      };

      await _fcmService.sendNotification(
        recipientUid: receiverUid,
        title: 'Contact Request',
        body: '$requesterName wants to send you a message',
        data: notificationData,
        imageUrl: requesterProfileUrl,
      );

      // Record Firestore notification
      await _firestoreService.sendNotification(
        recipientUid: receiverUid,
        title: 'Contact Request',
        body: '$requesterName wants to send you a message',
        type: FirestoreNotificationType.contactRequest,
        category: FirestoreNotificationCategory.contactRequests,
        imageUrl: requesterProfileUrl,
        senderName: requesterName,
        senderImageUrl: requesterProfileUrl,
        payload: {
          'chatRoomId': chatRoomId,
        },
      );

      debugPrint('Contact request notification sent to: $receiverUid');
    } catch (e) {
      debugPrint('Error sending contact request notification: $e');
    }
  }

  /// Send contact request accepted notification
  Future<void> sendContactRequestAcceptedNotification({
    required String receiverUid,
    required String accepterName,
    String? accepterProfileUrl,
  }) async {
    try {
      final notificationData = {
        'type': 'contact_request_accepted',
        'accepterId': _authService.getCurrentUser()?.uid ?? '',
        'accepterName': accepterName,
        'timestamp': DateTime.now().toIso8601String(),
        'accepterProfileUrl': accepterProfileUrl ?? '',
      };

      await _fcmService.sendNotification(
        recipientUid: receiverUid,
        title: 'Contact Request Accepted',
        body: '$accepterName accepted your contact request',
        data: notificationData,
        imageUrl: accepterProfileUrl,
      );

      // Record Firestore notification
      await _firestoreService.sendNotification(
        recipientUid: receiverUid,
        title: 'Contact Request Accepted',
        body: '$accepterName accepted your contact request',
        type: FirestoreNotificationType.contactRequest,
        category: FirestoreNotificationCategory.contactRequests,
        imageUrl: accepterProfileUrl,
        senderName: accepterName,
        senderImageUrl: accepterProfileUrl,
        payload: {
          'action': 'accepted',
          'accepterId': _authService.getCurrentUser()?.uid ?? '',
        },
      );

      debugPrint(
          'Contact request accepted notification sent to: $receiverUid');
    } catch (e) {
      debugPrint('Error sending contact request accepted notification: $e');
    }
  }

  /// Send contact request rejected notification
  Future<void> sendContactRequestRejectedNotification({
    required String receiverUid,
    required String rejecterName,
  }) async {
    try {
      final notificationData = {
        'type': 'contact_request_rejected',
        'rejecterId': _authService.getCurrentUser()?.uid ?? '',
        'rejecterName': rejecterName,
        'timestamp': DateTime.now().toIso8601String(),
      };

      await _fcmService.sendNotification(
        recipientUid: receiverUid,
        title: 'Contact Request Declined',
        body: '$rejecterName declined your contact request',
        data: notificationData,
      );

      // Record Firestore notification
      await _firestoreService.sendNotification(
        recipientUid: receiverUid,
        title: 'Contact Request Declined',
        body: '$rejecterName declined your contact request',
        type: FirestoreNotificationType.contactRequest,
        category: FirestoreNotificationCategory.contactRequests,
        senderName: rejecterName,
        payload: {
          'action': 'rejected',
          'rejecterId': _authService.getCurrentUser()?.uid ?? '',
        },
      );

      debugPrint(
          'Contact request rejected notification sent to: $receiverUid');
    } catch (e) {
      debugPrint('Error sending contact request rejected notification: $e');
    }
  }

  /// Send payment success notification
  Future<void> sendPaymentSuccessNotification({
    required String recipientUid,
    required String priceString,
    required String productId,
    required double price,
    required String currency,
    String? navigationRoute,
  }) async {
    try {
      final notificationData = {
        'type': 'payment_success',
        'productId': productId,
        'price': price.toString(),
        'priceString': priceString,
        'currency': currency,
        'timestamp': DateTime.now().toIso8601String(),
      };

      await _fcmService.sendNotification(
        recipientUid: recipientUid,
        title: 'Payment Successful',
        body: 'Your purchase of $priceString has been completed successfully.',
        data: notificationData,
      );

      // Record Firestore notification
      await _firestoreService.sendNotification(
        recipientUid: recipientUid,
        title: 'Payment Successful',
        body: 'Your purchase of $priceString has been completed successfully.',
        type: FirestoreNotificationType.payment,
        category: FirestoreNotificationCategory.paymentsWithdrawals,
        payload: {
          'productId': productId,
          'price': price,
          'priceString': priceString,
          'currency': currency,
        },
        navigationRoute: navigationRoute ?? '/payments',
      );

      debugPrint('Payment success notification sent to: $recipientUid');
    } catch (e) {
      debugPrint('Error sending payment success notification: $e');
    }
  }

  /// Send subscription purchase success notification
  Future<void> sendSubscriptionPurchaseNotification({
    required String recipientUid,
    required String priceString,
    required String productId,
    required double price,
    required String currency,
  }) async {
    try {
      final notificationData = {
        'type': 'subscription_purchase',
        'productId': productId,
        'price': price.toString(),
        'priceString': priceString,
        'currency': currency,
        'timestamp': DateTime.now().toIso8601String(),
      };

      await _fcmService.sendNotification(
        recipientUid: recipientUid,
        title: 'Subscription Activated',
        body:
            'Your subscription of $priceString has been activated successfully.',
        data: notificationData,
      );

      // Record Firestore notification
      await _firestoreService.sendNotification(
        recipientUid: recipientUid,
        title: 'Subscription Activated',
        body:
            'Your subscription of $priceString has been activated successfully.',
        type: FirestoreNotificationType.payment,
        category: FirestoreNotificationCategory.paymentsWithdrawals,
        payload: {
          'productId': productId,
          'price': price,
          'priceString': priceString,
          'currency': currency,
          'purchaseType': 'subscription',
        },
        navigationRoute: '/account',
      );

      debugPrint(
          'Subscription purchase notification sent to: $recipientUid');
    } catch (e) {
      debugPrint('Error sending subscription purchase notification: $e');
    }
  }

  /// Send points purchase success notification
  Future<void> sendPointsPurchaseNotification({
    required String recipientUid,
    required String priceString,
    required String productId,
    required double price,
    required String currency,
    required int points,
  }) async {
    try {
      final notificationData = {
        'type': 'points_purchase',
        'productId': productId,
        'price': price.toString(),
        'priceString': priceString,
        'currency': currency,
        'points': points,
        'timestamp': DateTime.now().toIso8601String(),
      };

      await _fcmService.sendNotification(
        recipientUid: recipientUid,
        title: 'Points Purchased',
        body: 'You successfully purchased $points points for $priceString.',
        data: notificationData,
      );

      // Record Firestore notification
      await _firestoreService.sendNotification(
        recipientUid: recipientUid,
        title: 'Points Purchased',
        body: 'You successfully purchased $points points for $priceString.',
        type: FirestoreNotificationType.payment,
        category: FirestoreNotificationCategory.paymentsWithdrawals,
        payload: {
          'productId': productId,
          'price': price,
          'priceString': priceString,
          'currency': currency,
          'points': points,
          'purchaseType': 'points',
        },
        navigationRoute: '/withdrawals',
      );

      debugPrint('Points purchase notification sent to: $recipientUid');
    } catch (e) {
      debugPrint('Error sending points purchase notification: $e');
    }
  }

  /// Send call ended notification (to cancel active call notifications)
  Future<void> sendCallEndedNotification({
    required String callId,
    required List<String> memberUids,
  }) async {
    try {
      for (final memberUid in memberUids) {
        final notificationData = {
          'type': 'call_ended',
          'callId': callId,
          'timestamp': DateTime.now().toIso8601String(),
        };

        await _fcmService.sendNotification(
          recipientUid: memberUid,
          title: 'Call Ended',
          body: 'Call has ended',
          data: notificationData,
        );
      }

      debugPrint('Call ended notifications sent for call: $callId');
    } catch (e) {
      debugPrint('Error sending call ended notification: $e');
    }
  }

  /// Check if a chat is muted for the user
  Future<bool> _isChatMuted(String chatRoomId, String uid) async {
    try {
      final conversationRef =
          _realTimeDb.ref('users/$uid/conversations/$chatRoomId');
      final snapshot = await conversationRef.get();

      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        return data['muteChat'] ?? false;
      }

      return false; // Default to not muted if no conversation found
    } catch (e) {
      debugPrint('Error checking if chat is muted: $e');
      return false;
    }
  }

  /// Get chat notification settings
  Future<Map<String, dynamic>> _getChatNotificationSettings(
      String chatRoomId, String uid) async {
    try {
      final settingsRef =
          _realTimeDb.ref('chatRooms/$chatRoomId/$uid/notification');
      final snapshot = await settingsRef.get();

      if (snapshot.exists) {
        return Map<String, dynamic>.from(snapshot.value as Map);
      }

      return {}; // Default to empty if no settings
    } catch (e) {
      debugPrint('Error getting chat notification settings: $e');
      return {};
    }
  }

  /// Get group notification status for member
  Future<String> _getGroupNotificationSettings(
      String groupId, String memberUid) async {
    try {
      final memberRef = _realTimeDb
          .ref('groupChats/$groupId/members/$memberUid/notifications');
      final snapshot = await memberRef.get();

      if (snapshot.exists) {
        return snapshot.value as String;
      }

      return 'all'; // Default to all notifications
    } catch (e) {
      debugPrint('Error getting group notification status: $e');
      return 'all';
    }
  }

  /// Check if notification should be sent based on settings
  bool _shouldSendNotification(Map<String, dynamic> settings, String type) {
    if (settings.isEmpty) return true; // Default to enabled

    final value = settings[type];
    return value != 'none' && value != 'muted';
  }

  /// Get media message text
  String _getMediaMessageText(MessageType messageType) {
    switch (messageType) {
      case MessageType.image:
        return '📷 Photo';
      case MessageType.video:
        return '🎥 Video';
      case MessageType.audio:
        return '🎵 Voice message';
      case MessageType.document:
        return '📄 Document';
      default:
        return 'Media message';
    }
  }

  /// Clear notifications when user opens chat
  Future<void> clearChatNotifications(String chatRoomId) async {
    // Clear local notifications for this chat
    await FCMService.instance.clearAllNotifications();
    debugPrint('Cleared notifications for chat: $chatRoomId');
  }

  /// Update user's notification preferences
  Future<void> updateNotificationPreferences({
    required String uid,
    required Map<String, dynamic> preferences,
  }) async {
    try {
      final preferencesRef =
          _realTimeDb.ref('users/$uid/notificationPreferences');
      await preferencesRef.update(preferences);
      debugPrint('Updated notification preferences for: $uid');
    } catch (e) {
      debugPrint('Error updating notification preferences: $e');
    }
  }

  /// Update user's notification settings (FCM-style)
  Future<void> updateNotificationSettings({
    required String userId,
    bool? messages,
    bool? calls,
    bool? groups,
    bool? contacts,
  }) async {
    try {
      final updates = <String, dynamic>{};

      if (messages != null) updates['messages'] = messages;
      if (calls != null) updates['calls'] = calls;
      if (groups != null) updates['groups'] = groups;
      if (contacts != null) updates['contacts'] = contacts;

      if (updates.isNotEmpty) {
        await _realTimeDb
            .ref('users/$userId/notification_settings')
            .update(updates);
        debugPrint('Notification settings updated for user: $userId');
      }
    } catch (e) {
      debugPrint('Error updating notification settings: $e');
    }
  }

  /// Get user's notification settings
  Future<Map<String, bool>> getUserNotificationSettings(String userId) async {
    try {
      final snapshot =
          await _realTimeDb.ref('users/$userId/notification_settings').get();

      if (snapshot.exists) {
        final settings = Map<String, dynamic>.from(snapshot.value as Map);
        return {
          'messages': settings['messages'] ?? true,
          'calls': settings['calls'] ?? true,
          'groups': settings['groups'] ?? true,
          'contacts': settings['contacts'] ?? true,
        };
      }

      // Default settings if not found
      return {
        'messages': true,
        'calls': true,
        'groups': true,
        'contacts': true,
      };
    } catch (e) {
      debugPrint('Error getting notification settings: $e');
      // Return default settings on error
      return {
        'messages': true,
        'calls': true,
        'groups': true,
        'contacts': true,
      };
    }
  }

  /// Check if user should receive notification based on chat settings
  Future<bool> shouldSendMessageNotification({
    required String receiverId,
    required String chatRoomId,
    bool isGroup = false,
  }) async {
    try {
      // For individual chats, check if the chat is muted first
      if (!isGroup) {
        final isMuted = await _isChatMuted(chatRoomId, receiverId);
        if (isMuted) {
          return false;
        }
      }

      String settingsPath;

      if (isGroup) {
        // Check group notification settings
        settingsPath =
            'groupChats/$chatRoomId/members/$receiverId/notifications';
      } else {
        // Check individual chat notification settings
        settingsPath = 'chatRooms/$chatRoomId/$receiverId/notification';
      }

      final snapshot = await _realTimeDb.ref(settingsPath).get();

      if (snapshot.exists) {
        final settings = snapshot.value;

        if (settings is Map) {
          final notificationSettings = Map<String, dynamic>.from(settings);

          // Check if chat is muted
          if (isGroup) {
            return notificationSettings['status'] != 'muted';
          } else {
            return notificationSettings['newConversation'] != 'none';
          }
        } else if (settings is String) {
          // For group members, check notification status
          return settings != 'muted';
        }
      }

      return true; // Default to sending notifications
    } catch (e) {
      debugPrint('Error checking notification settings: $e');
      return true; // Default to sending notifications on error
    }
  }

  /// Send notification about message status update (delivered/seen)
  Future<void> sendMessageStatusNotification({
    required String receiverId,
    required String messageId,
    required String status,
    required String chatRoomId,
  }) async {
    try {
      debugPrint('Message status updated: $messageId -> $status');
    } catch (e) {
      debugPrint('Error sending message status notification: $e');
    }
  }

  /// Get user's notification settings for a specific type
  Future<Map<String, dynamic>> _getUserNotificationSettings(
      String uid, String type) async {
    try {
      final settingsRef =
          _realTimeDb.ref('users/$uid/notification_settings');
      final snapshot = await settingsRef.get();

      if (snapshot.exists) {
        return Map<String, dynamic>.from(snapshot.value as Map);
      }

      return {}; // Default to empty if no settings
    } catch (e) {
      debugPrint('Error getting user notification settings: $e');
      return {};
    }
  }

  /// Helper method to capitalize first letter
  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }
}
