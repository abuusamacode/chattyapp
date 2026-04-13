import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/group_chat_model.dart';

final userGroupChatsProvider = StreamProvider.family<List<GroupChatModel>, String>((ref, userId) {
  return GroupChatService().streamUserGroups(userId);
});
