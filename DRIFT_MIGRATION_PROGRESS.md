# Drift Database Migration Progress

## Overview

Complete migration from unmaintained Isar to actively-maintained Drift SQLite ORM. Since the app is not in production, we're doing a clean cutover without data migration.

## Phase 1: Dependencies & Setup ✅ COMPLETE

- ✅ Added `drift: ^2.30.0`, `sqlite3_flutter_libs: ^0.5.0`, `drift_dev: ^2.30.0`
- ✅ Verified build: `flutter pub get` succeeds
- ✅ Directory structure created for `/lib/local_database/drift/`

## Phase 2: Database Classes & DAOs ✅ COMPLETE

- ✅ Created 18 Drift table definitions in `all_tables.dart`
- ✅ Created `AppDriftDatabase` main database class
- ✅ Created 17 DAO classes with CRUD and reactive operations
- ✅ Build runner generated all code (60+ outputs, 0 errors)

## Phase 3: Update LocalDatabaseHelper ✅ COMPLETE

Location: `/lib/local_database/local_database_helper.dart`

- ✅ `init()` method initializes Drift AppDriftDatabase
- ✅ `database` getter provides access to Drift database
- ✅ `close()` method properly closes database
- ✅ `driftDatabaseProvider` exposes database to Riverpod
- ✅ No Isar dependencies - clean cutover
- ✅ Compiles without errors

## Phase 4: Update Service Layer ✅ COMPLETE

### ✅ Phase 6 Complete - All Screen Models Migrated

All screen-level models are now Drift-compatible:

- ✅ `LocalMessageModel` → Drift-compatible with mapper functions
- ✅ `LocalChatRoomModel` → Drift-compatible with mapper functions
- ✅ `LocalGroupMessageModel` → Drift-compatible with mapper functions
- ✅ `LocalGroupChatRoomModel` → Drift-compatible with mapper functions
- ✅ `NotificationModel` → Drift-compatible with mapper functions

**All Phase 4 blockers have been removed!** Services can now be fully migrated.

### Phase 4 Strategy: Two Tracks

**Track A: Drift-Only Services** ✅ COMPLETE

1. ✅ `OutboxProcessor` - Fully migrated
2. ✅ `LocalNotificationService` - Fully migrated
3. ✅ `LocalSubscriptionPlanService` - Already migrated
4. ✅ `ReferralSyncService` - Already migrated
   - Status: ~60% complete (main queue processing done, validation ready)
5. ✅ `LocalSubscriptionPlanService` - Already migrated to Drift
6. ✅ `ReferralSyncService` - Already migrated to Drift
7. ✅ `LocalNotificationService` - Migrated to Drift (Phase 4A complete)
8. Settings/Preferences sync services - Check if needed
9. Simple draft management - Check if needed

**Track B: Services Dependent on Screen Models** ✅ COMPLETE

1. ✅ `CallLogSyncService` - Already migrated to Drift (no Isar references)
2. ✅ `ContactSyncService` - Fully migrated to Drift
3. ✅ `SyncService` - Fully migrated to Drift (Phase 4B complete)
4. ✅ `OutboxProcessor` - Fully migrated to Drift (Phase 4B complete)
5. ✅ `GroupMemberSyncService` - Fully migrated to Drift (LocalGroupChatRoomModel and LocalUserProfile both done)
6. ✅ `ChatSettingsService` - Fully migrated to Drift
7. ✅ `LocalChatService` - Fully migrated to Drift
8. ✅ `LocalGroupChatService` - Fully migrated to Drift
9. ✅ `LocalCallLogService` - Fully migrated to Drift
10. ✅ `CallLogLocalService` - Already migrated (uses Drift)

### Services needing Drift integration (12 total)

1. `SyncService` - Main sync orchestrator
2. `OutboxProcessor` - Offline queue processing (CRITICAL) - **60% complete**
3. `ContactSyncService` - Contact synchronization
4. `CallLogSyncService` - Call log sync
5. `GroupMemberSyncService` - Group member sync
6. `SyncInitializer` - Sync startup
7. `BackgroundSyncManager` - Background task management
8. `ProfileImageSyncService` - Image sync
9. `ProfileImageCacheHelper` - Image caching
10. `WorkManagerDispatcher` - Background work dispatch
11-12. Additional sync services

### Phase 4B Status: Track B Services ✅ COMPLETE (10/10)

