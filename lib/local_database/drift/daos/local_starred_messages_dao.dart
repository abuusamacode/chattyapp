import 'package:drift/drift.dart';
import '../tables/all_tables.dart';
import '../app_drift_database.dart';

part 'local_starred_messages_dao.g.dart';

@DriftAccessor(tables: [LocalStarredMessages])
class LocalStarredMessagesDao extends DatabaseAccessor<AppDriftDatabase>
    with _$LocalStarredMessagesDaoMixin {
  LocalStarredMessagesDao(super.db);

  Future<List<LocalStarredMessage>> getAllStarredMessages() =>
      select(localStarredMessages).get();

  Stream<List<LocalStarredMessage>> watchAllStarredMessages() =>
      select(localStarredMessages).watch();

  Future<LocalStarredMessage?> getStarredMessage(
          String userId, String messageId) =>
      (select(localStarredMessages)
            ..where((tbl) =>
                tbl.userId.equals(userId) & tbl.messageId.equals(messageId)))
          .getSingleOrNull();

  Future<List<LocalStarredMessage>> getStarredByChatRoom(
          String userId, String chatRoomId) =>
      (select(localStarredMessages)
            ..where((tbl) =>
                tbl.userId.equals(userId) & tbl.chatRoomId.equals(chatRoomId)))
          .get();

  Stream<List<LocalStarredMessage>> watchStarredByChatRoom(
          String userId, String chatRoomId) =>
      (select(localStarredMessages)
            ..where((tbl) =>
                tbl.userId.equals(userId) & tbl.chatRoomId.equals(chatRoomId)))
          .watch();

  Future<int> insertStarredMessage(LocalStarredMessagesCompanion message) =>
      into(localStarredMessages).insert(message);

  Future<int> deleteStarredMessage(String userId, String messageId) =>
      (delete(localStarredMessages)
            ..where((tbl) =>
                tbl.userId.equals(userId) & tbl.messageId.equals(messageId)))
          .go();

  Future<int> deleteAllStarredByUser(String userId) =>
      (delete(localStarredMessages)..where((tbl) => tbl.userId.equals(userId)))
          .go();

  Future<int> countStarredMessages(String userId) =>
      (selectOnly(localStarredMessages)
            ..where(localStarredMessages.userId.equals(userId))
            ..addColumns([countAll()]))
          .map((p0) => p0.read(countAll()) ?? 0)
          .getSingle();
}
