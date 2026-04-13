import 'dart:convert';
import 'dart:io';

import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_message_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Index;
import 'package:drift/drift.dart';
import 'package:chattik/app_data/service/encryption/media_encryption_service.dart';
import '../../../../../local_database/drift/app_drift_database.dart';

// Note: Isar part file removed - migrating to Drift
// part 'local_group_chat_room_model.g.dart';

// Drift-compatible LocalGroupChatRoomModel (no Isar annotations)
class LocalGroupChatRoomModel {
  int? isarId; // Changed from Id isarId = Isar.autoIncrement

  final String groupId;
  // Removed: @Backlink(to: 'groupChatRoom') final messages = IsarLinks<LocalGroupMessageModel>();
  // Use DAO queries instead: db.localGroupMessagesDao.getMessagesByGroupId(groupId)

  final String groupName;
  final String? groupDescription;
  final String? groupCreator;
  final List<String> groupAdmins;
  final LocalGroupImageModel? groupImage;
  final LocalGroupCoverImageModel? groupCover;
  // Local cached path for group image (decrypted)
  final String? groupImageLocalPath;
  final DateTime createdAt;
  final String notification;

  // Group-specific settings
  final LocalGroupPermissionsSettings permissions;
  final LocalGroupSharedSettings sharedSettings;
  final LocalCustomGroupSettings customSettings;

  // Member information stored as JSON strings for simplicity
  final List<String> memberIds; // Phone numbers

  // Conversation-level status fields
  final bool isPinned;
  final bool isMuted;

  LocalGroupChatRoomModel({
    this.isarId,
    required this.groupId,
    required this.groupName,
    this.groupDescription,
    this.groupCreator,
    required this.groupAdmins,
    this.groupImage,
    this.groupCover,
    this.groupImageLocalPath,
    required this.createdAt,
    required this.notification,
    required this.permissions,
    required this.sharedSettings,
    required this.customSettings,
    required this.memberIds,
    this.isPinned = false,
    this.isMuted = false,
  });

  // Removed: addMessages method - use DAO queries instead
  // To get messages: db.localGroupMessagesDao.getMessagesByGroupId(groupId)

  LocalGroupChatRoomModel copyWith({
    int? isarId,
    String? groupName,
    String? groupDescription,
    String? groupCreator,
    List<String>? groupAdmins,
    LocalGroupImageModel? groupImage,
    LocalGroupCoverImageModel? groupCover,
    String? groupImageLocalPath,
    String? notification,
    LocalGroupPermissionsSettings? permissions,
    LocalGroupSharedSettings? sharedSettings,
    LocalCustomGroupSettings? customSettings,
    List<String>? memberIds,
    bool? isPinned,
    bool? isMuted,
  }) {
    return LocalGroupChatRoomModel(
      isarId: isarId ?? this.isarId,
      groupId: groupId,
      groupName: groupName ?? this.groupName,
      groupDescription: groupDescription ?? this.groupDescription,
      groupCreator: groupCreator ?? this.groupCreator,
      groupAdmins: groupAdmins ?? this.groupAdmins,
      groupImage: groupImage ?? this.groupImage,
      groupCover: groupCover ?? this.groupCover,
      groupImageLocalPath: groupImageLocalPath ?? this.groupImageLocalPath,
      createdAt: createdAt,
      notification: notification ?? this.notification,
      permissions: permissions ?? this.permissions,
      sharedSettings: sharedSettings ?? this.sharedSettings,
      customSettings: customSettings ?? this.customSettings,
      memberIds: memberIds ?? this.memberIds,
      isPinned: isPinned ?? this.isPinned,
      isMuted: isMuted ?? this.isMuted,
    );
  }

