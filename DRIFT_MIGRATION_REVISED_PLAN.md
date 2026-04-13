# Isar to Drift Database Migration - Revised Comprehensive Plan

## Executive Summary

This document provides a **revised and comprehensive** migration plan from Isar to Drift database. The original plan has been reviewed and enhanced to ensure:

1. **100% functionality preservation** - All features must work identically
2. **Proper dependency sequencing** - Critical blockers identified and resolved
3. **Complete coverage** - All layers (models, services, repositories, providers) addressed
4. **No data migration** - Clean cutover since app is not in production

## Current Status Assessment

### ✅ Completed Phases

**Phase 1: Dependencies & Setup** ✅

- Drift packages added (`drift: ^2.30.0`, `sqlite3_flutter_libs: ^0.5.0`, `drift_dev: ^2.30.0`)
- Directory structure: `/lib/local_database/drift/`
- Build verification successful

**Phase 2: Database Infrastructure** ✅

- **16 Drift tables** created in `all_tables.dart`:
  1. LocalUserProfiles
  2. LocalStarredMessages
  3. LocalOutboxItems
  4. LocalAppSettingsTables
  5. LocalCallLogModels
  6. LocalChatParticipants
  7. LocalAuthUsers
  8. LocalSubscriptionPlans
  9. LocalDraftMessages
  10. LocalReferralModels
  11. LocalRewardLedgers
  12. LocalReferralSummaries
  13. LocalMessages ✅ (table exists)
  14. LocalChatRooms ✅ (table exists)
  15. LocalGroupChatRooms ✅ (table exists)
  16. LocalGroupMessages ✅ (table exists)

- **16 DAOs** created with full CRUD operations
- Build runner generated 622+ outputs with 0 errors

**Phase 3: LocalDatabaseHelper** ✅

- Migrated to use `AppDriftDatabase`
- `database` getter provides Drift access
- `driftDatabaseProvider` for Riverpod
- No Isar dependencies in helper

### 🚀 In Progress

**Phase 4: Service Layer** (Partial)

- ✅ `CallLogSyncService`: 100% complete
- 🟡 `OutboxProcessor`: 60% complete (main queue processing done, validation methods blocked)

### ⏳ Pending

- **Screen-level models** still use Isar annotations (CRITICAL BLOCKER)
- **Most services** still using Isar directly
- **All repositories** still using Isar
- **Riverpod providers** still using Isar streams
- **NotificationModel** needs Drift table + DAO creation

## Critical Insight: Drift Tables Already Exist

**Important Discovery**: The Drift **tables** for screen-level models (`LocalMessages`, `LocalChatRooms`, `LocalGroupChatRooms`, `LocalGroupMessages`) already exist. The issue is that the **model classes** themselves still use Isar `@collection` annotations.

**Solution**: Create Drift-compatible model classes (without Isar annotations) and use mapper functions to convert between Drift rows and model instances.

## Revised Migration Phases

### Phase 4: Service Layer Migration (Revised)

#### Phase 4A: Drift-Only Services (No Screen Model Dependencies)

**Status**: 1 of 8 services complete

**Services to migrate** (can proceed immediately):

1. ✅ `CallLogSyncService` - **COMPLETE**
2. ⏳ `BackgroundSyncManager` - Uses `LocalAppSettings` (Drift ready)
   - File: `lib/app_data/service/sync/background_sync_manager.dart`
   - Replace `LocalDatabaseHelper.isar.localAppSettings` with `db.localAppSettingsDao`
3. ⏳ `SyncInitializer` - Uses `LocalAppSettings` (Drift ready)
   - File: `lib/app_data/service/sync/sync_initializer.dart`
   - Replace Isar queries with DAO methods
4. ⏳ `LocalSubscriptionPlanService` - Uses `LocalSubscriptionPlans` (Drift ready)
   - File: `lib/app_data/service/subscription/local_subscription_plan_service.dart`
   - Update all Isar operations to use `localSubscriptionPlansDao`
5. ⏳ `ReferralSyncService` / `ReferralService` - Uses referral tables (Drift ready)
   - Files: `lib/app_data/service/referral/referral_sync_service.dart`, `referral_service.dart`
   - Uses `LocalReferralModels`, `LocalRewardLedgers`, `LocalReferralSummaries`
6. ⏳ `ProfileImageSyncService` / `ProfileImageCacheHelper` - Uses `LocalUserProfiles` (Drift ready)
   - Files: `lib/app_data/service/sync/profile_image_sync_service.dart`, `profile_image_cache_helper.dart`
   - Replace Isar with `localUserProfileDao`
