import 'package:drift/drift.dart';
import '../tables/all_tables.dart';
import '../app_drift_database.dart';

part 'local_draft_messages_dao.g.dart';

@DriftAccessor(tables: [LocalDraftMessages])
class LocalDraftMessagesDao extends DatabaseAccessor<AppDriftDatabase>
    with _$LocalDraftMessagesDaoMixin {
  LocalDraftMessagesDao(super.db);

  Future<LocalDraftMessage?> getDraftForChat(String chatRoomId, bool isGroup) =>
      (select(localDraftMessages)
            ..where((tbl) =>
                tbl.chatRoomId.equals(chatRoomId) &
                tbl.isGroup.equals(isGroup)))
          .getSingleOrNull();

  Stream<LocalDraftMessage?> watchDraftForChat(
          String chatRoomId, bool isGroup) =>
      (select(localDraftMessages)
            ..where((tbl) =>
                tbl.chatRoomId.equals(chatRoomId) &
                tbl.isGroup.equals(isGroup)))
          .watchSingleOrNull();

  Future<int> insertDraft(LocalDraftMessagesCompanion draft) =>
      into(localDraftMessages).insert(draft);

  Future<bool> updateDraft(LocalDraftMessagesCompanion draft) =>
      update(localDraftMessages).replace(draft);

  Future<int> deleteDraft(String chatRoomId, bool isGroup) =>
      (delete(localDraftMessages)
            ..where((tbl) =>
                tbl.chatRoomId.equals(chatRoomId) &
                tbl.isGroup.equals(isGroup)))
          .go();

  Future<int> deleteAllDrafts() => delete(localDraftMessages).go();
}
