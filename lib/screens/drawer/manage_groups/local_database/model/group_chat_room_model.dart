import 'package:chattik/screens/drawer/manage_groups/model/group_message_model.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';

class GroupChatRoomModel {
  final GroupChatModel groupChatModel;
  final List<GroupMessageModel> messages;

  GroupChatRoomModel({
    required this.groupChatModel,
    required this.messages,
  });
}
