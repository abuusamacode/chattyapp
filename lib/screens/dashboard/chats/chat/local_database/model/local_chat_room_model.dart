import 'dart:convert';
import 'package:drift/drift.dart';
import '../../../../../../app_data/model/chat_room_custom_variable.dart';
import '../../model/message_model.dart';
import '../../../../../../local_database/drift/app_drift_database.dart';

// Note: Isar part file removed - migrating to Drift
// part 'local_chat_room_model.g.dart';

// Drift-compatible LocalChatRoomModel (no Isar annotations)
class LocalChatRoomModel {
  int? isarId; // Changed from Id isarId = Isar.autoIncrement

  final String chatRoomId;
  // Removed: @Backlink(to: 'chatRoom') final messages = IsarLinks<LocalMessageModel>();
  // Use DAO queries instead: db.localMessagesDao.getMessagesByChatRoom(chatRoomId)
  final String? contactNickname;
  final LocalChatSettings chatSettings;
  final LocalSharedChatSettings sharedChatSettings;
  final LocalSharedNotificationSettings sharedNotification;

  // Conversation-level status fields
  final bool isPinned;
  final bool isMuted;

  LocalChatRoomModel({
    this.isarId,
    required this.chatRoomId,
    this.contactNickname,
    required this.chatSettings,
    required this.sharedChatSettings,
    required this.sharedNotification,
    this.isPinned = false,
    this.isMuted = false,
  });

  // Removed: addMessages method - use DAO queries instead
  // To get messages: db.localMessagesDao.getMessagesByChatRoom(chatRoomId)

  LocalChatRoomModel copyWith({
    int? isarId,
    String? contactNickname,
    String? chatRoomId,
    LocalChatSettings? chatSettings,
    LocalSharedChatSettings? sharedChatSettings,
    LocalSharedNotificationSettings? sharedNotification,
    bool? isPinned,
    bool? isMuted,
  }) {
    return LocalChatRoomModel(
      isarId: isarId ?? this.isarId,
      contactNickname: contactNickname ?? this.contactNickname,
      chatRoomId: chatRoomId ?? this.chatRoomId,
      chatSettings: chatSettings ?? this.chatSettings,
      sharedChatSettings: sharedChatSettings ?? this.sharedChatSettings,
      sharedNotification: sharedNotification ?? this.sharedNotification,
      isPinned: isPinned ?? this.isPinned,
      isMuted: isMuted ?? this.isMuted,
    );
  }

