import 'package:chattik/app_data/service/database_service.dart';
import 'package:chattik/app_data/service/scheduled_message/scheduled_message_service.dart';
import 'package:chattik/app_data/service/scheduled_message/scheduled_message_time_helper.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/isolate_tasks/encryption_tasks.dart';
import 'package:chattik/models/scheduled_message_model.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/dashboard/chats/conversations/service/conversation_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Helper service to schedule messages from chat/group input builders
class MessageSchedulingHelper {
  final _authService = AuthService();
  final _scheduledMessageService = ScheduledMessageService.instance;

  /// Schedule a text message for individual chat
  Future<bool> scheduleTextMessage({
    required String contactId,
    required String message,
    required DateTime scheduledTime,
    required WidgetRef ref,
    String? repliedToMessageId,
    String? repliedMessageText,
    String? repliedToSenderId,
    MessageType? repliedToMessageType,
  }) async {
    try {
      final user = _authService.getCurrentUser();
      if (user == null || user.phoneNumber == null) {
        AppLogger.instance.w('User not authenticated');
        return false;
      }

      // Validate scheduled time with timezone awareness
      final validation =
          ScheduledMessageTimeHelper.validateScheduledTime(scheduledTime);
      if (!validation['isValid']) {
        AppLogger.instance.w('Invalid scheduled time: ${validation['error']}');
        return false;
      }

      final myId = user.phoneNumber!;
      final chatRoomId =
          ConversationService().getChatRoomId(contactId: contactId);
      final messageId = DatabaseService.instance.database.ref().push().key;

      if (messageId == null) {
        AppLogger.instance.w('Failed to generate message ID');
        return false;
      }

      // Encrypt message
      final encryptedMessage = await encryptStringOffMainIsolate(
        data: message,
        identifier: chatRoomId,
      );

      // Log timezone information for debugging
      AppLogger.instance.d(
        'Scheduling message with timezone: ${ScheduledMessageTimeHelper.getTimezoneOffsetString()}',
        null,
      );

      // Prepare message data
      // Note: timestamp, deletionTimestamp, and statusTimestamps will be calculated
      // by Cloud Function when the message is actually sent, not at scheduling time
      final messageData = <String, dynamic>{
        'messageId': messageId,
        'senderId': myId,
        'receiverId': contactId,
        'message': encryptedMessage,
        'type': 'text',
        'status': 'sent',
      };

      // Add reply data if applicable
      if (repliedToMessageId != null &&
          repliedMessageText != null &&
          repliedToSenderId != null &&
          repliedToMessageType != null) {
        final encryptedRepliedMessageText = await encryptStringOffMainIsolate(
          data: repliedMessageText,
          identifier: chatRoomId,
        );

        messageData['repliedToMessageId'] = repliedToMessageId;
        messageData['repliedMessageText'] = encryptedRepliedMessageText;
        messageData['repliedToSenderId'] = repliedToSenderId;
        messageData['repliedToMessageType'] =
            repliedToMessageType.toShortString();
        messageData['isReply'] = true;
      }

      // Schedule the message
      return await _scheduledMessageService.scheduleMessage(
        messageId: messageId,
        scheduledTime: scheduledTime,
        chatType: ChatType.individual,
        chatRoomId: chatRoomId,
        senderId: myId,
        receiverId: contactId,
        messageData: messageData,
      );
    } catch (e, stackTrace) {
      AppLogger.instance.e('Failed to schedule text message', e, stackTrace);
      return false;
    }
  }

  /// Schedule a media message for individual chat (media already uploaded)
  Future<bool> scheduleMediaMessage({
    required String contactId,
    required MessageType type,
    required String mediaUrl,
    required String iv,
    required DateTime scheduledTime,
    required WidgetRef ref,
    String? documentName,
    int? giftPoints,
    String? repliedToMessageId,
    String? repliedMessageText,
    String? repliedToSenderId,
    MessageType? repliedToMessageType,
  }) async {
    try {
      final user = _authService.getCurrentUser();
      if (user == null || user.phoneNumber == null) {
        AppLogger.instance.w('User not authenticated');
        return false;
      }

      final myId = user.phoneNumber!;
      final chatRoomId =
          ConversationService().getChatRoomId(contactId: contactId);
      final messageId = DatabaseService.instance.database.ref().push().key;

      if (messageId == null) {
        AppLogger.instance.w('Failed to generate message ID');
        return false;
      }

      // Prepare message data
      // Note: timestamp, deletionTimestamp, and statusTimestamps will be calculated
      // by Cloud Function when the message is actually sent, not at scheduling time
      final messageData = <String, dynamic>{
        'messageId': messageId,
        'senderId': myId,
        'receiverId': contactId,
        'message': '',
        'type': type.toShortString(),
        'media': {
          'url': mediaUrl,
          'iv': iv,
          if (documentName != null) 'documentName': documentName,
        },
        if (giftPoints != null) 'giftPoints': giftPoints,
        'status': 'sent',
      };

      // Add reply data if applicable
      if (repliedToMessageId != null &&
          repliedMessageText != null &&
          repliedToSenderId != null &&
          repliedToMessageType != null) {
        final encryptedRepliedMessageText = await encryptStringOffMainIsolate(
          data: repliedMessageText,
          identifier: chatRoomId,
        );

        messageData['repliedToMessageId'] = repliedToMessageId;
        messageData['repliedMessageText'] = encryptedRepliedMessageText;
        messageData['repliedToSenderId'] = repliedToSenderId;
        messageData['repliedToMessageType'] =
            repliedToMessageType.toShortString();
        messageData['isReply'] = true;
      }

      // Schedule the message
      return await _scheduledMessageService.scheduleMessage(
        messageId: messageId,
        scheduledTime: scheduledTime,
        chatType: ChatType.individual,
        chatRoomId: chatRoomId,
        senderId: myId,
        receiverId: contactId,
        messageData: messageData,
      );
    } catch (e, stackTrace) {
      AppLogger.instance.e('Failed to schedule media message', e, stackTrace);
      return false;
    }
  }

