import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../messages_repository.dart';
import '../../../screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart';
import '../../../screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart';

final messagesRepositoryProvider = Provider<MessagesRepository>((ref) {
  // MessagesRepositoryImpl now uses Drift by default (LocalDatabaseHelper.database)
  // No need to pass database instance - it will use the default Drift database
  return MessagesRepositoryImpl();
});

// Individual chat providers
final tailMessagesProvider = StreamProvider.family
    .autoDispose<List<LocalMessageModel>, String>((ref, chatRoomId) {
  final repo = ref.read(messagesRepositoryProvider);
  return repo.watchTail(chatRoomId, limit: 50);
});

class LoadOlderParams {
  final String chatRoomId;
  final DateTime before;
  final int limit;
  const LoadOlderParams({
    required this.chatRoomId,
    required this.before,
    this.limit = 50,
  });
}

final loadOlderMessagesProvider = FutureProvider.family
    .autoDispose<List<LocalMessageModel>, LoadOlderParams>((ref, params) {
  final repo = ref.read(messagesRepositoryProvider);
  return repo.loadOlder(
    params.chatRoomId,
    before: params.before,
    limit: params.limit,
  );
});

// Group chat providers
final groupTailMessagesProvider = StreamProvider.family
    .autoDispose<List<LocalGroupMessageModel>, String>((ref, groupId) {
  final repo = ref.read(messagesRepositoryProvider);
  return repo.watchGroupTail(groupId, limit: 50);
});

class LoadGroupOlderParams {
  final String groupId;
  final DateTime before;
  final int limit;
  const LoadGroupOlderParams({
    required this.groupId,
    required this.before,
    this.limit = 50,
  });
}

final loadGroupOlderMessagesProvider = FutureProvider.family
    .autoDispose<List<LocalGroupMessageModel>, LoadGroupOlderParams>(
        (ref, params) {
  final repo = ref.read(messagesRepositoryProvider);
  return repo.loadGroupOlder(
    params.groupId,
    before: params.before,
    limit: params.limit,
  );
});
