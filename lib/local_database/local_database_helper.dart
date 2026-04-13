import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart';
import '../app_data/local/isar_models/local_call_log_model.dart';
import 'drift/app_drift_database.dart' as drift_db;

class LocalDatabaseHelper {
  static late drift_db.AppDriftDatabase _database;

  // Private constructor to prevent instantiation
  LocalDatabaseHelper._();

  // Getter for Drift database instance
  static drift_db.AppDriftDatabase get database => _database;

  // Method to initialize Drift database
  static Future<void> init() async {
    try {
      // Initialize Drift database
      _database = drift_db.AppDriftDatabase();
    } catch (e) {
      rethrow;
    }
  }

  // Method to close database properly
  static Future<void> close() async {
    try {
      // Close Drift database
      await _database.close();
    } catch (e) {
      rethrow;
    }
  }
}

// Riverpod provider for Drift database access
final driftDatabaseProvider = Provider<drift_db.AppDriftDatabase>((ref) {
  return LocalDatabaseHelper.database;
});

// Stream providers using Drift - Phase 5 & 6 complete

final localUserProfileStreamProvider = StreamProvider.family
    .autoDispose<drift_db.LocalUserProfile?, String>((ref, userId) {
  final db = ref.watch(driftDatabaseProvider);
  return db.localUserProfileDao
      .watchProfileById(userId)
      .map((profile) => profile);
});

final localUserModelStreamProvider = StreamProvider.family
    .autoDispose<drift_db.LocalUserProfile?, String>((ref, userId) {
  // Same as localUserProfileStreamProvider - returns Drift LocalUserProfile
  final db = ref.watch(driftDatabaseProvider);
  return db.localUserProfileDao
      .watchProfileById(userId)
      .map((profile) => profile);
});

final localChatListStreamProvider =
    StreamProvider.autoDispose<List<LocalChatRoomModel>>((ref) {
  final db = ref.watch(driftDatabaseProvider);
  return db.localChatRoomsDao.watchAllChatRooms().map((driftRows) =>
      driftRows.map((row) => LocalChatRoomModel.fromDriftRow(row)).toList());
});

final localMessagesStreamProvider = StreamProvider.family
    .autoDispose<List<LocalMessageModel>, String>((ref, chatRoomId) {
  final db = ref.watch(driftDatabaseProvider);
  return db.localMessagesDao.watchMessagesByChatRoom(chatRoomId).map(
      (driftRows) =>
          driftRows.map((row) => LocalMessageModel.fromDriftRow(row)).toList());
});

final localDraftStreamProvider = StreamProvider.family
    .autoDispose<drift_db.LocalDraftMessage?, String>((ref, chatRoomId) {
  final db = ref.watch(driftDatabaseProvider);
  // Using the Drift DAO directly
  return db.localDraftMessagesDao
      .watchDraftForChat(chatRoomId, false)
      .map((draft) => draft);
});

final localCallLogStreamProvider = StreamProvider.family
    .autoDispose<List<LocalCallLogModel>, String>((ref, ownerId) {
  final db = ref.watch(driftDatabaseProvider);
  // Map Drift rows to Isar-compatible LocalCallLogModel using mapper
  return db.localCallLogsDao.watchCallsByUser(ownerId).map((driftRows) =>
      driftRows.map((row) => LocalCallLogModel.fromDriftRow(row)).toList());
});