  /// Mapper: Create LocalChatRoomModel from Drift LocalChatRoom row
  factory LocalChatRoomModel.fromDriftRow(LocalChatRoom row) {
    // Deserialize chatSettings from JSON
    LocalChatSettings chatSettings;
    try {
      final settingsJson =
          jsonDecode(row.chatSettingsJson) as Map<String, dynamic>;
      chatSettings = LocalChatSettings()
        ..wallpaper = settingsJson['wallpaper'] as String? ?? 'default'
        ..fontSize = ((settingsJson['fontSize'] as num?) ?? 16.0).toDouble()
        ..messageDisappearing =
            settingsJson['messageDisappearing'] as String? ?? 'never'
        ..muteMessages = settingsJson['muteMessages'] as bool? ?? false
        ..muteVoiceCalls = settingsJson['muteVoiceCalls'] as bool? ?? false
        ..muteVideoCalls = settingsJson['muteVideoCalls'] as bool? ?? false
        ..lockChat = settingsJson['lockChat'] as bool? ?? false
        ..messageDeletionDuration =
            settingsJson['messageDeletionDuration'] as int?
        ..defaultMessageDeletionDuration =
            settingsJson['defaultMessageDeletionDuration'] as int?;
    } catch (e) {
      // Fallback to default settings if JSON parsing fails
      chatSettings = LocalChatSettings()
        ..wallpaper = 'default'
        ..fontSize = 16.0
        ..messageDisappearing = 'never'
        ..muteMessages = false
        ..muteVoiceCalls = false
        ..muteVideoCalls = false
        ..lockChat = false;
    }

    // Deserialize sharedChatSettings from JSON
    LocalSharedChatSettings sharedChatSettings;
    try {
      final settingsJson =
          jsonDecode(row.sharedChatSettingsJson) as Map<String, dynamic>;
      sharedChatSettings = LocalSharedChatSettings()
        ..wipeMessagesAfter =
            settingsJson['wipeMessagesAfter'] as String? ?? 'never'
        ..screenshots = settingsJson['screenshots'] as bool? ?? false
        ..messageCopy = settingsJson['messageCopy'] as bool? ?? false
        ..messageForward = settingsJson['messageForward'] as bool? ?? false
        ..messageSharing = settingsJson['messageSharing'] as bool? ?? false
        ..messageExport = settingsJson['messageExport'] as bool? ?? false
        ..messageDeliveryStatus =
            settingsJson['messageDeliveryStatus'] as bool? ?? false
        ..savedMediaToGallery =
            settingsJson['savedMediaToGallery'] as bool? ?? false
        ..coverMessages = settingsJson['coverMessages'] as bool? ?? false
        ..clearMessageOffscreen =
            settingsJson['clearMessageOffscreen'] as bool? ?? false
        ..allowDeleteForEveryone =
            settingsJson['allowDeleteForEveryone'] as bool? ?? false;
    } catch (e) {
      // Fallback to default settings if JSON parsing fails
      sharedChatSettings = LocalSharedChatSettings()
        ..wipeMessagesAfter = 'never'
        ..screenshots = false
        ..messageCopy = false
        ..messageForward = false
        ..messageSharing = false
        ..messageExport = false
        ..messageDeliveryStatus = false
        ..savedMediaToGallery = false
        ..coverMessages = false
        ..clearMessageOffscreen = false
        ..allowDeleteForEveryone = false;
    }

    // Deserialize sharedNotification from JSON
    LocalSharedNotificationSettings sharedNotification;
    try {
      final settingsJson =
          jsonDecode(row.sharedNotificationJson) as Map<String, dynamic>;
      sharedNotification = LocalSharedNotificationSettings()
        ..newConversation =
            settingsJson['newConversation'] as String? ?? 'default'
        ..wipeMessagesAfter =
            settingsJson['wipeMessagesAfter'] as String? ?? 'never'
        ..screenshots = settingsJson['screenshots'] as String? ?? 'default'
        ..messageCopy = settingsJson['messageCopy'] as String? ?? 'default'
        ..messageForward =
            settingsJson['messageForward'] as String? ?? 'default'
        ..messageSharing =
            settingsJson['messageSharing'] as String? ?? 'default'
        ..messageExport = settingsJson['messageExport'] as String? ?? 'default'
        ..messageDeliveryStatus =
            settingsJson['messageDeliveryStatus'] as String? ?? 'default'
        ..savedMediaToGallery =
            settingsJson['savedMediaToGallery'] as String? ?? 'default'
        ..coverMessages = settingsJson['coverMessages'] as String? ?? 'default'
        ..clearMessageOffscreen =
            settingsJson['clearMessageOffscreen'] as String? ?? 'default';
    } catch (e) {
      // Fallback to default settings if JSON parsing fails
      sharedNotification = LocalSharedNotificationSettings.fromModel(
        SharedNotificationModel(
          newConversation: 'default',
          wipeMessagesAfter: 'never',
          screenshots: 'default',
          messageCopy: 'default',
          messageForward: 'default',
          messageSharing: 'default',
          messageExport: 'default',
          messageDeliveryStatus: 'default',
          savedMediaToGallery: 'default',
          coverMessages: 'default',
          clearMessageOffscreen: 'default',
        ),
      );
    }

    return LocalChatRoomModel(
      isarId: row.isarId,
      chatRoomId: row.chatRoomId,
      contactNickname: row.contactNickname,
      chatSettings: chatSettings,
      sharedChatSettings: sharedChatSettings,
      sharedNotification: sharedNotification,
      isPinned: row.isPinned,
      isMuted: row.isMuted,
    );
  }

  /// Converter: Create LocalChatRoomsCompanion for Drift insert/update
  LocalChatRoomsCompanion toDriftCompanion() {
    // Serialize chatSettings to JSON
    final chatSettingsJson = jsonEncode(chatSettings.toModel().toJson());

    // Serialize sharedChatSettings to JSON
    final sharedChatSettingsJson =
        jsonEncode(sharedChatSettings.toModel().toJson());

    // Serialize sharedNotification to JSON
    final sharedNotificationJson =
        jsonEncode(sharedNotification.toModel().toJson());

    return LocalChatRoomsCompanion.insert(
      chatRoomId: chatRoomId,
      contactNickname: contactNickname != null
          ? Value(contactNickname)
          : const Value.absent(),
      chatSettingsJson: chatSettingsJson,
      sharedChatSettingsJson: sharedChatSettingsJson,
      sharedNotificationJson: sharedNotificationJson,
      isPinned: Value(isPinned),
      isMuted: Value(isMuted),
    );
  }
}

