import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';

import '../../../../../app_data/service/encryption/strings_encryption_service.dart';

class ConversationModel {
  final String lastMessage;
  final bool isFromMe;
  final DateTime timestamp;
  final String status;
  final String contactId;
  final int unreadMessageCount;
  final bool muteChat;
  final bool isChatRoomHaveAnyMessage;
  final String chatRoomId;
  final bool isPinned;
  final ContactUserModel contactDetail;
  final String? contactNickname;

  ConversationModel({
    required this.muteChat,
    required this.contactNickname,
    required this.isFromMe,
    required this.lastMessage,
    required this.timestamp,
    required this.status,
    required this.isChatRoomHaveAnyMessage,
    required this.contactId,
    required this.unreadMessageCount,
    required this.chatRoomId,
    required this.contactDetail,
    required this.isPinned,
  });

  static ConversationModel fromJson({
    required Map<String, dynamic> json,
    required int unreadMessageCount,
    required bool isChatRoomHaveAnyMessage,
    required ContactUserModel contactDetail,
    required String? nickname,
  }) {
    final encryptedMessage = json['lastMessage'] as String? ?? "";
    final chatRoomId = json['chatRoomId'] as String;
    final String decryptedMessage = StringEncryptionService.decryptData(
      encryptedData: encryptedMessage,
      identifier: chatRoomId,
    );
    // Handle Firebase returning Long instead of Int for timestamp
    final timestampValue = json['timestamp'];
    final timestamp = timestampValue is int
        ? timestampValue
        : (timestampValue as num).toInt();

    return ConversationModel(
      muteChat: json['muteChat'] as bool,
      isPinned: json['isPinned'] as bool,
      contactNickname: nickname,
      isChatRoomHaveAnyMessage: isChatRoomHaveAnyMessage,
      contactId: json['contactId'] as String,
      isFromMe: json['isFromMe'] as bool,
      lastMessage: decryptedMessage,
      timestamp: DateTime.fromMillisecondsSinceEpoch(timestamp),
      status: json['status'] as String,
      unreadMessageCount: unreadMessageCount,
      chatRoomId: chatRoomId,
      contactDetail: contactDetail,
    );
  }
}
