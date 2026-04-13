import 'package:chattik/screens/dashboard/chats/chat/local_database/service/local_chat_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../model/chat_room_model.dart';

final localChatRoomStreamProvider = StreamProvider.family.autoDispose<ChatRoomModel?, String>((ref, chatRoomId) {
  return LocalChatService().watchLocalChatRoom(chatRoomId, ref);
});

