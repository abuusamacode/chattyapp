import 'package:chattik/core/logging/app_logger.dart';

class ChatSettingsModel {
  final String wallpaper;
  final double fontSize;
  // COMMENTED OUT: Old delete seen/unseen messages logic - replaced with messageDeletionDuration
  // final String deleteSeenMessages;
  // final String deleteUnseenMessages;
  final String messageDisappearing;
  final bool muteMessages;
  final bool muteVoiceCalls;
  final bool muteVideoCalls;
  final bool lockChat;
  final int?
      messageDeletionDuration; // in milliseconds, null or 0 = use defaultMessageDeletionDuration
  final int?
      defaultMessageDeletionDuration; // in milliseconds, the default value from admin/shared settings

  ChatSettingsModel({
    required this.wallpaper,
    required this.fontSize,
    // COMMENTED OUT: Old delete seen/unseen messages parameters
    // required this.deleteSeenMessages,
    // required this.deleteUnseenMessages,
    required this.messageDisappearing,
    required this.muteMessages,
    required this.muteVoiceCalls,
    required this.muteVideoCalls,
    required this.lockChat,
    this.messageDeletionDuration,
    this.defaultMessageDeletionDuration,
  });

  ChatSettingsModel copyWith({
    String? wallpaper,
    double? fontSize,
    // COMMENTED OUT: Old delete seen/unseen messages parameters
    // String? deleteSeenMessages,
    // String? deleteUnseenMessages,
    String? messageDisappearing,
    bool? muteMessages,
    bool? muteVoiceCalls,
    bool? muteVideoCalls,
    bool? lockChat,
    int? messageDeletionDuration,
    int? defaultMessageDeletionDuration,
    bool resetMessageDeletionDuration = false,
  }) {
    return ChatSettingsModel(
      wallpaper: wallpaper ?? this.wallpaper,
      fontSize: fontSize ?? this.fontSize,
      // COMMENTED OUT: Old delete seen/unseen messages logic
      // deleteSeenMessages: deleteSeenMessages ?? this.deleteSeenMessages,
      // deleteUnseenMessages: deleteUnseenMessages ?? this.deleteUnseenMessages,
      messageDisappearing: messageDisappearing ?? this.messageDisappearing,
      muteMessages: muteMessages ?? this.muteMessages,
      muteVoiceCalls: muteVoiceCalls ?? this.muteVoiceCalls,
      muteVideoCalls: muteVideoCalls ?? this.muteVideoCalls,
      lockChat: lockChat ?? this.lockChat,
      messageDeletionDuration: resetMessageDeletionDuration
          ? messageDeletionDuration
          : (messageDeletionDuration ?? this.messageDeletionDuration),
      defaultMessageDeletionDuration:
          defaultMessageDeletionDuration ?? this.defaultMessageDeletionDuration,
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'wallpaper': wallpaper,
      'fontSize': fontSize,
      // COMMENTED OUT: Old delete seen/unseen messages fields
      // 'deleteSeenMessages': deleteSeenMessages,
      // 'deleteUnseenMessages': deleteUnseenMessages,
      'messageDisappearing': messageDisappearing,
      'muteMessages': muteMessages,
      'muteVoiceCalls': muteVoiceCalls,
      'muteVideoCalls': muteVideoCalls,
      'lockChat': lockChat,
    };
    // Only include messageDeletionDuration if it's not null (timer is enabled)
    // When null or 0, auto-delete is disabled
    if (messageDeletionDuration != null && messageDeletionDuration! > 0) {
      json['messageDeletionDuration'] = messageDeletionDuration;
    }
    return json;
  }

  static ChatSettingsModel fromJson(Map<String, dynamic> json) {
    return ChatSettingsModel(
      wallpaper: json['wallpaper'] as String? ?? 'default',
      fontSize: ((json['fontSize'] as num?) ?? 16.0).toDouble(),
      // COMMENTED OUT: Old delete seen/unseen messages - kept for backward compatibility in DB
      // deleteSeenMessages: json['deleteSeenMessages'] as String? ?? 'never',
      // deleteUnseenMessages: json['deleteUnseenMessages'] as String? ?? 'never',
      messageDisappearing: json['messageDisappearing'] as String? ?? 'never',
      muteMessages: json['muteMessages'] as bool? ?? false,
      muteVoiceCalls: json['muteVoiceCalls'] as bool? ?? false,
      muteVideoCalls: json['muteVideoCalls'] as bool? ?? false,
      lockChat: json['lockChat'] as bool? ?? false,
      messageDeletionDuration: json['messageDeletionDuration'] as int?,
      defaultMessageDeletionDuration:
          json['defaultMessageDeletionDuration'] as int?,
    );
  }

