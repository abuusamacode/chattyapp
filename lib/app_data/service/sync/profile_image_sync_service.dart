import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart';

import '../../../screens/auth/service/auth_service.dart';
import '../../../local_database/local_database_helper.dart';
import '../../../local_database/drift/app_drift_database.dart';
import '../../../local_database/drift/daos/local_user_profile_dao.dart';
import '../encryption/media_encryption_service.dart';
import '../../../core/logging/app_logger.dart';

/// Profile Image Sync Service - Handles offline-first profile image caching
///
/// Responsibilities:
/// - Download and decrypt profile images for contacts
/// - Cache decrypted images in persistent storage
/// - Update LocalUserProfile with cached image paths
/// - Provide progressive loading during app cold start
/// - Respect privacy settings and network conditions
class ProfileImageSyncService {
  static final AuthService _authService = AuthService();
  static AppDriftDatabase get _db => LocalDatabaseHelper.database;
  static LocalUserProfileDao get _profileDao => _db.localUserProfileDao;
  static final _logger = AppLogger.instance;

  // Sync status tracking
  static final Map<String, DateTime> _lastSyncAttempts = {};
  static const Duration _syncCooldown = Duration(minutes: 10);
  static const int _batchSize = 10; // Process images in batches

  /// Check if device is online
  static Future<bool> _isOnline() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((result) => result != ConnectivityResult.none);
    } catch (_) {
      return false;
    }
  }

  /// Sync profile images for all contacts
  /// Prioritizes contacts without cached images
  static Future<ProfileImageSyncResult> syncAllProfileImages() async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) {
      return ProfileImageSyncResult.failure('User not authenticated');
    }

    if (!await _isOnline()) {
      return ProfileImageSyncResult.failure('Device is offline');
    }

    // Check cooldown
    final lastSync = _lastSyncAttempts['all'];
    if (lastSync != null &&
        DateTime.now().difference(lastSync) < _syncCooldown) {
      return ProfileImageSyncResult.failure('Sync cooldown active');
    }

    try {
      _lastSyncAttempts['all'] = DateTime.now();
      _logger.i('🖼️ Starting profile image sync');

      // Get all contacts with profile images that need syncing
      final profiles = await (_db.select(_db.localUserProfiles)
            ..where((tbl) =>
                tbl.profileImageUrl.isNotNull() &
                tbl.profileImageIv.isNotNull()))
          .get();

      if (profiles.isEmpty) {
        _logger.i('🖼️ No profiles with images found');
        return ProfileImageSyncResult.success(syncedCount: 0);
      }

      // Prioritize profiles without cached images
      final uncached = profiles
          .where((p) =>
              p.profileImageLocalPath == null ||
              !File(p.profileImageLocalPath!).existsSync())
          .toList();

      final toSync = uncached.isNotEmpty ? uncached : profiles;

      _logger.i('🖼️ Found ${toSync.length} profile images to sync');

      int successCount = 0;
      int failureCount = 0;
      List<String> failedUserIds = [];

      // Process in batches to avoid overwhelming network/storage
      for (int i = 0; i < toSync.length; i += _batchSize) {
        final batch = toSync.sublist(
          i,
          (i + _batchSize > toSync.length) ? toSync.length : i + _batchSize,
        );

        for (final profile in batch) {
          try {
            // Check if we should skip based on privacy
            if (!_shouldSyncImage(profile)) {
              continue;
            }

            final success = await syncSingleProfileImage(profile.userId);
            if (success) {
              successCount++;
            } else {
              failureCount++;
              failedUserIds.add(profile.userId);
            }
          } catch (e) {
            _logger.e(
                '🖼️ Failed to sync profile image for ${profile.userId}', e);
            failureCount++;
            failedUserIds.add(profile.userId);
          }
        }

        // Brief pause between batches to avoid resource exhaustion
        if (i + _batchSize < toSync.length) {
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }

      _logger.i(
          '🖼️ Profile image sync completed. Success: $successCount, Failed: $failureCount');

      return ProfileImageSyncResult.success(
        syncedCount: successCount,
        failedCount: failureCount,
        failedUserIds: failedUserIds,
      );
    } catch (e, stackTrace) {
      _logger.e('🖼️ Profile image sync failed', e, stackTrace);
      return ProfileImageSyncResult.failure(e.toString());
    }
  }

  /// Sync profile image for a single user
  static Future<bool> syncSingleProfileImage(String userId) async {
    if (userId.isEmpty) return false;

    try {
      // Get profile from local database
      final profile = await _profileDao.getProfileById(userId);

      if (profile == null) {
        _logger.w('🖼️ Profile not found for user: $userId');
        return false;
      }

      // Check if image data is available
      if (profile.profileImageUrl == null || profile.profileImageIv == null) {
        _logger.w('🖼️ No image data for user: $userId');
        return false;
      }

      // Check if already cached and valid
      if (profile.profileImageLocalPath != null) {
        final cachedFile = File(profile.profileImageLocalPath!);
        if (await cachedFile.exists()) {
          _logger.d('🖼️ Image already cached for user: $userId');
          return true; // Already cached
        }
      }

      // Check privacy settings
      if (!_shouldSyncImage(profile)) {
        _logger.d('🖼️ Skipping image due to privacy for user: $userId');
        return false;
      }

      if (!await _isOnline()) {
        _logger.d('🖼️ Device offline, skipping sync for user: $userId');
        return false;
      }

      _logger.d('🖼️ Downloading profile image for user: $userId');

      // Download and decrypt image
      final file = await MediaEncryptionService().decryptFromDownloadUrl(
        downloadUrl: profile.profileImageUrl!,
        identifier: userId,
        ivBase64: profile.profileImageIv!,
      );

      if (file == null) {
        _logger.e('🖼️ Failed to download image for user: $userId');
        return false;
      }

      // Update profile with cached path
      await (_db.update(_db.localUserProfiles)
            ..where((tbl) => tbl.userId.equals(userId)))
          .write(
        LocalUserProfilesCompanion(
          profileImageLocalPath: Value(file.path),
          updatedAt: Value(DateTime.now()),
        ),
      );

      _logger.i('🖼️ Successfully synced image for user: $userId');
      return true;
    } catch (e, stackTrace) {
      _logger.e('🖼️ Error syncing image for user $userId', e, stackTrace);
      return false;
    }
  }

  /// Check if we should sync this profile image based on privacy
  static bool _shouldSyncImage(LocalUserProfile profile) {
    // If no privacy setting, assume public (allow sync)
    if (profile.profileImagePrivacy == null) return true;

    final privacy = profile.profileImagePrivacy!.toLowerCase();

    // Public images can always be synced
    if (privacy.contains('public')) return true;

    // For contacts-only, we're already in the user's contact list
    // (profiles are synced via ContactSyncService)
    if (privacy.contains('contacts')) return true;

    // Private images - skip sync
    if (privacy.contains('private')) return false;

    // Default: allow sync
    return true;
  }

  /// Clear cached profile image for a specific user
  static Future<bool> clearCachedImage(String userId) async {
    try {
      final profile = await _profileDao.getProfileById(userId);

      if (profile?.profileImageLocalPath != null) {
        final file = File(profile!.profileImageLocalPath!);
        if (await file.exists()) {
          await file.delete();
        }

        await (_db.update(_db.localUserProfiles)
              ..where((tbl) => tbl.userId.equals(userId)))
            .write(
          LocalUserProfilesCompanion(
            profileImageLocalPath: const Value(null),
            updatedAt: Value(DateTime.now()),
          ),
        );

        _logger.i('🖼️ Cleared cached image for user: $userId');
        return true;
      }

      return false;
    } catch (e, stackTrace) {
      _logger.e('🖼️ Error clearing cached image for $userId', e, stackTrace);
      return false;
    }
  }

  /// Get statistics about cached profile images
  static Future<ProfileImageCacheStats> getCacheStats() async {
    try {
      final allProfiles = await _db.select(_db.localUserProfiles).get();

      int totalWithImages = 0;
      int cachedImages = 0;
      int validCachedImages = 0;

      for (final profile in allProfiles) {
        if (profile.profileImageUrl != null) {
          totalWithImages++;

          if (profile.profileImageLocalPath != null) {
            cachedImages++;

            final file = File(profile.profileImageLocalPath!);
            if (await file.exists()) {
              validCachedImages++;
            }
          }
        }
      }

      return ProfileImageCacheStats(
        totalProfilesWithImages: totalWithImages,
        cachedImages: cachedImages,
        validCachedImages: validCachedImages,
      );
    } catch (e, stackTrace) {
      _logger.e('🖼️ Error getting cache stats', e, stackTrace);
      return ProfileImageCacheStats(
        totalProfilesWithImages: 0,
        cachedImages: 0,
        validCachedImages: 0,
      );
    }
  }
}

