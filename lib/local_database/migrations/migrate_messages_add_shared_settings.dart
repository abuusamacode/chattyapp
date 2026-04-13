// // ignore_for_file: unused_import, unused_local_variable, dead_code, undefined_getter
// import 'package:isar_community/isar.dart';
// import '../../screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// /// Migration to add per-message shared settings snapshots
// ///
// /// This migration handles existing messages that lack the per-message shared settings snapshot.
// /// According to the spec: all missing snapshots are set to all-false, wipeMessagesAfter='never'.
// /// The migration only affects local messages and does not push changes to the server.
// class MigrateMessagesAddSharedSettings {
//   static const String _migrationKey =
//       'migration_messages_shared_settings_v1_done';

//   /// Run the migration
//   /// Returns true if migration was performed, false if already completed or no messages to migrate
//   static Future<bool> run({required Isar isar}) async {
//     try {
//       final prefs = await SharedPreferences.getInstance();

//       // Check if migration was already performed
//       final alreadyDone = prefs.getBool(_migrationKey) ?? false;
//       if (alreadyDone) {
//         print(
//             '[Migration] Messages shared settings migration already completed');
//         return false;
//       }

//       // Find all messages without shared settings
//       final messagesWithoutSnapshot = await isar.localMessageModels
//           .where()
//           .findAll()
//           .then((messages) =>
//               messages.where((m) => m.sharedChatSettings == null).toList());

//       if (messagesWithoutSnapshot.isEmpty) {
//         print('[Migration] No messages need shared settings snapshot');
//         await prefs.setBool(_migrationKey, true);
//         return false;
//       }

//       print(
//           '[Migration] Found ${messagesWithoutSnapshot.length} messages without shared settings snapshot');

//       // Create default snapshot (all booleans false, wipeMessagesAfter 'never')
//       final defaultSnapshot = LocalSharedChatSettings()
//         ..wipeMessagesAfter = 'never'
//         ..screenshots = false
//         ..messageCopy = false
//         ..messageForward = false
//         ..messageSharing = false
//         ..messageExport = false
//         ..messageDeliveryStatus = false
//         ..savedMediaToGallery = false
//         ..coverMessages = false
//         ..clearMessageOffscreen = false;

//       // Process in batches to avoid transaction overload
//       const batchSize = 500;
//       for (int i = 0; i < messagesWithoutSnapshot.length; i += batchSize) {
//         final end = (i + batchSize < messagesWithoutSnapshot.length)
//             ? i + batchSize
//             : messagesWithoutSnapshot.length;
//         final batch = messagesWithoutSnapshot.sublist(i, end);

//         await isar.writeTxn(() async {
//           for (final message in batch) {
//             message.sharedChatSettings = defaultSnapshot;
//             message.sharedSettingsVersion = 1;
//             await isar.localMessageModels.put(message);
//           }
//         });

//         print(
//             '[Migration] Processed $end/${messagesWithoutSnapshot.length} messages');
//       }

//       // Mark migration as complete
//       await prefs.setBool(_migrationKey, true);

//       print(
//           '[Migration] Messages shared settings migration completed successfully');
//       return true;
//     } catch (e) {
//       print('[Migration] Error during messages shared settings migration: $e');
//       rethrow;
//     }
//   }

//   /// Reset migration flag for testing purposes only
//   static Future<void> resetMigrationFlag() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(_migrationKey);
//     print('[Migration] Reset migration flag for testing');
//   }
// }
