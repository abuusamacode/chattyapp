import '../../../../../app_data/service/encryption/strings_encryption_service.dart';
import '../../../../../app_data/model/chat_room_custom_variable.dart';
import 'message_status_timestamps.dart';

class MessageModel {
  final String? chatRoomId;
  final String message;
  final MessageType type;
  final String senderId;
  final String? receiverId;
  final String messageId;
  final String? reaction;
  final String status;
  final int? giftPoints;
  final List<String> deletedBy;
  final DateTime timestamp;
  final MediaModel? media;
  final MessageStatusTimestamps? statusTimestamps;
  final bool? isPinned; // Add isPinned field
  final bool? isStarred; // Add isStarred field
  final SharedChatSettingsModel?
      sharedSettings; // Per-message shared settings snapshot
  final int? sharedSettingsVersion; // Version of the shared settings snapshot
  final int?
      deletionTimestamp; // Milliseconds since epoch when message should be deleted
  final bool?
      systemDeleted; // Flag set by server when system deleted the message
  final bool?
      deletedBySystem; // Alias/compat flag for server-side deletion marker

  // Reply-related fields
  final String? repliedToMessageId;
  final String? repliedMessageText;
  final String? repliedToSenderId;
  final MessageType? repliedToMessageType;
  final bool? isReply;

  MessageModel({
    this.chatRoomId,
    required this.message,
    required this.type,
    required this.senderId,
    this.receiverId,
    required this.messageId,
    required this.giftPoints,
    required this.reaction,
    required this.media,
    required this.status,
    required this.deletedBy,
    required this.timestamp,
    this.statusTimestamps,
    this.isPinned, // Add to constructor
    this.isStarred, // Add to constructor
    this.sharedSettings, // Per-message snapshot
    this.sharedSettingsVersion, // Snapshot version
    this.deletionTimestamp, // Message deletion timestamp
    this.systemDeleted,
    this.deletedBySystem,
    // Reply-related parameters
    this.repliedToMessageId,
    this.repliedMessageText,
    this.repliedToSenderId,
    this.repliedToMessageType,
    this.isReply,
  });

  static MessageModel fromJson({
    required Map<String, dynamic> json,
    required String chatRoomId,
  }) {
    final encryptedMessage = json['message'] as String? ?? "";
    final String decryptedMessage = encryptedMessage.isEmpty
        ? ""
        : StringEncryptionService.decryptData(
            identifier: chatRoomId,
            encryptedData: encryptedMessage,
          );

    // Parse status timestamps if available
    MessageStatusTimestamps? statusTimestamps;
    if (json['statusTimestamps'] != null) {
      statusTimestamps = MessageStatusTimestamps.fromJson(
        Map<String, dynamic>.from(json['statusTimestamps']),
      );
    } else {
      // Create default timestamps based on existing timestamp and status
      final messageTimestamp =
          DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int? ?? 0);
      final messageStatus = json['status'] as String? ?? 'sent';

      statusTimestamps = MessageStatusTimestamps(
        sentAt: messageTimestamp,
        deliveredAt: messageStatus == 'delivered' || messageStatus == 'seen'
            ? messageTimestamp
            : null,
        seenAt: messageStatus == 'seen' ? messageTimestamp : null,
        failedAt: messageStatus == 'failed' ? messageTimestamp : null,
      );
    }