  static LocalGroupChatRoomModel fromRemote(GroupChatModel model) {
    return LocalGroupChatRoomModel(
      groupId: model.groupId,
      groupName: model.groupName,
      groupDescription: model.groupDescription,
      groupCreator: model.groupCreator,
      groupAdmins: model.groupAdmins,
      groupImage: model.groupImage != null
          ? LocalGroupImageModel.fromRemote(model.groupImage!)
          : null,
      groupCover: model.groupCover != null
          ? LocalGroupCoverImageModel.fromRemote(model.groupCover!)
          : null,
      groupImageLocalPath: null,
      createdAt: model.createdAt.toDate(),
      notification: model.notification,
      permissions: LocalGroupPermissionsSettings.fromRemote(model.permissions),
      sharedSettings: LocalGroupSharedSettings.fromRemote(model.sharedSettings),
      customSettings: LocalCustomGroupSettings.fromRemote(model.customSettings),
      memberIds: model.members.map((m) => m.phone.completePhoneNo).toList(),
    );
  }

  GroupChatModel toRemote() {
    return GroupChatModel(
      groupName: groupName,
      members: [], // Members will be populated separately
      groupImage: groupImage != null
          ? GroupImageModel(
              image: () async {
                try {
                  if (groupImageLocalPath != null) {
                    final f = File(groupImageLocalPath!);
                    if (await f.exists()) return f;
                  }
                  // Fall back to embedded downloadUrl/iv
                  if (groupImage?.downloadUrl != null &&
                      groupImage?.iv != null) {
                    return await MediaEncryptionService()
                        .decryptFromDownloadUrl(
                      downloadUrl: groupImage!.downloadUrl!,
                      identifier: groupId,
                      ivBase64: groupImage!.iv!,
                    );
                  }
                } catch (_) {}
                return null;
              }(),
              privacy: null,
            )
          : null,
      groupAdmins: groupAdmins,
      createdAt: Timestamp.fromDate(createdAt),
      groupId: groupId,
      groupCover: groupCover != null
          ? GroupCoverImageModel(
              image: () async {
                try {
                  if (groupImageLocalPath != null) {
                    final f = File(groupImageLocalPath!);
                    if (await f.exists()) return f;
                  }
                  if (groupCover?.downloadUrl != null &&
                      groupCover?.iv != null) {
                    return await MediaEncryptionService()
                        .decryptFromDownloadUrl(
                      downloadUrl: groupCover!.downloadUrl!,
                      identifier: groupId,
                      ivBase64: groupCover!.iv!,
                    );
                  }
                } catch (_) {}
                return null;
              }(),
              privacy: null,
            )
          : null,
      groupDescription: groupDescription,
      permissions: permissions.toRemote(),
      sharedSettings: sharedSettings.toRemote(),
      customSettings: customSettings.toRemote(),
      notification: notification,
      groupCreator: groupCreator,
    );
  }

  bool isContentEqual(LocalGroupChatRoomModel other) {
    return groupName == other.groupName &&
        groupDescription == other.groupDescription &&
        groupAdmins.length == other.groupAdmins.length &&
        memberIds.length == other.memberIds.length &&
        permissions.isContentEqual(other.permissions) &&
        sharedSettings.isContentEqual(other.sharedSettings) &&
        customSettings.isContentEqual(other.customSettings);
  }