**OutboxProcessor** ✅ COMPLETE

- ✅ All methods migrated to Drift DAOs
- ✅ `_validateAndReconcile()` - Migrated
- ✅ `_revertLocalChange()` - Migrated
- ✅ No Isar references remaining

**SyncService** ✅ COMPLETE

- ✅ All message sync operations migrated to Drift
- ✅ Group message sync operations migrated
- ✅ Outbox item operations migrated
- ✅ No Isar references remaining

**GroupMemberSyncService** ✅ COMPLETE

- ✅ LocalGroupChatRoomModel operations migrated to Drift
- ✅ LocalUserProfile operations migrated to Drift
- ✅ No Isar references remaining

**CallLogSyncService** ✅ ALREADY MIGRATED

- ✅ Already using Drift DAOs
- ✅ No Isar references

**ContactSyncService** ✅ COMPLETE

- ✅ Fully migrated to Drift DAOs
- ✅ LocalUserProfile operations migrated
- ✅ No Isar references remaining

**ChatSettingsService** ✅ COMPLETE

- ✅ Fully migrated to Drift DAOs
- ✅ No Isar references remaining

**LocalChatService** ✅ COMPLETE

- ✅ All methods migrated to Drift DAOs
- ✅ Chat room and message operations migrated
- ✅ Starred messages operations migrated
- ✅ No Isar references remaining

**LocalGroupChatService** ✅ COMPLETE

- ✅ All methods migrated to Drift DAOs
- ✅ Group chat room and message operations migrated
- ✅ Starred messages operations migrated
- ✅ No Isar references remaining

**LocalCallLogService** ✅ COMPLETE

- ✅ All methods migrated to Drift DAOs
- ✅ Call log operations migrated
- ✅ No Isar references remaining (removed separate Isar instance)

**CallLogLocalService** ✅ ALREADY MIGRATED

- ✅ Already using Drift DAOs
- ✅ No Isar references

## Phase 5: Update Repository Layer ✅ COMPLETE

### Repositories Status

1. ✅ `AuthRepository` - User authentication - **FULLY MIGRATED**
2. ✅ `MessagesRepository` - Message operations - **FULLY MIGRATED**
3. ✅ `OfflineContactsRepository` - Contact operations - **FULLY MIGRATED**
4. ✅ `OfflineCallLogRepository` - Call log operations - **FULLY MIGRATED**
5. ✅ `DraftRepository` - Draft management - **Already using Drift**
6. ✅ `SettingsRepository` - App settings - **Already using Drift**
7. ✅ `UserRepository` - User profile operations - **Already using Drift**

### Status

**All repositories migrated:**

- ✅ `lib/app_data/repository/auth_repository.dart` - Fully migrated to Drift
- ✅ `lib/app_data/repository/messages_repository.dart` - Fully migrated to Drift
- ✅ `lib/app_data/repository/offline_contacts_repository.dart` - Fully migrated to Drift
- ✅ `lib/app_data/repository/offline_call_log_repository.dart` - Fully migrated to Drift

### Migration Details

**AuthRepository** ✅ COMPLETE

- ✅ Replaced `Isar` with `AppDriftDatabase`
- ✅ `initialize()` - Uses `getActiveAuthUser()` DAO method
- ✅ `_cacheFromFirebaseUser()` - Uses `insertAuthUser()` and `updateAuthUser()` DAO methods
- ✅ `signOutLocalOnly()` - Uses `getActiveAuthUsers()` and `updateAuthUser()` DAO methods
- ✅ Added mapper functions to `LocalAuthUser` (`fromDriftRow`, `toDriftCompanion`)
- ✅ Added `getActiveAuthUser()` and `getActiveAuthUsers()` methods to `LocalAuthUsersDao`

**MessagesRepository** ✅ COMPLETE

- ✅ Replaced `Isar` with `AppDriftDatabase`
- ✅ `watchTail()` - Uses `watchMessagesByChatRoomDesc()` DAO method
- ✅ `loadOlder()` - Uses `getMessagesBefore()` DAO method
- ✅ `watchGroupTail()` - Uses `watchMessagesByGroupIdDesc()` DAO method
- ✅ `loadGroupOlder()` - Uses `getMessagesBefore()` DAO method
- ✅ All `enqueue*` methods - Use Drift DAOs for message updates and outbox item creation
- ✅ Added `watchMessagesByChatRoomDesc()` and `getMessagesBefore()` to `LocalMessagesDao`
- ✅ Added `watchMessagesByGroupIdDesc()` and `getMessagesBefore()` to `LocalGroupMessagesDao`
- ✅ Uses Drift-generated `LocalOutboxItem` directly (no mapper needed)