// Drift-compatible LocalMessageModel (no Isar annotations)
class LocalMessageModel {
  int? isarId; // Changed from Id isarId = Isar.autoIncrement

  final String message;
  final String type;
  final String senderId;
  final String receiverId;
  final String chatRoomId;
  final String messageId;

  final String? reaction;
  final int? giftPoints;
  final String status;
  final List<String> deletedBy;
  final DateTime timestamp;
  final bool isPinned;
  final bool isStarred;
  final int?
      deletionTimestamp; // Milliseconds since epoch when message should be deleted

  // Offline-first sync metadata
  final bool isSynced; // whether this local message is synced to remote
  final int
      version; // increment on each local/remote change for conflict resolution
  final DateTime updatedAt; // last local update timestamp

  // Reply-related fields
  final String? repliedMessageText;
  final String? repliedToMessageId;
  final String? repliedToSenderId;
  final String? repliedToMessageType;
  final bool? isReply;

  // Removed: final chatRoom = IsarLink<LocalChatRoomModel>();
  // Use DAO queries instead: db.localMessagesDao.getMessagesByChatRoom(chatRoomId)

  final LocalMediaModel? media;

  final LocalSharedChatSettings?
      sharedChatSettings; // Per-message shared settings snapshot
  final int? sharedSettingsVersion; // Version of the shared settings snapshot

  LocalMessageModel({
    this.isarId,
    required this.message,
    required this.type,
    required this.senderId,
    required this.receiverId,
    required this.messageId,
    required this.chatRoomId,
    required this.status,
    required this.deletedBy,
    required this.timestamp,
    this.reaction,
    this.media,
    this.giftPoints,
    this.isPinned = false,
    this.isStarred = false,
    this.isSynced = false,
    this.version = 0,
    required this.updatedAt,
    this.deletionTimestamp,
    this.repliedMessageText,
    this.repliedToMessageId,
    this.repliedToSenderId,
    this.repliedToMessageType,
    this.isReply,
    this.sharedChatSettings,
    this.sharedSettingsVersion,
  });

  /// Mapper: Create LocalMessageModel from Drift LocalMessage row
  factory LocalMessageModel.fromDriftRow(LocalMessage row) {
    // Deserialize deletedBy from JSON
    List<String> deletedByList = [];
    try {
      if (row.deletedByJson.isNotEmpty) {
        final decoded = jsonDecode(row.deletedByJson) as List<dynamic>;
        deletedByList = decoded.map((e) => e.toString()).toList();
      }
    } catch (e) {
      // Fallback to empty list if JSON parsing fails
      deletedByList = [];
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
      // Fallback to null if JSON parsing fails
      mediaModel = null;
    }

    // Deserialize sharedChatSettings from JSON
    LocalSharedChatSettings? sharedSettings;
    try {
      if (row.sharedChatSettingsJson != null &&
          row.sharedChatSettingsJson!.isNotEmpty) {
        final settingsJson =
            jsonDecode(row.sharedChatSettingsJson!) as Map<String, dynamic>;
        sharedSettings = LocalSharedChatSettings()
          ..wipeMessagesAfter =
              settingsJson['wipeMessagesAfter'] as String? ?? 'never'
          ..screenshots = settingsJson['screenshots'] as bool? ?? false
          ..messageCopy = settingsJson['messageCopy'] as bool? ?? false
          ..messageForward = settingsJson['messageForward'] as bool? ?? false
          ..messageSharing = settingsJson['messageSharing'] as bool? ?? false
          ..messageExport = settingsJson['messageExport'] as bool? ?? false
          ..messageDeliveryStatus =
              settingsJson['messageDeliveryStatus'] as bool? ?? false
          ..savedMediaToGallery =
              settingsJson['savedMediaToGallery'] as bool? ?? false
          ..coverMessages = settingsJson['coverMessages'] as bool? ?? false
          ..clearMessageOffscreen =
              settingsJson['clearMessageOffscreen'] as bool? ?? false
          ..allowDeleteForEveryone =
              settingsJson['allowDeleteForEveryone'] as bool? ?? false;
      }
    } catch (e) {
      // Fallback to null if JSON parsing fails
      sharedSettings = null;
    }

    return LocalMessageModel(
      isarId: row.isarId,
      message: row.message,
      type: row.type,
      senderId: row.senderId,
      receiverId: row.receiverId,
      messageId: row.messageId,
      chatRoomId: row.chatRoomId,
      status: row.status,
      deletedBy: deletedByList,
      timestamp: row.timestamp,
      reaction: row.reaction,
      media: mediaModel,
      giftPoints: row.giftPoints,
      isPinned: row.isPinned,
      isStarred: row.isStarred,
      isSynced: row.isSynced,
      version: row.version,
      updatedAt: row.updatedAt,
      deletionTimestamp: row.deletionTimestamp,
      repliedMessageText: row.repliedMessageText,
      repliedToMessageId: row.repliedToMessageId,
      repliedToSenderId: row.repliedToSenderId,
      repliedToMessageType: row.repliedToMessageType,
      isReply: row.isReply,
      sharedChatSettings: sharedSettings,
      sharedSettingsVersion: row.sharedSettingsVersion,
    );
  }