  /// Mapper: Create LocalGroupChatRoomModel from Drift LocalGroupChatRoom row
  factory LocalGroupChatRoomModel.fromDriftRow(LocalGroupChatRoom row) {
    // Deserialize chatSettings from JSON
    LocalCustomGroupSettings customSettings;
    try {
      final settingsJson =
          jsonDecode(row.chatSettingsJson) as Map<String, dynamic>;
      customSettings = LocalCustomGroupSettings.fromRemote(
        CustomGroupSettings(
          wallpaper: settingsJson['wallpaper'] as String? ?? 'default',
          fontSize: (settingsJson['fontSize'] as num?)?.toInt() ?? 16,
          muteVoiceCalls: settingsJson['muteVoiceCalls'] as bool? ?? false,
          muteVideoCalls: settingsJson['muteVideoCalls'] as bool? ?? false,
          muteMessages: settingsJson['muteMessages'] as bool? ?? false,
        ),
      );
    } catch (e) {
      customSettings = LocalCustomGroupSettings.fromRemote(
        CustomGroupSettings(
          wallpaper: 'default',
          fontSize: 16,
          muteVoiceCalls: false,
          muteVideoCalls: false,
          muteMessages: false,
        ),
      );
    }

    // Deserialize sharedChatSettings from JSON
    LocalGroupSharedSettings sharedSettings;
    try {
      final settingsJson =
          jsonDecode(row.sharedChatSettingsJson) as Map<String, dynamic>;
      sharedSettings = LocalGroupSharedSettings.fromRemote(
        GroupSharedSettings(
          screenShots: settingsJson['screenShots'] as bool? ?? false,
          messageCopy: settingsJson['messageCopy'] as bool? ?? false,
          messageForwarding:
              settingsJson['messageForwarding'] as bool? ?? false,
          messageSharing: settingsJson['messageSharing'] as bool? ?? false,
          messageExport: settingsJson['messageExport'] as bool? ?? false,
          messageDeliveryStatus:
              settingsJson['messageDeliveryStatus'] as bool? ?? false,
          saveMediaToGallery:
              settingsJson['saveMediaToGallery'] as bool? ?? false,
          clearMessageOffscreen:
              settingsJson['clearMessageOffscreen'] as bool? ?? false,
        ),
      );
    } catch (e) {
      sharedSettings = LocalGroupSharedSettings.fromRemote(
        GroupSharedSettings(
          screenShots: false,
          messageCopy: false,
          messageForwarding: false,
          messageSharing: false,
          messageExport: false,
          messageDeliveryStatus: false,
          saveMediaToGallery: false,
          clearMessageOffscreen: false,
        ),
      );
    }

    // Deserialize sharedNotification from JSON
    String notification = 'default';
    try {
      final notificationJson =
          jsonDecode(row.sharedNotificationJson) as Map<String, dynamic>;
      notification = notificationJson['notification'] as String? ?? 'default';
    } catch (e) {
      notification = 'default';
    }

    return LocalGroupChatRoomModel(
      isarId: row.isarId,
      groupId: row.groupId,
      groupName: row.groupName,
      groupDescription: row.groupDescription,
      groupCreator: row.ownerId,
      groupAdmins: [], // Admins not stored in current table - need separate table or JSON field
      groupImage: null, // Group image handled separately via groupImageUrl
      groupCover: null, // Group cover not in current table
      groupImageLocalPath: row.groupImageLocalPath,
      createdAt: row.createdAt,
      notification: notification,
      permissions: LocalGroupPermissionsSettings.fromRemote(
        GroupPermissionsSettings(
          allowMessages: 'all',
          allowAudioCalls: 'all',
          allowVideoCalls: 'all',
          fileSharing: 'all',
          allowLinks: 'all',
          deleteSeenMessages: 'never',
          deleteUnSendMessages: 'never',
          messageDisappearing: 'never',
          clearMessageOnScreenOff: false,
          sendGroupInvitation: 'all',
        ),
      ),
      sharedSettings: sharedSettings,
      customSettings: customSettings,
      memberIds: [], // Member IDs need separate handling - not in current table
      isPinned: row.isPinned,
      isMuted: row.isMuted,
    );
  }

  /// Converter: Create LocalGroupChatRoomsCompanion for Drift insert/update
  LocalGroupChatRoomsCompanion toDriftCompanion() {
    // Serialize customSettings to JSON
    final chatSettingsJson = jsonEncode({
      'wallpaper': customSettings.wallpaper,
      'fontSize': customSettings.fontSize,
      'muteMessages': customSettings.muteMessages,
      'muteVoiceCalls': customSettings.muteVoiceCalls,
      'muteVideoCalls': customSettings.muteVideoCalls,
    });

    // Serialize sharedSettings to JSON
    final sharedChatSettingsJson = jsonEncode({
      'screenShots': sharedSettings.screenShots,
      'messageCopy': sharedSettings.messageCopy,
      'messageForwarding': sharedSettings.messageForwarding,
      'messageSharing': sharedSettings.messageSharing,
      'messageExport': sharedSettings.messageExport,
      'messageDeliveryStatus': sharedSettings.messageDeliveryStatus,
      'saveMediaToGallery': sharedSettings.saveMediaToGallery,
      'clearMessageOffscreen': sharedSettings.clearMessageOffscreen,
    });

    // Serialize notification to JSON
    final sharedNotificationJson = jsonEncode({
      'notification': notification,
    });

    return LocalGroupChatRoomsCompanion.insert(
      groupId: groupId,
      groupName: groupName,
      groupDescription: groupDescription != null
          ? Value(groupDescription)
          : const Value.absent(),
      groupImageUrl: groupImage?.downloadUrl != null
          ? Value(groupImage!.downloadUrl!)
          : const Value.absent(),
      groupImageLocalPath: groupImageLocalPath != null
          ? Value(groupImageLocalPath)
          : const Value.absent(),
      ownerId: groupCreator ?? '',
      chatSettingsJson: chatSettingsJson,
      sharedChatSettingsJson: sharedChatSettingsJson,
      sharedNotificationJson: sharedNotificationJson,
      isPinned: Value(isPinned),
      isMuted: Value(isMuted),
    );
  }
}

