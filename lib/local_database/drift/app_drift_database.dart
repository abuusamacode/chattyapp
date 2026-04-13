// ignore_for_file: type=lint
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'dart:io';

import 'tables/all_tables.dart';
import 'daos/local_user_profile_dao.dart';
import 'daos/local_starred_messages_dao.dart';
import 'daos/local_outbox_items_dao.dart';
import 'daos/local_app_settings_dao.dart';
import 'daos/local_call_logs_dao.dart';
import 'daos/local_chat_participants_dao.dart';
import 'daos/local_auth_users_dao.dart';
import 'daos/local_subscription_plans_dao.dart';
import 'daos/local_draft_messages_dao.dart';
import 'daos/local_referral_models_dao.dart';
import 'daos/local_reward_ledgers_dao.dart';
import 'daos/local_referral_summaries_dao.dart';
import 'daos/local_messages_dao.dart';
import 'daos/local_chat_rooms_dao.dart';
import 'daos/local_group_chat_rooms_dao.dart';
import 'daos/local_group_messages_dao.dart';
import 'daos/local_notifications_dao.dart';

part 'app_drift_database.g.dart';

/// Main Drift Database class for Chattick
///
/// Manages all SQLite tables and provides access to DAOs for data operations.
/// This replaces the Isar database with Drift (maintained SQLite ORM).
///
/// Migration from Isar to Drift is necessary because:
/// - Isar is no longer maintained (NDK compatibility issues on Android)
/// - Drift is actively maintained and provides better SQLite integration
/// - Drift integrates well with Riverpod for reactive state management
@DriftDatabase(
  tables: [
    LocalUserProfiles,
    LocalStarredMessages,
    LocalOutboxItems,
    LocalAppSettingsTables,
    LocalCallLogModels,
    LocalChatParticipants,
    LocalAuthUsers,
    LocalSubscriptionPlans,
    LocalDraftMessages,
    LocalReferralModels,
    LocalRewardLedgers,
    LocalReferralSummaries,
    LocalMessages,
    LocalChatRooms,
    LocalGroupChatRooms,
    LocalGroupMessages,
    LocalNotifications,
  ],
  daos: [
    LocalUserProfileDao,
    LocalStarredMessagesDao,
    LocalOutboxItemsDao,
    LocalAppSettingsDao,
    LocalCallLogsDao,
    LocalChatParticipantsDao,
    LocalAuthUsersDao,
    LocalSubscriptionPlansDao,
    LocalDraftMessagesDao,
    LocalReferralModelsDao,
    LocalRewardLedgersDao,
    LocalReferralSummariesDao,
    LocalMessagesDao,
    LocalChatRoomsDao,
    LocalGroupChatRoomsDao,
    LocalGroupMessagesDao,
    LocalNotificationsDao,
  ],
)
class AppDriftDatabase extends _$AppDriftDatabase {
  AppDriftDatabase() : super(_openConnection());

  /// Database version for migrations
  /// Increment this value when making schema changes
  ///
  /// Version History:
  /// - Version 1: Initial schema (all tables created)
  /// - Version 2+: Future schema changes (add columns, modify tables, etc.)
  static const int databaseSchemaVersion = 2;

  @override
  int get schemaVersion => databaseSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        // Called when database is created for the first time
        onCreate: (Migrator m) async {
          await m.createAll();
          if (kDebugMode) {
            print(
                '[Drift] Database created with schema version $databaseSchemaVersion');
          }
        },
        // Called when database schema version changes
        onUpgrade: (Migrator m, int from, int to) async {
          if (kDebugMode) {
            print('[Drift] Migrating database from version $from to $to');
          }

          // Execute migrations in sequence
          for (int version = from + 1; version <= to; version++) {
            await _executeMigration(m, version);
          }

          if (kDebugMode) {
            print('[Drift] Migration completed successfully');
          }
        },
        // Called before migration (optional - for data backup/validation)
        beforeOpen: (OpeningDetails details) async {
          if (details.wasCreated) {
            if (kDebugMode) {
              print('[Drift] New database created');
            }
          } else if (details.hadUpgrade) {
            if (kDebugMode) {
              print(
                  '[Drift] Database upgraded to version ${details.versionNow}');
            }
          }

          // Enable foreign key constraints
          await enableForeignKeyConstraints();
        },
      );

  /// Execute migration for a specific version
  ///
  /// Add migration logic here when schema changes are needed.
  /// Example:
  /// ```dart
  /// if (version == 2) {
  ///   await m.addColumn(tableName, newColumn);
  /// }
  /// ```
  Future<void> _executeMigration(Migrator m, int version) async {
    switch (version) {
      case 1:
        // Version 1 is the initial schema - already handled in onCreate
        break;
      // Add future migrations here:
      // case 2:
      //   await m.addColumn(localChatRooms, localChatRooms.newColumn);
      //   break;
      // case 3:
      //   await m.alterTable(localMessages, (t) {
      //     t.add(t.newColumn);
      //   });
      //   break;
      default:
        if (kDebugMode) {
          print('[Drift] Warning: No migration defined for version $version');
        }
    }
  }

  /// Get the database file path
  /// Uses app documents directory on all platforms for persistence
  static Future<File> getDatabaseFile() async {
    final docsDir = await getApplicationDocumentsDirectory();
    return File(p.join(docsDir.path, 'chattick_main_v2.db'));
  }

  /// Open or create the database connection
  ///
  /// Returns a [LazyDatabase] that creates the SQLite file in the app documents directory.
  /// Uses native SQLite integration via sqlite3_flutter_libs.
  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      late final String dbPath;

      if (Platform.isAndroid) {
        final dbDir = await getDatabasesPath();
        dbPath = p.join(dbDir, 'chattick_main_v2.db');
      } else {
        final docDir = await getApplicationDocumentsDirectory();
        dbPath = p.join(docDir.path, 'chattick_main_v2.db');
      }

      if (kDebugMode) {
        print('[Drift] Using DB path: $dbPath');
      }

      final file = File(dbPath);
      if (!file.parent.existsSync()) {
        file.parent.createSync(recursive: true);
      }

      return NativeDatabase(file, logStatements: kDebugMode);
    });
  }

  /// Enable foreign key constraints
  /// Required for referential integrity across tables
  Future<void> enableForeignKeyConstraints() async {
    await customStatement('PRAGMA foreign_keys = ON');
  }

  /// Perform database cleanup and maintenance
  /// Called during app shutdown or as needed
  Future<void> performMaintenance() async {
    try {
      // VACUUM to reclaim unused space
      await customStatement('VACUUM');
    } catch (e) {
      print('[Drift] Maintenance error: $e');
    }
  }
}
