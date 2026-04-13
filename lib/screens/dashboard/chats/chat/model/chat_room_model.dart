import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';

class ChatRoomModel {
  final List<MessageModel> messages;
  final ChatSettingsModel chatSettings;
  final SharedChatSettingsModel sharedChatSettings;
  final SharedNotificationModel notification;
  final String? contactNickname;

  ChatRoomModel({
    required this.messages,
    required this.chatSettings,
    required this.contactNickname,
    required this.sharedChatSettings,
    required this.notification,
  });
}