**OfflineContactsRepository** ✅ COMPLETE

- ✅ Uses `LocalDatabaseHelper.database` and `LocalUserProfileDao`
- ✅ All methods use Drift DAOs (`getAllProfiles()`, `getProfileById()`, etc.)
- ✅ Uses `toContactUserModelFromDrift()` mapper for conversions
- ✅ No Isar dependencies

**OfflineCallLogRepository** ✅ COMPLETE

- ✅ Uses `LocalDatabaseHelper.database` and `LocalCallLogsDao`
- ✅ `streamCallLogs()` - Uses `watchCallsByUser()` DAO method
- ✅ `addCallLog()` - Uses `insertCallLog()` DAO method
- ✅ `finalizeCallLog()` - Uses `getCallLogById()` and `updateCallLog()` DAO methods
- ✅ `upsertRemoteLog()` - Uses `getCallLogById()`, `insertCallLog()`, and `updateCallLog()` DAO methods
- ✅ `deleteCallLog()` - Uses `deleteCallLog()` DAO method
- ✅ `clearAllCallLogs()` - Uses `deleteCallLogsByOwner()` DAO method
- ✅ Uses `LocalCallLogModel` (now Isar-independent) with mapper functions
- ✅ Fixed blocker: `LocalCallLogModel` is now standalone (no Isar annotations)

## Phase 7: Riverpod Provider Updates 🚀 IN PROGRESS

### Status

**Task 7.3: Update Provider Dependencies** ✅ COMPLETE

- ✅ Updated `messagesRepositoryProvider` - Removed `isarInstanceProvider` dependency
- ✅ Updated `localUserProfileStreamProvider` - Now uses Drift DAO
- ✅ Updated `localUserModelStreamProvider` - Now uses Drift DAO
- ✅ Updated `localChatListStreamProvider` - Now uses Drift DAO with mapper
- ✅ Updated `localMessagesStreamProvider` - Now uses Drift DAO with mapper
- ✅ Updated `localCallLogStreamProvider` - Now uses Drift DAO with mapper
- ✅ All providers use `driftDatabaseProvider` instead of Isar

**Remaining Tasks** (User handling in parallel):

- ⏳ Task 7.1: Search for Isar Stream Providers
- ⏳ Task 7.2: Update Stream Providers

### Files Modified

- ✅ `lib/app_data/repository/providers/messages_providers.dart` - Removed Isar dependency
- ✅ `lib/local_database/local_database_helper.dart` - All stream providers migrated to Drift

## Phase 8: Schema Migrations & Versioning ✅ COMPLETE

### Status

**Task 8.1: Add Schema Versioning** ✅ COMPLETE

- ✅ `schemaVersion` getter already exists in `AppDriftDatabase`
- ✅ `MigrationStrategy` implemented with `onCreate`, `onUpgrade`, and `beforeOpen`
- ✅ Initial schema version set to 1
- ✅ Version history documentation added

**Task 8.2: Create Migration Handler** ✅ COMPLETE

- ✅ Created `DriftMigrationHandler` documentation class
- ✅ Created `MIGRATION_GUIDE.md` with comprehensive migration documentation
- ✅ Migration patterns and examples documented
- ✅ Best practices documented

### Implementation Details

**Schema Versioning**:

- Current version: 1 (initial schema)
- Version increment pattern documented
- Migration execution logic implemented in `_executeMigration` method

**Migration Strategy**:

- `onCreate`: Creates all tables for new databases
- `onUpgrade`: Executes migrations sequentially from old version to new version
- `beforeOpen`: Enables foreign key constraints and logs migration events

**Migration Handler**:

- Documentation class for migration patterns
- Comprehensive guide in `MIGRATION_GUIDE.md`
- Examples for common operations (add column, alter table, etc.)

### Files Created/Modified

- ✅ `lib/local_database/drift/app_drift_database.dart` - Added `MigrationStrategy`
- ✅ `lib/local_database/drift/migrations/drift_migration_handler.dart` - Documentation class
- ✅ `lib/local_database/drift/migrations/MIGRATION_GUIDE.md` - Comprehensive migration guide

