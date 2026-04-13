import 'package:drift/drift.dart';
import '../tables/all_tables.dart';
import '../app_drift_database.dart';

part 'local_chat_participants_dao.g.dart';

@DriftAccessor(tables: [LocalChatParticipants])
class LocalChatParticipantsDao extends DatabaseAccessor<AppDriftDatabase>
    with _$LocalChatParticipantsDaoMixin {
  LocalChatParticipantsDao(super.db);

  Future<List<LocalChatParticipant>> getParticipantsByChatRoom(
          String chatRoomId) =>
      (select(localChatParticipants)
            ..where((tbl) => tbl.chatRoomId.equals(chatRoomId)))
          .get();

  Stream<List<LocalChatParticipant>> watchParticipantsByChatRoom(
          String chatRoomId) =>
      (select(localChatParticipants)
            ..where((tbl) => tbl.chatRoomId.equals(chatRoomId)))
          .watch();

  Future<LocalChatParticipant?> getParticipant(
          String chatRoomId, String userId) =>
      (select(localChatParticipants)
            ..where((tbl) =>
                tbl.chatRoomId.equals(chatRoomId) & tbl.userId.equals(userId)))
          .getSingleOrNull();

  Future<int> insertParticipant(LocalChatParticipantsCompanion participant) =>
      into(localChatParticipants).insert(participant);

  Future<bool> updateParticipant(LocalChatParticipantsCompanion participant) =>
      update(localChatParticipants).replace(participant);

  Future<int> deleteParticipant(String chatRoomId, String userId) =>
      (delete(localChatParticipants)
            ..where((tbl) =>
                tbl.chatRoomId.equals(chatRoomId) & tbl.userId.equals(userId)))
          .go();

  Future<int> removeAllFromChat(String chatRoomId) =>
      (delete(localChatParticipants)
            ..where((tbl) => tbl.chatRoomId.equals(chatRoomId)))
          .go();
}