// Drift-compatible LocalGroupMessageModel (no Isar annotations)
class LocalGroupMessageModel {
  int? isarId; // Changed from Id isarId = Isar.autoIncrement

  final String message;
  final String type;
  final String senderId;
  final String groupId;
  final String messageId;

  final String? reaction; // Keep for backward compatibility
  final List<String>? reactions; // Store reactions as JSON strings - nullable
  final String memberStatusesJson; // Store as JSON string instead of Map
  final int? giftPoints;
  final String status;
  final List<String> deletedBy;
  final DateTime timestamp;
  final bool isPinned;
  final bool isStarred;
  final int?
      deletionTimestamp; // Milliseconds since epoch when message should be deleted

  // Sync-related fields
  final bool isSynced;
  final int version;
  final DateTime updatedAt;

  // Removed: final groupChatRoom = IsarLink<LocalGroupChatRoomModel>();
  // Use DAO queries instead: db.localGroupMessagesDao.getMessagesByGroupId(groupId)

  final LocalMediaModel? media;

  final String? repliedToMessageId;
  final String? repliedMessageText;
  final String? repliedToSenderId;
  final String? repliedToMessageType;
  final bool? isReply;

  LocalGroupMessageModel({
    this.isarId,
    required this.message,
    required this.type,
    required this.senderId,
    required this.groupId,
    required this.messageId,
    this.reaction,
    this.reactions,
    required this.memberStatusesJson,
    this.giftPoints,
    required this.status,
    required this.deletedBy,
    required this.timestamp,
    this.media,
    this.isPinned = false,
    this.isStarred = false,
    this.deletionTimestamp,
    this.repliedToMessageId,
    this.repliedMessageText,
    this.repliedToSenderId,
    this.repliedToMessageType,
    this.isReply = false,
    this.isSynced = false,
    this.version = 0,
    required this.updatedAt,
  });

  static LocalGroupMessageModel fromRemote({
    required GroupMessageModel model,
    required String groupId,
  }) {
    // Convert reactions to JSON strings for storage
    final List<String>? reactionStrings = model.reactions?.map((r) {
      return '${r.userId}:${r.emoji}:${r.timestamp.millisecondsSinceEpoch}';
    }).toList();

    // Convert member statuses to JSON string
    final memberStatusesJson = model.memberStatuses.entries
        .map((e) => '${e.key}:${e.value}')
        .join(',');

    // Create media model
    LocalMediaModel? mediaModel;
    if (model.media != null) {
      mediaModel = LocalMediaModel()
        ..url = model.media?.url
        ..iv = model.media?.iv
        ..localPath = model.media!.localPath
        ..documentName = model.media?.documentName;
    }

    return LocalGroupMessageModel(
      message: model.message,
      type: model.type.toShortString(),
      senderId: model.senderId,
      groupId: groupId,
      messageId: model.messageId,
      reaction: model.reaction,
      reactions: reactionStrings,
      memberStatusesJson: memberStatusesJson,
      giftPoints: model.giftPoints,
      status: model.status,
      deletedBy: model.deletedBy,
      timestamp: model.timestamp,
      isPinned: model.isPinned,
      isStarred: model.isStarred,
      media: mediaModel,
      repliedToMessageId: model.repliedToMessageId,
      repliedMessageText: model.repliedMessageText,
      repliedToSenderId: model.repliedToSenderId,
      repliedToMessageType: model.repliedToMessageType?.toShortString(),
      isReply: model.isReply,
      isSynced: true, // Mark as synced when coming from remote
      version: 1, // Initial version
      updatedAt: DateTime.now(), // Set current time as updatedAt
    );
  }

