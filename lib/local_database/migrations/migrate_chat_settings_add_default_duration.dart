// // ignore_for_file: unused_import, unused_local_variable, dead_code, undefined_getter
// import 'package:chattik/core/logging/app_logger.dart';
// import 'package:isar_community/isar.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart';

// /// Migration to handle schema change in LocalChatSettings
// /// (adding defaultMessageDeletionDuration field)
// ///
// /// Since LocalChatSettings is a nested object in LocalChatRoomModel,
// /// we need to clear all chat room data and let it resync from Firebase.
// /// This ensures the new schema is properly loaded.
// class MigrateChatSettingsAddDefaultDuration {
//   static const String _migrationKey =
//       'migration_chat_settings_default_duration_v1_done';

//   /// Run the migration to clear and resync chat room data
//   /// Returns true if migration completed successfully, false otherwise
//   static Future<bool> run({required Isar isar}) async {
//     try {
//       final prefs = await SharedPreferences.getInstance();

//       // Check if migration already completed
//       final migrationDone = prefs.getBool(_migrationKey) ?? false;
//       if (migrationDone) {
//         AppLogger.instance.i(
//           'Migration: Chat settings schema already updated, skipping',
//         );
//         return true;
//       }

//       AppLogger.instance.i(
//         'Migration: Starting chat settings schema migration (add defaultMessageDeletionDuration)',
//       );

//       // Get count of chat rooms before clearing
//       final totalChatRooms = await isar.localChatRoomModels.count();
//       AppLogger.instance.i(
//         'Migration: Found $totalChatRooms chat rooms - clearing for resync',
//       );

//       // Clear all chat room data to force resync from Firebase
//       // This is necessary because the schema has changed (LocalChatSettings now has defaultMessageDeletionDuration)
//       await isar.writeTxn(() async {
//         await isar.localChatRoomModels.clear();
//       });

//       AppLogger.instance.i(
//         'Migration: Cleared $totalChatRooms chat rooms for schema update',
//       );

//       // Mark migration as done
//       await prefs.setBool(_migrationKey, true);

//       AppLogger.instance.i(
//         'Migration: Chat settings schema migration completed successfully',
//       );

//       return true;
//     } catch (e, st) {
//       AppLogger.instance.e(
//         'Migration: Error during chat settings schema migration: $e',
//         st,
//       );
//       return false;
//     }
//   }
// }