7. ⏳ `JanitorService` - Uses `LocalUserProfiles` (Drift ready)
   - File: `lib/app_data/service/storage/janitor_service.dart`
   - Update user profile cleanup to use Drift DAO

**Migration Pattern**:

```dart
// OLD
final isar = LocalDatabaseHelper.isar;
final settings = await isar.localAppSettings.where().findFirst();
await isar.writeTxn(() async {
  await isar.localAppSettings.put(settings);
});

// NEW
final db = LocalDatabaseHelper.database;
final settings = await db.localAppSettingsDao.getSettings();
await db.localAppSettingsDao.updateSettings(settings);
```

#### Phase 4B: Screen-Model-Dependent Services (Blocked by Phase 6)

**Status**: Blocked until Phase 6 completes

**Services requiring Phase 6**:

1. 🟡 `OutboxProcessor` - **60% complete**, remaining 40% blocked
   - File: `lib/app_data/service/sync/outbox_processor.dart`
   - Blocked methods: `_validateAndReconcile()`, `_revertLocalChange()`
   - Uses: `LocalMessageModel`, `LocalGroupMessageModel`

2. ⏳ `SyncService` - Main sync orchestrator
   - File: `lib/app_data/service/sync/sync_service.dart`
   - Uses: `LocalOutboxItems` (Drift ready) but depends on other services

3. ⏳ `ContactSyncService` - Contact synchronization
   - File: `lib/app_data/service/sync/contact_sync_service.dart`
   - Uses: `LocalUserProfiles` (Drift ready) but may have screen dependencies

4. ⏳ `GroupMemberSyncService` - Group member sync
   - File: `lib/app_data/service/sync/group_member_sync_service.dart`
   - Uses: `LocalGroupChatRoomModel` (blocked by Phase 6)

5. ⏳ `MessageSyncService` - Message sync (if exists)
   - Uses: `LocalMessageModel` (blocked by Phase 6)

6. ⏳ `ChatRoomSyncService` - Chat room sync (if exists)
   - Uses: `LocalChatRoomModel` (blocked by Phase 6)

### Phase 5: Repository Layer Migration

**Repositories to migrate**:

1. ⏳ `AuthRepository`
   - File: `lib/app_data/repository/auth_repository.dart`
   - Uses: `LocalAuthUsers` (Drift ready)
   - Replace `LocalDatabaseHelper.isar` with `LocalDatabaseHelper.database`
   - Use `localAuthUsersDao` methods

2. 🔴 `MessagesRepository` - **CRITICAL, BLOCKED BY PHASE 6**
   - File: `lib/app_data/repository/messages_repository.dart`
   - Uses: `LocalMessageModel`, `LocalGroupMessageModel` (blocked)
   - **Key Issue**: `messagesRepositoryProvider` uses `isarInstanceProvider` - needs replacement

3. ✅ `DraftRepository` - Drift ready
   - File: `lib/app_data/repository/draft_repository.dart`
   - Uses: `LocalDraftMessages` (Drift ready)

4. ✅ `SettingsRepository` - Drift ready (if exists)
   - Uses: `LocalAppSettings` (Drift ready)

5. ✅ `UserRepository` - Drift ready (if exists)
   - Uses: `LocalUserProfiles` (Drift ready)

6. ⏳ `OfflineCallLogRepository`
   - File: `lib/app_data/repository/offline_call_log_repository.dart`
   - Uses: `LocalCallLogModel` (Drift table ready, but model class still Isar)

7. ⏳ `OfflineContactsRepository`
   - File: `lib/app_data/repository/offline_contacts_repository.dart`
   - Uses: `LocalUserProfiles` (Drift ready)

### Phase 6: Screen-Level Model Migration 🔴 CRITICAL PATH

**Critical Insight**: Drift tables already exist. We need to:

1. Create Drift-compatible model classes (remove Isar annotations)
2. Create mapper functions (Drift row ↔ Model instance)
3. Update all screen code to use Drift models
4. Replace Isar backlinks with DAO queries

#### 6.1 LocalMessageModel Migration

**Location**: `lib/screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart` (lines 64-480)

**Drift Table**: `LocalMessages` ✅ (exists)
**DAO**: `LocalMessagesDao` ✅ (exists)

**Action Items**:

1. Create new `LocalMessageModel` class **without** `@collection` annotation
2. Remove `Id isarId = Isar.autoIncrement;` → Use `int? isarId;`
3. Remove `final chatRoom = IsarLink<LocalChatRoomModel>();` → Use DAO queries instead
4. Create mapper: `LocalMessageModel.fromDriftRow(LocalMessagesData row)`
5. Create converter: `LocalMessagesCompanion toDriftCompanion()`
6. Handle JSON fields: `mediaJson`, `sharedChatSettingsJson`, `deletedByJson`
7. Update all screen services to use `LocalMessagesDao` + mapper

**Model Structure**:

```dart
// NEW Drift-compatible model (no Isar annotations)
class LocalMessageModel {
  final int? isarId;
  final String messageId;
  final String chatRoomId;
  final String message;
  final String type;
  final String senderId;
  final String receiverId;
  final String status;
  final List<String> deletedBy;
  final DateTime timestamp;
  final bool isPinned;
  final bool isStarred;
  final int? deletionTimestamp;
  final bool isSynced;
  final int version;
  final DateTime updatedAt;
  // ... reply fields, media, reactions, etc.

  // Mapper from Drift row
  factory LocalMessageModel.fromDriftRow(LocalMessagesData row) {
    return LocalMessageModel(
      isarId: row.isarId,
      messageId: row.messageId,
      chatRoomId: row.chatRoomId,
      message: row.message,
      // ... map all fields
      deletedBy: jsonDecode(row.deletedByJson) as List<dynamic>)
          .map((e) => e.toString()).toList(),
      media: row.mediaJson != null
          ? MediaModel.fromJson(jsonDecode(row.mediaJson))
          : null,
      // ... handle all JSON fields
    );
  }

  // Convert to Drift companion for insert/update
  LocalMessagesCompanion toDriftCompanion() {
    return LocalMessagesCompanion.insert(
      messageId: messageId,
      chatRoomId: chatRoomId,
      message: message,
      // ... all fields
      deletedByJson: Value(jsonEncode(deletedBy)),
      mediaJson: media != null ? Value(jsonEncode(media.toJson())) : const Value.absent(),
      // ...
    );
  }
}
```

#### 6.2 LocalChatRoomModel Migration

**Location**: `lib/screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart` (lines 7-62)

**Drift Table**: `LocalChatRooms` ✅ (exists)
**DAO**: `LocalChatRoomsDao` ✅ (exists)

**Action Items**:

1. Create new `LocalChatRoomModel` class without Isar annotations
2. Remove `IsarLinks<LocalMessageModel>()` backlink
3. Create mapper for nested objects:
   - `chatSettingsJson` → `LocalChatSettings`
   - `sharedChatSettingsJson` → `LocalSharedChatSettings`
   - `sharedNotificationJson` → `LocalSharedNotificationSettings`
4. Create mapper and converter methods
5. Update all screen services

#### 6.3 LocalGroupMessageModel Migration

**Location**: `lib/screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart` (lines 206+)

**Drift Table**: `LocalGroupMessages` ✅ (exists)
**DAO**: `LocalGroupMessagesDao` ✅ (exists)

**Action Items**: Same pattern as `LocalMessageModel`

#### 6.4 LocalGroupChatRoomModel Migration

**Location**: `lib/screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart` (lines 14-205)

**Drift Table**: `LocalGroupChatRooms` ✅ (exists)
**DAO**: `LocalGroupChatRoomsDao` ✅ (exists)

**Action Items**: Same pattern as `LocalChatRoomModel`

#### 6.5 NotificationModel Migration

**Location**: `lib/app_data/model/notification_model.dart`

**Drift Table**: ❌ **NEEDS CREATION**
**DAO**: ❌ **NEEDS CREATION**

**Action Items**:

1. **Create `LocalNotifications` table** in `lib/local_database/drift/tables/all_tables.dart`:

   ```dart
   class LocalNotifications extends Table {
     IntColumn get isarId => integer().autoIncrement()();
     TextColumn get notificationId => text().unique()();
     TextColumn get title => text()();
     TextColumn get body => text()();
     TextColumn get imageUrl => text().nullable()();
     TextColumn get category => text()(); // enum as string
     TextColumn get type => text()(); // enum as string
     DateTimeColumn get timestamp => dateTime()();
     BoolColumn get isRead => boolean().withDefault(const Constant(false))();
     BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
     TextColumn get navigationRoute => text().nullable()();
     TextColumn get navigationData => text().nullable()(); // JSON
     TextColumn get senderId => text().nullable()();
     TextColumn get senderName => text().nullable()();
     TextColumn get senderImageUrl => text().nullable()();
     TextColumn get actionData => text().nullable()(); // JSON
     // ... add indexes
   }
   ```