  GroupMessageModel toRemote() {
    // Convert stored reactions back to MessageReaction objects
    final List<MessageReaction>? messageReactions = reactions?.map((r) {
      final parts = r.split(':');
      if (parts.length == 3) {
        return MessageReaction(
          userId: parts[0],
          emoji: parts[1],
          timestamp: DateTime.fromMillisecondsSinceEpoch(int.parse(parts[2])),
        );
      }
      // Fallback for malformed data
      return MessageReaction(
        userId: 'unknown',
        emoji: '👍',
        timestamp: DateTime.now(),
      );
    }).toList();

    // Convert member statuses JSON string back to Map
    final Map<String, String> memberStatuses = {};
    if (memberStatusesJson.isNotEmpty) {
      final statusPairs = memberStatusesJson.split(',');
      for (final pair in statusPairs) {
        final parts = pair.split(':');
        if (parts.length == 2) {
          memberStatuses[parts[0]] = parts[1];
        }
      }
    }

    return GroupMessageModel(
      chatRoomId: groupId,
      message: message,
      type: MessageTypeExtension.fromString(type),
      senderId: senderId,
      receiverId: '', // Not applicable for group messages
      messageId: messageId,
      reactions: messageReactions,
      giftPoints: giftPoints,
      status: status,
      memberStatuses: memberStatuses,
      deletedBy: deletedBy,
      timestamp: timestamp,
      media: media?.toRemote(),
      isPinned: isPinned, // Add isPinned to toRemote
      isStarred: isStarred, // Add isStarred to toRemote
      repliedToMessageId: repliedToMessageId,
      repliedMessageText: repliedMessageText,
      repliedToSenderId: repliedToSenderId,
      repliedToMessageType: repliedToMessageType != null
          ? MessageTypeExtension.fromString(repliedToMessageType!)
          : null,
      isReply: isReply ?? false, // Default to false if null
    );
  }

  bool isContentEqual(LocalGroupMessageModel other) {
    return message == other.message &&
        status == other.status &&
        (reactions?.length ?? 0) == (other.reactions?.length ?? 0) &&
        memberStatusesJson == other.memberStatusesJson &&
        timestamp == other.timestamp &&
        isPinned == other.isPinned &&
        isStarred == other.isStarred;
  }

  LocalGroupMessageModel copyWith({
    int? isarId,
    String? message,
    String? type,
    String? senderId,
    String? messageId,
    String? groupId,
    String? reaction,
    List<String>? reactions,
    String? memberStatusesJson,
    String? status,
    int? giftPoints,
    List<String>? deletedBy,
    DateTime? timestamp,
    LocalMediaModel? media,
    bool? isPinned,
    bool? isStarred,
    String? repliedToMessageId,
    String? repliedMessageText,
    String? repliedToSenderId,
    String? repliedToMessageType,
    bool? isReply,
    bool? isSynced,
    int? version,
    DateTime? updatedAt,
  }) {
    return LocalGroupMessageModel(
      isarId: isarId ?? this.isarId,
      groupId: groupId ?? this.groupId,
      message: message ?? this.message,
      type: type ?? this.type,
      giftPoints: giftPoints ?? this.giftPoints,
      senderId: senderId ?? this.senderId,
      messageId: messageId ?? this.messageId,
      reaction: reaction ?? this.reaction,
      reactions: reactions ?? this.reactions,
      memberStatusesJson: memberStatusesJson ?? this.memberStatusesJson,
      status: status ?? this.status,
      deletedBy: deletedBy ?? this.deletedBy,
      timestamp: timestamp ?? this.timestamp,
      media: media ?? this.media,
      isPinned: isPinned ?? this.isPinned,
      isStarred: isStarred ?? this.isStarred,
      repliedToMessageId: repliedToMessageId ?? this.repliedToMessageId,
      repliedMessageText: repliedMessageText ?? this.repliedMessageText,
      repliedToSenderId: repliedToSenderId ?? this.repliedToSenderId,
      repliedToMessageType: repliedToMessageType ?? this.repliedToMessageType,
      isReply: isReply ?? this.isReply,
      isSynced: isSynced ?? this.isSynced,
      version: version ?? this.version,
      updatedAt: updatedAt ?? this.updatedAt,
      deletionTimestamp: deletionTimestamp ?? deletionTimestamp,
    );
  }

