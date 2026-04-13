import 'package:chattik/screens/dashboard/chats/chat/local_database/service/local_chat_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final chatRoomMetaDataStreamProvider =
    StreamProvider.family<Map<String, dynamic>?, String>((ref, chatRoomId) {
  return LocalChatService().watchChatRoomMetaData(chatRoomId);
});