  /// Converter: Create LocalMessagesCompanion for Drift insert/update
  LocalMessagesCompanion toDriftCompanion() {
    // Serialize deletedBy to JSON
    final deletedByJson = jsonEncode(deletedBy);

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

    // Serialize sharedChatSettings to JSON
    String? sharedSettingsJsonStr;
    if (sharedChatSettings != null) {
      sharedSettingsJsonStr = jsonEncode({
        'wipeMessagesAfter': sharedChatSettings!.wipeMessagesAfter,
        'screenshots': sharedChatSettings!.screenshots,
        'messageCopy': sharedChatSettings!.messageCopy,
        'messageForward': sharedChatSettings!.messageForward,
        'messageSharing': sharedChatSettings!.messageSharing,
        'messageExport': sharedChatSettings!.messageExport,
        'messageDeliveryStatus': sharedChatSettings!.messageDeliveryStatus,
        'savedMediaToGallery': sharedChatSettings!.savedMediaToGallery,
        'coverMessages': sharedChatSettings!.coverMessages,
        'clearMessageOffscreen': sharedChatSettings!.clearMessageOffscreen,
        'allowDeleteForEveryone': sharedChatSettings!.allowDeleteForEveryone,
      });
    }

    return LocalMessagesCompanion.insert(
      messageId: messageId,
      chatRoomId: chatRoomId,
      message: message,
      type: type,
      senderId: senderId,
      receiverId: receiverId,
      status: status,
      deletedByJson: Value(deletedByJson),
      timestamp: timestamp,
      updatedAt: updatedAt,
      isPinned: Value(isPinned),
      isStarred: Value(isStarred),
      deletionTimestamp: deletionTimestamp != null
          ? Value(deletionTimestamp)
          : const Value.absent(),
      isSynced: Value(isSynced),
      version: Value(version),
      repliedMessageText: repliedMessageText != null
          ? Value(repliedMessageText)
          : const Value.absent(),
      repliedToMessageId: repliedToMessageId != null
          ? Value(repliedToMessageId)
          : const Value.absent(),
      repliedToSenderId: repliedToSenderId != null
          ? Value(repliedToSenderId)
          : const Value.absent(),
      repliedToMessageType: repliedToMessageType != null
          ? Value(repliedToMessageType)
          : const Value.absent(),
      isReply: isReply != null ? Value(isReply) : const Value.absent(),
      mediaJson:
          mediaJsonStr != null ? Value(mediaJsonStr) : const Value.absent(),
      giftPoints: giftPoints != null ? Value(giftPoints) : const Value.absent(),
      sharedChatSettingsJson: sharedSettingsJsonStr != null
          ? Value(sharedSettingsJsonStr)
          : const Value.absent(),
      sharedSettingsVersion: sharedSettingsVersion != null
          ? Value(sharedSettingsVersion)
          : const Value.absent(),
      reaction: reaction != null ? Value(reaction) : const Value.absent(),
    );
  }

