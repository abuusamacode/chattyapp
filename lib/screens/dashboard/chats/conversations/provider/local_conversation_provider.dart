import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/local_database/local_database_helper.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:rxdart/rxdart.dart';

// Simple local conversation item for offline-first behavior
class LocalConversationItem {
  final String chatRoomId;
  final String contactId;
  final String contactName;
  final String lastMessage;
  final DateTime timestamp;
  final bool isFromMe;
  final int unreadMessageCount;
  final bool isPinned;
  final bool muteChat;
  final String status;
  final bool isGroup;

  LocalConversationItem({
    required this.chatRoomId,
    required this.contactId,
    required this.contactName,
    required this.lastMessage,
    required this.timestamp,
    required this.isFromMe,
    required this.unreadMessageCount,
    required this.isPinned,
    required this.muteChat,
    required this.status,
    this.isGroup = false,
  });
}

// Local conversation provider for offline-first behavior
final localConversationListProvider =
    StreamProvider.family<List<LocalConversationItem>, String>((ref, userId) {
  final db = LocalDatabaseHelper.database;
  final logger = AppLogger.instance;

  logger.d(
      '[localConversationListProvider] Android Debug - Starting stream watch for userId: $userId');

  return db.localChatRoomsDao.watchAllChatRooms().asyncMap((chatRooms) async {
    try {
      logger.d(
          '[localConversationListProvider] Android Debug - watchAllChatRooms emitted ${chatRooms.length} rooms');
      final List<LocalConversationItem> conversations = [];

      for (final chatRoom in chatRooms) {
        try {
          // Fetch messages for the chat room and determine the last message
          final messages = await db.localMessagesDao
              .getMessagesByChatRoom(chatRoom.chatRoomId);
          if (messages.isEmpty) continue;

          messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
          final lastMessage = messages.last;

          // Determine contact ID from chat room ID (assuming format: contactId_myId or myId_contactId)
          final chatRoomId = chatRoom.chatRoomId;
          final parts = chatRoomId.split('_');
          String? contactId;
          if (parts.length == 2) {
            contactId = parts[0] == userId ? parts[1] : parts[0];
          }

          if (contactId == null) {
            logger.w('Invalid chat room ID format: $chatRoomId');
            continue;
          }

          // Calculate unread count
          int unreadCount = 0;
          for (final message in messages) {
            if (message.senderId != userId && message.status != 'seen') {
              unreadCount++;
            }
          }

          // Derive privacy-aware display name
          String displayName = 'Unknown';
          if (chatRoom.contactNickname?.isNotEmpty == true) {
            displayName = chatRoom.contactNickname!;
          } else {
            try {
              final profile =
                  await db.localUserProfileDao.getProfileById(contactId);
              if (profile != null) {
                final namePrivacy = profile.namePrivacy != null
                    ? privacyLevelFromString(profile.namePrivacy!)
                    : PrivacyLevel.public;
                if (namePrivacy == PrivacyLevel.private) {
                  displayName = profile.username ?? contactId;
                  if (!displayName.startsWith('@'))
                    displayName = '@$displayName';
                } else {
                  displayName = (profile.fullName?.isNotEmpty == true)
                      ? profile.fullName!
                      : (profile.name?.isNotEmpty == true
                          ? profile.name!
                          : contactId);
                }
              }
            } catch (_) {
              displayName = contactId;
            }
          }

          final conversation = LocalConversationItem(
            chatRoomId: chatRoomId,
            contactId: contactId,
            contactName: displayName,
            lastMessage: lastMessage.message,
            timestamp: lastMessage.timestamp,
            isFromMe: lastMessage.senderId == userId,
            unreadMessageCount: unreadCount,
            isPinned: chatRoom.isPinned,
            muteChat: chatRoom.isMuted,
            status: unreadCount > 0 ? 'unread' : 'read',
            isGroup: false,
          );

          conversations.add(conversation);
        } catch (e) {
          logger.e(
              'Error processing local chat room: ${chatRoom.chatRoomId}', e);
          continue;
        }
      }

      conversations.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      logger.d(
          'Loaded ${conversations.length} local conversations for user: $userId');
      return conversations;
    } catch (e, stackTrace) {
      logger.e(
          'Error loading local conversations for user: $userId', e, stackTrace);
      return <LocalConversationItem>[];
    }
  });
});

// Local group conversation provider for offline-first behavior
final localGroupConversationListProvider =
    StreamProvider.family<List<LocalConversationItem>, String>((ref, userId) {
  final db = LocalDatabaseHelper.database;
  final logger = AppLogger.instance;

  logger.d(
      '[localGroupConversationListProvider] Android Debug - Starting stream watch for userId: $userId');

  return db.localGroupChatRoomsDao.watchAllGroups().asyncMap((groups) async {
    try {
      logger.d(
          '[localGroupConversationListProvider] Android Debug - watchAllGroups emitted ${groups.length} groups');
      final List<LocalConversationItem> groupConversations = [];

      for (final group in groups) {
        try {
          final messages = await db.localGroupMessagesDao
              .getMessagesByGroupId(group.groupId);
          if (messages.isEmpty) continue;

          final lastMessage = messages.last;

          final unreadCount = messages
              .where((m) => m.senderId != userId && m.status != 'seen')
              .length;

          // Create local group conversation item
          final groupConversation = LocalConversationItem(
            chatRoomId: group.groupId,
            contactId: group.groupId,
            contactName:
                group.groupName.isNotEmpty ? group.groupName : 'Unknown Group',
            lastMessage: lastMessage.message,
            timestamp: lastMessage.timestamp,
            isFromMe: lastMessage.senderId == userId,
            unreadMessageCount: unreadCount,
            isPinned: group.isPinned,
            muteChat: group.isMuted,
            status: unreadCount > 0 ? 'unread' : 'read',
            isGroup: true,
          );

          groupConversations.add(groupConversation);
        } catch (e) {
          logger.e(
              'Error processing local group chat room: ${group.groupId}', e);
          continue;
        }
      }

      // Sort by timestamp (most recent first)
      groupConversations.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      logger.d(
          'Loaded ${groupConversations.length} local group conversations for user: $userId');
      return groupConversations;
    } catch (e, stackTrace) {
      logger.e('Error loading local group conversations for user: $userId', e,
          stackTrace);
      return <LocalConversationItem>[];
    }
  });
});

// Combined local conversation provider
final localCombinedConversationListProvider =
    StreamProvider.family<List<LocalConversationItem>, String>((ref, userId) {
  final logger = AppLogger.instance;

  // Get the underlying streams from the StreamProviders
  final localConversationStream =
      ref.watch(localConversationListProvider(userId).stream);
  final localGroupConversationStream =
      ref.watch(localGroupConversationListProvider(userId).stream);

  // Use RxDart to combine both streams properly
  return Rx.combineLatest2(
    localConversationStream,
    localGroupConversationStream,
    (List<LocalConversationItem> conversations,
        List<LocalConversationItem> groupConversations) {
      try {
        final List<LocalConversationItem> combinedList = [];
        combinedList.addAll(conversations);
        combinedList.addAll(groupConversations);

        // Sort by timestamp (most recent first)
        combinedList.sort((a, b) => b.timestamp.compareTo(a.timestamp));

        logger.d(
            'Combined ${conversations.length} individual + ${groupConversations.length} group conversations for user: $userId');
        return combinedList;
      } catch (e, stackTrace) {
        logger.e('Error combining local conversations for user: $userId', e,
            stackTrace);
        // Return at least the individual conversations on error
        return conversations;
      }
    },
  );
});
