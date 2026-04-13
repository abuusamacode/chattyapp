# Drift Database Migration Guide

## Overview

This guide explains how to perform schema migrations in the Drift database for the Chattick app.

## Current Schema Version

**Version 1**: Initial schema with all tables created.

## How to Add a New Migration

### Step 1: Update Schema Version

In `lib/local_database/drift/app_drift_database.dart`:

```dart
static const int databaseSchemaVersion = 2; // Increment from previous version
```

### Step 2: Update Version History Comment

```dart
/// Version History:
/// - Version 1: Initial schema (all tables created)
/// - Version 2: Added newColumn to localChatRooms table
```

### Step 3: Implement Migration Logic

In the `_executeMigration` method:

```dart
Future<void> _executeMigration(Migrator m, int version) async {
  switch (version) {
    case 1:
      // Version 1 is the initial schema - already handled in onCreate
      break;
    case 2:
      // Add your migration logic here
      await m.addColumn(localChatRooms, localChatRooms.newColumn);
      break;
    // Add more cases as needed
    default:
      if (kDebugMode) {
        print('[Drift] Warning: No migration defined for version $version');
      }
  }
}
```

## Common Migration Operations

### Adding a Column

```dart
await m.addColumn(localChatRooms, localChatRooms.newColumn);
```

**Important**: The column must be defined in the table definition in `all_tables.dart` first.

### Altering a Table (Multiple Changes)

```dart
await m.alterTable(localMessages, (t) {
  t.add(t.newColumn);
  // Can add multiple columns
});
```

### Custom SQL Statements

For complex migrations, you may need custom SQL. Access the database instance:

```dart
// In _executeMigration, if you need custom SQL:
// You can access the database via 'this' (the AppDriftDatabase instance)
await customStatement('UPDATE local_messages SET status = "sent" WHERE status IS NULL');
```

### Creating Indexes

Indexes should be defined in the table definition. If you need to add them during migration:

```dart
await customStatement(
  'CREATE INDEX IF NOT EXISTS idx_chat_room_updated ON local_chat_rooms (updated_at)'
);
```

### Dropping/Renaming Columns

SQLite has limited support. You may need to recreate the table:

1. Create new table with desired schema
2. Copy data: `INSERT INTO new_table SELECT col1, col2 FROM old_table`
3. Drop old table: `DROP TABLE old_table`
4. Rename: `ALTER TABLE new_table RENAME TO old_table`

## Testing Migrations

1. **Test on fresh database**: Verify `onCreate` works correctly
2. **Test migration path**: Start with version 1, upgrade to version 2
3. **Test data integrity**: Ensure existing data is preserved
4. **Test rollback**: If possible, test downgrade scenarios

## Best Practices

1. ✅ **Always increment version** when making schema changes
2. ✅ **Document changes** in version history comment
3. ✅ **Test thoroughly** before deploying
4. ✅ **Handle data migration** if needed (defaults, transformations)
5. ✅ **Make migrations idempotent** when possible
6. ✅ **Backup data** before complex migrations (production)

## Example: Adding a New Column

### 1. Update Table Definition

In `lib/local_database/drift/tables/all_tables.dart`:

```dart
class LocalChatRooms extends Table {
  // ... existing columns ...

  TextColumn get newColumn => text().nullable()(); // Add new column
}
```

### 2. Update Schema Version

In `lib/local_database/drift/app_drift_database.dart`:

```dart
static const int databaseSchemaVersion = 2; // Increment
```

### 3. Add Migration Logic

```dart
case 2:
  await m.addColumn(localChatRooms, localChatRooms.newColumn);
  break;
```

### 4. Run Build Runner

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 5. Test

- Test on fresh database (should create with new column)
- Test migration from version 1 to 2 (should add column to existing database)

## Troubleshooting

### Migration Not Running

- Check that `databaseSchemaVersion` was incremented
- Verify migration logic is in the correct `case` statement
- Check logs for migration errors

### Data Loss

- Always test migrations with sample data
- Consider data transformation in migration logic
- Backup database before complex migrations

### Build Errors After Migration

- Run `build_runner` after schema changes
- Check that table definitions match migration logic
- Verify all DAOs are updated if needed
