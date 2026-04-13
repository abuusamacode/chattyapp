import '../../../../../app_data/service/encryption/strings_encryption_service.dart';
import 'group_chat_model.dart';

class GroupConversationModel {
  final String groupId;
  final String? lastMessage;
  final bool isFromMe;
  final DateTime? lastMessageTime;
  final DateTime? updatedAt;
  final DateTime joinedAt;
  final String status;
  final int unreadMessageCount;
  final bool muteChat;
  final bool isPinned;
  final GroupChatModel groupDetails;

  GroupConversationModel({
    required this.groupId,
    required this.lastMessage,
    required this.isFromMe,
    required this.lastMessageTime,
    required this.updatedAt,
    required this.joinedAt,
    required this.status,
    required this.unreadMessageCount,
    required this.muteChat,
    required this.isPinned,
    required this.groupDetails,
  });

  static GroupConversationModel fromJson({
    required Map<String, dynamic> json,
    required int unreadMessageCount,
    required GroupChatModel groupDetails,
  }) {
    final encryptedMessage = json['lastMessage'] as String?;
    final groupId = json['groupId'] as String;

    String? decryptedMessage;
    if (encryptedMessage != null && encryptedMessage.isNotEmpty) {
      decryptedMessage = StringEncryptionService.decryptData(
        encryptedData: encryptedMessage,
        identifier: groupId,
      );
    }

    return GroupConversationModel(
      groupId: groupId,
      lastMessage: decryptedMessage,
      isFromMe: json['isFromMe'] as bool? ?? false,
      lastMessageTime: json['lastMessageTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['lastMessageTime'] as int)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      joinedAt: DateTime.parse(json['joinedAt'] as String),
      status: json['status'] as String? ?? 'new',
      unreadMessageCount: unreadMessageCount,
      muteChat: json['muteChat'] as bool? ?? false,
      isPinned: json['isPinned'] as bool? ?? false,
      groupDetails: groupDetails,
    );
  }

  DateTime get timestamp => lastMessageTime ?? updatedAt ?? joinedAt;
}