  /// Get the effective message deletion duration
  /// Returns the user's set duration, or the default if user duration is null/0
  /// Auto-delete is ALWAYS enabled - either with user's custom value or the default
  /// This method should NEVER return null
  int getEffectiveMessageDeletionDuration() {
    // Use user's custom value if set
    if (messageDeletionDuration != null && messageDeletionDuration! > 0) {
      return messageDeletionDuration!;
    }

    // If user hasn't set a custom value, use default (must exist)
    if (defaultMessageDeletionDuration != null &&
        defaultMessageDeletionDuration! > 0) {
      AppLogger.instance.d(
          'Using default message deletion duration: $defaultMessageDeletionDuration ms');
      return defaultMessageDeletionDuration!;
    }

    // Fallback: This should rarely happen if defaults are always set
    // But if somehow there's no default, use a safe fallback (24 hours)
    AppLogger.instance.w(
        'No message deletion duration available (user or default). messageDeletionDuration=$messageDeletionDuration, defaultMessageDeletionDuration=$defaultMessageDeletionDuration. Using 24-hour fallback.');
    return 24 * 60 * 60 * 1000; // 24 hours in milliseconds
  }

  /// Check if the current value is using the default
  bool isUsingDefaultMessageDeletionDuration() {
    return (messageDeletionDuration == null || messageDeletionDuration == 0) &&
        defaultMessageDeletionDuration != null &&
        defaultMessageDeletionDuration! > 0;
  }
}

class SharedChatSettingsModel {
  final String wipeMessagesAfter;
  final bool screenshots;
  final bool messageCopy;
  final bool messageForward;
  final bool messageSharing;
  final bool messageExport;
  final bool messageDeliveryStatus;
  final bool savedMediaToGallery;
  final bool coverMessages;
  final bool clearMessageOffscreen;
  // New flag: allow users to delete their own messages for everyone when enabled
  final bool allowDeleteForEveryone;

  SharedChatSettingsModel({
    required this.wipeMessagesAfter,
    required this.screenshots,
    required this.messageCopy,
    required this.messageForward,
    required this.messageSharing,
    required this.messageExport,
    required this.messageDeliveryStatus,
    required this.savedMediaToGallery,
    required this.coverMessages,
    required this.clearMessageOffscreen,
    this.allowDeleteForEveryone = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'screenshots': screenshots,
      'messageCopy': messageCopy,
      'messageForward': messageForward,
      'messageSharing': messageSharing,
      'messageExport': messageExport,
      'messageDeliveryStatus': messageDeliveryStatus,
      'savedMediaToGallery': savedMediaToGallery,
      'coverMessages': coverMessages,
      'clearMessageOffscreen': clearMessageOffscreen,
      'allowDeleteForEveryone': allowDeleteForEveryone,
      'wipeMessagesAfter': wipeMessagesAfter,
    };
  }

  SharedChatSettingsModel copyWith({
    String? wipeMessagesAfter,
    bool? screenshots,
    bool? messageCopy,
    bool? messageForward,
    bool? messageSharing,
    bool? messageExport,
    bool? messageDeliveryStatus,
    bool? savedMediaToGallery,
    bool? coverMessages,
    bool? clearMessageOffscreen,
    bool? allowDeleteForEveryone,
  }) {
    return SharedChatSettingsModel(
      wipeMessagesAfter: wipeMessagesAfter ?? this.wipeMessagesAfter,
      screenshots: screenshots ?? this.screenshots,
      messageCopy: messageCopy ?? this.messageCopy,
      messageForward: messageForward ?? this.messageForward,
      messageSharing: messageSharing ?? this.messageSharing,
      messageExport: messageExport ?? this.messageExport,
      messageDeliveryStatus:
          messageDeliveryStatus ?? this.messageDeliveryStatus,
      savedMediaToGallery: savedMediaToGallery ?? this.savedMediaToGallery,
      coverMessages: coverMessages ?? this.coverMessages,
      clearMessageOffscreen:
          clearMessageOffscreen ?? this.clearMessageOffscreen,
      allowDeleteForEveryone:
          allowDeleteForEveryone ?? this.allowDeleteForEveryone,
    );
  }

  static SharedChatSettingsModel fromJson(Map<String, dynamic> json) {
    return SharedChatSettingsModel(
      wipeMessagesAfter: json['wipeMessagesAfter'] as String? ?? 'never',
      screenshots: json['screenshots'] as bool? ?? false,
      messageCopy: json['messageCopy'] as bool? ?? false,
      messageForward: json['messageForward'] as bool? ?? false,
      messageSharing: json['messageSharing'] as bool? ?? false,
      messageExport: json['messageExport'] as bool? ?? false,
      messageDeliveryStatus: json['messageDeliveryStatus'] as bool? ?? false,
      savedMediaToGallery: json['savedMediaToGallery'] as bool? ?? false,
      coverMessages: json['coverMessages'] as bool? ?? false,
      clearMessageOffscreen: json['clearMessageOffscreen'] as bool? ?? false,
      allowDeleteForEveryone: json['allowDeleteForEveryone'] as bool? ?? false,
    );
  }
}