  /// Mapper: Create LocalGroupMessageModel from Drift LocalGroupMessage row
  factory LocalGroupMessageModel.fromDriftRow(LocalGroupMessage row) {
    // Deserialize deletedBy from JSON
    List<String> deletedByList = [];
    try {
      if (row.deletedByJson != null && row.deletedByJson!.isNotEmpty) {
        final decoded = jsonDecode(row.deletedByJson!) as List<dynamic>;
        deletedByList = decoded.map((e) => e.toString()).toList();
      }
    } catch (e) {
      deletedByList = [];
    }

    // Deserialize reactions from JSON
    List<String>? reactionsList;
    try {
      if (row.reactionsJson != null && row.reactionsJson!.isNotEmpty) {
        final decoded = jsonDecode(row.reactionsJson!) as List<dynamic>;
        reactionsList = decoded.map((e) => e.toString()).toList();
      }
    } catch (e) {
      reactionsList = null;
    }

    // Deserialize media from JSON
    LocalMediaModel? mediaModel;
    try {
      if (row.mediaJson != null && row.mediaJson!.isNotEmpty) {
        final mediaJson = jsonDecode(row.mediaJson!) as Map<String, dynamic>;
        mediaModel = LocalMediaModel()
          ..url = mediaJson['url'] as String?
          ..iv = mediaJson['iv'] as String?
          ..localPath = mediaJson['localPath'] as String?
          ..documentName = mediaJson['documentName'] as String?;
      }
    } catch (e) {
      mediaModel = null;
    }

    return LocalGroupMessageModel(
      isarId: row.isarId,
      message: row.message,
      type: row.type,
      senderId: row.senderId,
      groupId: row.groupId,
      messageId: row.messageId,
      reaction: row.reaction,
      reactions: reactionsList,
      memberStatusesJson: row.memberStatusesJson ?? '',
      giftPoints: row.giftPoints,
      status: row.status,
      deletedBy: deletedByList,
      timestamp: row.timestamp,
      media: mediaModel,
      isPinned: row.isPinned,
      isStarred: row.isStarred,
      isSynced: row.isSynced,
      version: row.version,
      updatedAt: row.updatedAt,
      deletionTimestamp: row.deletionTimestamp,
      repliedToMessageId: row.repliedToMessageId,
      repliedMessageText: row.repliedMessageText,
      repliedToSenderId: row.repliedToSenderId,
      repliedToMessageType: row.repliedToMessageType,
      isReply: row.isReply,
    );
  }

