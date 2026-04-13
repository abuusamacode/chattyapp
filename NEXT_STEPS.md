# Drift Migration - Next Steps

> **Note**: For parallel work breakdown, see `NEXT_STEPS_PARALLEL.md`

## ✅ Completed Work Summary

### Phase 4: Service Layer - COMPLETE ✅

**All services have been migrated to Drift:**

1. ✅ **Core Services:**
   - OutboxProcessor
   - SyncService
   - CallLogSyncService
   - GroupMemberSyncService
   - ContactSyncService
   - ChatSettingsService

2. ✅ **Local Services:**
   - LocalChatService
   - LocalGroupChatService
   - LocalCallLogService
   - CallLogLocalService

3. ✅ **Utility Services:**
   - GroupCache (already using Drift)
   - ReportService (already using Drift)
   - LogoutManager (already using Drift)
   - JanitorService (no Isar usage)

4. ✅ **Model Utilities:**
   - GroupImageModel (migrated to Drift)
   - GroupCoverImageModel (migrated to Drift)
   - ProfileImageModel (migrated to Drift)

5. ✅ **Database Schema:**
   - Added `groupImageLocalPath` field to `LocalGroupChatRooms` table

## 🚀 Next Steps: Phase 5 - Repository Layer

### Repositories Migration Status

1. ✅ **`AuthRepository`** (`lib/app_data/repository/auth_repository.dart`)
   - **COMPLETE** - Fully migrated to Drift DAOs
   - Uses `LocalAuthUsersDao` for all operations
   - Added mapper functions to `LocalAuthUser`

2. ✅ **`MessagesRepository`** (`lib/app_data/repository/messages_repository.dart`)
   - **COMPLETE** - Fully migrated to Drift DAOs
   - Uses `LocalMessagesDao`, `LocalGroupMessagesDao`, and `LocalOutboxItemsDao`
   - All watch and enqueue methods migrated

3. ⏳ **`OfflineContactsRepository`** (`lib/app_data/repository/offline_contacts_repository.dart`)
   - **User handling** - Uses Isar for contact operations
   - Needs migration to Drift DAOs (LocalUserProfileDao)

4. ⏳ **`OfflineCallLogRepository`** (`lib/app_data/repository/offline_call_log_repository.dart`)
   - **User handling** - Uses Isar for call log operations
   - Needs migration to Drift DAOs (LocalCallLogsDao)

### Migration Pattern for Repositories

```dart
// OLD (Isar)
final isar = LocalDatabaseHelper.isar;
final items = await isar.localOutboxItems.where().findAll();
await isar.writeTxn(() async {
  await isar.localOutboxItems.put(item);
});

// NEW (Drift)
final db = LocalDatabaseHelper.database;
final items = await db.localOutboxItemsDao.getPendingItems();
await db.localOutboxItemsDao.insertItem(item.toDriftCompanion());
```

### Verification Needed

These repositories should be verified (may already be using Drift):
- `DraftRepository` - Check if using Drift
- `SettingsRepository` - Check if using Drift
- `UserRepository` - Check if using Drift

## 📋 After Phase 5: Remaining Phases

### Phase 7: Riverpod Provider Updates
- Migrate all stream providers from Isar to Drift
- Update providers using `isar.watch()` to use Drift streams

### Phase 8: Schema Migrations & Versioning
- Set up Drift schema versioning
- Create migration handlers for future schema changes

### Phase 9: Comprehensive Testing
- Unit tests for DAOs
- Integration tests for services
- End-to-end testing

### Phase 10: Cleanup & Dependencies
- Remove Isar from `pubspec.yaml`
- Remove Isar model files
- Final verification build

## 🎯 Priority Order

1. ✅ **Phase 5** (In Progress): Repository Layer Migration
   - ✅ `AuthRepository` - COMPLETE
   - ✅ `MessagesRepository` - COMPLETE
   - ⏳ `OfflineCallLogRepository` - User handling
   - ⏳ `OfflineContactsRepository` - User handling

2. **Phase 7**: Riverpod Providers (depends on Phase 5)

3. **Phase 8**: Schema Migrations (can be done in parallel)

4. **Phase 9**: Testing (should be incremental throughout)

5. **Phase 10**: Cleanup (final step)

## 📊 Progress Summary

- ✅ Phases 1-3: Complete (Setup, Database, Helper)
- ✅ Phase 4: Complete (All Services)
- ✅ Phase 6: Complete (Screen Models)
- 🚀 Phase 5: In Progress (Repositories - 2/4 complete, 2 remaining - user handling)
- ⏳ Phases 7-10: Pending

**Estimated Time Remaining:** 1-3 days (Phase 5 partially complete)
