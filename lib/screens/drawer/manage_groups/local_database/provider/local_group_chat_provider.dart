import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../service/local_group_chat_service.dart';
import '../model/group_chat_room_model.dart';

/// Provider for watching a local group chat room with messages
final localGroupChatRoomStreamProvider =
    StreamProvider.family<GroupChatRoomModel?, String>((ref, groupId) {
  return LocalGroupChatService.watchLocalGroupChatRoom(groupId, ref);
});

/// Provider for managing group chat font size per room
final groupChatFontSizePerRoomProvider =
    StateProvider.family<double?, String>((ref, groupId) => null);

/// Provider for managing group chat mute status per room
final groupChatMutePerRoomProvider =
    StateProvider.family<bool?, String>((ref, groupId) => null);