  /// Converter: Create LocalGroupMessagesCompanion for Drift insert/update
  LocalGroupMessagesCompanion toDriftCompanion() {
    // Serialize deletedBy to JSON
    final deletedByJson = jsonEncode(deletedBy);

    // Serialize reactions to JSON
    String? reactionsJsonStr;
    if (reactions != null && reactions!.isNotEmpty) {
      reactionsJsonStr = jsonEncode(reactions);
    }

    // Serialize media to JSON
    String? mediaJsonStr;
    if (media != null) {
      mediaJsonStr = jsonEncode({
        'url': media!.url,
        'iv': media!.iv,
        'localPath': media!.localPath,
        'documentName': media!.documentName,
      });
    }

    return LocalGroupMessagesCompanion.insert(
      message: message,
      type: type,
      senderId: senderId,
      groupId: groupId,
      messageId: messageId,
      reaction: reaction != null ? Value(reaction) : const Value.absent(),
      reactionsJson: reactionsJsonStr != null
          ? Value(reactionsJsonStr)
          : const Value.absent(),
      memberStatusesJson: memberStatusesJson.isNotEmpty
          ? Value(memberStatusesJson)
          : const Value.absent(),
      giftPoints: giftPoints != null ? Value(giftPoints) : const Value.absent(),
      status: status,
      deletedByJson: deletedByJson.isNotEmpty
          ? Value(deletedByJson)
          : const Value.absent(),
      timestamp: timestamp,
      deletionTimestamp: deletionTimestamp != null
          ? Value(deletionTimestamp)
          : const Value.absent(),
      isPinned: Value(isPinned),
      isStarred: Value(isStarred),
      isSynced: Value(isSynced),
      version: Value(version),
      updatedAt: Value(updatedAt),
      mediaJson:
          mediaJsonStr != null ? Value(mediaJsonStr) : const Value.absent(),
      repliedToMessageId: repliedToMessageId != null
          ? Value(repliedToMessageId)
          : const Value.absent(),
      repliedMessageText: repliedMessageText != null
          ? Value(repliedMessageText)
          : const Value.absent(),
      repliedToSenderId: repliedToSenderId != null
          ? Value(repliedToSenderId)
          : const Value.absent(),
      repliedToMessageType: repliedToMessageType != null
          ? Value(repliedToMessageType)
          : const Value.absent(),
      isReply: isReply != null ? Value(isReply) : const Value.absent(),
    );
  }
}

// Removed @embedded annotation - not needed for Drift
class LocalGroupImageModel {
  late String? downloadUrl;
  late String? iv;

  static LocalGroupImageModel fromRemote(GroupImageModel model) {
    return LocalGroupImageModel()
      ..downloadUrl = "" // Will be populated from Firebase Storage
      ..iv = ""; // Will be populated from Firebase Storage
  }

  GroupImageModel toRemote() {
    return GroupImageModel(
      image: Future.value(null), // Image will be handled separately
      privacy: null,
    );
  }
}

// Removed @embedded annotation - not needed for Drift
class LocalGroupCoverImageModel {
  late String? downloadUrl;
  late String? iv;

  static LocalGroupCoverImageModel fromRemote(GroupCoverImageModel model) {
    return LocalGroupCoverImageModel()
      ..downloadUrl = "" // Will be populated from Firebase Storage
      ..iv = ""; // Will be populated from Firebase Storage
  }

  GroupCoverImageModel toRemote() {
    return GroupCoverImageModel(
      image: Future.value(null), // Image will be handled separately
      privacy: null,
    );
  }
}

// Removed @embedded annotation - not needed for Drift
class LocalGroupPermissionsSettings {
  late String allowMessages;
  late String allowAudioCalls;
  late String allowVideoCalls;
  late String fileSharing;
  late String allowLinks;
  late String deleteSeenMessages;
  late String deleteUnSendMessages;
  late String messageDisappearing;
  late bool clearMessageOnScreenOff;
  late String sendGroupInvitation;

  static LocalGroupPermissionsSettings fromRemote(
      GroupPermissionsSettings model) {
    return LocalGroupPermissionsSettings()
      ..allowMessages = model.allowMessages
      ..allowAudioCalls = model.allowAudioCalls
      ..allowVideoCalls = model.allowVideoCalls
      ..fileSharing = model.fileSharing
      ..allowLinks = model.allowLinks
      ..deleteSeenMessages = model.deleteSeenMessages
      ..deleteUnSendMessages = model.deleteUnSendMessages
      ..messageDisappearing = model.messageDisappearing
      ..clearMessageOnScreenOff = model.clearMessageOnScreenOff
      ..sendGroupInvitation = model.sendGroupInvitation;
  }

