// // ignore_for_file: unused_import, unused_local_variable, dead_code, undefined_getter, invalid_assignment
// import 'package:chattik/core/logging/app_logger.dart';
// import 'package:isar_community/isar.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart';

// /// Migration to add deletionTimestamp field to LocalMessageModel
// /// This migration is idempotent and can be safely run multiple times
// class MigrateMessagesAddDeletionTimestamp {
//   static const String _migrationKey =
//       'migration_messages_deletion_timestamp_v1_done';

//   /// Run the migration to add deletionTimestamp to all existing messages
//   /// Returns true if migration completed successfully, false otherwise
//   static Future<bool> run({required Isar isar}) async {
//     try {
//       final prefs = await SharedPreferences.getInstance();

//       // Check if migration already completed
//       final migrationDone = prefs.getBool(_migrationKey) ?? false;
//       if (migrationDone) {
//         AppLogger.instance.i(
//           'Migration: deletionTimestamp already applied, skipping',
//         );
//         return true;
//       }

//       AppLogger.instance.i(
//         'Migration: Starting deletionTimestamp migration for messages',
//       );

//       // Get total count for logging
//       final totalMessages = await isar.localMessageModels.count();
//       AppLogger.instance.i(
//         'Migration: Found $totalMessages messages to process',
//       );

//       if (totalMessages == 0) {
//         // No messages to migrate, mark as done
//         await prefs.setBool(_migrationKey, true);
//         AppLogger.instance.i(
//           'Migration: No messages found, marking migration as complete',
//         );
//         return true;
//       }

//       // Process messages in batches for better performance
//       const batchSize = 500;
//       int processedCount = 0;
//       int offset = 0;

//       while (offset < totalMessages) {
//         await isar.writeTxn(() async {
//           final messages = await isar.localMessageModels
//               .where()
//               .offset(offset)
//               .limit(batchSize)
//               .findAll();

//           // The deletionTimestamp field is already nullable and defaults to null
//           // We just need to ensure the schema is updated
//           // No actual data modification needed since null is the desired default
//           // This is just to trigger the schema update if needed

//           // If there's any future logic to set initial deletion timestamps
//           // based on existing settings, it would go here

//           // For now, we just leave deletionTimestamp as null for existing messages
//           // Just count the messages for logging
//           processedCount += messages.length;
//           AppLogger.instance.d(
//             'Migration: Processed $processedCount / $totalMessages messages',
//           );
//         });

//         offset += batchSize;
//       }

//       // Mark migration as complete
//       await prefs.setBool(_migrationKey, true);
//       AppLogger.instance.i(
//         'Migration: deletionTimestamp migration completed successfully. '
//         'Processed $processedCount messages.',
//       );

//       return true;
//     } catch (e, stackTrace) {
//       AppLogger.instance.e(
//         'Migration: Failed to add deletionTimestamp to messages',
//         e,
//         stackTrace,
//       );
//       // Don't mark as done if failed, so it can retry next time
//       rethrow;
//     }
//   }

//   /// Reset migration flag for testing purposes
//   /// WARNING: Only use this in development/testing
//   static Future<void> resetMigrationFlag() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(_migrationKey);
//     AppLogger.instance.w(
//       'Migration: Reset deletionTimestamp migration flag',
//     );
//   }
// }
