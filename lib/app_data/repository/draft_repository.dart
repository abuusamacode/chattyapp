import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../local_database/local_database_helper.dart';
import '../../local_database/drift/app_drift_database.dart';

class DraftRepository {
  DraftRepository._();
  static final DraftRepository instance = DraftRepository._();

  /// Get draft for a specific chat room
  /// Note: Returns Drift's LocalDraftMessage, not Isar's
  Future<LocalDraftMessage?> getDraft(String chatRoomId, bool isGroup) async {
    final db = LocalDatabaseHelper.database;
    return await db.localDraftMessagesDao.getDraftForChat(chatRoomId, isGroup);
  }

  /// Watch draft for a specific chat room
  /// Note: Returns stream of Drift's LocalDraftMessage, not Isar's
  Stream<LocalDraftMessage?> watchDraft(String chatRoomId, bool isGroup) {
    final db = LocalDatabaseHelper.database;
    return db.localDraftMessagesDao.watchDraftForChat(chatRoomId, isGroup);
  }

  /// Save or update a draft message
  Future<void> saveDraft({
    required String chatRoomId,
    required bool isGroup,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return deleteDraft(chatRoomId, isGroup);
    }

    final db = LocalDatabaseHelper.database;
    final existing =
        await db.localDraftMessagesDao.getDraftForChat(chatRoomId, isGroup);

    if (existing != null) {
      // Update existing draft
      final updatedCompanion = LocalDraftMessagesCompanion(
        isarId: Value(existing.isarId),
        chatRoomId: Value(chatRoomId),
        isGroup: Value(isGroup),
        messageText: Value(trimmed),
        updatedAt: Value(DateTime.now()),
      );
      await db.localDraftMessagesDao.updateDraft(updatedCompanion);
    } else {
      // Insert new draft
      final newCompanion = LocalDraftMessagesCompanion(
        chatRoomId: Value(chatRoomId),
        isGroup: Value(isGroup),
        messageText: Value(trimmed),
        updatedAt: Value(DateTime.now()),
      );
      await db.localDraftMessagesDao.insertDraft(newCompanion);
    }
  }

  /// Delete a draft
  Future<void> deleteDraft(String chatRoomId, bool isGroup) async {
    final db = LocalDatabaseHelper.database;
    await db.localDraftMessagesDao.deleteDraft(chatRoomId, isGroup);
  }
}

final draftRepositoryProvider = Provider<DraftRepository>((ref) {
  return DraftRepository.instance;
});