  GroupPermissionsSettings toRemote() {
    return GroupPermissionsSettings(
      allowMessages: allowMessages,
      allowAudioCalls: allowAudioCalls,
      allowVideoCalls: allowVideoCalls,
      fileSharing: fileSharing,
      allowLinks: allowLinks,
      deleteSeenMessages: deleteSeenMessages,
      deleteUnSendMessages: deleteUnSendMessages,
      messageDisappearing: messageDisappearing,
      clearMessageOnScreenOff: clearMessageOnScreenOff,
      sendGroupInvitation: sendGroupInvitation,
    );
  }

  bool isContentEqual(LocalGroupPermissionsSettings other) {
    return allowMessages == other.allowMessages &&
        allowAudioCalls == other.allowAudioCalls &&
        allowVideoCalls == other.allowVideoCalls &&
        fileSharing == other.fileSharing &&
        allowLinks == other.allowLinks &&
        deleteSeenMessages == other.deleteSeenMessages &&
        deleteUnSendMessages == other.deleteUnSendMessages &&
        messageDisappearing == other.messageDisappearing &&
        clearMessageOnScreenOff == other.clearMessageOnScreenOff &&
        sendGroupInvitation == other.sendGroupInvitation;
  }
}

// Removed @embedded annotation - not needed for Drift
class LocalGroupSharedSettings {
  late bool screenShots;
  late bool messageCopy;
  late bool messageForwarding;
  late bool messageSharing;
  late bool messageExport;
  late bool messageDeliveryStatus;
  late bool saveMediaToGallery;
  bool clearMessageOffscreen =
      false; // Default value for backward compatibility

  static LocalGroupSharedSettings fromRemote(GroupSharedSettings model) {
    return LocalGroupSharedSettings()
      ..screenShots = model.screenShots
      ..messageCopy = model.messageCopy
      ..messageForwarding = model.messageForwarding
      ..messageSharing = model.messageSharing
      ..messageExport = model.messageExport
      ..messageDeliveryStatus = model.messageDeliveryStatus
      ..saveMediaToGallery = model.saveMediaToGallery
      ..clearMessageOffscreen = model.clearMessageOffscreen;
  }

  GroupSharedSettings toRemote() {
    return GroupSharedSettings(
      screenShots: screenShots,
      messageCopy: messageCopy,
      messageForwarding: messageForwarding,
      messageSharing: messageSharing,
      messageExport: messageExport,
      messageDeliveryStatus: messageDeliveryStatus,
      saveMediaToGallery: saveMediaToGallery,
      clearMessageOffscreen: clearMessageOffscreen,
    );
  }

  bool isContentEqual(LocalGroupSharedSettings other) {
    return screenShots == other.screenShots &&
        messageCopy == other.messageCopy &&
        messageForwarding == other.messageForwarding &&
        messageSharing == other.messageSharing &&
        messageExport == other.messageExport &&
        messageDeliveryStatus == other.messageDeliveryStatus &&
        saveMediaToGallery == other.saveMediaToGallery &&
        clearMessageOffscreen == other.clearMessageOffscreen;
  }
}

// Removed @embedded annotation - not needed for Drift
class LocalCustomGroupSettings {
  late String wallpaper;
  late int fontSize;
  late bool muteVoiceCalls;
  late bool muteVideoCalls;
  late bool muteMessages;

  static LocalCustomGroupSettings fromRemote(CustomGroupSettings model) {
    return LocalCustomGroupSettings()
      ..wallpaper = model.wallpaper
      ..fontSize = model.fontSize
      ..muteVoiceCalls = model.muteVoiceCalls
      ..muteVideoCalls = model.muteVideoCalls
      ..muteMessages = model.muteMessages;
  }

  CustomGroupSettings toRemote() {
    return CustomGroupSettings(
      wallpaper: wallpaper,
      fontSize: fontSize,
      muteVoiceCalls: muteVoiceCalls,
      muteVideoCalls: muteVideoCalls,
      muteMessages: muteMessages,
    );
  }

  bool isContentEqual(LocalCustomGroupSettings other) {
    return wallpaper == other.wallpaper &&
        fontSize == other.fontSize &&
        muteVoiceCalls == other.muteVoiceCalls &&
        muteVideoCalls == other.muteVideoCalls &&
        muteMessages == other.muteMessages;
  }
}
