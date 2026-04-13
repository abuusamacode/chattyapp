import 'package:cloud_firestore/cloud_firestore.dart';

enum ScheduledMessageStatus {
  pending,
  sent,
  cancelled,
  failed,
}

extension ScheduledMessageStatusExtension on ScheduledMessageStatus {
  String toShortString() {
    return toString().split('.').last;
  }

  static ScheduledMessageStatus fromString(String value) {
    switch (value) {
      case 'pending':
        return ScheduledMessageStatus.pending;
      case 'sent':
        return ScheduledMessageStatus.sent;
      case 'cancelled':
        return ScheduledMessageStatus.cancelled;
      case 'failed':
        return ScheduledMessageStatus.failed;
      default:
        return ScheduledMessageStatus.pending;
    }
  }
}

enum ChatType {
  individual,
  group,
}

extension ChatTypeExtension on ChatType {
  String toShortString() {
    return toString().split('.').last;
  }

  static ChatType fromString(String value) {
    switch (value) {
      case 'individual':
        return ChatType.individual;
      case 'group':
        return ChatType.group;
      default:
        return ChatType.individual;
    }
  }
}

class ScheduledMessageModel {
  final String messageId;
  final DateTime scheduledTime;
  final ScheduledMessageStatus status;
  final DateTime createdAt;

  // Chat context
  final ChatType chatType;
  final String chatRoomId; // chatRoomId for individual, groupId for group
  final String senderId;
  final String? receiverId; // Only for individual chats

  // Pre-encrypted message payload
  final Map<String, dynamic> messageData;

  // Metadata
  final String? failureReason;
  final int attemptCount;
  final String? cloudTaskName; // Cloud Task identifier for cancellation

  ScheduledMessageModel({
    required this.messageId,
    required this.scheduledTime,
    required this.status,
    required this.createdAt,
    required this.chatType,
    required this.chatRoomId,
    required this.senderId,
    this.receiverId,
    required this.messageData,
    this.failureReason,
    this.attemptCount = 0,
    this.cloudTaskName,
  });

  factory ScheduledMessageModel.fromJson(Map<String, dynamic> json) {
    return ScheduledMessageModel(
      messageId: json['messageId'] as String,
      scheduledTime: (json['scheduledTime'] as Timestamp).toDate(),
      status:
          ScheduledMessageStatusExtension.fromString(json['status'] as String),
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      chatType: ChatTypeExtension.fromString(json['chatType'] as String),
      chatRoomId: json['chatRoomId'] as String,
      senderId: json['senderId'] as String,
      receiverId: json['receiverId'] as String?,
      messageData: Map<String, dynamic>.from(json['messageData'] as Map),
      failureReason: json['failureReason'] as String?,
      attemptCount: json['attemptCount'] as int? ?? 0,
      cloudTaskName: json['cloudTaskName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'messageId': messageId,
      'scheduledTime': Timestamp.fromDate(scheduledTime),
      'status': status.toShortString(),
      'createdAt': Timestamp.fromDate(createdAt),
      'chatType': chatType.toShortString(),
      'chatRoomId': chatRoomId,
      'senderId': senderId,
      if (receiverId != null) 'receiverId': receiverId,
      'messageData': messageData,
      if (failureReason != null) 'failureReason': failureReason,
      'attemptCount': attemptCount,
      if (cloudTaskName != null) 'cloudTaskName': cloudTaskName,
    };
  }

  ScheduledMessageModel copyWith({
    String? messageId,
    DateTime? scheduledTime,
    ScheduledMessageStatus? status,
    DateTime? createdAt,
    ChatType? chatType,
    String? chatRoomId,
    String? senderId,
    String? receiverId,
    Map<String, dynamic>? messageData,
    String? failureReason,
    int? attemptCount,
    String? cloudTaskName,
  }) {
    return ScheduledMessageModel(
      messageId: messageId ?? this.messageId,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      chatType: chatType ?? this.chatType,
      chatRoomId: chatRoomId ?? this.chatRoomId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      messageData: messageData ?? this.messageData,
      failureReason: failureReason ?? this.failureReason,
      attemptCount: attemptCount ?? this.attemptCount,
      cloudTaskName: cloudTaskName ?? this.cloudTaskName,
    );
  }
}
