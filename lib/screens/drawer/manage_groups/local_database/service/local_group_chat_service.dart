import 'dart:developer';

import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;
import 'package:rxdart/rxdart.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';

import '../../../../../local_database/local_database_helper.dart';
import '../../../../../local_database/drift/app_drift_database.dart'
    as drift_db;
import '../../model/group_message_model.dart';
import '../../../../auth/service/auth_service.dart';
import '../../../../../app_data/provider/defualt_chat_room_settings_provider.dart';
import '../model/group_chat_room_model.dart';
import '../../../../dashboard/chats/chat/local_database/model/local_chat_room_model.dart';

class LocalGroupChatService {
  static final FirebaseDatabase _realTimeDb = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );
  static final _authService = AuthService();

  // Make _realTimeDb accessible for the provider
  static FirebaseDatabase get realTimeDb => _realTimeDb;

  /// Helper method to check if two reaction lists are equal
  static bool _areReactionsEqual(List<String>? reactions1, List<String>? reactions2) {
    if (reactions1 == null && reactions2 == null) return true;
    if (reactions1 == null || reactions2 == null) return false;
    if (reactions1.length != reactions2.length) return false;
    final sorted1 = List<String>.from(reactions1)..sort();
    final sorted2 = List<String>.from(reactions2)..sort();
    return sorted1.toString() == sorted2.toString();
  }

  /// Send a local group message similar to individual chat
  static Future<void> sendLocalGroupMessage({
    required String groupId,
    required String message,
    required String type,
    required String myId,
    int? giftPoints,
    required String messageId,
    MediaModel? media,
    // Reply-related parameters
    String? repliedToMessageId,
    String? repliedMessageText,
    String? repliedToSenderId,
    MessageType? repliedToMessageType,
    bool? isReply,
  }) async {
    final now = DateTime.now();
    final localMessage = LocalGroupMessageModel(
      groupId: groupId,
      message: message,
      type: type,
      reaction: null,
      reactions: null, // Initialize as null instead of empty list
      memberStatusesJson:
          '', // Initialize empty member statuses as empty string
      senderId: myId,
      messageId: messageId,
      giftPoints: giftPoints,
      status: "uploading",
      deletedBy: [],
      timestamp: now,
      media: media != null ? LocalMediaModel.fromRemote(media) : null,
      updatedAt: now,
      // Set reply-related fields
      repliedToMessageId: repliedToMessageId,
      repliedMessageText: repliedMessageText,
      repliedToSenderId: repliedToSenderId,
      repliedToMessageType: repliedToMessageType?.toShortString(),
      isReply: isReply ?? false,
    );

    final db = LocalDatabaseHelper.database;

    // Check if group exists
    final groupChatRoomRow =
        await db.localGroupChatRoomsDao.getGroupById(groupId);

    if (groupChatRoomRow != null) {
      // Insert message
      final companion = localMessage.toDriftCompanion();
      await db.localGroupMessagesDao.insertMessage(companion);
    } else {
      print('Warning: Group chat room not found locally for groupId: $groupId');
    }
  }

  /// Store a group message locally
  static Future<void> storeGroupMessageLocally({
    required String groupId,
    required GroupMessageModel message,
    required WidgetRef ref,
  }) async {
    final db = LocalDatabaseHelper.database;

    final localMessage = LocalGroupMessageModel.fromRemote(
      model: message,
      groupId: groupId,
    );

    // Check if group chat room exists locally
    final groupChatRoomRow =
        await db.localGroupChatRoomsDao.getGroupById(groupId);

    if (groupChatRoomRow != null) {
      // Insert message
      final companion = localMessage.toDriftCompanion();
      await db.localGroupMessagesDao.insertMessage(companion);
    } else {
      // If group chat room doesn't exist, we need to create it
      print('Warning: Group chat room not found locally for groupId: $groupId');
    }
  }

  // clear all group messages for a user locally
  static Future<void> clearAllGroupMessagesForMeLocally({
    required String groupId,
    required String userId,
  }) async {
    final db = LocalDatabaseHelper.database;

    // Delete all messages for this groupId
    await db.localGroupMessagesDao.deleteMessagesByGroupId(groupId);

    // Optionally, you can also delete the group chat room if needed
    await db.localGroupChatRoomsDao.deleteGroup(groupId);
  }

  /// Watch local group chat room with messages
  static Stream<GroupChatRoomModel?> watchLocalGroupChatRoom(
      String groupId, Ref ref) {
    final db = LocalDatabaseHelper.database;

    final groupChatRoomStream = db.localGroupChatRoomsDao
        .watchGroupById(groupId)
        .map((row) =>
            row != null ? LocalGroupChatRoomModel.fromDriftRow(row) : null);

    final messagesStream =
        db.localGroupMessagesDao.watchMessagesByGroupId(groupId).map((rows) {
      final messages =
          rows.map((row) => LocalGroupMessageModel.fromDriftRow(row)).toList();
      // Already sorted by timestamp in DAO query
      return messages;
    });

    return Rx.combineLatest2(
      groupChatRoomStream,
      messagesStream,
      (LocalGroupChatRoomModel? groupChatRoom,
          List<LocalGroupMessageModel> messages) {
        if (groupChatRoom == null) {
          return null;
        }

        return GroupChatRoomModel(
          groupChatModel: groupChatRoom.toRemote(),
          messages: messages.map((m) => m.toRemote()).toList(),
        );
      },
    );
  }

  /// Sync group chat from Firebase similar to individual chat sync
  static StreamSubscription<void> syncGroupChatFromFirebase({
    required String groupId,
    required WidgetRef ref,
    required bool markAsSeen,
  }) {
    final groupRef = _realTimeDb.ref('groupChats/$groupId');
    final myId = _authService.getCurrentUser()?.phoneNumber;
    final defaultChatRoomSettings = ref.read(defaultChatRoomSettingsProvider);

    return groupRef.onValue.listen((event) async {
      try {
        final data = event.snapshot.value;
        if (data == null || myId == null || defaultChatRoomSettings == null) {
          return;
        }

        final dataMap = Map<String, dynamic>.from(data as Map);

        // Get user's joinedAt timestamp to filter messages
        DateTime? userJoinedAt;
        try {
          final userGroupSnapshot = await _realTimeDb
              .ref('users/$myId/groups/$groupId/joinedAt')
              .get();
          if (userGroupSnapshot.exists) {
            final joinedAtString = userGroupSnapshot.value as String?;
            if (joinedAtString != null) {
              userJoinedAt = DateTime.parse(joinedAtString);
            }
          }
        } catch (e) {
          print('Error fetching user joinedAt timestamp: $e');
        }

        // Parse group settings
        final permissions =
            Map<String, dynamic>.from(dataMap['permissions'] ?? {});
        final sharedSettings =
            Map<String, dynamic>.from(dataMap['shareSettings'] ?? {});
        final membersData = Map<String, dynamic>.from(dataMap['members'] ?? {});
        final customSettings = Map<String, dynamic>.from(
            membersData[myId]?['customGroupSettings'] ?? {});

        // Parse Firebase messages
        final firebaseMessagesMap =
            Map<String, dynamic>.from(dataMap['messages'] as Map? ?? {});
        final List<LocalGroupMessageModel> firebaseMessages = [];

        for (final entry in firebaseMessagesMap.entries) {
          final messageId = entry.key;
          final value = Map<String, dynamic>.from(entry.value as Map);

          // Skip if deleted by me
          final deleteBy = value['deletedBy'] as List<dynamic>?;
          if (deleteBy != null && deleteBy.contains(myId)) continue;

          // Skip messages sent before user joined the group
          if (userJoinedAt != null && value['timestamp'] != null) {
            final messageTimestamp =
                DateTime.fromMillisecondsSinceEpoch(value['timestamp'] as int);
            if (messageTimestamp.isBefore(userJoinedAt)) {
              continue; // Skip this message - it was sent before user joined
            }
          }

          if (markAsSeen) {
            /*
            flutter: LocalGroupChatService:
            {
              messageId: -OZ0SPVKEwf313r3gn6j,
              senderId: +923038455524,
              status: seen,
              message: {"data":"+5Gij56wbSnS3GgcxNg2kA==","iv":"vpYzFiNFkebEDQADNj+EFg=="},
              type: text,
              statusTimestamps:
                {memberTimestamps:
                  {+923011234567:
                    {seenAt: 1759781318166, deliveredAt: 1759781318166},
                  +923006924622:
                    {seenAt: 1757530473257, deliveredAt: 1756666112962}},
                  +923006924622:
                    {sentAt: 1756666112045}},
                memberStatuses: {+923011234567: seen, +923006924622: seen}, timestamp: 1756666112045}

            */

            if (value['senderId'] != myId &&
                value['memberStatuses'][myId] != 'seen' &&
                value['statusTimestamps'][myId]?['seenAt'] == null) {
              log('LocalGroupChatService: Marking message $messageId as seen');
              print('LocalGroupChatService: $value');
              // Promote directly to seen; underlying logic sets deliveredAt if needed
              await Future.wait(
                [
                  groupRef
                      .child('messages/$messageId/memberStatuses')
                      .update({myId: 'seen'}),
                  groupRef
                      .child('messages/$messageId/statusTimestamps/$myId')
                      .update({'seenAt': DateTime.now().millisecondsSinceEpoch})
                ],
              );
            }

            // if all the members have seen the message, update overall status to seen
            final memberStatuses =
                Map<String, dynamic>.from(value['memberStatuses'] ?? {});
            final allSeen = membersData.keys.every((memberId) =>
                memberStatuses[memberId] == 'seen' ||
                memberId == value['senderId']);

            print(
                'LocalGroupChatService: memberStatuses=$memberStatuses for message $messageId');
            if (allSeen && value['status'] != 'seen') {
              await groupRef
                  .child('messages/$messageId/status')
                  .update({'status': 'seen'});
            }
          }

          final messageModel =
              GroupMessageModel.fromJson(json: value, chatRoomId: groupId);
          final localMessage = LocalGroupMessageModel.fromRemote(
              model: messageModel, groupId: groupId);
          firebaseMessages.add(localMessage);
        }

        firebaseMessages.sort((a, b) => a.timestamp.compareTo(b.timestamp));

        final db = LocalDatabaseHelper.database;

        // Get the current notification status from member data
        final currentNotificationStatus =
            membersData[myId]?['notifications'] ?? 'all';
        print(
            'DEBUG: Firebase notification status: $currentNotificationStatus'); // Debug log

        // Get or create group chat room
        final localGroupChatRoomRow =
            await db.localGroupChatRoomsDao.getGroupById(groupId);

        LocalGroupChatRoomModel groupChatRoom;

        if (localGroupChatRoomRow != null) {
          // Update existing group chat room
          groupChatRoom =
              LocalGroupChatRoomModel.fromDriftRow(localGroupChatRoomRow);

          if (groupChatRoom.notification != currentNotificationStatus) {
            print(
                'DEBUG: Updating notification from ${groupChatRoom.notification} to $currentNotificationStatus');
          }

          // Build updated group image if available
          LocalGroupImageModel? updatedGroupImage = groupChatRoom.groupImage;
          try {
            final groupImageRaw =
                dataMap['groupImage'] as Map<dynamic, dynamic>?;
            if (groupImageRaw != null) {
              updatedGroupImage ??= LocalGroupImageModel();
              updatedGroupImage.downloadUrl =
                  groupImageRaw['downloadUrl'] as String?;
              updatedGroupImage.iv = groupImageRaw['iv'] as String?;
            }
          } catch (_) {
            // ignore malformed group image data
          }

          // Build updated group cover if available
          LocalGroupCoverImageModel? updatedGroupCover =
              groupChatRoom.groupCover;
          try {
            final groupCoverRaw =
                dataMap['groupCover'] as Map<dynamic, dynamic>?;
            if (groupCoverRaw != null) {
              updatedGroupCover ??= LocalGroupCoverImageModel();
              updatedGroupCover.downloadUrl =
                  groupCoverRaw['downloadUrl'] as String?;
              updatedGroupCover.iv = groupCoverRaw['iv'] as String?;
            }
          } catch (_) {
            // ignore malformed group cover data
          }

          // Update using copyWith
          groupChatRoom = groupChatRoom.copyWith(
            notification: currentNotificationStatus,
            groupName: dataMap['groupName'] ?? groupChatRoom.groupName,
            groupDescription:
                dataMap['groupDescription'] ?? groupChatRoom.groupDescription,
            groupAdmins: List<String>.from(
                dataMap['groupAdmins'] ?? groupChatRoom.groupAdmins),
            permissions: LocalGroupPermissionsSettings.fromRemote(
                GroupPermissionsSettings.fromJson(permissions)),
            sharedSettings: LocalGroupSharedSettings.fromRemote(
                GroupSharedSettings.fromJson(sharedSettings)),
            customSettings: LocalCustomGroupSettings.fromRemote(
                CustomGroupSettings.fromJson(customSettings)),
            memberIds: membersData.keys.toList(),
            groupImage: updatedGroupImage,
            groupCover: updatedGroupCover,
          );

          final companion = groupChatRoom.toDriftCompanion().copyWith(
                isarId: Value(localGroupChatRoomRow.isarId),
              );
          await db.localGroupChatRoomsDao.updateGroup(companion);

          print(
              'DEBUG: Successfully updated group chat room in local database');
        } else {
          // Create new group chat room if it doesn't exist
          LocalGroupImageModel? groupImage;
          LocalGroupCoverImageModel? groupCover;

          // Populate embedded group image metadata if present
          try {
            final groupImageRaw =
                dataMap['groupImage'] as Map<dynamic, dynamic>?;
            if (groupImageRaw != null) {
              groupImage = LocalGroupImageModel()
                ..downloadUrl = groupImageRaw['downloadUrl'] as String?
                ..iv = groupImageRaw['iv'] as String?;
            }

            final groupCoverRaw =
                dataMap['groupCover'] as Map<dynamic, dynamic>?;
            if (groupCoverRaw != null) {
              groupCover = LocalGroupCoverImageModel()
                ..downloadUrl = groupCoverRaw['downloadUrl'] as String?
                ..iv = groupCoverRaw['iv'] as String?;
            }
          } catch (_) {
            // ignore malformed group image data
          }

          groupChatRoom = LocalGroupChatRoomModel(
            groupId: groupId,
            groupName: dataMap['groupName'] ?? 'Group Chat',
            groupDescription: dataMap['groupDescription'],
            groupCreator: dataMap['groupCreator'],
            groupAdmins: List<String>.from(dataMap['groupAdmins'] ?? []),
            groupImage: groupImage,
            groupCover: groupCover,
            createdAt: DateTime.parse(
                dataMap['createdAt'] ?? DateTime.now().toIso8601String()),
            notification: currentNotificationStatus,
            permissions: LocalGroupPermissionsSettings.fromRemote(
                GroupPermissionsSettings.fromJson(permissions)),
            sharedSettings: LocalGroupSharedSettings.fromRemote(
                GroupSharedSettings.fromJson(sharedSettings)),
            customSettings: LocalCustomGroupSettings.fromRemote(
                CustomGroupSettings.fromJson(customSettings)),
            memberIds: membersData.keys.toList(),
          );

          final companion = groupChatRoom.toDriftCompanion();
          await db.localGroupChatRoomsDao.insertGroup(companion);
        }

        final localMessageRows =
            await db.localGroupMessagesDao.getMessagesByGroupId(groupId);
        final localMessages = localMessageRows
            .map((row) => LocalGroupMessageModel.fromDriftRow(row))
            .toList();

        final localMessageMap = {
          for (var msg in localMessages) msg.messageId: msg
        };
        final firebaseMessageMap = {
          for (var msg in firebaseMessages) msg.messageId: msg
        };

        final messagesToAddOrUpdate = <LocalGroupMessageModel>[];
        final messageIdsToDelete = <String>[];

        // CRITICAL FIX: Get starred messages for this group to preserve starred state
        // myId is already checked to be non-null above
        final starredMessages = await db.localStarredMessagesDao
            .getStarredByChatRoom(myId, groupId);
        final starredMessageIds =
            starredMessages.map((s) => s.messageId).toSet();

        for (final firebaseMsg in firebaseMessages) {
          final localMsg = localMessageMap[firebaseMsg.messageId];
          // CRITICAL FIX: Always update if message doesn't exist, content changed, OR if status/reaction changed
          // This ensures real-time updates for status and reaction changes
          final statusChanged = localMsg != null && localMsg.status != firebaseMsg.status;
          // For group messages, check reactions list changes
          final reactionsChanged = localMsg != null &&
              (localMsg.reactions?.length != firebaseMsg.reactions?.length ||
               (localMsg.reactions != null && firebaseMsg.reactions != null &&
                !_areReactionsEqual(localMsg.reactions!, firebaseMsg.reactions!)));
          final shouldUpdate = localMsg == null ||
              !localMsg.isContentEqual(firebaseMsg) ||
              statusChanged ||
              reactionsChanged;

          if (shouldUpdate) {
            LocalGroupMessageModel msgToUpdate = firebaseMsg;
            if (localMsg != null) {
              // Preserve isarId, local media path, and starred state
              bool shouldBeStarred = starredMessageIds
                      .contains(firebaseMsg.messageId) ||
                  localMsg.isStarred; // Preserve local starred state if exists

              msgToUpdate = firebaseMsg.copyWith(
                isarId: localMsg.isarId,
                isStarred:
                    shouldBeStarred, // CRITICAL FIX: Preserve starred state
                // CRITICAL FIX: Update timestamp and version when status/reactions change to trigger stream
                updatedAt: (statusChanged || reactionsChanged) ? DateTime.now() : firebaseMsg.updatedAt,
                version: (statusChanged || reactionsChanged) ? localMsg.version + 1 : firebaseMsg.version,
              );
              // Preserve local media path if it exists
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
            await db.localGroupMessagesDao.updateMessage(updateCompanion);
          } else {
            // Insert new message
            await db.localGroupMessagesDao.insertMessage(companion);
          }
        }

        // Delete messages
        if (messageIdsToDelete.isNotEmpty) {
          for (final messageId in messageIdsToDelete) {
            await db.localGroupMessagesDao.deleteMessage(messageId);
          }
        }
      } catch (e, stack) {
        debugPrint('Error syncing group chat: $e');
        debugPrint(stack.toString());
      }
    });
  }

  /// Sync all group chats for a user
  static StreamSubscription<void> syncAllGroupChats({
    required String myId,
    required WidgetRef ref,
  }) {
    final userGroupsRef = _realTimeDb.ref('users/$myId/groups');

    final Map<String, StreamSubscription<void>> groupChatSubscriptions = {};

    return userGroupsRef.onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;

      if (data == null) return;

      final currentGroupIds = data.values
          .map((e) => (e as Map)['groupId'] as String?)
          .whereType<String>()
          .toSet();

      final existingGroupIds = groupChatSubscriptions.keys.toSet();

      // Subscribe to new group chats
      for (final groupId in currentGroupIds.difference(existingGroupIds)) {
        final sub = syncGroupChatFromFirebase(
          markAsSeen: false,
          groupId: groupId,
          ref: ref,
        );
        groupChatSubscriptions[groupId] = sub;
      }

      // Cancel subscriptions that are no longer in user's groups
      for (final removedId in existingGroupIds.difference(currentGroupIds)) {
        groupChatSubscriptions[removedId]?.cancel();
        groupChatSubscriptions.remove(removedId);
      }
    });
  }

  /// Update group message status
  /// CRITICAL FIX: Update updatedAt and version to ensure stream detects the change
  static Future<void> updateGroupMessageStatus({
    required String groupId,
    required String messageId,
    required String status,
  }) async {
    final db = LocalDatabaseHelper.database;

    final messageRow = await db.localGroupMessagesDao.getMessageById(messageId);

    if (messageRow != null) {
      final message = LocalGroupMessageModel.fromDriftRow(messageRow);
      final updatedMessage = message.copyWith(
        status: status,
        updatedAt: DateTime.now(), // CRITICAL FIX: Update timestamp to trigger stream
        version: message.version + 1, // CRITICAL FIX: Increment version to trigger stream
      );
      final companion = updatedMessage.toDriftCompanion().copyWith(
            isarId: Value(messageRow.isarId),
          );
      await db.localGroupMessagesDao.updateMessage(companion);
    }
  }

  /// Update group message pinned status locally
  static Future<void> updateGroupMessagePinnedStatus({
    required String groupId,
    required String messageId,
    required bool isPinned,
  }) async {
    final db = LocalDatabaseHelper.database;

    final messageRow = await db.localGroupMessagesDao.getMessageById(messageId);

    if (messageRow != null) {
      final message = LocalGroupMessageModel.fromDriftRow(messageRow);
      final updatedMessage = message.copyWith(isPinned: isPinned);
      final companion = updatedMessage.toDriftCompanion().copyWith(
            isarId: Value(messageRow.isarId),
          );
      await db.localGroupMessagesDao.updateMessage(companion);
    }
  }

  /// Get all pinned messages for a group chat from local database
  static Future<List<LocalGroupMessageModel>> getPinnedGroupMessages({
    required String groupId,
  }) async {
    final db = LocalDatabaseHelper.database;

    final messageRows =
        await db.localGroupMessagesDao.getMessagesByGroupId(groupId);
    final pinnedMessages = messageRows
        .where((row) => row.isPinned == true)
        .map((row) => LocalGroupMessageModel.fromDriftRow(row))
        .toList();

    // Sort by timestamp descending
    pinnedMessages.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return pinnedMessages;
  }

  /// Update group message starred status locally
  /// Update group message starred status locally
  /// CRITICAL FIX: Update updatedAt and version to ensure stream detects the change
  static Future<void> updateGroupMessageStarredStatus({
    required String groupId,
    required String messageId,
    required bool isStarred,
  }) async {
    final db = LocalDatabaseHelper.database;

    final messageRow = await db.localGroupMessagesDao.getMessageById(messageId);

    if (messageRow != null) {
      final message = LocalGroupMessageModel.fromDriftRow(messageRow);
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
      await db.localGroupMessagesDao.updateMessage(companion);
    }
  }

  /// Add a starred group message to local starred collection
  static Future<void> addStarredGroupMessage({
    required String userId,
    required String groupId,
    required String messageId,
  }) async {
    final db = LocalDatabaseHelper.database;

    final companion = drift_db.LocalStarredMessagesCompanion.insert(
      userId: userId,
      chatRoomId: groupId,
      messageId: messageId,
      isGroup: true,
      starredAt: DateTime.now().millisecondsSinceEpoch,
      compositeKey: '$userId:$groupId:$messageId',
    );
    await db.localStarredMessagesDao.insertStarredMessage(companion);
  }

  /// Remove a starred group message from local starred collection
  static Future<void> removeStarredGroupMessage({
    required String userId,
    required String groupId,
    required String messageId,
  }) async {
    final db = LocalDatabaseHelper.database;

    await db.localStarredMessagesDao.deleteStarredMessage(userId, messageId);
  }

  /// Update group media local path
  static Future<void> updateGroupMediaLocalPath({
    required String groupId,
    required String messageId,
    required String localPath,
  }) async {
    final db = LocalDatabaseHelper.database;

    final messageRow = await db.localGroupMessagesDao.getMessageById(messageId);

    if (messageRow != null) {
      final message = LocalGroupMessageModel.fromDriftRow(messageRow);
      if (message.media != null) {
        final updatedMedia = message.media!.copyWith(localPath: localPath);
        final updatedMessage = message.copyWith(media: updatedMedia);
        final companion = updatedMessage.toDriftCompanion().copyWith(
              isarId: Value(messageRow.isarId),
            );
        await db.localGroupMessagesDao.updateMessage(companion);
      }
    }
  }

  /// Store or update group chat room locally
  static Future<void> storeGroupChatRoomLocally({
    required GroupChatModel groupChatModel,
  }) async {
    final db = LocalDatabaseHelper.database;

    // Check if group chat room already exists
    final existingGroupChatRoomRow =
        await db.localGroupChatRoomsDao.getGroupById(groupChatModel.groupId);

    final localGroupChatRoom =
        LocalGroupChatRoomModel.fromRemote(groupChatModel);

    if (existingGroupChatRoomRow != null) {
      // Update existing
      final companion = localGroupChatRoom.toDriftCompanion().copyWith(
            isarId: Value(existingGroupChatRoomRow.isarId),
          );
      await db.localGroupChatRoomsDao.updateGroup(companion);
    } else {
      // Insert new
      final companion = localGroupChatRoom.toDriftCompanion();
      await db.localGroupChatRoomsDao.insertGroup(companion);
    }
  }

  /// Get all local group chat rooms
  static Future<List<LocalGroupChatRoomModel>>
      getAllLocalGroupChatRooms() async {
    final db = LocalDatabaseHelper.database;
    final rows = await db.localGroupChatRoomsDao.getAllGroups();
    return rows
        .map((row) => LocalGroupChatRoomModel.fromDriftRow(row))
        .toList();
  }

  /// Delete group chat room locally
  static Future<void> deleteGroupChatRoomLocally(String groupId) async {
    final db = LocalDatabaseHelper.database;

    // Delete all messages first
    await db.localGroupMessagesDao.deleteMessagesByGroupId(groupId);

    // Delete group chat room
    await db.localGroupChatRoomsDao.deleteGroup(groupId);
  }

  /// Clear all messages in a group chat locally
  static Future<void> clearGroupChatMessagesLocally(String groupId) async {
    final db = LocalDatabaseHelper.database;
    await db.localGroupMessagesDao.deleteMessagesByGroupId(groupId);
  }

  /// Update group chat room settings locally
  static Future<void> updateGroupChatRoomSettingsLocally({
    required String groupId,
    LocalGroupPermissionsSettings? permissions,
    LocalGroupSharedSettings? sharedSettings,
    LocalCustomGroupSettings? customSettings,
  }) async {
    final db = LocalDatabaseHelper.database;

    final groupChatRoomRow =
        await db.localGroupChatRoomsDao.getGroupById(groupId);

    if (groupChatRoomRow != null) {
      final groupChatRoom =
          LocalGroupChatRoomModel.fromDriftRow(groupChatRoomRow);
      final updatedGroupChatRoom = groupChatRoom.copyWith(
        permissions: permissions,
        sharedSettings: sharedSettings,
        customSettings: customSettings,
      );

      final companion = updatedGroupChatRoom.toDriftCompanion().copyWith(
            isarId: Value(groupChatRoomRow.isarId),
          );
      await db.localGroupChatRoomsDao.updateGroup(companion);
    }
  }

  // Search group chats by group name or last message
  static Future<List<GroupChatModel>> searchGroupChats(
      String query, String myId) async {
    final db = LocalDatabaseHelper.database;
    if (query.trim().isEmpty) return [];

    // First get local group chat rooms that match the search
    final allGroups = await db.localGroupChatRoomsDao.getAllGroups();
    final queryLower = query.toLowerCase();

    // Filter by group name (message search would require joining with messages table)
    final localGroupChats = allGroups.where((row) {
      final group = LocalGroupChatRoomModel.fromDriftRow(row);
      return group.groupName.toLowerCase().contains(queryLower);
    }).toList();

    // Convert local models to proper GroupChatModel with populated members
    final List<GroupChatModel> groupChatModels = [];

    for (final row in localGroupChats) {
      final localGroup = LocalGroupChatRoomModel.fromDriftRow(row);
      try {
        // Use GroupChatService to get the group with properly populated members
        final groupChatModel =
            await GroupChatService().getGroupById(localGroup.groupId);
        if (groupChatModel != null) {
          groupChatModels.add(groupChatModel);
        }
      } catch (e) {
        print('Error fetching group ${localGroup.groupId}: $e');
        // Skip groups that can't be fetched from Firebase
      }
    }

    return groupChatModels;
  }

  static Future<List<LocalGroupMessageModel>> searchGroupMessages(
      String query, String myId) async {
    final db = LocalDatabaseHelper.database;
    if (query.trim().isEmpty) return [];

    // Get all group messages and filter in memory (Drift doesn't have case-insensitive contains)
    // For better performance, we could add a full-text search index later
    final allMessages = await db.localGroupMessagesDao.getAllMessages();
    final queryLower = query.toLowerCase();

    final matchingMessages = allMessages.where((row) {
      return row.message.toLowerCase().contains(queryLower);
    }).toList();

    return matchingMessages
        .map((row) => LocalGroupMessageModel.fromDriftRow(row))
        .toList();
  }

  /// Get all starred group messages from local database
  static Future<List<LocalGroupMessageModel>> getAllStarredGroupMessages(
      String myId) async {
    final db = LocalDatabaseHelper.database;

    final allMessages = await db.localGroupMessagesDao.getAllMessages();
    final starredMessages = allMessages
        .where((row) => row.isStarred == true)
        .map((row) => LocalGroupMessageModel.fromDriftRow(row))
        .toList();

    // Sort by timestamp descending
    starredMessages.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return starredMessages;
  }

  /// Delete a specific group message locally (for "delete for everyone")
  static Future<void> deleteGroupMessageLocally({
    required String groupId,
    required String messageId,
  }) async {
    final db = LocalDatabaseHelper.database;
    await db.localGroupMessagesDao.deleteMessage(messageId);
  }

  /// Delete group message for specific user locally (for "delete for me")
  static Future<void> deleteGroupMessageForMeLocally({
    required String groupId,
    required String messageId,
    required String userId,
  }) async {
    final db = LocalDatabaseHelper.database;

    final messageRow = await db.localGroupMessagesDao.getMessageById(messageId);

    if (messageRow != null) {
      final message = LocalGroupMessageModel.fromDriftRow(messageRow);
      // Add user to deletedBy list if not already present
      if (!message.deletedBy.contains(userId)) {
        final updatedDeletedBy = List<String>.from(message.deletedBy)
          ..add(userId);
        final updatedMessage = message.copyWith(deletedBy: updatedDeletedBy);
        final companion = updatedMessage.toDriftCompanion().copyWith(
              isarId: Value(messageRow.isarId),
            );
        await db.localGroupMessagesDao.updateMessage(companion);
      }
    }
  }

  /// Watch media messages (images, videos, audio) for a group
  static Stream<List<LocalGroupMessageModel>> watchGroupMediaMessages({
    required String groupId,
  }) {
    final db = LocalDatabaseHelper.database;
    return db.localGroupMessagesDao.watchMessagesByGroupId(groupId).map((rows) {
      final mediaTypes = ['image', 'video', 'audio'];
      final mediaMessages = rows
          .where((row) => mediaTypes.contains(row.type))
          .map((row) => LocalGroupMessageModel.fromDriftRow(row))
          .toList();
      // Sort by timestamp descending
      mediaMessages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return mediaMessages;
    });
  }

  /// Watch gift messages for a group
  static Stream<List<LocalGroupMessageModel>> watchGiftMessages({
    required String groupId,
  }) {
    final db = LocalDatabaseHelper.database;
    return db.localGroupMessagesDao.watchMessagesByGroupId(groupId).map((rows) {
      final giftMessages = rows
          .where((row) => row.type == 'gift')
          .map((row) => LocalGroupMessageModel.fromDriftRow(row))
          .toList();
      // Sort by timestamp descending
      giftMessages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return giftMessages;
    });
  }

  /// Watch document messages for a group
  static Stream<List<LocalGroupMessageModel>> watchGroupDocumentMessages({
    required String groupId,
  }) {
    final db = LocalDatabaseHelper.database;
    return db.localGroupMessagesDao.watchMessagesByGroupId(groupId).map((rows) {
      final docMessages = rows
          .where((row) => row.type == 'document')
          .map((row) => LocalGroupMessageModel.fromDriftRow(row))
          .toList();
      // Sort by timestamp descending
      docMessages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return docMessages;
    });
  }

  /// Watch messages containing links for a group
  static Stream<List<LocalGroupMessageModel>> watchGroupLinkMessages({
    required String groupId,
  }) {
    final db = LocalDatabaseHelper.database;
    final urlRegex = RegExp(r'(https?:\/\/|www\.)[^\s]+', caseSensitive: false);
    return db.localGroupMessagesDao.watchMessagesByGroupId(groupId).map((rows) {
      final messages =
          rows.map((row) => LocalGroupMessageModel.fromDriftRow(row)).toList();
      // Sort by timestamp descending
      messages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      // Filter by URL regex
      return messages.where((m) => urlRegex.hasMatch(m.message)).toList();
    });
  }

  /// Alias: Watch media messages for a group (images, videos, audio, gifts)
  static Stream<List<LocalGroupMessageModel>> watchMediaMessages({
    required String groupId,
  }) {
    return watchGroupMediaMessages(groupId: groupId);
  }

  /// Alias: Watch document messages for a group
  static Stream<List<LocalGroupMessageModel>> watchDocumentMessages({
    required String groupId,
  }) {
    return watchGroupDocumentMessages(groupId: groupId);
  }

  /// Alias: Watch link-containing messages for a group
  static Stream<List<LocalGroupMessageModel>> watchLinkMessages({
    required String groupId,
  }) {
    return watchGroupLinkMessages(groupId: groupId);
  }

  /// Delete all messages for a group locally (for clear on screen off)
  static Future<void> deleteAllGroupMessagesLocally({
    required String groupId,
  }) async {
    final db = LocalDatabaseHelper.database;
    await db.localGroupMessagesDao.deleteMessagesByGroupId(groupId);
  }
}
