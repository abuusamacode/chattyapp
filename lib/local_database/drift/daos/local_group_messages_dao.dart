import 'package:drift/drift.dart';
import '../tables/all_tables.dart';
import '../app_drift_database.dart';

part 'local_group_messages_dao.g.dart';

@DriftAccessor(tables: [LocalGroupMessages])
class LocalGroupMessagesDao extends DatabaseAccessor<AppDriftDatabase>
    with _$LocalGroupMessagesDaoMixin {
  LocalGroupMessagesDao(super.db);

  Future<LocalGroupMessage?> getMessageById(String messageId) =>
      (select(localGroupMessages)
            ..where((tbl) => tbl.messageId.equals(messageId)))
          .getSingleOrNull();

  Future<List<LocalGroupMessage>> getMessagesByGroupId(String groupId) =>
      (select(localGroupMessages)
            ..where((tbl) => tbl.groupId.equals(groupId))
            ..orderBy([(t) => OrderingTerm(expression: t.timestamp)]))
          .get();

  Stream<List<LocalGroupMessage>> watchMessagesByGroupId(String groupId) =>
      (select(localGroupMessages)
            ..where((tbl) => tbl.groupId.equals(groupId))
            ..orderBy([(t) => OrderingTerm(expression: t.timestamp)]))
          .watch();

  Future<List<LocalGroupMessage>> getUnSyncedMessages() =>
      (select(localGroupMessages)..where((tbl) => tbl.isSynced.equals(false)))
          .get();

  Stream<List<LocalGroupMessage>> watchUnSyncedMessages() =>
      (select(localGroupMessages)..where((tbl) => tbl.isSynced.equals(false)))
          .watch();

  Future<int> insertMessage(LocalGroupMessagesCompanion message) =>
      into(localGroupMessages).insert(message);

  Future<bool> updateMessage(LocalGroupMessagesCompanion message) =>
      update(localGroupMessages).replace(message);

  Future<int> deleteMessage(String messageId) => (delete(localGroupMessages)
        ..where((tbl) => tbl.messageId.equals(messageId)))
      .go();

  Future<int> deleteMessagesByGroupId(String groupId) =>
      (delete(localGroupMessages)..where((tbl) => tbl.groupId.equals(groupId)))
          .go();

  Future<int> markMessageAsSynced(String messageId) =>
      (update(localGroupMessages)
            ..where((tbl) => tbl.messageId.equals(messageId)))
          .write(const LocalGroupMessagesCompanion(isSynced: Value(true)));

  Future<int> markMessageAsStarred(String messageId, bool isStarred) =>
      (update(localGroupMessages)
            ..where((tbl) => tbl.messageId.equals(messageId)))
          .write(LocalGroupMessagesCompanion(isStarred: Value(isStarred)));

  Future<int> markMessageAsPinned(String messageId, bool isPinned) =>
      (update(localGroupMessages)
            ..where((tbl) => tbl.messageId.equals(messageId)))
          .write(LocalGroupMessagesCompanion(isPinned: Value(isPinned)));

  Future<int> updateMessageStatus(String messageId, String status) =>
      (update(localGroupMessages)
            ..where((tbl) => tbl.messageId.equals(messageId)))
          .write(LocalGroupMessagesCompanion(status: Value(status)));

  Future<int> updateMessageReaction(String messageId, String? reaction) =>
      (update(localGroupMessages)
            ..where((tbl) => tbl.messageId.equals(messageId)))
          .write(LocalGroupMessagesCompanion(reaction: Value(reaction)));

  Future<List<LocalGroupMessage>> getAllMessages() =>
      select(localGroupMessages).get();

  /// Watch latest messages for a group, sorted by timestamp descending
  Stream<List<LocalGroupMessage>> watchMessagesByGroupIdDesc(
    String groupId, {
    int limit = 50,
  }) =>
      (select(localGroupMessages)
            ..where((tbl) => tbl.groupId.equals(groupId))
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)])
            ..limit(limit))
          .watch();

  /// Get older messages before a timestamp, sorted by timestamp descending
  Future<List<LocalGroupMessage>> getMessagesBefore(
    String groupId,
    DateTime before, {
    int limit = 50,
  }) =>
      (select(localGroupMessages)
            ..where((tbl) =>
                tbl.groupId.equals(groupId) &
                tbl.timestamp.isSmallerThanValue(before))
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)])
            ..limit(limit))
          .get();
}
