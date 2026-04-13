import 'package:chattik/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/group_chat_room_model.dart';

final localGroupChatRoomStreamProvider = StreamProvider.family
    .autoDispose<GroupChatRoomModel?, String>((ref, groupId) {
  return LocalGroupChatService.watchLocalGroupChatRoom(groupId, ref);
});
