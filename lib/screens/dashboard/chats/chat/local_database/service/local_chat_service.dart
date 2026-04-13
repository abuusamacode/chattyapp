import 'dart:async';
import 'dart:developer';
import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';
import '../../../../../../app_data/model/chat_room_custom_variable.dart';
import '../../../../../../app_data/model/default_chat_room_settings_model.dart';
import '../../../../../../app_data/provider/defualt_chat_room_settings_provider.dart';
import '../../../../../../local_database/local_database_helper.dart';
import '../../../../../../local_database/drift/app_drift_database.dart'
    as drift_db;
import '../../../../../../app_data/local/isar_models/local_starred_message.dart';
import '../../../../../auth/service/auth_service.dart';
import '../../model/chat_room_model.dart';
import '../../model/message_model.dart';
import '../model/local_chat_room_model.dart';

class LocalChatService {
  final FirebaseDatabase _realTimeDb = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );
  final _authService = AuthService();

  Future<void> sendLocalMessage({
    required String chatRoomId,
    required String contactId,
    required String message,
    required String type,
    required String myId,
    int? giftPoints,
    required String messageId,
    required DefaultChatRoomSettingsModel defaultChatRoomSettings,
    MediaModel? media,
    // Reply-related parameters
    String? repliedToMessageId,
    String? repliedMessageText,
    String? repliedToSenderId,
    MessageType? repliedToMessageType,
    bool? isReply,
  }) async {
    final now = DateTime.now();
    final localMessage = LocalMessageModel(
      chatRoomId: chatRoomId,
      message: message,
      type: type,
      reaction: null,
      senderId: myId,
      receiverId: contactId,
      messageId: messageId,
      giftPoints: giftPoints,
      status: "uploading",
      deletedBy: [],
      timestamp: now,
      updatedAt: now,
      media: media != null ? LocalMediaModel.fromRemote(media) : null,
      // Capture snapshot of shared settings at message creation time
      sharedChatSettings: LocalSharedChatSettings.fromModel(
          defaultChatRoomSettings.sharedChatSettings),
      sharedSettingsVersion: 1,
      // Set reply-related fields
      repliedToMessageId: repliedToMessageId,
      repliedMessageText: repliedMessageText,
      repliedToSenderId: repliedToSenderId,
      repliedToMessageType: repliedToMessageType?.toShortString(),
      isReply: isReply,
    );

    final db = LocalDatabaseHelper.database;
    final chatRoomRow = await db.localChatRoomsDao.getChatRoomById(chatRoomId);

    if (chatRoomRow == null) {
      // Create new chat room
      final newChatRoom = LocalChatRoomModel(
        contactNickname: null,
        chatRoomId: chatRoomId,
        chatSettings:
            LocalChatSettings.fromModel(defaultChatRoomSettings.chatSettings),
        sharedChatSettings: LocalSharedChatSettings.fromModel(
            defaultChatRoomSettings.sharedChatSettings),
        sharedNotification: LocalSharedNotificationSettings.fromModel(
            SharedNotificationModel.create()),
      );
      final chatRoomCompanion = newChatRoom.toDriftCompanion();
      await db.localChatRoomsDao.insertChatRoom(chatRoomCompanion);
    }

    // Insert message
    final messageCompanion = localMessage.toDriftCompanion();
    await db.localMessagesDao.insertMessage(messageCompanion);
  }

  Stream<ChatRoomModel?> watchLocalChatRoom(String chatRoomId, Ref ref) {
    final db = LocalDatabaseHelper.database;
    final defaultSettings = ref.read(defaultChatRoomSettingsProvider);

    final chatRoomStream = db.localChatRoomsDao
        .watchChatRoomById(chatRoomId)
        .map(
            (row) => row != null ? LocalChatRoomModel.fromDriftRow(row) : null);

    final messagesStream =
        db.localMessagesDao.watchMessagesByChatRoom(chatRoomId).map((rows) {
      final messages =
          rows.map((row) => LocalMessageModel.fromDriftRow(row)).toList();
      // Sort by timestamp (Drift doesn't have sortByTimestamp, so we sort manually)
      messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return messages;
    });

    return Rx.combineLatest2(
      chatRoomStream,
      messagesStream,
      (LocalChatRoomModel? chatRoom, List<LocalMessageModel> messages) {
        if (chatRoom == null) {
          return ChatRoomModel(
            contactNickname: null,
            messages: [],
            chatSettings: defaultSettings!.chatSettings,
            sharedChatSettings: defaultSettings.sharedChatSettings,
            notification: SharedNotificationModel.create(),
          );
        }

        return ChatRoomModel(
          contactNickname: chatRoom.contactNickname,
          messages: messages.map((m) => m.toRemote()).toList(),
          chatSettings: chatRoom.chatSettings.toModel(),
          sharedChatSettings: chatRoom.sharedChatSettings.toModel(),
          notification: chatRoom.sharedNotification.toModel(),
        );
      },
    );
  }

  Stream<Map<String, dynamic>?> watchChatRoomMetaData(String chatRoomId) {
    final db = LocalDatabaseHelper.database;

    return db.localChatRoomsDao.watchChatRoomById(chatRoomId).map((row) {
      if (row == null) return null;

      final room = LocalChatRoomModel.fromDriftRow(row);
      return {
        'contactNickname': room.contactNickname,
        'chatSettings': room.chatSettings.toModel(),
        'sharedChatSettings': room.sharedChatSettings.toModel(),
      };
    });
  }

  StreamSubscription<void> syncChatRoomFromFirebase({
    required String chatRoomId,
    required WidgetRef ref,
    required bool markAsSeen,
  }) {
    final chatRoomRef = _realTimeDb.ref('chatRooms/$chatRoomId');
    final myId = _authService.getCurrentUser()?.phoneNumber;
    final defaultChatRoomSettings = ref.read(defaultChatRoomSettingsProvider);

    return chatRoomRef.onValue.listen((event) async {
      try {
        final data = event.snapshot.value;
        if (data == null || myId == null || defaultChatRoomSettings == null) {
          return;
        }

        if (data is! Map) {
          debugPrint(
              'LocalChatService: Expected map for chatRooms/$chatRoomId but got ${data.runtimeType}');
          return;
        }

        final dataMap = _stringKeyedMap(data, 'chatRooms/$chatRoomId');

        final myDataMap = _stringKeyedMap(
          dataMap[myId],
          'chatRooms/$chatRoomId/$myId',
        );
        final chatSettingsMap = _stringKeyedMap(
          myDataMap['chatSettings'],
          'chatRooms/$chatRoomId/$myId/chatSettings',
        );
        final rawNotificationMap = _stringKeyedMap(
          myDataMap['notification'],
          'chatRooms/$chatRoomId/$myId/notification',
        );
        final sharedChatSettingsMap = _stringKeyedMap(
          dataMap['sharedChatSettings'],
          'chatRooms/$chatRoomId/sharedChatSettings',
        );

        final updatedChatSettings = ChatSettingsModel.fromJson(chatSettingsMap);

        // Add the default message deletion duration from global settings
        final defaultDuration =
            defaultChatRoomSettings.chatSettings.defaultMessageDeletionDuration;
        AppLogger.instance.d(
            'LocalChatService.syncChatRoomFromFirebase: defaultMessageDeletionDuration from global settings = $defaultDuration ms');
        final chatSettingsWithDefault = updatedChatSettings.copyWith(
          defaultMessageDeletionDuration: defaultDuration,
        );

        final updatedSharedChatSettings =
            SharedChatSettingsModel.fromJson(sharedChatSettingsMap);
        final updatedNotification = rawNotificationMap.isNotEmpty
            ? SharedNotificationModel.fromJson(rawNotificationMap)
            : SharedNotificationModel.create();

        // Parse Firebase messages
        final firebaseMessagesMap = _stringKeyedMap(
          dataMap['messages'],
          'chatRooms/$chatRoomId/messages',
        );
        final List<LocalMessageModel> firebaseMessages = [];

        for (final entry in firebaseMessagesMap.entries) {
          final messageId = entry.key;
          final value = _stringKeyedMap(
            entry.value,
            'chatRooms/$chatRoomId/messages/$messageId',
          );
          if (value.isEmpty) {
            continue;
          }

          // Skip if deleted by me
          final deleteByRaw = value['deletedBy'];
          final deleteBy = deleteByRaw is List<dynamic> ? deleteByRaw : null;
          if (deleteBy != null && deleteBy.contains(myId)) continue;

          // Only mark as seen when explicitly opening the chat, not on automatic sync
          if (markAsSeen) {
            final currentStatus = value['status'] as String?;
            final senderId = value['senderId'] as String?;
            AppLogger.instance.d(
                "👁️ [MARK_SEEN] Checking message $messageId - senderId: $senderId, currentStatus: $currentStatus, myId: $myId");

            if (senderId != myId &&
                currentStatus != 'seen' &&
                value['statusTimestamps']?['seenAt'] == null) {
              AppLogger.instance.d(
                  "👁️ [MARK_SEEN] Marking message $messageId as seen (was: $currentStatus)");
              log('LocalChatService: Marking message $messageId as seen');
              await chatRoomRef
                  .child('messages/$messageId')
                  .update({'status': 'seen'});
              await chatRoomRef
                  .child('messages/$messageId/statusTimestamps')
                  .update({'seenAt': DateTime.now().millisecondsSinceEpoch});
              AppLogger.instance.d(
                  "👁️ [MARK_SEEN] Successfully marked message $messageId as seen");
            } else {
              if (senderId == myId) {
                AppLogger.instance.d(
                    "👁️ [MARK_SEEN] Skipping message $messageId - sent by me");
              } else if (currentStatus == 'seen') {
                AppLogger.instance.d(
                    "👁️ [MARK_SEEN] Skipping message $messageId - already seen");
              } else if (value['statusTimestamps']?['seenAt'] != null) {
                AppLogger.instance.d(
                    "👁️ [MARK_SEEN] Skipping message $messageId - already has seenAt timestamp");
              }
            }
          } else {
            AppLogger.instance.d(
                "👁️ [MARK_SEEN] markAsSeen is false, not marking messages as seen");
          }

          try {
            final messageModel =
                MessageModel.fromJson(json: value, chatRoomId: chatRoomId);
            final localMessage = LocalMessageModel.fromRemote(
              model: messageModel,
              chatRoomId: chatRoomId,
            );
            firebaseMessages.add(localMessage);
          } catch (error, stackTrace) {
            debugPrint(
                'LocalChatService: Failed to parse message $messageId for $chatRoomId: $error');
            debugPrint(stackTrace.toString());
          }
        }

        firebaseMessages.sort((a, b) => a.timestamp.compareTo(b.timestamp));

        final db = LocalDatabaseHelper.database;

        // Get or create chat room
        final localChatRoomRow =
            await db.localChatRoomsDao.getChatRoomById(chatRoomId);

        // Fetch nickname
        final nickname = myDataMap['contactNickname'] as String?;

        LocalChatRoomModel chatRoom;
        if (localChatRoomRow == null) {
          // Create new chat room
          chatRoom = LocalChatRoomModel(
            chatRoomId: chatRoomId,
            contactNickname: nickname,
            chatSettings: LocalChatSettings.fromModel(chatSettingsWithDefault),
            sharedChatSettings:
                LocalSharedChatSettings.fromModel(updatedSharedChatSettings),
            sharedNotification:
                LocalSharedNotificationSettings.fromModel(updatedNotification),
          );
          final companion = chatRoom.toDriftCompanion();
          await db.localChatRoomsDao.insertChatRoom(companion);
        } else {
          // Update existing chat room
          chatRoom = LocalChatRoomModel.fromDriftRow(localChatRoomRow);
          chatRoom = chatRoom.copyWith(
            contactNickname: nickname,
            chatSettings: LocalChatSettings.fromModel(chatSettingsWithDefault),
            sharedChatSettings:
                LocalSharedChatSettings.fromModel(updatedSharedChatSettings),
            sharedNotification:
                LocalSharedNotificationSettings.fromModel(updatedNotification),
          );

          final companion = chatRoom.toDriftCompanion().copyWith(
                isarId: Value(localChatRoomRow.isarId),
              );
          await db.localChatRoomsDao.updateChatRoom(companion);
        }

        final localMessageRows =
            await db.localMessagesDao.getMessagesByChatRoom(chatRoomId);
        final localMessages = localMessageRows
            .map((row) => LocalMessageModel.fromDriftRow(row))
            .toList();

        final localMessageMap = {
          for (var msg in localMessages) msg.messageId: msg
        };
        final firebaseMessageMap = {
          for (var msg in firebaseMessages) msg.messageId: msg
        };

        final messagesToAddOrUpdate = <LocalMessageModel>[];
        final messageIdsToDelete = <String>[];

        // CRITICAL FIX: Get starred messages for this chat room to preserve starred state
        // myId is already checked to be non-null above
        final starredMessages = await db.localStarredMessagesDao
            .getStarredByChatRoom(myId, chatRoomId);
        final starredMessageIds =
            starredMessages.map((s) => s.messageId).toSet();

        for (final firebaseMsg in firebaseMessages) {
          final localMsg = localMessageMap[firebaseMsg.messageId];
          // CRITICAL FIX: Always update if message doesn't exist, content changed, OR if status/reaction changed
          // This ensures real-time updates for status and reaction changes
          final statusChanged = localMsg != null && localMsg.status != firebaseMsg.status;
          final reactionChanged = localMsg != null && localMsg.reaction != firebaseMsg.reaction;
          final shouldUpdate = localMsg == null ||
              !localMsg.isContentEqual(firebaseMsg) ||
              statusChanged ||
              reactionChanged;

          if (shouldUpdate) {
            LocalMessageModel msgToUpdate = firebaseMsg;
            if (localMsg != null) {
              // Preserve isarId, local media path, and starred state
              bool shouldBeStarred = starredMessageIds
                      .contains(firebaseMsg.messageId) ||
                  localMsg.isStarred; // Preserve local starred state if exists

              msgToUpdate = firebaseMsg.copyWith(
                isarId: localMsg.isarId,
                isStarred:
                    shouldBeStarred, // CRITICAL FIX: Preserve starred state
                // CRITICAL FIX: Update timestamp and version when status/reaction changes to trigger stream
                updatedAt: (statusChanged || reactionChanged) ? DateTime.now() : firebaseMsg.updatedAt,
                version: (statusChanged || reactionChanged) ? localMsg.version + 1 : firebaseMsg.version,
              );
              if (localMsg.media != null && firebaseMsg.media != null) {
                final updatedMedia = firebaseMsg.media!.copyWith(
                  localPath: localMsg.media!.localPath,
                );
                msgToUpdate = msgToUpdate.copyWith(media: updatedMedia);
              }
            } else {
              // New message - check if it should be starred
              bool shouldBeStarred =
                  starredMessageIds.contains(firebaseMsg.messageId);
              if (shouldBeStarred) {
                msgToUpdate = firebaseMsg.copyWith(isStarred: true);
              }
            }

            messagesToAddOrUpdate.add(msgToUpdate);
          }
        }

        final now = DateTime.now();
        final uploadingTimeout = Duration(minutes: 10);

        for (final localMsg in localMessages) {
          final existsInFirebase =
              firebaseMessageMap.containsKey(localMsg.messageId);

          if (!existsInFirebase) {
            final isUploading = localMsg.status == 'uploading';

            if (!isUploading) {
              messageIdsToDelete.add(localMsg.messageId);
            } else {
              final messageAge = now.difference(localMsg.timestamp);
              if (messageAge > uploadingTimeout) {
                messageIdsToDelete.add(localMsg.messageId);
              }
            }
          }
        }

        // Update messages
        for (final msg in messagesToAddOrUpdate) {
          final companion = msg.toDriftCompanion();
          if (msg.isarId != null) {
            // Update existing message
            final updateCompanion = companion.copyWith(
              isarId: Value(msg.isarId!),
            );
            await db.localMessagesDao.updateMessage(updateCompanion);
          } else {
            // Insert new message
            await db.localMessagesDao.insertMessage(companion);
          }
        }

        // Delete messages
        if (messageIdsToDelete.isNotEmpty) {
          for (final messageId in messageIdsToDelete) {
            await db.localMessagesDao.deleteMessage(messageId);
          }
        }
      } catch (e, stack) {
        debugPrint('Error syncing chat room: $e');
        debugPrint(stack.toString());
      }
    });
  }

  StreamSubscription<void> syncAllChatRooms({
    required String myId,
    required WidgetRef ref,
  }) {
    final conversationsRef = _realTimeDb.ref('users/$myId/conversations');

    final Map<String, StreamSubscription<void>> chatRoomSubscriptions = {};

    return conversationsRef.onValue.listen((event) {
      final rawData = event.snapshot.value;

      if (rawData == null) return;
      if (rawData is! Map) {
        debugPrint(
            'LocalChatService: Expected Map for users/$myId/conversations but received ${rawData.runtimeType}');
        return;
      }

      final data = _stringKeyedMap(rawData, 'users/$myId/conversations');

      final currentChatRoomIds = data.values
          .map((entry) {
            final entryMap = _stringKeyedMap(
              entry,
              'users/$myId/conversations entry',
            );
            final chatRoomId = entryMap['chatRoomId'];
            return chatRoomId is String ? chatRoomId : null;
          })
          .whereType<String>()
          .toSet();

      final existingChatRoomIds = chatRoomSubscriptions.keys.toSet();

      // Subscribe to new chatRooms
      for (final chatRoomId
          in currentChatRoomIds.difference(existingChatRoomIds)) {
        final sub = syncChatRoomFromFirebase(
          markAsSeen: false,
          chatRoomId: chatRoomId,
          ref: ref,
        );
        chatRoomSubscriptions[chatRoomId] = sub;
      }

      // Cancel subscriptions that are no longer in user's conversations
      for (final removedId
          in existingChatRoomIds.difference(currentChatRoomIds)) {
        chatRoomSubscriptions[removedId]?.cancel();
        chatRoomSubscriptions.remove(removedId);
      }
    });
  }

  /// Update message status locally
  /// CRITICAL FIX: Update updatedAt and version to ensure stream detects the change
  Future<void> updateMessageStatus({
    required String chatRoomId,
    required String messageId,
    required String status,
  }) async {
    final db = LocalDatabaseHelper.database;

    final messageRow = await db.localMessagesDao.getMessageById(messageId);

    if (messageRow != null) {
      final message = LocalMessageModel.fromDriftRow(messageRow);
      final updatedMessage = message.copyWith(
        status: status,
        updatedAt: DateTime.now(), // CRITICAL FIX: Update timestamp to trigger stream
        version: message.version + 1, // CRITICAL FIX: Increment version to trigger stream
      );
      final companion = updatedMessage.toDriftCompanion().copyWith(
            isarId: Value(messageRow.isarId),
          );
      await db.localMessagesDao.updateMessage(companion);
    }
  }

  /// Update message pinned status locally
  static Future<void> updateMessagePinnedStatus({
    required String chatRoomId,
    required String messageId,
    required bool isPinned,
  }) async {
    final db = LocalDatabaseHelper.database;

    final messageRow = await db.localMessagesDao.getMessageById(messageId);

    if (messageRow != null) {
      final message = LocalMessageModel.fromDriftRow(messageRow);
      final updatedMessage = message.copyWith(isPinned: isPinned);
      final companion = updatedMessage.toDriftCompanion().copyWith(
            isarId: Value(messageRow.isarId),
          );
      await db.localMessagesDao.updateMessage(companion);
    }
  }

  /// Get all pinned messages for a chat room from local database
  static Future<List<LocalMessageModel>> getPinnedMessages({
    required String chatRoomId,
  }) async {
    final db = LocalDatabaseHelper.database;

    final messageRows =
        await db.localMessagesDao.getMessagesByChatRoom(chatRoomId);
    final pinnedMessages = messageRows
        .where((row) => row.isPinned == true)
        .map((row) => LocalMessageModel.fromDriftRow(row))
        .toList();

    // Sort by timestamp descending
    pinnedMessages.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return pinnedMessages;
  }

  /// Update message starred status locally
  /// CRITICAL FIX: Update updatedAt and version to ensure stream detects the change
  static Future<void> updateMessageStarredStatus({
    required String chatRoomId,
    required String messageId,
    required bool isStarred,
  }) async {
    final db = LocalDatabaseHelper.database;

    final messageRow = await db.localMessagesDao.getMessageById(messageId);

    if (messageRow != null) {
      final message = LocalMessageModel.fromDriftRow(messageRow);
      final updatedMessage = message.copyWith(
        isStarred: isStarred,
        updatedAt:
            DateTime.now(), // CRITICAL FIX: Update timestamp to trigger stream
        version: message.version +
            1, // CRITICAL FIX: Increment version to trigger stream
      );
      final companion = updatedMessage.toDriftCompanion().copyWith(
            isarId: Value(messageRow.isarId),
          );
      await db.localMessagesDao.updateMessage(companion);
    }
  }

  /// Add a starred message to local starred collection
  static Future<void> addStarredMessage({
    required String userId,
    required String chatRoomId,
    required String messageId,
    required bool isGroup,
  }) async {
    final db = LocalDatabaseHelper.database;

    final companion = drift_db.LocalStarredMessagesCompanion.insert(
      userId: userId,
      chatRoomId: chatRoomId,
      messageId: messageId,
      isGroup: isGroup,
      starredAt: DateTime.now().millisecondsSinceEpoch,
      compositeKey: '$userId:$chatRoomId:$messageId',
    );
    await db.localStarredMessagesDao.insertStarredMessage(companion);
  }

  /// Remove a starred message from local starred collection
  static Future<void> removeStarredMessage({
    required String userId,
    required String chatRoomId,
    required String messageId,
  }) async {
    final db = LocalDatabaseHelper.database;

    await db.localStarredMessagesDao.deleteStarredMessage(userId, messageId);
  }

  /// Get all starred messages from local starred collection
  static Future<List<LocalStarredMessage>> getAllLocalStarredMessages(
      String userId) async {
    final db = LocalDatabaseHelper.database;

    final rows = await db.localStarredMessagesDao.getAllStarredMessages();
    final userStarred = rows.where((row) => row.userId == userId).toList();

    // Sort by starredAt descending
    userStarred.sort((a, b) => b.starredAt.compareTo(a.starredAt));

    // Convert to Isar model for backward compatibility
    return userStarred.map((row) {
      final msg = LocalStarredMessage(
        userId: row.userId,
        chatRoomId: row.chatRoomId,
        messageId: row.messageId,
        isGroup: row.isGroup,
        starredAt: row.starredAt,
      );
      msg.isarId = row.isarId;
      return msg;
    }).toList();
  }

  Future<void> updateMediaLocalPath({
    required String chatRoomId,
    required String messageId,
    required String localPath,
  }) async {
    final db = LocalDatabaseHelper.database;

    final messageRow = await db.localMessagesDao.getMessageById(messageId);

    if (messageRow != null) {
      final message = LocalMessageModel.fromDriftRow(messageRow);
      if (message.media != null) {
        final updatedMedia = message.media!.copyWith(localPath: localPath);
        final updatedMessage = message.copyWith(media: updatedMedia);
        final companion = updatedMessage.toDriftCompanion().copyWith(
              isarId: Value(messageRow.isarId),
            );
        await db.localMessagesDao.updateMessage(companion);
      }
    }
  }

  // Search chat rooms by contact name or last message
  Future<List<LocalChatRoomModel>> searchChats(
      String query, String myId) async {
    final db = LocalDatabaseHelper.database;
    if (query.trim().isEmpty) return [];

    final allChatRooms = await db.localChatRoomsDao.getAllChatRooms();
    final queryLower = query.toLowerCase();

    // Filter by contact nickname
    final matchingRooms = allChatRooms.where((row) {
      final room = LocalChatRoomModel.fromDriftRow(row);
      if (room.contactNickname?.toLowerCase().contains(queryLower) ?? false) {
        return true;
      }
      // Note: Message search would require joining with messages table
      // For now, we'll search by nickname only
      return false;
    }).toList();

    return matchingRooms
        .map((row) => LocalChatRoomModel.fromDriftRow(row))
        .toList();
  }

  Future<List<LocalMessageModel>> searchMessages(
      String query, String myId) async {
    final db = LocalDatabaseHelper.database;
    if (query.trim().isEmpty) return [];

    // Get all messages and filter in memory (Drift doesn't have case-insensitive contains)
    // For better performance, we could add a full-text search index later
    final allMessages = await db.localMessagesDao.getAllMessages();
    final queryLower = query.toLowerCase();

    final matchingMessages = allMessages.where((row) {
      return row.message.toLowerCase().contains(queryLower);
    }).toList();

    return matchingMessages
        .map((row) => LocalMessageModel.fromDriftRow(row))
        .toList();
  }

  /// Get all starred messages from local database
  Future<List<LocalMessageModel>> getAllStarredMessages(String myId) async {
    final db = LocalDatabaseHelper.database;

    final allMessages = await db.localMessagesDao.getAllMessages();
    final starredMessages = allMessages
        .where((row) => row.isStarred == true)
        .map((row) => LocalMessageModel.fromDriftRow(row))
        .toList();

    // Sort by timestamp descending
    starredMessages.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return starredMessages;
  }

  /// Delete a specific message locally (for "delete for everyone")
  static Future<void> deleteMessageLocally({
    required String chatRoomId,
    required String messageId,
  }) async {
    final db = LocalDatabaseHelper.database;
    await db.localMessagesDao.deleteMessage(messageId);
  }

  /// Delete message for specific user locally (for "delete for me")
  /// For "delete for me", we completely remove the message from the local database
  /// since the user should never see it again in their UI
  static Future<void> deleteMessageForMeLocally({
    required String chatRoomId,
    required String messageId,
    required String userId,
  }) async {
    final db = LocalDatabaseHelper.database;

    // Simply delete the message from local database
    // This is different from deleteMessageLocally which is for "delete for everyone"
    // For "delete for me", we remove it completely from the user's local view
    await db.localMessagesDao.deleteMessage(messageId);
  }

  /// Watch media messages (images, videos, audio) for a chat room
  static Stream<List<LocalMessageModel>> watchMediaMessages({
    required String chatRoomId,
  }) {
    final db = LocalDatabaseHelper.database;
    return db.localMessagesDao.watchMessagesByChatRoom(chatRoomId).map((rows) {
      final mediaTypes = ['image', 'video', 'audio'];
      final mediaMessages = rows
          .where((row) => mediaTypes.contains(row.type))
          .map((row) => LocalMessageModel.fromDriftRow(row))
          .toList();
      // Sort by timestamp descending
      mediaMessages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return mediaMessages;
    });
  }

  /// Watch gift messages for a chat room
  static Stream<List<LocalMessageModel>> watchGiftMessages({
    required String chatRoomId,
  }) {
    final db = LocalDatabaseHelper.database;
    return db.localMessagesDao.watchMessagesByChatRoom(chatRoomId).map((rows) {
      final giftMessages = rows
          .where((row) => row.type == 'gift')
          .map((row) => LocalMessageModel.fromDriftRow(row))
          .toList();
      // Sort by timestamp descending
      giftMessages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return giftMessages;
    });
  }

  /// Watch document messages for a chat room
  static Stream<List<LocalMessageModel>> watchDocumentMessages({
    required String chatRoomId,
  }) {
    final db = LocalDatabaseHelper.database;
    return db.localMessagesDao.watchMessagesByChatRoom(chatRoomId).map((rows) {
      final docMessages = rows
          .where((row) => row.type == 'document')
          .map((row) => LocalMessageModel.fromDriftRow(row))
          .toList();
      // Sort by timestamp descending
      docMessages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return docMessages;
    });
  }

  /// Watch messages that contain links for a chat room
  static Stream<List<LocalMessageModel>> watchLinkMessages({
    required String chatRoomId,
  }) {
    final db = LocalDatabaseHelper.database;
    // Watch all recent messages in this chat, then filter with URL regex
    final urlRegex = RegExp(r'(https?:\/\/|www\.)[^\s]+', caseSensitive: false);
    return db.localMessagesDao.watchMessagesByChatRoom(chatRoomId).map((rows) {
      final messages =
          rows.map((row) => LocalMessageModel.fromDriftRow(row)).toList();
      // Sort by timestamp descending
      messages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      // Filter by URL regex
      return messages.where((m) => urlRegex.hasMatch(m.message)).toList();
    });
  }

  Map<String, dynamic> _stringKeyedMap(
    dynamic value,
    String contextLabel,
  ) {
    if (value is Map) {
      return value.map((key, val) => MapEntry(key.toString(), val));
    }

    if (value != null) {
      debugPrint(
        'LocalChatService: Expected Map for $contextLabel but received ${value.runtimeType}',
      );
    }

    return <String, dynamic>{};
  }

  /// Update the embedded `sharedChatSettings.allowDeleteForEveryone` for
  /// all local chat room records so the UI reflects a bulk change immediately.
  static Future<void> updateAllowDeleteForEveryoneLocally(bool allow) async {
    final db = LocalDatabaseHelper.database;
    final allChatRooms = await db.localChatRoomsDao.getAllChatRooms();

    for (final row in allChatRooms) {
      final room = LocalChatRoomModel.fromDriftRow(row);
      // Create new LocalSharedChatSettings with updated allowDeleteForEveryone
      final updatedSharedSettings = LocalSharedChatSettings.fromModel(
        room.sharedChatSettings.toModel().copyWith(
              allowDeleteForEveryone: allow,
            ),
      );
      final updatedRoom = room.copyWith(
        sharedChatSettings: updatedSharedSettings,
      );
      final companion = updatedRoom.toDriftCompanion().copyWith(
            isarId: Value(row.isarId),
          );
      await db.localChatRoomsDao.updateChatRoom(companion);
    }
  }
}