## Phase 6: Screen-Level Model Migration ✅ COMPLETE

### Models migrated to Drift

- ✅ `LocalChatRoomModel` → Drift table + DAO + mapper functions
- ✅ `LocalMessageModel` → Drift table + DAO + mapper functions
- ✅ `LocalGroupChatRoomModel` → Drift table + DAO + mapper functions
- ✅ `LocalGroupMessageModel` → Drift table + DAO + mapper functions
- ✅ `NotificationModel` → Drift table + DAO + mapper functions

### Migration Details

**Phase 6.1: LocalMessageModel**

- ✅ Removed Isar annotations (`@collection`, `@Index`)
- ✅ Converted to final fields
- ✅ Added `fromDriftRow()` mapper (handles JSON deserialization)
- ✅ Added `toDriftCompanion()` converter (handles JSON serialization)
- ✅ Updated `fromRemote()`, `copyWith()`, `toRemote()` methods

**Phase 6.2: LocalChatRoomModel**

- ✅ Removed Isar annotations and backlinks
- ✅ Converted to final fields
- ✅ Added `fromDriftRow()` mapper (deserializes chatSettings, sharedChatSettings, sharedNotification)
- ✅ Added `toDriftCompanion()` converter (serializes nested objects to JSON)
- ✅ Updated `copyWith()` method

**Phase 6.3: LocalGroupMessageModel**

- ✅ Removed Isar annotations and backlinks
- ✅ Converted to final fields
- ✅ Added `fromDriftRow()` mapper (handles deletedBy, reactions, media JSON)
- ✅ Added `toDriftCompanion()` converter (serializes complex fields)
- ✅ Updated `fromRemote()`, `copyWith()`, `toRemote()` methods

**Phase 6.4: LocalGroupChatRoomModel**

- ✅ Removed Isar annotations and backlinks
- ✅ Converted to final fields
- ✅ Added `fromDriftRow()` mapper (deserializes settings JSON)
- ✅ Added `toDriftCompanion()` converter (serializes settings to JSON)
- ✅ Removed `addMessages()` method (use DAO queries instead)
- ✅ Updated `copyWith()` method

**Phase 6.5: NotificationModel**

- ✅ Removed Isar annotations
- ✅ Converted to final fields
- ✅ Added `fromDriftRow()` mapper (converts enum strings to enums)
- ✅ Added `toDriftCompanion()` converter (converts enums to strings)
- ✅ Updated `markAsRead()` and `markAsDeleted()` to return new instances

### Impact

- ✅ **Unblocks OutboxProcessor completion** - Can now migrate validation/revert methods
- ✅ **Unblocks SyncService** - Can now migrate message sync operations
- ✅ **Unblocks GroupMemberSyncService** - Can now use LocalGroupChatRoomModel
- ✅ **Unblocks MessagesRepository** - Can now use LocalMessageModel
- ✅ **All screen-level models are Drift-compatible** - No more Isar dependencies

### Files Modified

- ✅ `lib/screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart`
- ✅ `lib/screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart`
- ✅ `lib/app_data/model/notification_model.dart`
- ✅ `lib/local_database/drift/tables/all_tables.dart` - Added LocalMessages, LocalChatRooms, LocalGroupChatRooms, LocalGroupMessages, LocalNotifications
- ✅ `lib/local_database/drift/daos/*.dart` - Added 4 new DAOs
- ✅ `lib/local_database/drift/app_drift_database.dart` - Registered new tables and DAOs

## Phase 7: Riverpod Provider Updates ✅ COMPLETE

### Status

**Task 7.3: Update Provider Dependencies** ✅ COMPLETE

- ✅ Updated `messagesRepositoryProvider` - Removed `isarInstanceProvider` dependency
- ✅ Updated all stream providers in `local_database_helper.dart` to use Drift
- ✅ All providers use `driftDatabaseProvider` instead of Isar

**Task 7.1 & 7.2: Stream Providers Migration** ✅ COMPLETE

