import 'dart:convert';
import 'package:chattik/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_message_model.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:chattik/app_data/service/database_service.dart';
import 'package:chattik/app_data/service/sync/outbox_processor.dart';
import 'package:chattik/local_database/local_database_helper.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:drift/drift.dart';
import 'package:chattik/local_database/drift/app_drift_database.dart'
    as drift_db;
import '../local_database/service/local_chat_service.dart';
import '../model/base_message.dart';
import '../model/message_model.dart';

/// Service for managing message pinning functionality
class MessagePinningService {
  static const int maxPinnedMessages = 3; // WhatsApp-like limit

  final _authService = AuthService();

  /// Pin or unpin a message in individual chat
  Future<void> pinMessage({
    required String chatRoomId,
    required String messageId,
    required bool isPinned,
    required bool isGroup,
  }) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) throw Exception("User not authenticated");

      if (isGroup) {
        await _pinGroupMessage(
          groupId: chatRoomId,
          messageId: messageId,
          isPinned: isPinned,
          userId: myId,
        );
      } else {
        await _pinIndividualMessage(
          chatRoomId: chatRoomId,
          messageId: messageId,
          isPinned: isPinned,
          userId: myId,
        );
      }
    } catch (e) {
      throw Exception("Failed to ${isPinned ? 'pin' : 'unpin'} message: $e");
    }
  }

  /// Pin/unpin message in individual chat (offline-first)
  Future<void> _pinIndividualMessage({
    required String chatRoomId,
    required String messageId,
    required bool isPinned,
    required String userId,
  }) async {
    if (isPinned) {
      // Check pinned message limit from local DB
      final pinnedMessages = await LocalChatService.getPinnedMessages(
        chatRoomId: chatRoomId,
      );
      if (pinnedMessages.length >= maxPinnedMessages) {
        throw Exception("Maximum $maxPinnedMessages pinned messages allowed");
      }
    }

    // Update locally first (offline-first pattern)
    await LocalChatService.updateMessagePinnedStatus(
      chatRoomId: chatRoomId,
      messageId: messageId,
      isPinned: isPinned,
    );

    // Create outbox item for background sync (Drift)
    final db = LocalDatabaseHelper.database;
    final companion = drift_db.LocalOutboxItemsCompanion(
      entityType: const Value('message_pin'),
      entityId: Value(messageId),
      payloadJson: Value(jsonEncode({
        'chatRoomId': chatRoomId,
        'messageId': messageId,
        'isPinned': isPinned,
        'userId': userId,
      })),
      maxAttempts: const Value(5),
      priority: Value(OutboxProcessor.PRIORITY_HIGH),
    );
    await db.localOutboxItemsDao.insertItem(companion);

    // Trigger background sync
    AppLogger.instance.d(
        'MessagePinningService: Triggering background sync for pin operation');
    OutboxProcessor.instance.processOnce();
  }

  /// Pin/unpin message in group chat (offline-first)
  Future<void> _pinGroupMessage({
    required String groupId,
    required String messageId,
    required bool isPinned,
    required String userId,
  }) async {
    if (isPinned) {
      // Check pinned message limit from local DB
      final pinnedMessages = await LocalGroupChatService.getPinnedGroupMessages(
        groupId: groupId,
      );
      if (pinnedMessages.length >= maxPinnedMessages) {
        throw Exception("Maximum $maxPinnedMessages pinned messages allowed");
      }
    }

    // Update locally first (offline-first pattern)
    await LocalGroupChatService.updateGroupMessagePinnedStatus(
      groupId: groupId,
      messageId: messageId,
      isPinned: isPinned,
    );

    // Create outbox item for background sync (Drift)
    final db = LocalDatabaseHelper.database;
    final companion = drift_db.LocalOutboxItemsCompanion(
      entityType: const Value('group_message_pin'),
      entityId: Value(messageId),
      payloadJson: Value(jsonEncode({
        'groupId': groupId,
        'messageId': messageId,
        'isPinned': isPinned,
        'userId': userId,
      })),
      maxAttempts: const Value(5),
      priority: Value(OutboxProcessor.PRIORITY_HIGH),
    );
    await db.localOutboxItemsDao.insertItem(companion);

    // Trigger background sync
    AppLogger.instance.d(
        'MessagePinningService: Triggering background sync for group pin operation');
    OutboxProcessor.instance.processOnce();
  }

  /// Get all pinned messages for a chat (offline-first)
  Future<List<BaseMessage>> getPinnedMessages({
    required String chatId,
    required bool isGroup,
  }) async {
    try {
      // Try local first (offline-first pattern)
      if (isGroup) {
        final localMessages =
            await LocalGroupChatService.getPinnedGroupMessages(
          groupId: chatId,
        );
        if (localMessages.isNotEmpty) {
          AppLogger.instance.d(
              'MessagePinningService: Returning ${localMessages.length} pinned group messages from local DB');
          // Convert LocalGroupMessageModel -> GroupMessageModel -> BaseMessage
          return localMessages
              .map((msg) => msg.toRemote() as BaseMessage)
              .toList();
        }
      } else {
        final localMessages = await LocalChatService.getPinnedMessages(
          chatRoomId: chatId,
        );
        if (localMessages.isNotEmpty) {
          AppLogger.instance.d(
              'MessagePinningService: Returning ${localMessages.length} pinned messages from local DB');
          // Convert LocalMessageModel -> MessageModel -> BaseMessage
          return localMessages
              .map((msg) => msg.toRemote().asBaseMessage)
              .toList();
        }
      }

      // Fallback to remote if local is empty (first-time load or cache miss)
      AppLogger.instance.d(
          'MessagePinningService: No local pinned messages, falling back to Firebase');
      return await _getPinnedMessagesFromFirebase(chatId, isGroup);
    } catch (e) {
      AppLogger.instance
          .e('MessagePinningService: Error getting pinned messages: $e');
      return [];
    }
  }

  /// Get pinned messages from Firebase (fallback)
  Future<List<BaseMessage>> _getPinnedMessagesFromFirebase(
    String chatId,
    bool isGroup,
  ) async {
    try {
      final DatabaseReference messagesRef = isGroup
          ? DatabaseService.instance.database.ref('groupChats/$chatId/messages')
          : DatabaseService.instance.database.ref('chatRooms/$chatId/messages');

      final snapshot = await messagesRef.get();
      if (!snapshot.exists) return [];

      final messagesData = snapshot.value;
      final List<BaseMessage> pinnedMessages = [];

      // Handle different data structures from Firebase
      if (messagesData is Map) {
        final messages = Map<String, dynamic>.from(messagesData);
        for (final entry in messages.entries) {
          final messageValue = entry.value;
          if (messageValue == null) continue;

          // Only process Map entries (actual message objects)
          if (messageValue is Map) {
            final messageData = Map<String, dynamic>.from(messageValue);
            if (messageData['isPinned'] == true) {
              // Validate that this is a proper message with required fields
              if (_isValidMessageData(messageData)) {
                // Convert to appropriate message type
                if (isGroup) {
                  final groupMessage =
                      _convertToGroupMessage(messageData, chatId);
                  if (groupMessage != null) pinnedMessages.add(groupMessage);
                } else {
                  final individualMessage =
                      _convertToIndividualMessage(messageData, chatId);
                  if (individualMessage != null) {
                    pinnedMessages.add(individualMessage);
                  }
                }
              } else {
                print(
                    'Warning: Invalid message data structure for pinned message: ${entry.key}');
              }
            }
          } else if (messageValue is String) {
            print(
                'Warning: Skipping string entry in messages: ${entry.key} = $messageValue');
            continue;
          }
        }
      } else if (messagesData is List) {
        for (int i = 0; i < messagesData.length; i++) {
          final message = messagesData[i];
          if (message == null) continue;

          if (message is Map) {
            final messageData = Map<String, dynamic>.from(message);
            if (messageData['isPinned'] == true) {
              // For list structure, ensure messageId exists
              if (!messageData.containsKey('messageId')) {
                messageData['messageId'] = i.toString();
              }

              if (_isValidMessageData(messageData)) {
                // Convert to appropriate message type
                if (isGroup) {
                  final groupMessage =
                      _convertToGroupMessage(messageData, chatId);
                  if (groupMessage != null) pinnedMessages.add(groupMessage);
                } else {
                  final individualMessage =
                      _convertToIndividualMessage(messageData, chatId);
                  if (individualMessage != null) {
                    pinnedMessages.add(individualMessage);
                  }
                }
              }
            }
          } else if (message is String) {
            print(
                'Warning: Skipping string entry in message list at index $i: $message');
            continue;
          }
        }
      } else {
        print(
            'Warning: Unexpected messagesData type: ${messagesData.runtimeType}');
        return [];
      }

      // Sort by timestamp (newest first)
      pinnedMessages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return pinnedMessages;
    } catch (e) {
      print('Error getting pinned messages: $e');
      return [];
    }
  }

  /// Convert Firebase data to individual message
  BaseMessage? _convertToIndividualMessage(
      Map<String, dynamic> data, String chatRoomId) {
    try {
      // Create a MessageModel from Firebase data and convert to BaseMessage
      final message = MessageModel.fromJson(json: data, chatRoomId: chatRoomId);
      return message.asBaseMessage;
    } catch (e) {
      print('Error converting individual message: $e');
      return null;
    }
  }

  /// Convert Firebase data to group message
  BaseMessage? _convertToGroupMessage(
      Map<String, dynamic> data, String groupId) {
    try {
      // Create a GroupMessageModel from Firebase data
      final message =
          GroupMessageModel.fromJson(json: data, chatRoomId: groupId);
      return message; // GroupMessageModel already implements BaseMessage
    } catch (e) {
      print('Error converting group message: $e');
      return null;
    }
  }

  /// Check if user can pin messages (for groups, check admin permissions)
  Future<bool> canUserPinMessages({
    required String chatId,
    required bool isGroup,
  }) async {
    if (!isGroup) return true; // Anyone can pin in individual chats

    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return false;

      final groupRef =
          DatabaseService.instance.database.ref('groupChats/$chatId');
      final snapshot = await groupRef.get();

      if (!snapshot.exists) return false;

      final groupData = Map<String, dynamic>.from(snapshot.value as Map);
      final groupAdmins = List<String>.from(groupData['groupAdmins'] ?? []);
      final permissions =
          Map<String, dynamic>.from(groupData['permissions'] ?? {});

      // Check if user is admin
      if (groupAdmins.contains(myId)) return true;

      // Check group permissions for pinning messages
      final allowMembersToPinMessages =
          permissions['allowMembersToPinMessages'] ?? false;
      return allowMembersToPinMessages;
    } catch (e) {
      print('Error checking pin permissions: $e');
      return false;
    }
  }

  /// Validate that message data has required fields for proper message conversion
  bool _isValidMessageData(Map<String, dynamic> messageData) {
    final requiredFields = [
      'messageId',
      'senderId',
      'message',
      'type',
      'timestamp'
    ];

    for (final field in requiredFields) {
      if (!messageData.containsKey(field) || messageData[field] == null) {
        print('Warning: Message missing required field: $field');
        return false;
      }
    }

    // Validate timestamp is a number
    final timestamp = messageData['timestamp'];
    if (timestamp is! int && timestamp is! double) {
      print('Warning: Invalid timestamp type: ${timestamp.runtimeType}');
      return false;
    }

    return true;
  }
}
