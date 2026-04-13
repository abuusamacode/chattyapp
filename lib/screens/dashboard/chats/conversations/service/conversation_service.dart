import 'dart:async';

import 'package:chattik/screens/dashboard/chats/chat/service/chat_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_settings_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:chattik/app_data/service/database_service.dart';
import 'package:rxdart/rxdart.dart';
import 'package:chattik/isolate_tasks/parsing_tasks.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:drift/drift.dart' show Value;
import '../../../../auth/service/auth_service.dart';
import '../../../../drawer/manage_contacts/model/contact_user_model.dart';
import '../model/conversation_model.dart';
import 'package:chattik/local_database/local_database_helper.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart';

class ConversationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _authService = AuthService();
  final _logger = AppLogger.instance;

  /// Stream user conversations with pagination support
  /// Set [limit] to control how many conversations to load initially
  Stream<List<ConversationModel>> streamUserConversations(
    String myId, {
    int limit = 20,
  }) {
    _logger.d(
        '[ConversationService] Android Debug - streamUserConversations started for userId: $myId with limit: $limit');

    final conversationRef = DatabaseService.instance.database
        .ref()
        .child('users/$myId/conversations');

    // Note: Not using orderByChild('timestamp') to avoid Android Firebase plugin Long->Int casting issues
    // We'll sort in Dart instead

    return conversationRef.onValue
        .handleError((Object error, StackTrace stackTrace) {
      _logger.e(
          '[ConversationService] Android Debug - Firebase stream error for user $myId',
          error,
          stackTrace);
      // Log but don't rethrow - let the switchMap handle empty state
    }).switchMap((event) {
      try {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        _logger.d(
            '[ConversationService] Android Debug - Firebase conversations snapshot: ${data?.length ?? 0} conversations');

        if (data == null) {
          _logger.d(
              '[ConversationService] Android Debug - Firebase conversations is NULL, returning empty list');
          return Stream.value([]);
        }

        final List<Stream<Future<ConversationModel?>>> conversationStreams = [];

        for (var entry in data.entries) {
          try {
            final map = Map<String, dynamic>.from(entry.value);
            final chatRoomId = map['chatRoomId'] as String;
            final contactId = map['contactId'] as String;

            final nicknameStream = DatabaseService.instance.database
                .ref('chatRooms/$chatRoomId/$myId/contactNickname')
                .onValue
                .map((e) => e.snapshot.value as String?);

            final messagesStream = DatabaseService.instance.database
                .ref('chatRooms/$chatRoomId/messages')
                .onValue;

            final contactStream =
                _firestore.collection('Users').doc(contactId).snapshots();

            // Combine all into a reactive substream
            final combinedStream = Rx.combineLatest3(
              nicknameStream,
              messagesStream,
              contactStream,
              (String? nickname, DatabaseEvent messagesEvent,
                  DocumentSnapshot contactSnap) async {
                try {
                  if (!contactSnap.exists) return null;

                  final contactDetail = ContactUserModel.fromJson(
                    json: contactSnap.data() as Map<String, dynamic>,
                    identifier: contactId,
                  );

                  int unreadCount = 0;
                  bool isChatRoomHaveAnyMessage = false;

                  final raw =
                      messagesEvent.snapshot.value as Map<dynamic, dynamic>?;
                  if (raw != null) {
                    final normalized =
                        await normalizeRtdbMessagesOffMainIsolate(raw);
                    for (final messageMap in normalized) {
                      final deletedBy = messageMap['deletedBy'];
                      if (deletedBy is List && deletedBy.contains(myId)) {
                        AppLogger.instance.d("Message deleted by you");
                        continue;
                      }
                      isChatRoomHaveAnyMessage = true;
                      final status = messageMap['status'];
                      final senderId = messageMap['senderId'];

                      // Skip messages sent by me
                      if (senderId == myId) {
                        continue;
                      }

                      // ONLY count messages that are NOT 'seen'
                      // This properly excludes messages marked as seen from unread count
                      if (status == 'delivered') {
                        unreadCount++;
                      } else if (status == 'sent') {
                        // update the status to 'delivered' in the database
                        ChatService()
                            .setLastMessageToDelivered(chatRoomId: chatRoomId);
                        unreadCount++;
                      }
                      // NOTE: 'seen' messages are intentionally NOT counted
                    }
                  }

                  AppLogger.instance
                      .d("isChatHaveAnyMessage: $isChatRoomHaveAnyMessage");
                  if (unreadCount == 0 && map['status'] != 'read') {
                    updateMyConversationStatus(
                      chatRoomId: chatRoomId,
                      status: "read",
                    );
                  }

                  final conversationModel = ConversationModel.fromJson(
                    nickname: nickname,
                    isChatRoomHaveAnyMessage: isChatRoomHaveAnyMessage,
                    json: map,
                    unreadMessageCount: unreadCount,
                    contactDetail: contactDetail,
                  );
                  AppLogger.instance.d(
                      "🔍 [UNREAD_COUNT] Returning ConversationModel with unreadCount: $unreadCount, status: ${conversationModel.status}");
                  return conversationModel;
                } catch (e) {
                  print('Error building conversation: $e');
                  return null;
                }
              },
            );

            conversationStreams.add(combinedStream);
          } catch (e) {
            _logger.e(
                '[ConversationService] Error processing conversation entry', e);
            // Skip this conversation on error and continue with others
            continue;
          }
        }

        return Rx.combineLatestList(conversationStreams)
            .asyncMap((futures) async {
          final conversations = (await Future.wait(futures))
              .whereType<ConversationModel>()
              .toList();
          conversations.sort((a, b) => b.timestamp.compareTo(a.timestamp));

          // Apply limit in Dart (since we removed orderByChild to avoid Firebase plugin casting issues)
          final limitedConversations = conversations.length > limit
              ? conversations.sublist(0, limit)
              : conversations;

          // Sync conversations to local Drift database for offline-first fallback
          // This happens on every Firebase snapshot to keep local data current
          unawaited(_syncConversationsToDriftDatabase(limitedConversations));

          return limitedConversations;
        });
      } catch (e, s) {
        _logger.e(
            '[ConversationService] Android Debug - Error processing Firebase conversations',
            e,
            s);
        return Stream.value([]);
      }
    });
  }

  /// Load more conversations with pagination
  /// [beforeTimestamp] is the timestamp of the oldest conversation currently loaded
  /// Returns a one-time list of older conversations
  Future<List<ConversationModel>> loadMoreConversations(
    String myId, {
    required int beforeTimestamp,
    int limit = 20,
  }) async {
    try {
      final conversationRef = DatabaseService.instance.database
          .ref()
          .child('users/$myId/conversations');

      // Query conversations older than the given timestamp
      final snapshot = await conversationRef
          .orderByChild('timestamp')
          .endBefore(beforeTimestamp)
          .limitToLast(limit)
          .get();

      if (!snapshot.exists || snapshot.value == null) {
        return [];
      }

      final data = snapshot.value as Map<dynamic, dynamic>;
      final List<ConversationModel> conversations = [];

      for (var entry in data.entries) {
        try {
          final map = Map<String, dynamic>.from(entry.value);
          final chatRoomId = map['chatRoomId'] as String;
          final contactId = map['contactId'] as String;

          // Fetch nickname
          final nicknameSnapshot = await DatabaseService.instance.database
              .ref('chatRooms/$chatRoomId/$myId/contactNickname')
              .get();
          final nickname = nicknameSnapshot.value as String?;

          // Fetch messages for unread count
          final messagesSnapshot = await DatabaseService.instance.database
              .ref('chatRooms/$chatRoomId/messages')
              .get();

          int unreadCount = 0;
          bool isChatRoomHaveAnyMessage = false;

          final raw = messagesSnapshot.value as Map<dynamic, dynamic>?;
          if (raw != null) {
            final normalized = await normalizeRtdbMessagesOffMainIsolate(raw);
            for (final messageMap in normalized) {
              final deletedBy = messageMap['deletedBy'];
              if (deletedBy is List && deletedBy.contains(myId)) {
                continue;
              }
              isChatRoomHaveAnyMessage = true;
              final status = messageMap['status'];
              final senderId = messageMap['senderId'];

              if (senderId == myId) continue;

              if (status == 'delivered' || status == 'sent') {
                unreadCount++;
              }
            }
          }

          // Fetch contact details
          final contactSnap =
              await _firestore.collection('Users').doc(contactId).get();

          if (!contactSnap.exists) continue;

          final contactDetail = ContactUserModel.fromJson(
            json: contactSnap.data() as Map<String, dynamic>,
            identifier: contactId,
          );

          final conversation = ConversationModel.fromJson(
            nickname: nickname,
            isChatRoomHaveAnyMessage: isChatRoomHaveAnyMessage,
            json: map,
            unreadMessageCount: unreadCount,
            contactDetail: contactDetail,
          );

          conversations.add(conversation);
        } catch (e) {
          AppLogger.instance.e('Error loading conversation: $e');
        }
      }

      // Sort by timestamp descending
      conversations.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return conversations;
    } catch (e) {
      AppLogger.instance.e('Error loading more conversations: $e');
      return [];
    }
  }

  Future<void> setContactNickname({
    required String chatRoomId,
    required String nickname,
  }) async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    final nicknamePath = 'chatRooms/$chatRoomId/$myId/contactNickname';
    await DatabaseService.instance.database.ref(nicknamePath).set(nickname);
  }

  Future<void> removeContactNickname({
    required String chatRoomId,
  }) async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    final nicknamePath = 'chatRooms/$chatRoomId/$myId/contactNickname';
    await DatabaseService.instance.database.ref(nicknamePath).remove();
  }

  Future<void> storeConversation({
    required String chatRoomId,
    required String contactId,
    required String message,
  }) async {
    print("Storing conversation");
    final user = _authService.getCurrentUser();
    if (user == null || user.phoneNumber == null) return;

    final myId = user.phoneNumber!;
    final conversationRef = DatabaseService.instance.database.ref();

    try {
      // Check if the conversation already exists for the sender
      final senderConversationSnapshot = await conversationRef
          .child('users/$myId/conversations/$chatRoomId')
          .get();

      if (senderConversationSnapshot.value != null &&
          senderConversationSnapshot.child("chatRoomId").value != null) {
        print(senderConversationSnapshot.value);
        // If conversation exists, update only the relevant fields
        await conversationRef
            .child('users/$myId/conversations/$chatRoomId')
            .update({
          "lastMessage": message,
          "timestamp": DateTime.now().millisecondsSinceEpoch,
          "isFromMe": true,
        });
      } else {
        // If conversation does not exist, create new conversation entry
        await conversationRef
            .child('users/$myId/conversations/$chatRoomId')
            .set({
          "chatRoomId": chatRoomId,
          "contactId": contactId,
          "lastMessage": message,
          "timestamp": DateTime.now().millisecondsSinceEpoch,
          "isFromMe": true,
          "isPinned": false,
          "muteChat": false,
          "status": "read",
        });
      }

      // Similarly, for the receiver (contact)
      final receiverConversationSnapshot = await conversationRef
          .child('users/$contactId/conversations/$chatRoomId')
          .get();

      if (receiverConversationSnapshot.exists) {
        // If conversation exists for receiver, update only the relevant fields
        await conversationRef
            .child('users/$contactId/conversations/$chatRoomId')
            .update({
          "lastMessage": message,
          "timestamp": DateTime.now().millisecondsSinceEpoch,
          "isFromMe": false,
          "status": "unread", // Update status to "unread"
        });
      } else {
        // If conversation does not exist for receiver, create new conversation entry
        await conversationRef
            .child('users/$contactId/conversations/$chatRoomId')
            .set({
          "chatRoomId": chatRoomId,
          "contactId": myId,
          "lastMessage": message,
          "timestamp": DateTime.now().millisecondsSinceEpoch,
          "isFromMe": false,
          "isPinned": false,
          "muteChat": false,
          "status": "new",
        });
      }
    } catch (e) {
      print('Error storing conversation: $e');
    }
  }

  Future<void> updateMyConversationStatus({
    required String chatRoomId,
    required String status,
  }) async {
    final conversationRef = DatabaseService.instance.database.ref();
    final myId = _authService.getCurrentUser()!.phoneNumber;

    AppLogger.instance.d(
        "📝 [CONV_STATUS] Updating conversation status - chatRoomId: $chatRoomId, newStatus: $status, myId: $myId");
    try {
      final myConversationRef =
          conversationRef.child('users/$myId/conversations/$chatRoomId');

      final snapshot = await myConversationRef.get();

      if (snapshot.exists) {
        final currentData = snapshot.value as Map<dynamic, dynamic>?;
        final currentStatus = currentData?['status'] as String?;
        AppLogger.instance.d(
            "📝 [CONV_STATUS] Conversation exists, currentStatus: $currentStatus");

        if (currentData != null) {
          await myConversationRef.update({
            "status": status,
          });
          AppLogger.instance.d(
              "📝 [CONV_STATUS] Successfully updated conversation status to: $status");
        } else {
          AppLogger.instance.d("📝 [CONV_STATUS] Warning: currentData is null");
        }
      } else {
        AppLogger.instance.d(
            "📝 [CONV_STATUS] Conversation not found for chatRoomId: $chatRoomId");
        print(" Conversation not found for chatRoomId: $chatRoomId");
      }
    } catch (e) {
      AppLogger.instance
          .d("📝 [CONV_STATUS] Error updating conversation status: $e");
      print(' Error updating your conversation status: $e');
    }
  }

  Future<void> deleteMyConversation({
    required String chatRoomId,
  }) async {
    final conversationRef = DatabaseService.instance.database.ref();
    final myId = _authService.getCurrentUser()!.phoneNumber;

    try {
      await conversationRef
          .child('users/$myId/conversations/$chatRoomId')
          .remove();
    } catch (e) {
      print('Error deleting your conversation: $e');
    }
  }

  String getChatRoomId({required String contactId}) {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    return ([contactId, myId]..sort()).join('_');
  }

  Future<void> pinUnpinConversation({
    required String chatRoomId,
    required bool isPinned,
  }) async {
    final conversationRef = DatabaseService.instance.database.ref();
    final myId = _authService.getCurrentUser()!.phoneNumber;

    try {
      final myConversationRef =
          conversationRef.child('users/$myId/conversations/$chatRoomId');

      final snapshot = await myConversationRef.get();

      if (snapshot.exists) {
        final currentData = snapshot.value as Map<dynamic, dynamic>?;

        if (currentData != null) {
          await myConversationRef.update({
            "isPinned": isPinned,
          });
        }
      } else {
        print("Conversation not found for chatRoomId: $chatRoomId");
      }
    } catch (e) {
      print('Error updating isPinned status: $e');
    }
  }

  Future<void> muteChatConversation({
    required String chatRoomId,
    required bool muteChat,
  }) async {
    final conversationRef = DatabaseService.instance.database.ref();
    final myId = _authService.getCurrentUser()!.phoneNumber;
    try {
      final myConversationRef =
          conversationRef.child('users/$myId/conversations/$chatRoomId');

      final snapshot = await myConversationRef.get();

      if (snapshot.exists) {
        final currentData = snapshot.value as Map<dynamic, dynamic>?;

        if (currentData != null) {
          await myConversationRef.update({
            "muteChat": muteChat,
          });
          ChatSettingsService()
              .updateMuteChat(chatRoomId: chatRoomId, muteChat: muteChat);
        }
      } else {
        print("Conversation not found for chatRoomId: $chatRoomId");
      }
    } catch (e) {
      print('Error updating isPinned status: $e');
    }
  }

  Future<void> markReadUnreadConversation({
    required bool markRead,
    required String chatRoomId,
  }) async {
    if (markRead) {
      await ChatService().markAllMessagesAsSeen(chatRoomId: chatRoomId);
    } else {
      await ChatService().unreadRecentMessage(chatRoomId: chatRoomId);
      await updateMyConversationStatus(
          chatRoomId: chatRoomId, status: "unread");
    }
  }

  /// Sync conversation metadata to local Drift database
  /// This enables offline-first fallback when Firebase fails on Android
  Future<void> _syncConversationsToDriftDatabase(
    List<ConversationModel> conversations,
  ) async {
    try {
      final db = LocalDatabaseHelper.database;

      for (final conversation in conversations) {
        try {
          _logger.d(
              '[ConversationService] Syncing conversation to Drift: ${conversation.chatRoomId}');

          // Create LocalChatSettings with defaults
          final chatSettings = LocalChatSettings()
            ..wallpaper = 'default'
            ..fontSize = 16.0
            ..messageDisappearing = 'never'
            ..muteMessages = false
            ..muteVoiceCalls = false
            ..muteVideoCalls = false
            ..lockChat = false;

          // Create LocalSharedChatSettings with defaults
          final sharedChatSettings = LocalSharedChatSettings()
            ..wipeMessagesAfter = 'never'
            ..screenshots = true
            ..messageCopy = true
            ..messageForward = true
            ..messageSharing = true
            ..messageExport = true
            ..messageDeliveryStatus = true
            ..savedMediaToGallery = true
            ..coverMessages = false
            ..clearMessageOffscreen = false
            ..allowDeleteForEveryone = false;

          // Create LocalSharedNotificationSettings with defaults
          final sharedNotification = LocalSharedNotificationSettings()
            ..newConversation = 'all'
            ..wipeMessagesAfter = 'all'
            ..screenshots = 'all'
            ..messageCopy = 'all'
            ..messageForward = 'all'
            ..messageSharing = 'all'
            ..messageExport = 'all'
            ..messageDeliveryStatus = 'all'
            ..savedMediaToGallery = 'all'
            ..coverMessages = 'all'
            ..clearMessageOffscreen = 'all';

          // Create local chat room model with conversation data
          final localChatRoom = LocalChatRoomModel(
            chatRoomId: conversation.chatRoomId,
            contactNickname: conversation.contactNickname,
            chatSettings: chatSettings,
            sharedChatSettings: sharedChatSettings,
            sharedNotification: sharedNotification,
          );

          // Check if conversation already exists in local database
          final existingRoom = await db.localChatRoomsDao
              .getChatRoomById(conversation.chatRoomId);

          if (existingRoom == null) {
            // Insert new conversation
            final companion = localChatRoom.toDriftCompanion();
            await db.localChatRoomsDao.insertChatRoom(companion);
            _logger.d(
                '[ConversationService] Inserted conversation to Drift: ${conversation.chatRoomId}');
          } else {
            // Update existing conversation
            final updatedRoom = LocalChatRoomModel.fromDriftRow(existingRoom);
            final updated = updatedRoom.copyWith(
              contactNickname: conversation.contactNickname,
            );
            final companion = updated.toDriftCompanion().copyWith(
                  isarId: Value(existingRoom.isarId),
                );
            await db.localChatRoomsDao.updateChatRoom(companion);
            _logger.d(
                '[ConversationService] Updated conversation in Drift: ${conversation.chatRoomId}');
          }
        } catch (e, s) {
          _logger.e(
              '[ConversationService] Error syncing individual conversation',
              e,
              s);
          // Continue syncing other conversations even if one fails
        }
      }
    } catch (e, s) {
      _logger.e(
          '[ConversationService] Error syncing conversations to Drift database',
          e,
          s);
      // Don't rethrow - syncing to Drift is a convenience feature, not critical
    }
  }
}