  /// Schedule a text message for group chat
  Future<bool> scheduleGroupTextMessage({
    required String groupId,
    required String message,
    required DateTime scheduledTime,
    required WidgetRef ref,
    String? repliedToMessageId,
    String? repliedMessageText,
    String? repliedToSenderId,
    MessageType? repliedToMessageType,
  }) async {
    try {
      final user = _authService.getCurrentUser();
      if (user == null || user.phoneNumber == null) {
        AppLogger.instance.w('User not authenticated');
        return false;
      }

      final myId = user.phoneNumber!;
      final messageId = DatabaseService.instance.database.ref().push().key;

      if (messageId == null) {
        AppLogger.instance.w('Failed to generate message ID');
        return false;
      }

      // Encrypt message
      final encryptedMessage = await encryptStringOffMainIsolate(
        data: message,
        identifier: groupId,
      );

      // Prepare message data
      // Note: timestamp, deletionTimestamp, and memberTimestamps will be calculated
      // by Cloud Function when the message is actually sent, not at scheduling time
      final messageData = <String, dynamic>{
        'messageId': messageId,
        'senderId': myId,
        'message': encryptedMessage,
        'type': 'text',
        'status': 'sent',
      };

      // Add reply data if applicable
      if (repliedToMessageId != null &&
          repliedMessageText != null &&
          repliedToSenderId != null &&
          repliedToMessageType != null) {
        final encryptedRepliedMessageText = await encryptStringOffMainIsolate(
          data: repliedMessageText,
          identifier: groupId,
        );

        messageData['repliedToMessageId'] = repliedToMessageId;
        messageData['repliedMessageText'] = encryptedRepliedMessageText;
        messageData['repliedToSenderId'] = repliedToSenderId;
        messageData['repliedToMessageType'] =
            repliedToMessageType.toShortString();
        messageData['isReply'] = true;
      }

      // Schedule the message
      return await _scheduledMessageService.scheduleMessage(
        messageId: messageId,
        scheduledTime: scheduledTime,
        chatType: ChatType.group,
        chatRoomId: groupId, // For groups, this is the groupId
        senderId: myId,
        messageData: messageData,
      );
    } catch (e, stackTrace) {
      AppLogger.instance
          .e('Failed to schedule group text message', e, stackTrace);
      return false;
    }
  }

  /// Schedule a media message for group chat (media already uploaded)
  Future<bool> scheduleGroupMediaMessage({
    required String groupId,
    required MessageType type,
    required String mediaUrl,
    required String iv,
    required DateTime scheduledTime,
    required WidgetRef ref,
    String? documentName,
    int? giftPoints,
    String? repliedToMessageId,
    String? repliedMessageText,
    String? repliedToSenderId,
    MessageType? repliedToMessageType,
  }) async {
    try {
      final user = _authService.getCurrentUser();
      if (user == null || user.phoneNumber == null) {
        AppLogger.instance.w('User not authenticated');
        return false;
      }

      final myId = user.phoneNumber!;
      final messageId = DatabaseService.instance.database.ref().push().key;

      if (messageId == null) {
        AppLogger.instance.w('Failed to generate message ID');
        return false;
      }

      // Prepare message data
      // Note: timestamp, deletionTimestamp, and memberTimestamps will be calculated
      // by Cloud Function when the message is actually sent, not at scheduling time
      final messageData = <String, dynamic>{
        'messageId': messageId,
        'senderId': myId,
        'message': '',
        'type': type.toShortString(),
        'media': {
          'url': mediaUrl,
          'iv': iv,
          if (documentName != null) 'documentName': documentName,
        },
        if (giftPoints != null) 'giftPoints': giftPoints,
        'status': 'sent',
      };

      // Add reply data if applicable
      if (repliedToMessageId != null &&
          repliedMessageText != null &&
          repliedToSenderId != null &&
          repliedToMessageType != null) {
        final encryptedRepliedMessageText = await encryptStringOffMainIsolate(
          data: repliedMessageText,
          identifier: groupId,
        );

        messageData['repliedToMessageId'] = repliedToMessageId;
        messageData['repliedMessageText'] = encryptedRepliedMessageText;
        messageData['repliedToSenderId'] = repliedToSenderId;
        messageData['repliedToMessageType'] =
            repliedToMessageType.toShortString();
        messageData['isReply'] = true;
      }

      // Schedule the message
      return await _scheduledMessageService.scheduleMessage(
        messageId: messageId,
        scheduledTime: scheduledTime,
        chatType: ChatType.group,
        chatRoomId: groupId,
        senderId: myId,
        messageData: messageData,
      );
    } catch (e, stackTrace) {
      AppLogger.instance
          .e('Failed to schedule group media message', e, stackTrace);
      return false;
    }
  }
}