- ✅ `localConversationListProvider` - Migrated to use Drift DAOs
- ✅ `localGroupConversationListProvider` - Migrated to use Drift DAOs
- ✅ `localCombinedConversationListProvider` - Migrated to use Drift DAOs
- ✅ `localChatRoomStreamProvider` - Uses `LocalChatService` (already migrated)
- ✅ `localGroupChatRoomStreamProvider` - Uses `LocalGroupChatService` (already migrated)
- ✅ `callLogsStreamProvider` - Uses `OfflineCallLogRepository` (already migrated)
- ✅ `offlineCallLogsStreamProvider` - Uses `OfflineCallLogRepository` (already migrated)
- ✅ All stream providers in `local_database_helper.dart` - Migrated to Drift
- ✅ All message providers in `messages_providers.dart` - Using Drift repository

### Verification

- ✅ No Isar references in provider files
- ✅ All providers use `LocalDatabaseHelper.database` or `driftDatabaseProvider`
- ✅ All stream providers use Drift DAO watch methods
- ✅ All providers properly map Drift rows to models using mappers

### Files Modified

- ✅ `lib/app_data/repository/providers/messages_providers.dart` - Removed Isar dependency
- ✅ `lib/local_database/local_database_helper.dart` - All stream providers migrated to Drift

## Phase 8: Schema Migrations & Versioning ✅ COMPLETE

### Status

**Task 8.1: Add Schema Versioning** ✅ COMPLETE

- ✅ `schemaVersion` getter implemented
- ✅ `MigrationStrategy` with `onCreate`, `onUpgrade`, and `beforeOpen`
- ✅ Initial schema version set to 1
- ✅ Version history documentation added

**Task 8.2: Create Migration Handler** ✅ COMPLETE

- ✅ Created `DriftMigrationHandler` documentation class
- ✅ Created `MIGRATION_GUIDE.md` with comprehensive migration documentation
- ✅ Migration patterns and examples documented

### Implementation Details

- Current schema version: 1 (initial schema)
- Migration execution logic in `_executeMigration` method
- Foreign key constraints enabled in `beforeOpen`
- Comprehensive migration guide created

### Files Created/Modified

- ✅ `lib/local_database/drift/app_drift_database.dart` - Added `MigrationStrategy`
- ✅ `lib/local_database/drift/migrations/drift_migration_handler.dart` - Documentation class
- ✅ `lib/local_database/drift/migrations/MIGRATION_GUIDE.md` - Comprehensive migration guide

## Phase 9: Comprehensive Testing ⏳ PENDING

Unit tests for DAOs, integration tests for services, end-to-end testing.

## Phase 10: Cleanup & Dependencies ✅ COMPLETE

### Status

**Service Files Migration** ✅ COMPLETE

- ✅ All 5 critical service files migrated from Isar to Drift
- ✅ `chat_service.dart` - 5 Isar references removed
- ✅ `message_starring_service.dart` - 11 Isar references removed
- ✅ `message_pinning_service.dart` - Already migrated
- ✅ `auth_gate.dart` - Already migrated
- ✅ `conversation_screen.dart` - Already migrated

**Model Cleanup** ✅ COMPLETE

- ✅ Removed Isar annotations from all 10 model files in `lib/app_data/local/isar_models/`
- ✅ Removed Isar annotations from `lib/app_data/data_models/call_log_model.dart`
- ✅ Deleted all 9 Isar-generated `.g.dart` files
- ✅ Fixed nullable `isarId` handling in mappers

**Dependencies Cleanup** ✅ COMPLETE

- ✅ Removed `isar_community_flutter_libs: ^3.3.0` from `pubspec.yaml`
- ✅ Removed `isar_community: ^3.3.0` from `pubspec.yaml`
- ✅ Removed `isar_community_generator: ^3.3.0` from dev dependencies
- ✅ Run `flutter pub get` successfully

**Additional Fixes** ✅ COMPLETE

- ✅ Fixed `CallLog` model (removed Isar annotations)
- ✅ Fixed `call_log_providers.dart` (added missing imports, updated comment)
- ✅ Verified `CallStateMachine` has no Isar references

**The codebase is now completely free of Isar dependencies!**

**See `PHASE_10_CLEANUP_STATUS.md` for detailed status report.**

## Compilation Status

