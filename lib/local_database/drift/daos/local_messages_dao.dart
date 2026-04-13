import 'package:drift/drift.dart';
import '../tables/all_tables.dart';
import '../app_drift_database.dart';
import 'package:chattik/core/logging/app_logger.dart';

part 'local_messages_dao.g.dart';

@DriftAccessor(tables: [LocalMessages])
class LocalMessagesDao extends DatabaseAccessor<AppDriftDatabase>
    with _$LocalMessagesDaoMixin {
  LocalMessagesDao(super.db);

  Future<LocalMessage?> getMessageById(String messageId) =>
      (select(localMessages)..where((tbl) => tbl.messageId.equals(messageId)))
          .getSingleOrNull();

  Future<List<LocalMessage>> getMessagesByChatRoom(String chatRoomId) async {
    try {
      AppLogger.instance.d(
          '[LocalMessagesDao] getMessagesByChatRoom - fetching for: $chatRoomId');
      final result = await (select(localMessages)
            ..where((tbl) => tbl.chatRoomId.equals(chatRoomId)))
          .get();
      AppLogger.instance.d(
          '[LocalMessagesDao] getMessagesByChatRoom - retrieved ${result.length} messages for: $chatRoomId');
      return result;
    } catch (e, s) {
      AppLogger.instance.e(
          '[LocalMessagesDao] getMessagesByChatRoom - error for $chatRoomId',
          e,
          s);
      rethrow;
    }
  }

  Stream<List<LocalMessage>> watchMessagesByChatRoom(String chatRoomId) {
    AppLogger.instance.d(
        '[LocalMessagesDao] watchMessagesByChatRoom - starting stream for: $chatRoomId');
    final stream = (select(localMessages)
          ..where((tbl) => tbl.chatRoomId.equals(chatRoomId)))
        .watch();
    return stream.map((messages) {
      AppLogger.instance.d(
          '[LocalMessagesDao] watchMessagesByChatRoom - emitting ${messages.length} messages for: $chatRoomId');
      return messages;
    }).handleError((error) {
      AppLogger.instance.e(
          '[LocalMessagesDao] watchMessagesByChatRoom - stream error for $chatRoomId',
          error);
    });
  }

  Future<int> insertMessage(LocalMessagesCompanion message) async {
    try {
      AppLogger.instance.d(
          '[LocalMessagesDao] insertMessage - inserting message for chatRoom: ${message.chatRoomId.value}');
      final result = await into(localMessages).insert(message);
      AppLogger.instance.d(
          '[LocalMessagesDao] insertMessage - success for chatRoom: ${message.chatRoomId.value}');
      return result;
    } catch (e, s) {
      AppLogger.instance.e('[LocalMessagesDao] insertMessage - error', e, s);
      rethrow;
    }
  }

  Future<bool> updateMessage(LocalMessagesCompanion message) =>
      update(localMessages).replace(message);

  Future<int> deleteMessage(String messageId) =>
      (delete(localMessages)..where((tbl) => tbl.messageId.equals(messageId)))
          .go();

  Future<int> deleteMessagesByChatRoom(String chatRoomId) =>
      (delete(localMessages)..where((tbl) => tbl.chatRoomId.equals(chatRoomId)))
          .go();

  Future<List<LocalMessage>> getAllMessages() async {
    try {
      AppLogger.instance.d('[LocalMessagesDao] getAllMessages - fetching all');
      final result = await select(localMessages).get();
      AppLogger.instance.d(
          '[LocalMessagesDao] getAllMessages - retrieved ${result.length} messages');
      return result;
    } catch (e, s) {
      AppLogger.instance.e('[LocalMessagesDao] getAllMessages - error', e, s);
      rethrow;
    }
  }

  Stream<List<LocalMessage>> watchMessagesByChatRoomDesc(
    String chatRoomId, {
    int limit = 50,
  }) =>
      (select(localMessages)
            ..where((tbl) => tbl.chatRoomId.equals(chatRoomId))
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)])
            ..limit(limit))
          .watch();

  /// Get older messages before a timestamp, sorted by timestamp descending
  Future<List<LocalMessage>> getMessagesBefore(
    String chatRoomId,
    DateTime before, {
    int limit = 50,
  }) =>
      (select(localMessages)
            ..where((tbl) =>
                tbl.chatRoomId.equals(chatRoomId) &
                tbl.timestamp.isSmallerThanValue(before))
            ..orderBy([(t) => OrderingTerm.desc(t.timestamp)])
            ..limit(limit))
          .get();
}