2. **Create `LocalNotificationsDao`** in `lib/local_database/drift/daos/local_notifications_dao.dart`
3. **Add to `AppDriftDatabase`** (table + DAO)
4. **Create Drift-compatible `NotificationModel`** class
5. **Create mapper functions**
6. **Update `LocalNotificationService`** to use Drift

### Phase 7: Riverpod Provider Updates

**Providers to migrate**:

1. 🔴 `messagesRepositoryProvider` - **CRITICAL**
   - File: `lib/app_data/repository/providers/messages_providers.dart`
   - **Issue**: Uses `isarInstanceProvider` (needs to be found and removed)
   - Replace with `driftDatabaseProvider`

2. ⏳ `tailMessagesProvider` - Stream provider for messages
   - Update to use `LocalMessagesDao.watchMessagesByChatRoom()`

3. ⏳ `loadOlderMessagesProvider` - Future provider for pagination
   - Update to use `LocalMessagesDao.getMessagesBefore()`

4. ⏳ `groupTailMessagesProvider` - Group messages stream
   - Update to use `LocalGroupMessagesDao.watchMessagesByGroup()`

5. ⏳ `loadGroupOlderMessagesProvider` - Group pagination
   - Update to use `LocalGroupMessagesDao.getMessagesBefore()`

6. ⏳ `localChatListStreamProvider` - Chat room list
   - File: `lib/local_database/local_database_helper.dart`
   - Update to use `LocalChatRoomsDao.watchAllChatRooms()`

7. ⏳ `localMessagesStreamProvider` - Messages stream
   - Update to use `LocalMessagesDao.watchMessagesByChatRoom()`

8. ⏳ `localUserProfileStreamProvider` - User profile stream
   - Update to use `LocalUserProfileDao.watchUserProfile()`

9. ⏳ `localUserModelStreamProvider` - User model stream
   - Update to use `LocalUserProfileDao.watchUserProfile()`

10. ✅ `offlineCallLogsStreamProvider` - Already using Drift
11. ✅ `localDraftStreamProvider` - Already using Drift

12. ⏳ All conversation/chat screen providers using Isar streams
    - `lib/screens/dashboard/chats/conversations/provider/local_conversation_provider.dart`
    - `lib/screens/dashboard/chats/chat/local_database/provider/local_chat_room_stream_provider.dart`
    - Other screen-level providers

**Migration Pattern**:

```dart
// OLD (Isar stream)
final messagesStream = isar.localMessageModels
    .filter()
    .chatRoomIdEqualTo(chatRoomId)
    .watch(fireImmediately: true);

// NEW (Drift stream)
final db = ref.watch(driftDatabaseProvider);
final messagesStream = db.localMessagesDao
    .watchMessagesByChatRoom(chatRoomId)
    .map((rows) => rows.map((r) => LocalMessageModel.fromDriftRow(r)).toList());
```

### Phase 8: Screen Services Migration

**Screen-level services using Isar**:

1. 🔴 `LocalChatService` - **EXTENSIVE USAGE**
   - File: `lib/screens/dashboard/chats/chat/local_database/service/local_chat_service.dart`
   - **142+ Isar references** - Major migration effort
   - Uses: `LocalChatRoomModel`, `LocalMessageModel`

2. 🔴 `LocalGroupChatService` - **EXTENSIVE USAGE**
   - File: `lib/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart`
   - **50+ Isar references** - Major migration effort
   - Uses: `LocalGroupChatRoomModel`, `LocalGroupMessageModel`

3. ⏳ `ChatService` - Chat operations
   - File: `lib/screens/dashboard/chats/chat/service/chat_service.dart`
   - Uses: `LocalMessageModel` queries

4. ⏳ `MessageStarringService` - Star/unstar messages
   - File: `lib/screens/dashboard/chats/chat/service/message_starring_service.dart`
   - Uses: Isar for starred messages

5. ⏳ `MessagePinningService` - Pin/unpin messages
   - File: `lib/screens/dashboard/chats/chat/service/message_pinning_service.dart`
   - Uses: Isar for pinned messages

6. ⏳ `ChatSettingsService` - Chat room settings
   - File: `lib/screens/dashboard/chats/chat/service/chat_settings_service.dart`
   - Uses: Isar for chat room settings