- ✅ LocalDatabaseHelper: No errors
- ✅ All Drift DAOs: No errors (17 DAOs total)
- ✅ AppDriftDatabase: No errors
- ✅ All screen-level models: No errors (Drift-compatible)
- ✅ NotificationModel: No errors (Drift-compatible)
- ✅ OutboxProcessor: Fully migrated to Drift (Phase 4B complete)
- ✅ SyncService: Fully migrated to Drift (Phase 4B complete)
- 🟡 GroupMemberSyncService: LocalGroupChatRoomModel migrated, LocalUserProfile blocked
- ✅ CallLogSyncService: Already migrated to Drift
- ✅ ContactSyncService: Fully migrated to Drift
- ✅ LocalChatService: Fully migrated to Drift
- ✅ LocalGroupChatService: Fully migrated to Drift
- ✅ LocalCallLogService: Fully migrated to Drift
- ✅ CallLogLocalService: Already migrated (uses Drift)

## Pattern for Service Updates

```dart
// Old Isar pattern:
final isar = LocalDatabaseHelper.isar;
final items = await isar.localOutboxItems.where().findAll();
await isar.writeTxn(() async {
  await isar.localOutboxItems.delete(item.isarId);
});

// New Drift pattern:
final db = LocalDatabaseHelper.database;
final items = await db.localOutboxItemsDao.getPendingItems();
await db.localOutboxItemsDao.deleteItem(item.isarId);
```

## Next Steps (Recommended)

1. ✅ **Phase 6**: COMPLETE - All screen-level models migrated
2. ✅ **Phase 4B (Track B)**: COMPLETE (10/10 services)
   - ✅ OutboxProcessor: Fully migrated
   - ✅ SyncService: Fully migrated
   - ✅ CallLogSyncService: Already migrated
   - ✅ GroupMemberSyncService: Fully migrated
   - ✅ ContactSyncService: Fully migrated
   - ✅ ChatSettingsService: Fully migrated
   - ✅ LocalChatService: Fully migrated
   - ✅ LocalGroupChatService: Fully migrated
   - ✅ LocalCallLogService: Fully migrated
   - ✅ CallLogLocalService: Already migrated
3. ✅ **Phase 4**: COMPLETE - All services migrated (including GroupCache, ReportService, LogoutManager, JanitorService, and image models)
4. ✅ **Phase 5**: COMPLETE - All repositories migrated
5. **Phase 7**: Riverpod Provider Updates
6. **Phase 8**: Schema Migrations & Versioning
7. **Phase 9**: Comprehensive Testing
8. **Phase 10**: Cleanup & Dependencies

## Files Modified