/// Result of profile image sync operation
class ProfileImageSyncResult {
  final bool isSuccess;
  final int syncedCount;
  final int failedCount;
  final List<String> failedUserIds;
  final String? error;

  ProfileImageSyncResult._({
    required this.isSuccess,
    this.syncedCount = 0,
    this.failedCount = 0,
    this.failedUserIds = const [],
    this.error,
  });

  factory ProfileImageSyncResult.success({
    int syncedCount = 0,
    int failedCount = 0,
    List<String> failedUserIds = const [],
  }) {
    return ProfileImageSyncResult._(
      isSuccess: true,
      syncedCount: syncedCount,
      failedCount: failedCount,
      failedUserIds: failedUserIds,
    );
  }

  factory ProfileImageSyncResult.failure(String error) {
    return ProfileImageSyncResult._(
      isSuccess: false,
      error: error,
    );
  }
}

/// Statistics about cached profile images
class ProfileImageCacheStats {
  final int totalProfilesWithImages;
  final int cachedImages;
  final int validCachedImages;

  ProfileImageCacheStats({
    required this.totalProfilesWithImages,
    required this.cachedImages,
    required this.validCachedImages,
  });

  double get cacheHitRate {
    if (totalProfilesWithImages == 0) return 0.0;
    return validCachedImages / totalProfilesWithImages;
  }
}
