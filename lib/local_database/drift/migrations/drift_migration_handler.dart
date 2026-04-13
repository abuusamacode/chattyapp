/// Migration Handler Documentation and Utilities for Drift Database
///
/// This file provides documentation, examples, and helper functions for
/// database schema migrations in Drift.
///
/// **Important**: Migration logic should be implemented directly in the
/// `_executeMigration` method of `AppDriftDatabase`. This file serves as
/// a reference and documentation resource.
class DriftMigrationHandler {
  // This class is primarily for documentation purposes.
  // Actual migrations should be implemented in AppDriftDatabase._executeMigration()
}

/// Migration Helper Documentation
///
/// This documentation provides examples and patterns for common migration operations.
/// For actual migrations, implement them in `AppDriftDatabase._executeMigration()`.
///
/// ## Common Migration Patterns
///
/// ### 1. Adding a Column
/// ```dart
/// // In _executeMigration method:
/// case 2:
///   await m.addColumn(localChatRooms, localChatRooms.newColumn);
///   break;
/// ```
///
/// ### 2. Altering a Table (Multiple Changes)
/// ```dart
/// case 3:
///   await m.alterTable(localMessages, (t) {
///     t.add(t.newColumn);
///     // Can add multiple columns or modifications
///   });
///   break;
/// ```
///
/// ### 3. Custom SQL Statements
/// For custom SQL during migrations, you can use the database instance:
/// ```dart
/// // Note: You may need to access the database instance directly
/// // For example, in a migration that needs custom SQL:
/// // This would typically be done by accessing the database instance
/// // passed to the migration method or stored in the class
/// ```
///
/// ### 4. Creating Indexes
/// Indexes are typically defined in the table definition. If you need to add
/// them during migration, you can use custom SQL or define them in the table
/// and let Drift handle the creation.
///
/// ### 5. Renaming/Dropping Columns
/// SQLite has limited support for these operations. You may need to:
/// 1. Create a new table with the desired schema
/// 2. Copy data from old table to new table
/// 3. Drop old table
/// 4. Rename new table to original name
///
/// **Example for dropping a column:**
/// ```dart
/// // Step 1: Create new table (define in all_tables.dart)
/// // Step 2: Copy data
/// await m.customStatement(
///   'INSERT INTO new_table (col1, col2) SELECT col1, col2 FROM old_table'
/// );
/// // Step 3: Drop old table
/// await m.deleteTable('old_table');
/// // Step 4: Rename (if needed)
/// await m.customStatement('ALTER TABLE new_table RENAME TO old_table');
/// ```
///
/// ## Migration Best Practices
///
/// 1. **Always increment `databaseSchemaVersion`** when making schema changes
/// 2. **Test migrations thoroughly** before deploying to production
/// 3. **Document each migration** in the version history comment in `AppDriftDatabase`
/// 4. **Handle data migration** if needed (e.g., default values, data transformation)
/// 5. **Make migrations idempotent** when possible (safe to run multiple times)
/// 6. **Backup data** before complex migrations (if in production)
///
/// ## Version History Template
///
/// When adding a new migration, update the version history in `AppDriftDatabase`:
/// ```dart
/// /// Version History:
/// /// - Version 1: Initial schema (all tables created)
/// /// - Version 2: Added newColumn to localChatRooms table
/// /// - Version 3: Modified localMessages table structure
/// ```