7. ⏳ `LocalConversationProvider` - Conversation list
   - File: `lib/screens/dashboard/chats/conversations/provider/local_conversation_provider.dart`
   - Uses: Isar for conversation queries

### Phase 9: Additional Services & Utilities

**Other services with Isar usage**:

1. ⏳ `LocalCallLogService` - Separate Isar instance
   - File: `lib/app_data/service/call/local_call_log_service.dart`
   - Uses separate Isar database - needs migration to Drift

2. ⏳ `CallLogLocalService` - Call log operations
   - File: `lib/app_data/service/call/call_log_local_service.dart`
   - Uses Isar - needs migration

3. ⏳ `ReportService` - User reporting
   - File: `lib/app_data/service/report/report_service.dart`
   - Uses Isar for user profiles

4. ⏳ `UserCustomVariables` - User custom data
   - File: `lib/app_data/model/user_custom_variables.dart`
   - Uses Isar for user profiles

5. ⏳ `AuthService` - Authentication
   - File: `lib/screens/auth/service/auth_service.dart`
   - Uses Isar for user profiles

6. ⏳ `AuthGate` - Auth routing
   - File: `lib/screens/auth/auth_gate.dart`
   - Uses Isar for user profiles

7. ⏳ `GroupCache` - Group caching utility
   - File: `lib/app_data/service/call/util/group_cache.dart`
   - Uses Isar for group chat rooms

### Phase 10: Schema Migrations & Versioning

**Action Items**:

1. Set up Drift schema versioning in `AppDriftDatabase`
2. Create migration handlers for future schema changes
3. Document migration process
4. Test schema version upgrades

**Current Status**: `databaseSchemaVersion = 1` in `AppDriftDatabase`

**Implementation**:

```dart
@override
MigrationStrategy get migration => MigrationStrategy(
  onCreate: (Migrator m) async {
    await m.createAll();
  },
  onUpgrade: (Migrator m, int from, int to) async {
    // Handle schema upgrades
    if (from < 2) {
      // Migration logic for version 2
    }
  },
);
```

### Phase 11: Remove Isar Dependencies

**Cleanup Tasks**:

1. **Find and remove `isarInstanceProvider`** definition
2. Remove `isar_community` from `pubspec.yaml`
3. Remove all Isar model files:
   - `lib/app_data/local/isar_models/*.dart`
   - Screen-level Isar models
4. Remove Isar imports across codebase
5. Remove Isar-generated `.g.dart` files
6. Run `flutter pub get` and verify build
7. Remove Isar migration files (if any)

### Phase 12: Comprehensive Testing

**Testing Requirements**:

1. **Unit Tests**:
   - All DAO methods
   - Mapper functions (Drift row ↔ Model)
   - Service methods using Drift

2. **Integration Tests**:
   - Service layer with Drift
   - Repository layer with Drift
   - Sync system end-to-end

3. **Screen Tests**:
   - Chat screen functionality
   - Group chat functionality
   - Message operations (send, receive, star, pin, delete)
   - Chat room operations

4. **Offline-First Tests**:
   - Sync queue processing
   - Offline message storage
   - Conflict resolution

5. **Performance Tests**:
   - Query performance (compare with Isar baseline)
   - Stream performance
   - Large dataset handling

## Dependency Graph & Sequencing

```
Phase 4A (Drift-only services)
  ↓ (can proceed in parallel)
Phase 6 (Screen models) ← CRITICAL PATH
  ↓ (unblocks)
Phase 4B (Screen-model services)
Phase 5 (Repositories)
Phase 7 (Providers)
Phase 8 (Screen services)
  ↓
Phase 9 (Additional services)
Phase 10 (Schema) ← can proceed anytime
  ↓
Phase 11 (Cleanup) ← requires all phases
Phase 12 (Testing) ← should be incremental
```

## Files Requiring Migration

### Critical Path (Phase 6)

- `lib/screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart`
- `lib/screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart`
- `lib/app_data/model/notification_model.dart` (needs table + DAO)

### High-Impact Services

- `lib/app_data/service/sync/outbox_processor.dart` (40% remaining)
- `lib/app_data/service/sync/sync_service.dart`
- `lib/screens/dashboard/chats/chat/local_database/service/local_chat_service.dart` (142+ references)
- `lib/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart` (50+ references)

### Repositories