  static LocalMessageModel fromRemote(
      {required MessageModel model, required String chatRoomId}) {
    // Create media model
    LocalMediaModel? mediaModel;
    if (model.media != null) {
      mediaModel = LocalMediaModel()
        ..url = model.media?.url
        ..iv = model.media?.iv
        ..localPath = model.media!.localPath
        ..documentName = model.media?.documentName;
    }

    // Create shared settings
    LocalSharedChatSettings? sharedSettings;
    if (model.sharedSettings != null) {
      sharedSettings = LocalSharedChatSettings.fromModel(model.sharedSettings!);
    }

    return LocalMessageModel(
      chatRoomId: chatRoomId,
      message: model.message,
      type: model.type.toShortString(),
      senderId: model.senderId,
      receiverId: model.receiverId ?? "",
      messageId: model.messageId,
      status: model.status,
      deletedBy: model.deletedBy,
      timestamp: model.timestamp,
      reaction: model.reaction,
      giftPoints: model.giftPoints,
      isPinned: model.isPinned ?? false,
      isStarred: model.isStarred ?? false,
      updatedAt: model.timestamp,
      media: mediaModel,
      sharedChatSettings: sharedSettings,
      sharedSettingsVersion: model.sharedSettingsVersion,
      deletionTimestamp: model.deletionTimestamp,
      repliedMessageText: model.repliedMessageText,
      repliedToMessageId: model.repliedToMessageId,
      repliedToSenderId: model.repliedToSenderId,
      repliedToMessageType: model.repliedToMessageType?.toShortString(),
      isReply: model.isReply,
    );
  }

  bool isContentEqual(LocalMessageModel other) {
    return message == other.message &&
        status == other.status &&
        reaction == other.reaction &&
        timestamp == other.timestamp &&
        isPinned == other.isPinned &&
        isStarred == other.isStarred;
  }

  LocalMessageModel copyWith({
    int? isarId,
    String? message,
    String? type,
    String? senderId,
    String? receiverId,
    String? messageId,
    String? chatRoomId,
    String? reaction,
    String? status,
    int? giftPoints,
    List<String>? deletedBy,
    DateTime? timestamp,
    LocalMediaModel? media,
    String? repliedMessageText,
    String? repliedToMessageId,
    String? repliedToSenderId,
    String? repliedToMessageType,
    bool? isReply,
    bool? isPinned,
    bool? isStarred,
    LocalSharedChatSettings? sharedChatSettings,
    int? sharedSettingsVersion,
    bool? isSynced,
    int? version,
    DateTime? updatedAt,
    int? deletionTimestamp,
  }) {
    return LocalMessageModel(
      isarId: isarId ?? this.isarId,
      chatRoomId: chatRoomId ?? this.chatRoomId,
      message: message ?? this.message,
      type: type ?? this.type,
      giftPoints: giftPoints ?? this.giftPoints,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      messageId: messageId ?? this.messageId,
      reaction: reaction ?? this.reaction,
      status: status ?? this.status,
      deletedBy: deletedBy ?? this.deletedBy,
      timestamp: timestamp ?? this.timestamp,
      media: media ?? this.media,
      isPinned: isPinned ?? this.isPinned,
      isStarred: isStarred ?? this.isStarred,
      isSynced: isSynced ?? this.isSynced,
      version: version ?? this.version,
      updatedAt: updatedAt ?? this.updatedAt,
      deletionTimestamp: deletionTimestamp ?? this.deletionTimestamp,
      repliedMessageText: repliedMessageText ?? this.repliedMessageText,
      repliedToMessageId: repliedToMessageId ?? this.repliedToMessageId,
      repliedToSenderId: repliedToSenderId ?? this.repliedToSenderId,
      repliedToMessageType: repliedToMessageType ?? this.repliedToMessageType,
      isReply: isReply ?? this.isReply,
      sharedChatSettings: sharedChatSettings ?? this.sharedChatSettings,
      sharedSettingsVersion:
          sharedSettingsVersion ?? this.sharedSettingsVersion,
    );
  }

  MessageModel toRemote() {
    return MessageModel(
      chatRoomId: chatRoomId,
      message: message,
      type: MessageTypeExtension.fromString(type),
      senderId: senderId,
      receiverId: receiverId,
      messageId: messageId,
      status: status,
      deletedBy: deletedBy,
      timestamp: timestamp,
      reaction: reaction,
      giftPoints: giftPoints,
      media: media?.toRemote(),
      isPinned: isPinned, // Add isPinned to toRemote
      isStarred: isStarred, // Add isStarred to toRemote
      sharedSettings: sharedChatSettings?.toModel(), // Per-message snapshot
      sharedSettingsVersion: sharedSettingsVersion, // Snapshot version
      deletionTimestamp: deletionTimestamp,
      // Reply-related fields
      repliedMessageText: repliedMessageText,
      repliedToMessageId: repliedToMessageId,
      repliedToSenderId: repliedToSenderId,
      repliedToMessageType: repliedToMessageType != null
          ? MessageTypeExtension.fromString(repliedToMessageType!)
          : null,
      isReply: isReply,
    );
  }
}