- ✅ `/lib/local_database/local_database_helper.dart` - Phase 3 complete
- ✅ `/lib/local_database/drift/app_drift_database.dart` - Phase 2b + Phase 6 complete
- ✅ `/lib/local_database/drift/tables/all_tables.dart` - Phase 2a + Phase 6 complete (18 tables)
- ✅ `/lib/local_database/drift/daos/*.dart` - 17 DAOs complete (Phase 2b + Phase 6)
- ✅ `/lib/screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart` - Phase 6.1 & 6.2 complete
- ✅ `/lib/screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart` - Phase 6.3 & 6.4 complete
- ✅ `/lib/app_data/model/notification_model.dart` - Phase 6.5 complete
- ✅ `/lib/app_data/service/sync/outbox_processor.dart` - Phase 4B complete
- ✅ `/lib/app_data/service/sync/sync_service.dart` - Phase 4B complete
- ✅ `/lib/app_data/service/sync/group_member_sync_service.dart` - Phase 4B complete
- ✅ `/lib/app_data/service/sync/contact_sync_service.dart` - Phase 4B complete
- ✅ `/lib/app_data/service/sync/call_log_sync_service.dart` - Already migrated
- ✅ `/lib/screens/dashboard/chats/chat/service/chat_settings_service.dart` - Phase 4B complete
- ✅ `/lib/screens/dashboard/chats/chat/local_database/service/local_chat_service.dart` - Phase 4B complete
- ✅ `/lib/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart` - Phase 4B complete
- ✅ `/lib/app_data/service/call/local_call_log_service.dart` - Phase 4B complete
- ✅ `/lib/app_data/service/call/call_log_local_service.dart` - Already migrated (uses Drift)
- ✅ `/lib/app_data/service/call/util/group_cache.dart` - Already migrated (uses Drift)
- ✅ `/lib/app_data/repository/auth_repository.dart` - Phase 5 complete
- ✅ `/lib/app_data/repository/messages_repository.dart` - Phase 5 complete
- ✅ `/lib/app_data/repository/offline_contacts_repository.dart` - Phase 5 complete
- ✅ `/lib/app_data/repository/offline_call_log_repository.dart` - Phase 5 complete
- ✅ `/lib/app_data/local/isar_models/local_auth_user.dart` - Added mapper functions
- ✅ `/lib/app_data/local/isar_models/local_call_log_model.dart` - Removed Isar annotations (now standalone)
- ✅ `/lib/local_database/drift/daos/local_auth_users_dao.dart` - Added getActiveAuthUser methods
- ✅ `/lib/local_database/drift/daos/local_messages_dao.dart` - Added watchMessagesByChatRoomDesc and getMessagesBefore
- ✅ `/lib/local_database/drift/daos/local_group_messages_dao.dart` - Added watchMessagesByGroupIdDesc and getMessagesBefore
- ✅ `/lib/app_data/service/report/report_service.dart` - Already migrated (uses Drift)
- ✅ `/lib/app_data/service/auth/logout_manager.dart` - Already migrated (uses Drift)
- ✅ `/lib/app_data/service/storage/janitor_service.dart` - No Isar usage
- ✅ `/lib/app_data/model/user_custom_variables.dart` - GroupImageModel, GroupCoverImageModel, ProfileImageModel migrated
- ✅ `/lib/local_database/drift/tables/all_tables.dart` - Added `groupImageLocalPath` to LocalGroupChatRooms table
- ✅ `/lib/app_data/repository/auth_repository.dart` - Phase 5 complete
- ✅ `/lib/app_data/repository/messages_repository.dart` - Phase 5 complete
- ✅ `/lib/app_data/repository/offline_contacts_repository.dart` - Phase 5 complete
- ✅ `/lib/app_data/repository/offline_call_log_repository.dart` - Phase 5 complete
- ✅ `/lib/app_data/local/isar_models/local_auth_user.dart` - Added mapper functions
- ✅ `/lib/app_data/local/isar_models/local_call_log_model.dart` - Removed Isar annotations (now standalone)
- ✅ `/lib/local_database/drift/daos/local_auth_users_dao.dart` - Added getActiveAuthUser methods
- ✅ `/lib/local_database/drift/daos/local_messages_dao.dart` - Added watchMessagesByChatRoomDesc and getMessagesBefore
- ✅ `/lib/local_database/drift/daos/local_group_messages_dao.dart` - Added watchMessagesByGroupIdDesc and getMessagesBefore

## Timeline

- Phases 1-3: ✅ Complete
- Phase 6: ✅ Complete (All screen-level models migrated)
- Phase 4A (Track A): ✅ Complete (LocalNotificationService, LocalSubscriptionPlanService, ReferralSyncService, OutboxProcessor)
- Phase 4B (Track B): ✅ Complete (10/10 services fully migrated)
  - ✅ OutboxProcessor: Fully migrated
  - ✅ SyncService: Fully migrated
  - ✅ CallLogSyncService: Already migrated
  - ✅ GroupMemberSyncService: Fully migrated
  - ✅ ContactSyncService: Fully migrated
  - ✅ ChatSettingsService: Fully migrated
  - ✅ LocalChatService: Fully migrated
- Phase 4: ✅ COMPLETE (All services migrated)
  - ✅ LocalGroupChatService: Fully migrated
  - ✅ LocalCallLogService: Fully migrated
  - ✅ CallLogLocalService: Already migrated (uses Drift)
  - ✅ JanitorService: No Isar usage (file cleanup only)
  - ✅ ReportService: Already migrated (uses Drift)
  - ✅ LogoutManager: Already migrated (uses Drift)
  - ✅ GroupCache: Already migrated (uses Drift)
  - ✅ GroupImageModel: Migrated to use Drift
  - ✅ GroupCoverImageModel: Migrated to use Drift
  - ✅ ProfileImageModel: Migrated to use Drift
  - ✅ Added `groupImageLocalPath` field to Drift table `LocalGroupChatRooms`
- Phase 4: ✅ COMPLETE (All services, models, and utilities migrated)
- Phase 5: ✅ COMPLETE (All repositories migrated)
- Phases 7-10: ⏳ Pending (Estimated 2-3 days)
- **Total**: 2-3 days remaining (Phases 1-5 complete, remaining phases are cleanup and testing)
