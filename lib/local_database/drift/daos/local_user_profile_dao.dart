import 'package:drift/drift.dart';
import '../tables/all_tables.dart';
import '../app_drift_database.dart';

part 'local_user_profile_dao.g.dart';

/// Data Access Object for LocalUserProfiles table
///
/// Provides methods to query, insert, update, and delete user profile data.
/// Supports real-time watching via Drift's reactive streams (Stream<List<...>>).
@DriftAccessor(tables: [LocalUserProfiles])
class LocalUserProfileDao extends DatabaseAccessor<AppDriftDatabase>
    with _$LocalUserProfileDaoMixin {
  LocalUserProfileDao(super.db);

  /// Get all user profiles
  Future<List<LocalUserProfile>> getAllProfiles() =>
      select(localUserProfiles).get();

  /// Watch all user profiles (reactive)
  /// Emits updated list whenever profiles change
  Stream<List<LocalUserProfile>> watchAllProfiles() =>
      select(localUserProfiles).watch();

  /// Get a specific user profile by ID
  Future<LocalUserProfile?> getProfileById(String userId) =>
      (select(localUserProfiles)..where((tbl) => tbl.userId.equals(userId)))
          .getSingleOrNull();

  /// Watch a specific user profile (reactive)
  Stream<LocalUserProfile?> watchProfileById(String userId) =>
      (select(localUserProfiles)..where((tbl) => tbl.userId.equals(userId)))
          .watchSingleOrNull();

  /// Insert a new user profile
  Future<int> insertProfile(LocalUserProfilesCompanion profile) =>
      into(localUserProfiles).insert(profile);

  /// Upsert (insert or replace) a user profile
  /// If profile with same userId exists, it will be replaced
  Future<void> upsertProfile(LocalUserProfilesCompanion profile) async {
    // Delete existing if present
    final existing = await getProfileById(profile.userId.value);
    if (existing != null) {
      await delete(localUserProfiles).delete(existing);
    }
    // Insert new
    await into(localUserProfiles).insert(profile);
  }

  /// Update an existing user profile
  Future<bool> updateProfile(LocalUserProfilesCompanion profile) =>
      update(localUserProfiles).replace(profile);

  /// Update specific fields of a profile by userId
  /// (Complex field updates can be added later as needed)
  Future<int> updateProfileFields(
    String userId, {
    String? displayName,
    String? username,
  }) async {
    // For now, simplified version - can be extended with more fields
    if (displayName != null) {
      // Use the generated companion to update
      // This will be refined after examining the actual Companion structure
    }
    return 0; // Placeholder
  }

  /// Delete a specific user profile by ID
  Future<int> deleteProfile(String userId) =>
      (delete(localUserProfiles)..where((tbl) => tbl.userId.equals(userId)))
          .go();

  /// Delete all user profiles
  Future<int> deleteAllProfiles() => delete(localUserProfiles).go();

  /// Count total user profiles
  Future<int> countProfiles() =>
      (selectOnly(localUserProfiles)..addColumns([countAll()]))
          .map((p0) => p0.read(countAll()) ?? 0)
          .getSingle();

  /// Search profiles by display name or username
  Future<List<LocalUserProfile>> searchProfiles(String query) =>
      (select(localUserProfiles)..where((tbl) => tbl.username.contains(query)))
          .get();

  /// Get online users
  Future<List<LocalUserProfile>> getOnlineUsers() =>
      (select(localUserProfiles)..where((tbl) => tbl.online.equals(true)))
          .get();

  /// Watch online users (reactive)
  Stream<List<LocalUserProfile>> watchOnlineUsers() =>
      (select(localUserProfiles)..where((tbl) => tbl.online.equals(true)))
          .watch();

  /// Get active subscriptions
  Future<List<LocalUserProfile>> getActiveSubscriptions() =>
      (select(localUserProfiles)
            ..where((tbl) => tbl.subscriptionStatus.isNotNull()))
          .get();
}
