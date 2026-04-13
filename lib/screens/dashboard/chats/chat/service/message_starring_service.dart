import 'dart:convert';
import 'package:chattik/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_message_model.dart';
import 'package:chattik/local_database/local_database_helper.dart';
import 'package:chattik/local_database/drift/app_drift_database.dart'
    as drift_db;
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:chattik/app_data/service/database_service.dart';
import 'package:drift/drift.dart' show Value;
import '../../../../auth/service/auth_service.dart';
import '../local_database/service/local_chat_service.dart';
import '../model/base_message.dart';
import '../model/message_model.dart';

/// Service for managing message starring functionality with offline-first support
class MessageStarringService {
  final _authService = AuthService();
  final _logger = AppLogger.instance;

  /// Star or unstar a message in individual or group chat (offline-first)
  Future<void> starMessage({
    required String chatRoomId,
    required String messageId,
    required bool isStarred,
    required bool isGroup,
  }) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) throw Exception("User not authenticated");

      if (isGroup) {
        await _starGroupMessageOfflineFirst(
          groupId: chatRoomId,
          messageId: messageId,
          isStarred: isStarred,
          userId: myId,
        );
      } else {
        await _starIndividualMessageOfflineFirst(
          chatRoomId: chatRoomId,
          messageId: messageId,
          isStarred: isStarred,
          userId: myId,
        );
      }
    } catch (e) {
      _logger.e("Failed to ${isStarred ? 'star' : 'unstar'} message", {
        'error': e.toString(),
        'chatRoomId': chatRoomId,
        'messageId': messageId,
      });
      rethrow;
    }
  }

  /// Star/unstar message in individual chat with offline-first approach
  Future<void> _starIndividualMessageOfflineFirst({
    required String chatRoomId,
    required String messageId,
    required bool isStarred,
    required String userId,
  }) async {
    final db = LocalDatabaseHelper.database;

    try {
      // Step 1: Update local message isStarred status
      await LocalChatService.updateMessageStarredStatus(
        chatRoomId: chatRoomId,
        messageId: messageId,
        isStarred: isStarred,
      );

      // Step 2: Update local starred messages collection
      if (isStarred) {
        await LocalChatService.addStarredMessage(
          userId: userId,
          chatRoomId: chatRoomId,
          messageId: messageId,
          isGroup: false,
        );
      } else {
        await LocalChatService.removeStarredMessage(
          userId: userId,
          chatRoomId: chatRoomId,
          messageId: messageId,
        );
      }

      // Step 3: Queue operation in outbox for remote sync
      final payload = {
        'chatRoomId': chatRoomId,
        'messageId': messageId,
        'isStarred': isStarred,
        'userId': userId,
      };

      final outboxCompanion = drift_db.LocalOutboxItemsCompanion.insert(
        entityType: 'message_star',
        entityId: Value('$chatRoomId:$messageId:star'),
        payloadJson: jsonEncode(payload),
        createdAt: Value(DateTime.now()),
        attemptCount: const Value(0),
        maxAttempts: const Value(5),
        priority: const Value(1), // MEDIUM priority
      );

      await db.localOutboxItemsDao.insertItem(outboxCompanion);

      _logger.i('Message star operation queued for sync', {
        'chatRoomId': chatRoomId,
        'messageId': messageId,
        'isStarred': isStarred,
      });
    } catch (e) {
      // If any step fails, rollback local changes
      _logger.e('Failed to star message locally, rolling back', {
        'error': e.toString(),
        'chatRoomId': chatRoomId,
        'messageId': messageId,
      });

      // Rollback: revert starred status
      await LocalChatService.updateMessageStarredStatus(
        chatRoomId: chatRoomId,
        messageId: messageId,
        isStarred: !isStarred,
      );

      // Rollback: revert starred collection
      if (isStarred) {
        await LocalChatService.removeStarredMessage(
          userId: userId,
          chatRoomId: chatRoomId,
          messageId: messageId,
        );
      } else {
        await LocalChatService.addStarredMessage(
          userId: userId,
          chatRoomId: chatRoomId,
          messageId: messageId,
          isGroup: false,
        );
      }

      rethrow;
    }
  }

  /// Star/unstar message in group chat with offline-first approach
  Future<void> _starGroupMessageOfflineFirst({
    required String groupId,
    required String messageId,
    required bool isStarred,
    required String userId,
  }) async {
    final db = LocalDatabaseHelper.database;

    try {
      // Step 1: Update local group message isStarred status
      await LocalGroupChatService.updateGroupMessageStarredStatus(
        groupId: groupId,
        messageId: messageId,
        isStarred: isStarred,
      );

      // Step 2: Update local starred messages collection
      if (isStarred) {
        await LocalGroupChatService.addStarredGroupMessage(
          userId: userId,
          groupId: groupId,
          messageId: messageId,
        );
      } else {
        await LocalGroupChatService.removeStarredGroupMessage(
          userId: userId,
          groupId: groupId,
          messageId: messageId,
        );
      }

      // Step 3: Queue operation in outbox for remote sync
      final payload = {
        'groupId': groupId,
        'messageId': messageId,
        'isStarred': isStarred,
        'userId': userId,
      };

      final outboxCompanion = drift_db.LocalOutboxItemsCompanion.insert(
        entityType: 'group_message_star',
        entityId: Value('$groupId:$messageId:star'),
        payloadJson: jsonEncode(payload),
        createdAt: Value(DateTime.now()),
        attemptCount: const Value(0),
        maxAttempts: const Value(5),
        priority: const Value(1), // MEDIUM priority
      );

      await db.localOutboxItemsDao.insertItem(outboxCompanion);

      _logger.i('Group message star operation queued for sync', {
        'groupId': groupId,
        'messageId': messageId,
        'isStarred': isStarred,
      });
    } catch (e) {
      // If any step fails, rollback local changes
      _logger.e('Failed to star group message locally, rolling back', {
        'error': e.toString(),
        'groupId': groupId,
        'messageId': messageId,
      });

      // Rollback: revert starred status
      await LocalGroupChatService.updateGroupMessageStarredStatus(
        groupId: groupId,
        messageId: messageId,
        isStarred: !isStarred,
      );

      // Rollback: revert starred collection
      if (isStarred) {
        await LocalGroupChatService.removeStarredGroupMessage(
          userId: userId,
          groupId: groupId,
          messageId: messageId,
        );
      } else {
        await LocalGroupChatService.addStarredGroupMessage(
          userId: userId,
          groupId: groupId,
          messageId: messageId,
        );
      }

      rethrow;
    }
  }

  /// Get all starred messages for current user (offline-first)
  /// Reads from local DB first, can optionally sync from Firebase
  Future<List<Map<String, dynamic>>> getAllStarredMessages({
    bool syncFromFirebase = false,
  }) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return [];

      // Primary: Read from local starred messages collection
      final localStarred =
          await LocalChatService.getAllLocalStarredMessages(myId);

      final results = <Map<String, dynamic>>[];

      for (final starredEntry in localStarred) {
        final message = await _fetchMessageLocally(
          chatRoomId: starredEntry.chatRoomId,
          messageId: starredEntry.messageId,
          isGroup: starredEntry.isGroup,
        );

        if (message != null) {
          results.add({
            'message': message,
            'starredAt': starredEntry.starredAt,
            'chatRoomId': starredEntry.chatRoomId,
            'isGroup': starredEntry.isGroup,
          });
        }
      }

      // Sort by starred time (newest first)
      results.sort(
          (a, b) => (b['starredAt'] as int).compareTo(a['starredAt'] as int));

      // Optional: Sync from Firebase in background if requested
      if (syncFromFirebase) {
        _syncStarredMessagesFromFirebase(myId);
      }

      return results;
    } catch (e) {
      _logger.e('Error getting starred messages', {'error': e.toString()});
      return [];
    }
  }

  /// Fetch message from local database first, fallback to Firebase
  Future<BaseMessage?> _fetchMessageLocally({
    required String chatRoomId,
    required String messageId,
    required bool isGroup,
  }) async {
    try {
      final db = LocalDatabaseHelper.database;

      if (isGroup) {
        // Fetch from local group messages
        final localMessageRow =
            await db.localGroupMessagesDao.getMessageById(messageId);

        if (localMessageRow != null && localMessageRow.groupId == chatRoomId) {
          final localMessage =
              LocalGroupMessageModel.fromDriftRow(localMessageRow);
          return localMessage.toRemote();
        }
      } else {
        // Fetch from local individual messages
        final localMessageRow =
            await db.localMessagesDao.getMessageById(messageId);

        if (localMessageRow != null &&
            localMessageRow.chatRoomId == chatRoomId) {
          final localMessage = LocalMessageModel.fromDriftRow(localMessageRow);
          return localMessage.toRemote().asBaseMessage;
        }
      }

      // Fallback: Fetch from Firebase if not in local DB
      return await _fetchMessageFromFirebase(
        chatRoomId: chatRoomId,
        messageId: messageId,
        isGroup: isGroup,
      );
    } catch (e) {
      _logger.e('Error fetching message locally', {
        'error': e.toString(),
        'chatRoomId': chatRoomId,
        'messageId': messageId,
      });
      return null;
    }
  }

  /// Fetch message from Firebase (fallback method)
  Future<BaseMessage?> _fetchMessageFromFirebase({
    required String chatRoomId,
    required String messageId,
    required bool isGroup,
  }) async {
    try {
      final DatabaseReference messageRef = isGroup
          ? DatabaseService.instance.database
              .ref('groupChats/$chatRoomId/messages')
          : DatabaseService.instance.database
              .ref('chatRooms/$chatRoomId/messages');

      final snapshot = await messageRef.child(messageId).get();
      if (!snapshot.exists) return null;

      final messageData = Map<String, dynamic>.from(snapshot.value as Map);

      if (isGroup) {
        final groupMessage = GroupMessageModel.fromJson(
          json: messageData,
          chatRoomId: chatRoomId,
        );
        return groupMessage;
      } else {
        final individualMessage = MessageModel.fromJson(
          json: messageData,
          chatRoomId: chatRoomId,
        );
        return individualMessage.asBaseMessage;
      }
    } catch (e) {
      _logger.w('Error fetching message from Firebase', {
        'error': e.toString(),
        'chatRoomId': chatRoomId,
        'messageId': messageId,
      });
      return null;
    }
  }

  /// Sync starred messages from Firebase to local DB (background operation)
  Future<void> _syncStarredMessagesFromFirebase(String userId) async {
    try {
      final starredRef = DatabaseService.instance.database
          .ref('users/$userId/starredMessages');
      final snapshot = await starredRef.get();

      if (!snapshot.exists) return;

      final starredData = Map<String, dynamic>.from(snapshot.value as Map);
      final db = LocalDatabaseHelper.database;

      // Replace local cache for this user
      await db.localStarredMessagesDao.deleteAllStarredByUser(userId);

      for (final entry in starredData.entries) {
        final data = Map<String, dynamic>.from(entry.value);
        final chatRoomId = data['chatRoomId'] as String;
        final messageId = data['messageId'] as String;
        final isGroup = data['isGroup'] as bool;
        final starredAt = data['starredAt'] as int;

        final companion = drift_db.LocalStarredMessagesCompanion.insert(
          userId: userId,
          chatRoomId: chatRoomId,
          messageId: messageId,
          isGroup: isGroup,
          starredAt: starredAt,
          compositeKey: '$userId:$chatRoomId:$messageId',
        );

        await db.localStarredMessagesDao.insertStarredMessage(companion);
      }

      _logger.i('Synced starred messages from Firebase', {
        'userId': userId,
        'count': starredData.length,
      });
    } catch (e) {
      _logger.w('Failed to sync starred messages from Firebase', {
        'error': e.toString(),
      });
    }
  }

  /// Get starred messages count from local DB (offline-capable)
  Future<int> getStarredMessagesCount() async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return 0;

      final db = LocalDatabaseHelper.database;
      return await db.localStarredMessagesDao.countStarredMessages(myId);
    } catch (e) {
      _logger
          .e('Error getting starred messages count', {'error': e.toString()});
      return 0;
    }
  }

  /// Remove all starred messages (offline-first with batch operations)
  Future<void> removeAllStarredMessages() async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return;

      // Get all starred messages
      final starredMessages =
          await LocalChatService.getAllLocalStarredMessages(myId);

      // Unstar each message locally and queue for sync
      for (final starredEntry in starredMessages) {
        await starMessage(
          chatRoomId: starredEntry.chatRoomId,
          messageId: starredEntry.messageId,
          isStarred: false,
          isGroup: starredEntry.isGroup,
        );
      }

      _logger.i('Removed all starred messages', {
        'userId': myId,
        'count': starredMessages.length,
      });
    } catch (e) {
      _logger.e('Error removing all starred messages', {'error': e.toString()});
      rethrow;
    }
  }
}