- `lib/app_data/repository/messages_repository.dart`
- `lib/app_data/repository/auth_repository.dart`
- `lib/app_data/repository/offline_call_log_repository.dart`

### Providers

- `lib/app_data/repository/providers/messages_providers.dart`
- `lib/screens/dashboard/chats/conversations/provider/local_conversation_provider.dart`
- All screen providers using Isar streams

## Migration Patterns Reference

### Service Migration

```dart
// OLD
final isar = LocalDatabaseHelper.isar;
final items = await isar.localOutboxItems.where().findAll();
await isar.writeTxn(() async {
  await isar.localOutboxItems.delete(item.isarId);
});

// NEW
final db = LocalDatabaseHelper.database;
final items = await db.localOutboxItemsDao.getPendingItems();
await db.localOutboxItemsDao.deleteItem(item.isarId);
```

### Model Migration

```dart
// OLD (Isar)
@collection
class LocalMessageModel {
  Id isarId = Isar.autoIncrement;
  late String messageId;
  final chatRoom = IsarLink<LocalChatRoomModel>();
}

// NEW (Drift-compatible)
class LocalMessageModel {
  final int? isarId;
  final String messageId;
  // No backlink - use DAO queries

  factory LocalMessageModel.fromDriftRow(LocalMessagesData row) {
    return LocalMessageModel(
      isarId: row.isarId,
      messageId: row.messageId,
      // ... map all fields, deserialize JSON
    );
  }

  LocalMessagesCompanion toDriftCompanion() {
    return LocalMessagesCompanion.insert(
      messageId: messageId,
      // ... all fields, serialize JSON
    );
  }
}
```

### Provider Migration

```dart
// OLD
final messagesStream = isar.localMessageModels
    .filter()
    .chatRoomIdEqualTo(chatRoomId)
    .watch(fireImmediately: true);

// NEW
final db = ref.watch(driftDatabaseProvider);
final messagesStream = db.localMessagesDao
    .watchMessagesByChatRoom(chatRoomId)
    .map((rows) => rows.map((r) => LocalMessageModel.fromDriftRow(r)).toList());
```

## Estimated Timeline

- **Phase 4A**: 1-2 days (7 remaining services)
- **Phase 6**: 3-4 days (5 models, most critical)
- **Phase 4B**: 1-2 days (6 services)
- **Phase 5**: 1-2 days (7 repositories)
- **Phase 7**: 1-2 days (12+ providers)
- **Phase 8**: 2-3 days (7 screen services)
- **Phase 9**: 1-2 days (7 additional services)
- **Phase 10**: 0.5 days (schema setup)
- **Phase 11**: 0.5 days (cleanup)
- **Phase 12**: 2-3 days (testing)

**Total**: 13-20 days of focused development

## Success Criteria

1. ✅ Zero Isar imports in codebase
2. ✅ All functionalities work identically to before
3. ✅ All tests pass
4. ✅ No performance regressions
5. ✅ Clean build with no warnings
6. ✅ All Riverpod providers working with Drift streams
7. ✅ Offline-first sync system fully functional
8. ✅ All screen features working (chat, groups, messages, etc.)

## Key Principles

1. **100% Functionality Preservation** - Non-negotiable requirement
2. **No Data Migration** - Clean cutover, app not in production
3. **Mapper Pattern** - Use factory constructors for Drift row ↔ Model conversion
4. **Incremental Testing** - Test each phase before proceeding
5. **Backlinks Become Queries** - Isar `IsarLinks` become DAO query methods
6. **JSON for Complex Types** - Nested objects stored as JSON strings in Drift
7. **Type Safety** - Leverage Drift's compile-time type checking

## Next Steps (Recommended Order)

1. **Immediate**: Complete Phase 4A (Drift-only services) - 1-2 days
2. **Critical**: Begin Phase 6 (Screen models) - Start with `LocalMessageModel` - 3-4 days
3. **After Phase 6**: Complete Phase 4B, Phase 5, Phase 7, Phase 8 - 5-9 days
4. **Final**: Phase 9, Phase 10, Phase 11, Phase 12 - 4-6 days

**Total Estimated Time**: 13-20 days

## Notes

- Drift tables already exist for screen models - focus on model classes and usage
- `isarInstanceProvider` needs to be found and removed
- NotificationModel needs table + DAO creation (not just migration)
- Screen services have extensive Isar usage - plan for significant refactoring
- Test incrementally to catch issues early
- Maintain backward compatibility during migration (if needed)
