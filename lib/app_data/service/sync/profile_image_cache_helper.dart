import 'dart:io';
import 'package:drift/drift.dart';

import '../../../local_database/local_database_helper.dart';
import '../../../local_database/drift/app_drift_database.dart';
import '../../../local_database/drift/daos/local_user_profile_dao.dart';
import '../encryption/media_encryption_service.dart';
import 'profile_image_sync_service.dart';

/// Profile Image Cache Helper
///
/// Provides offline-first profile image loading with automatic caching.
/// Checks local cache first, downloads and caches if missing.
/// This ensures profile images are available on cold start after first load.
class ProfileImageCacheHelper {
  static AppDriftDatabase get _db => LocalDatabaseHelper.database;
  static LocalUserProfileDao get _profileDao => _db.localUserProfileDao;

  /// Get profile image for a user, checking cache first
  ///
  /// Returns:
  /// - Cached file if available (instant, cold start friendly)
  /// - Downloaded and cached file if online
  /// - null if unavailable or download fails
  static Future<File?> getProfileImage({
    required String userId,
  }) async {
    try {
      // 1. Get profile from local database
      final profile = await _profileDao.getProfileById(userId);

      if (profile == null) {
        return null;
      }

      // 2. Check if we have a cached image
      if (profile.profileImageLocalPath != null) {
        final cachedFile = File(profile.profileImageLocalPath!);
        if (await cachedFile.exists()) {
          // Cache hit! Return immediately (cold start friendly)
          return cachedFile;
        }
      }

      // 3. No cache or invalid cache - check if we have image data
      if (profile.profileImageUrl == null || profile.profileImageIv == null) {
        return null; // No image data available
      }

      // 4. Download, decrypt, and cache the image
      final file = await MediaEncryptionService().decryptFromDownloadUrl(
        downloadUrl: profile.profileImageUrl!,
        identifier: userId,
        ivBase64: profile.profileImageIv!,
      );

      if (file != null) {
        // 5. Update profile with cached path for next time
        await _updateCachedPath(userId, file.path);
      }

      return file;
    } catch (e) {
      // Log error but don't throw - return null to allow graceful fallback
      print('ProfileImageCacheHelper: Error loading image for $userId: $e');
      return null;
    }
  }

  /// Get profile image with explicit download URL and IV
  /// Useful when loading from Firebase data directly
  static Future<File?> getProfileImageWithData({
    required String userId,
    required String downloadUrl,
    required String iv,
  }) async {
    try {
      // 1. Check cache first
      final profile = await _profileDao.getProfileById(userId);

      if (profile?.profileImageLocalPath != null) {
        final cachedFile = File(profile!.profileImageLocalPath!);
        if (await cachedFile.exists()) {
          return cachedFile; // Cache hit
        }
      }

      // 2. Download and cache
      final file = await MediaEncryptionService().decryptFromDownloadUrl(
        downloadUrl: downloadUrl,
        identifier: userId,
        ivBase64: iv,
      );

      if (file != null) {
        await _updateCachedPath(userId, file.path);
      }

      return file;
    } catch (e) {
      print(
          'ProfileImageCacheHelper: Error loading image with data for $userId: $e');
      return null;
    }
  }

  /// Trigger background sync for a specific user's profile image
  /// Does not block - sync happens asynchronously
  static Future<void> triggerSyncForUser(String userId) async {
    // Fire and forget - don't block caller
    ProfileImageSyncService.syncSingleProfileImage(userId)
        .catchError((_) => false);
  }

  /// Update cached path in database
  static Future<void> _updateCachedPath(String userId, String localPath) async {
    try {
      await (_db.update(_db.localUserProfiles)
            ..where((tbl) => tbl.userId.equals(userId)))
          .write(
        LocalUserProfilesCompanion(
          profileImageLocalPath: Value(localPath),
          updatedAt: Value(DateTime.now()),
        ),
      );
    } catch (e) {
      print(
          'ProfileImageCacheHelper: Error updating cached path for $userId: $e');
    }
  }

  /// Check if profile image is cached for a user
  static Future<bool> isCached(String userId) async {
    try {
      final profile = await _profileDao.getProfileById(userId);

      if (profile?.profileImageLocalPath != null) {
        final file = File(profile!.profileImageLocalPath!);
        return await file.exists();
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Clear cached image for a user
  static Future<void> clearCache(String userId) async {
    await ProfileImageSyncService.clearCachedImage(userId);
  }
}