// Removed @embedded annotation - not needed for Drift
class LocalMediaModel {
  String? url;
  String? iv;
  String? localPath;
  String? documentName;

  LocalMediaModel copyWith({
    String? url,
    String? iv,
    String? localPath,
    String? documentName,
  }) {
    return LocalMediaModel()
      ..url = url ?? this.url
      ..iv = iv ?? this.iv
      ..localPath = localPath ?? this.localPath
      ..documentName = documentName ?? this.documentName;
  }

  static LocalMediaModel fromRemote(MediaModel model) {
    return LocalMediaModel()
      ..url = model.url
      ..iv = model.iv
      ..localPath = model.localPath
      ..documentName = model.documentName;
  }

  MediaModel toRemote() {
    return MediaModel(
      url: url,
      iv: iv,
      localPath: localPath,
      documentName: documentName,
    );
  }
}

// Removed @embedded annotation - not needed for Drift
class LocalChatSettings {
  late String wallpaper;
  late double fontSize;
  // COMMENTED OUT: Old delete seen/unseen messages logic - replaced with messageDeletionDuration
  // late String deleteSeenMessages;
  // late String deleteUnseenMessages;
  late String messageDisappearing;
  late bool muteMessages;
  late bool muteVoiceCalls;
  late bool muteVideoCalls;
  late bool lockChat;
  int?
      messageDeletionDuration; // in milliseconds, null or 0 = use defaultMessageDeletionDuration
  int? defaultMessageDeletionDuration; // in milliseconds, the default value

  static LocalChatSettings fromModel(ChatSettingsModel model) {
    return LocalChatSettings()
      ..wallpaper = model.wallpaper
      ..fontSize = model.fontSize
      // COMMENTED OUT: Old delete seen/unseen messages fields
      // ..deleteSeenMessages = model.deleteSeenMessages
      // ..deleteUnseenMessages = model.deleteUnseenMessages
      ..messageDisappearing = model.messageDisappearing
      ..muteMessages = model.muteMessages
      ..muteVoiceCalls = model.muteVoiceCalls
      ..muteVideoCalls = model.muteVideoCalls
      ..lockChat = model.lockChat
      ..messageDeletionDuration = model.messageDeletionDuration
      ..defaultMessageDeletionDuration = model.defaultMessageDeletionDuration;
  }

  ChatSettingsModel toModel() {
    return ChatSettingsModel(
      wallpaper: wallpaper,
      fontSize: fontSize,
      // COMMENTED OUT: Old delete seen/unseen messages fields
      // deleteSeenMessages: deleteSeenMessages,
      // deleteUnseenMessages: deleteUnseenMessages,
      messageDisappearing: messageDisappearing,
      muteMessages: muteMessages,
      muteVoiceCalls: muteVoiceCalls,
      muteVideoCalls: muteVideoCalls,
      lockChat: lockChat,
      messageDeletionDuration: messageDeletionDuration,
      defaultMessageDeletionDuration: defaultMessageDeletionDuration,
    );
  }

  bool isContentEqual(LocalChatSettings other) {
    return wallpaper == other.wallpaper &&
        fontSize == other.fontSize &&
        // COMMENTED OUT: Old delete seen/unseen messages comparison
        // deleteSeenMessages == other.deleteSeenMessages &&
        // deleteUnseenMessages == other.deleteUnseenMessages &&
        messageDisappearing == other.messageDisappearing &&
        muteMessages == other.muteMessages &&
        muteVoiceCalls == other.muteVoiceCalls &&
        muteVideoCalls == other.muteVideoCalls &&
        lockChat == other.lockChat &&
        messageDeletionDuration == other.messageDeletionDuration &&
        defaultMessageDeletionDuration == other.defaultMessageDeletionDuration;
  }
}

// Removed @embedded annotation - not needed for Drift
class LocalSharedChatSettings {
  late String wipeMessagesAfter;
  late bool screenshots;
  late bool messageCopy;
  late bool messageForward;
  late bool messageSharing;
  late bool messageExport;
  late bool messageDeliveryStatus;
  late bool savedMediaToGallery;
  late bool coverMessages;
  late bool clearMessageOffscreen;
  // Provide a sensible default to avoid LateInitializationError when Isar
  // constructs the object but the field is missing/unset.
  bool allowDeleteForEveryone = false;