class SharedNotificationModel {
  final String newConversation;
  final String wipeMessagesAfter;
  final String screenshots;
  final String messageCopy;
  final String messageForward;
  final String messageSharing;
  final String messageExport;
  final String messageDeliveryStatus;
  final String savedMediaToGallery;
  final String coverMessages;
  final String clearMessageOffscreen;

  SharedNotificationModel({
    required this.newConversation,
    required this.wipeMessagesAfter,
    required this.screenshots,
    required this.messageCopy,
    required this.messageForward,
    required this.messageSharing,
    required this.messageExport,
    required this.messageDeliveryStatus,
    required this.savedMediaToGallery,
    required this.coverMessages,
    required this.clearMessageOffscreen,
  });

  SharedNotificationModel copyWith({
    String? generalNotification,
    String? newConversation,
    String? wipeMessagesAfter,
    String? screenshots,
    String? messageCopy,
    String? messageForward,
    String? messageSharing,
    String? messageExport,
    String? messageDeliveryStatus,
    String? savedMediaToGallery,
    String? coverMessages,
    String? clearMessageOffscreen,
  }) {
    return SharedNotificationModel(
      newConversation: newConversation ?? this.newConversation,
      wipeMessagesAfter: wipeMessagesAfter ?? this.wipeMessagesAfter,
      screenshots: screenshots ?? this.screenshots,
      messageCopy: messageCopy ?? this.messageCopy,
      messageForward: messageForward ?? this.messageForward,
      messageSharing: messageSharing ?? this.messageSharing,
      messageExport: messageExport ?? this.messageExport,
      messageDeliveryStatus:
          messageDeliveryStatus ?? this.messageDeliveryStatus,
      savedMediaToGallery: savedMediaToGallery ?? this.savedMediaToGallery,
      coverMessages: coverMessages ?? this.coverMessages,
      clearMessageOffscreen:
          clearMessageOffscreen ?? this.clearMessageOffscreen,
    );
  }

  factory SharedNotificationModel.create({
    String? newConversation,
    String? wipeMessagesAfter,
    String? screenshots,
    String? messageCopy,
    String? messageForward,
    String? messageSharing,
    String? messageExport,
    String? messageDeliveryStatus,
    String? savedMediaToGallery,
    String? coverMessages,
    String? clearMessageOffscreen,
  }) {
    return SharedNotificationModel(
      newConversation: newConversation ?? "none",
      wipeMessagesAfter: wipeMessagesAfter ?? "none",
      screenshots: screenshots ?? "none",
      messageCopy: messageCopy ?? "none",
      messageForward: messageForward ?? "none",
      messageSharing: messageSharing ?? "none",
      messageExport: messageExport ?? "none",
      messageDeliveryStatus: messageDeliveryStatus ?? "none",
      savedMediaToGallery: savedMediaToGallery ?? "none",
      coverMessages: coverMessages ?? "none",
      clearMessageOffscreen: clearMessageOffscreen ?? "none",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'newConversation': newConversation,
      'wipeMessagesAfter': wipeMessagesAfter,
      'screenshots': screenshots,
      'messageCopy': messageCopy,
      'messageForward': messageForward,
      'messageSharing': messageSharing,
      'messageExport': messageExport,
      'messageDeliveryStatus': messageDeliveryStatus,
      'savedMediaToGallery': savedMediaToGallery,
      'coverMessages': coverMessages,
      'clearMessageOffscreen': clearMessageOffscreen,
    };
  }

  static SharedNotificationModel fromJson(Map<String, dynamic> json) {
    return SharedNotificationModel(
      newConversation: json['newConversation'] as String? ?? "none",
      wipeMessagesAfter: json['wipeMessagesAfter'] as String? ?? "none",
      screenshots: json['screenshots'] as String? ?? "none",
      messageCopy: json['messageCopy'] as String? ?? "none",
      messageForward: json['messageForward'] as String? ?? "none",
      messageSharing: json['messageSharing'] as String? ?? "none",
      messageExport: json['messageExport'] as String? ?? "none",
      messageDeliveryStatus: json['messageDeliveryStatus'] as String? ?? "none",
      savedMediaToGallery: json['savedMediaToGallery'] as String? ?? "none",
      coverMessages: json['coverMessages'] as String? ?? "none",
      clearMessageOffscreen: json['clearMessageOffscreen'] as String? ?? "none",
    );
  }
}