    return MessageModel(
      chatRoomId: chatRoomId,
      message: decryptedMessage,
      media: json['media'] != null
          ? MediaModel.fromJson(
              (json['media'] as Map).map(
                (key, value) => MapEntry(key.toString(), value),
              ),
            )
          : null,
      reaction: json['reaction'] as String?,
      giftPoints: json['giftPoints'] != null
          ? int.tryParse(json['giftPoints'].toString())
          : null,
      type: MessageTypeExtension.fromString(json['type'] as String? ?? 'text'),
      senderId: json['senderId'] as String? ?? '',
      receiverId: json['receiverId'] as String?,
      messageId: json['messageId'] as String? ?? '',
      status: json['status'] as String? ?? 'sent',
      deletedBy:
          json['deletedBy'] != null ? List<String>.from(json['deletedBy']) : [],
      timestamp:
          DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int? ?? 0),
      statusTimestamps: statusTimestamps,
      isPinned: json['isPinned'] as bool? ?? false, // Add isPinned parsing
      isStarred: json['isStarred'] as bool? ?? false, // Add isStarred parsing
      sharedSettings: json['sharedSettings'] != null
          ? SharedChatSettingsModel.fromJson(
              Map<String, dynamic>.from(json['sharedSettings']))
          : null,
      sharedSettingsVersion: json['sharedSettingsVersion'] as int?,
      deletionTimestamp: json['deletionTimestamp'] as int?,
      systemDeleted: json['systemDeleted'] as bool? ?? false,
      deletedBySystem: json['deletedBySystem'] as bool? ?? false,
      // Reply-related fields parsing
      repliedToMessageId: json['repliedToMessageId'] as String?,
      repliedMessageText: json['repliedMessageText'] as String?,
      repliedToSenderId: json['repliedToSenderId'] as String?,
      repliedToMessageType: MessageTypeExtension.fromString(
          json['repliedToMessageType'] as String? ?? 'text'),
      isReply: json['isReply'] as bool? ?? false,
    );
  }

  /// Get formatted delivery status info for display
  String getDeliveryStatusInfo() {
    if (statusTimestamps == null) return 'No status information available';

    final buffer = StringBuffer();
    buffer.writeln('Sent: ${_formatTimestamp(statusTimestamps!.sentAt)}');

    if (statusTimestamps!.deliveredAt != null) {
      buffer.writeln(
          'Delivered: ${_formatTimestamp(statusTimestamps!.deliveredAt!)}');
    }

    if (statusTimestamps!.seenAt != null) {
      buffer.writeln('Read: ${_formatTimestamp(statusTimestamps!.seenAt!)}');
    }

    if (statusTimestamps!.failedAt != null) {
      buffer
          .writeln('Failed: ${_formatTimestamp(statusTimestamps!.failedAt!)}');
    }

    return buffer.toString().trim();
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      // Today - show time
      return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      // Yesterday
      return 'Yesterday ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else {
      // Older - show date and time
      return '${timestamp.day}/${timestamp.month}/${timestamp.year} ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }

  MessageModel copyWith({
    String? chatRoomId,
    String? message,
    MessageType? type,
    String? senderId,
    String? receiverId,
    String? messageId,
    String? reaction,
    String? status,
    int? giftPoints,
    List<String>? deletedBy,
    DateTime? timestamp,
    MediaModel? media,
    MessageStatusTimestamps? statusTimestamps,
    bool? isPinned, // Add isPinned to copyWith
    bool? isStarred, // Add isStarred to copyWith
    SharedChatSettingsModel? sharedSettings, // Per-message snapshot
    int? sharedSettingsVersion, // Snapshot version
    int? deletionTimestamp, // Message deletion timestamp
    bool? systemDeleted, // Flag set by server when system deleted the message
    bool? deletedBySystem, // Alias/compat flag for server-side deletion marker
    // Reply-related fields
    String? repliedToMessageId,
    String? repliedMessageText,
    String? repliedToSenderId,
    MessageType? repliedToMessageType,
    bool? isReply,
  }) {
    return MessageModel(
      chatRoomId: chatRoomId ?? this.chatRoomId,
      message: message ?? this.message,
      type: type ?? this.type,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      messageId: messageId ?? this.messageId,
      reaction: reaction ?? this.reaction,
      status: status ?? this.status,
      giftPoints: giftPoints ?? this.giftPoints,
      deletedBy: deletedBy ?? this.deletedBy,
      timestamp: timestamp ?? this.timestamp,
      media: media ?? this.media,
      statusTimestamps: statusTimestamps ?? this.statusTimestamps,
      isPinned: isPinned ?? this.isPinned, // Add isPinned to copyWith
      isStarred: isStarred ?? this.isStarred, // Add isStarred to copyWith
      sharedSettings:
          sharedSettings ?? this.sharedSettings, // Per-message snapshot
      sharedSettingsVersion: sharedSettingsVersion ??
          this.sharedSettingsVersion, // Snapshot version
      deletionTimestamp: deletionTimestamp ?? this.deletionTimestamp,
      systemDeleted: systemDeleted ?? this.systemDeleted,
      deletedBySystem: deletedBySystem ?? this.deletedBySystem,
      // Reply-related fields
      repliedToMessageId: repliedToMessageId ?? this.repliedToMessageId,
      repliedMessageText: repliedMessageText ?? this.repliedMessageText,
      repliedToSenderId: repliedToSenderId ?? this.repliedToSenderId,
      repliedToMessageType: repliedToMessageType ?? this.repliedToMessageType,
      isReply: isReply ?? this.isReply,
    );
  }
}

enum MessageType {
  text,
  image,
  video,
  document,
  audio,
  chatNotification,
  gift,
}

extension MessageTypeExtension on MessageType {
  String toShortString() {
    switch (this) {
      case MessageType.audio:
        return 'audio';
      case MessageType.text:
        return 'text';
      case MessageType.image:
        return 'image';
      case MessageType.video:
        return 'video';
      case MessageType.document:
        return 'document';
      case MessageType.chatNotification:
        return 'chat_notification';
      case MessageType.gift:
        return 'gift';
    }
  }

  static MessageType fromString(String type) {
    switch (type) {
      case 'audio':
        return MessageType.audio;
      case 'text':
        return MessageType.text;
      case 'image':
        return MessageType.image;
      case 'video':
        return MessageType.video;
      case 'document':
        return MessageType.document;
      case 'chat_notification':
        return MessageType.chatNotification;
      case 'gift':
        return MessageType.gift;
      default:
        return MessageType.text;
    }
  }
}

class MediaModel {
  final String? url;
  final String? iv;
  final String? localPath;
  final String? documentName;

  MediaModel({
    this.url,
    this.iv,
    this.localPath,
    this.documentName,
  });

  static MediaModel fromJson(Map<String, dynamic> json) {
    return MediaModel(
      url: json['url'] != null ? json['url'] as String : null,
      iv: json['iv'] != null ? json['iv'] as String : null,
      documentName:
          json['documentName'] != null ? json['documentName'] as String : null,
    );
  }
}