  static LocalSharedChatSettings fromModel(SharedChatSettingsModel model) {
    return LocalSharedChatSettings()
      ..wipeMessagesAfter = model.wipeMessagesAfter
      ..screenshots = model.screenshots
      ..messageCopy = model.messageCopy
      ..messageForward = model.messageForward
      ..messageSharing = model.messageSharing
      ..messageExport = model.messageExport
      ..messageDeliveryStatus = model.messageDeliveryStatus
      ..savedMediaToGallery = model.savedMediaToGallery
      ..coverMessages = model.coverMessages
      ..clearMessageOffscreen = model.clearMessageOffscreen
      ..allowDeleteForEveryone = model.allowDeleteForEveryone;
  }

  SharedChatSettingsModel toModel() {
    return SharedChatSettingsModel(
      wipeMessagesAfter: wipeMessagesAfter,
      screenshots: screenshots,
      messageCopy: messageCopy,
      messageForward: messageForward,
      messageSharing: messageSharing,
      messageExport: messageExport,
      messageDeliveryStatus: messageDeliveryStatus,
      savedMediaToGallery: savedMediaToGallery,
      coverMessages: coverMessages,
      clearMessageOffscreen: clearMessageOffscreen,
      allowDeleteForEveryone: allowDeleteForEveryone,
    );
  }

  bool isContentEqual(LocalSharedChatSettings other) {
    return wipeMessagesAfter == other.wipeMessagesAfter &&
        screenshots == other.screenshots &&
        messageCopy == other.messageCopy &&
        messageForward == other.messageForward &&
        messageSharing == other.messageSharing &&
        messageExport == other.messageExport &&
        messageDeliveryStatus == other.messageDeliveryStatus &&
        savedMediaToGallery == other.savedMediaToGallery &&
        coverMessages == other.coverMessages &&
        clearMessageOffscreen == other.clearMessageOffscreen &&
        allowDeleteForEveryone == other.allowDeleteForEveryone;
  }
}

// Removed @embedded annotation - not needed for Drift
class LocalSharedNotificationSettings {
  late String newConversation;
  late String wipeMessagesAfter;
  late String screenshots;
  late String messageCopy;
  late String messageForward;
  late String messageSharing;
  late String messageExport;
  late String messageDeliveryStatus;
  late String savedMediaToGallery;
  late String coverMessages;
  late String clearMessageOffscreen;

  static LocalSharedNotificationSettings fromModel(
      SharedNotificationModel model) {
    return LocalSharedNotificationSettings()
      ..newConversation = model.newConversation
      ..wipeMessagesAfter = model.wipeMessagesAfter
      ..screenshots = model.screenshots
      ..messageCopy = model.messageCopy
      ..messageForward = model.messageForward
      ..messageSharing = model.messageSharing
      ..messageExport = model.messageExport
      ..messageDeliveryStatus = model.messageDeliveryStatus
      ..savedMediaToGallery = model.savedMediaToGallery
      ..coverMessages = model.coverMessages
      ..clearMessageOffscreen = model.clearMessageOffscreen;
  }

  SharedNotificationModel toModel() {
    return SharedNotificationModel(
      newConversation: newConversation,
      wipeMessagesAfter: wipeMessagesAfter,
      screenshots: screenshots,
      messageCopy: messageCopy,
      messageForward: messageForward,
      messageSharing: messageSharing,
      messageExport: messageExport,
      messageDeliveryStatus: messageDeliveryStatus,
      savedMediaToGallery: savedMediaToGallery,
      coverMessages: coverMessages,
      clearMessageOffscreen: clearMessageOffscreen,
    );
  }

  bool isContentEqual(LocalSharedNotificationSettings other) {
    return newConversation == other.newConversation &&
        wipeMessagesAfter == other.wipeMessagesAfter &&
        screenshots == other.screenshots &&
        messageCopy == other.messageCopy &&
        messageForward == other.messageForward &&
        messageSharing == other.messageSharing &&
        messageExport == other.messageExport &&
        messageDeliveryStatus == other.messageDeliveryStatus &&
        savedMediaToGallery == other.savedMediaToGallery &&
        coverMessages == other.coverMessages &&
        clearMessageOffscreen == other.clearMessageOffscreen;
  }
}
