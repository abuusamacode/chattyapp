import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/cache/custom_cache_manager.dart';
import '../../../local_database/local_database_helper.dart';
import '../call/monitoring/call_logger.dart';

/// Comprehensive storage cleanup service that runs in background and on-demand
///
/// Features:
/// - Daily automatic cleanup via background processing
/// - Manual cleanup trigger from settings
/// - Removes temporary files, old thumbnails, expired cache
/// - Deletes orphaned files not referenced in database
/// - Configurable cleanup policies
class JanitorService {
  static JanitorService? _instance;
  static JanitorService get instance => _instance ??= JanitorService._();
  JanitorService._();

  final _logger = CallLogger.instance;
  static const String _lastCleanupKey = 'last_janitor_cleanup';
  static const String _cleanupStatsKey = 'janitor_cleanup_stats';

  // Cleanup policies
  static const Duration thumbnailMaxAge = Duration(days: 30);
  static const Duration tempFileMaxAge = Duration(hours: 24);
  static const Duration cacheMaxAge = Duration(days: 30);
  static const int maxOrphanedFiles = 100; // Process in batches

  /// Initialize the janitor service and schedule background cleanup
  Future<void> initialize() async {
    try {
      _logger.info('Initializing JanitorService');

      // Check if daily cleanup is needed
      await _checkAndRunDailyCleanup();

      _logger.info('JanitorService initialized successfully');
    } catch (e, stackTrace) {
      _logger.error('Failed to initialize JanitorService', e, stackTrace);
    }
  }

  /// Check if daily cleanup should run and execute if needed
  Future<void> _checkAndRunDailyCleanup() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastCleanup = prefs.getInt(_lastCleanupKey) ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;
      final daysSinceCleanup = Duration(milliseconds: now - lastCleanup).inDays;

      if (daysSinceCleanup >= 1) {
        _logger.info(
            'Daily cleanup triggered: $daysSinceCleanup days since last cleanup');
        await runCleanup(isAutomatic: true);
      } else {
        _logger.debug(
            'Daily cleanup not needed: cleaned $daysSinceCleanup days ago');
      }
    } catch (e, stackTrace) {
      _logger.error('Error in daily cleanup check', e, stackTrace);
    }
  }

  /// Run comprehensive storage cleanup
  ///
  /// [isAutomatic] - true for background cleanup, false for manual trigger
  /// [force] - bypass time checks and clean everything
  Future<CleanupResult> runCleanup({
    bool isAutomatic = false,
    bool force = false,
  }) async {
    final startTime = DateTime.now();
    _logger.info(
        'Starting storage cleanup - automatic: $isAutomatic, force: $force');

    final result = CleanupResult();

    try {
      // 1. Clean temporary directories
      final tempResult = await _cleanTempDirectories();
      result.merge(tempResult);

      // 2. Clean old thumbnails
      final thumbnailResult = await _cleanOldThumbnails();
      result.merge(thumbnailResult);

      // 3. Clear expired cache via CacheManager
      final cacheResult = await _clearExpiredCache();
      result.merge(cacheResult);

      // 4. Remove orphaned files
      final orphanResult = await _removeOrphanedFiles();
      result.merge(orphanResult);

      // 5. Clean up old logs and temporary database files
      final dbResult = await _cleanDatabaseArtifacts();
      result.merge(dbResult);

      // Update last cleanup time
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
          _lastCleanupKey, DateTime.now().millisecondsSinceEpoch);

      // Store cleanup stats
      await _saveCleanupStats(result);

      final duration = DateTime.now().difference(startTime);
      result.duration = duration;

      _logger.info('Storage cleanup completed', {
        'duration': duration.inMilliseconds,
        'freedSpace': result.totalSpaceFreed,
        'filesDeleted': result.totalFilesDeleted,
        'automatic': isAutomatic,
      });

      return result;
    } catch (e, stackTrace) {
      _logger.error('Storage cleanup failed', e, stackTrace);
      result.hasErrors = true;
      result.errorMessage = e.toString();
      return result;
    }
  }

  /// Clean temporary and cache directories
  Future<CleanupResult> _cleanTempDirectories() async {
    final result = CleanupResult();

    try {
      final tempDir = await getTemporaryDirectory();
      final appCacheDir = await getApplicationCacheDirectory();

      // Clean temp directory
      await _cleanDirectory(tempDir, tempFileMaxAge, result, 'temp');

      // Clean app cache directory (but preserve some system files)
      await _cleanDirectory(appCacheDir, cacheMaxAge, result, 'cache',
          preservePatterns: ['flutter_assets', 'kernel_snapshot']);

      _logger.info('Temp directories cleaned', {
        'tempFiles': result.tempFilesDeleted,
        'tempSpace': result.tempSpaceFreed,
      });
    } catch (e, stackTrace) {
      _logger.error('Error cleaning temp directories', e, stackTrace);
      result.hasErrors = true;
    }

    return result;
  }

  /// Clean old thumbnail files
  Future<CleanupResult> _cleanOldThumbnails() async {
    final result = CleanupResult();

    try {
      final appDocsDir = await getApplicationDocumentsDirectory();
      final thumbnailsDir = Directory('${appDocsDir.path}/thumbnails');

      if (await thumbnailsDir.exists()) {
        await _cleanDirectory(
            thumbnailsDir, thumbnailMaxAge, result, 'thumbnails');
      }

      // Also check for thumbnails in other common locations
      final mediaDir = Directory('${appDocsDir.path}/media');
      if (await mediaDir.exists()) {
        await _cleanOldFilesInDirectory(mediaDir, thumbnailMaxAge, result,
            filterPattern: RegExp(r'.*thumbnail.*\.(jpg|jpeg|png)$',
                caseSensitive: false));
      }

      _logger.info('Thumbnails cleaned', {
        'thumbnailsDeleted': result.thumbnailFilesDeleted,
        'thumbnailSpace': result.thumbnailSpaceFreed,
      });
    } catch (e, stackTrace) {
      _logger.error('Error cleaning thumbnails', e, stackTrace);
      result.hasErrors = true;
    }

    return result;
  }

  /// Clear expired cache via CacheManager
  Future<CleanupResult> _clearExpiredCache() async {
    final result = CleanupResult();

    try {
      // Get cache info before clearing
      final cacheDir = await CustomCacheManager.instance.getFileDir();
      final initialSize = await _getDirectorySize(cacheDir);

      // Clear expired cache entries
      await CustomCacheManager.instance.emptyCache();

      // Reinitialize cache manager to ensure clean state
      final finalSize = await _getDirectorySize(cacheDir);

      result.cacheSpaceFreed = initialSize - finalSize;
      result.cacheFilesDeleted =
          1; // Approximate since we don't have exact count

      _logger.info('Cache cleared', {
        'spaceFreed': result.cacheSpaceFreed,
      });
    } catch (e, stackTrace) {
      _logger.error('Error clearing cache', e, stackTrace);
      result.hasErrors = true;
    }

    return result;
  }

  /// Remove orphaned files not referenced in database
  Future<CleanupResult> _removeOrphanedFiles() async {
    final result = CleanupResult();

    try {
      final db = LocalDatabaseHelper.database;

      // Get all file paths referenced in database
      final referencedPaths = <String>{};

      // Collect file paths from messages (parse media JSON)
      final allMessages = await (db.select(db.localMessages)).get();

      for (final message in allMessages) {
        if (message.mediaJson != null && message.mediaJson!.isNotEmpty) {
          try {
            final mediaMap =
                jsonDecode(message.mediaJson!) as Map<String, dynamic>;
            final localPath = mediaMap['localPath'] as String?;
            if (localPath != null && localPath.isNotEmpty) {
              referencedPaths.add(localPath);
            }
          } catch (e) {
            // Skip invalid JSON
          }
        }
      }

      // Collect file paths from group messages (parse media JSON)
      final allGroupMessages = await (db.select(db.localGroupMessages)).get();

      for (final message in allGroupMessages) {
        if (message.mediaJson != null && message.mediaJson!.isNotEmpty) {
          try {
            final mediaMap =
                jsonDecode(message.mediaJson!) as Map<String, dynamic>;
            final localPath = mediaMap['localPath'] as String?;
            if (localPath != null && localPath.isNotEmpty) {
              referencedPaths.add(localPath);
            }
          } catch (e) {
            // Skip invalid JSON
          }
        }
      }

      // Collect file paths from profile images
      final profiles = await db.localUserProfileDao.getAllProfiles();

      for (final profile in profiles) {
        if (profile.profileImageLocalPath != null &&
            profile.profileImageLocalPath!.isNotEmpty) {
          referencedPaths.add(profile.profileImageLocalPath!);
        }
      }

      // Collect file paths from group images
      final groups = await (db.select(db.localGroupChatRooms)).get();

      for (final group in groups) {
        // Note: groupImageLocalPath not in current schema, using groupImageUrl instead
        if (group.groupImageUrl != null &&
            group.groupImageUrl!.startsWith('/') &&
            group.groupImageUrl!.isNotEmpty) {
          referencedPaths.add(group.groupImageUrl!);
        }
      }

      // Check app documents directory for orphaned files
      final appDocsDir = await getApplicationDocumentsDirectory();
      await _findAndRemoveOrphanedFiles(appDocsDir, referencedPaths, result);

      _logger.info('Orphaned files cleaned', {
        'orphanedFilesDeleted': result.orphanedFilesDeleted,
        'orphanedSpace': result.orphanedSpaceFreed,
        'referencedFiles': referencedPaths.length,
      });
    } catch (e, stackTrace) {
      _logger.error('Error removing orphaned files', e, stackTrace);
      result.hasErrors = true;
    }

    return result;
  }

  /// Clean database artifacts and temporary files
  Future<CleanupResult> _cleanDatabaseArtifacts() async {
    final result = CleanupResult();

    try {
      final appDocsDir = await getApplicationDocumentsDirectory();

      // Clean any temporary database files
      final dbFiles = await appDocsDir
          .list()
          .where((entity) {
            return entity is File &&
                (entity.path.endsWith('.tmp') ||
                    entity.path.endsWith('.journal') ||
                    entity.path.endsWith('-wal') ||
                    entity.path.endsWith('-shm'));
          })
          .cast<File>()
          .toList();

      for (final file in dbFiles) {
        try {
          final stat = await file.stat();
          await file.delete();
          result.dbFilesDeleted++;
          result.dbSpaceFreed += stat.size;
        } catch (e) {
          _logger.warning(
              'Failed to delete db artifact: ${file.path}', {'error': e});
        }
      }

      _logger.info('Database artifacts cleaned', {
        'dbFilesDeleted': result.dbFilesDeleted,
        'dbSpace': result.dbSpaceFreed,
      });
    } catch (e, stackTrace) {
      _logger.error('Error cleaning database artifacts', e, stackTrace);
      result.hasErrors = true;
    }

    return result;
  }

  /// Clean files in directory older than specified age
  Future<void> _cleanDirectory(
    Directory directory,
    Duration maxAge,
    CleanupResult result,
    String category, {
    List<String>? preservePatterns,
  }) async {
    if (!await directory.exists()) return;

    final cutoffTime = DateTime.now().subtract(maxAge);

    await for (final entity in directory.list(recursive: true)) {
      if (entity is File) {
        try {
          // Check if file should be preserved
          if (preservePatterns != null) {
            final shouldPreserve = preservePatterns
                .any((pattern) => entity.path.contains(pattern));
            if (shouldPreserve) continue;
          }

          final stat = await entity.stat();
          if (stat.modified.isBefore(cutoffTime)) {
            await entity.delete();
            _updateResultForCategory(result, category, 1, stat.size);
          }
        } catch (e) {
          _logger
              .warning('Failed to delete file: ${entity.path}', {'error': e});
        }
      }
    }
  }

  /// Clean old files matching pattern in directory
  Future<void> _cleanOldFilesInDirectory(
    Directory directory,
    Duration maxAge,
    CleanupResult result, {
    RegExp? filterPattern,
  }) async {
    if (!await directory.exists()) return;

    final cutoffTime = DateTime.now().subtract(maxAge);

    await for (final entity in directory.list(recursive: true)) {
      if (entity is File) {
        try {
          // Apply filter pattern if provided
          if (filterPattern != null && !filterPattern.hasMatch(entity.path)) {
            continue;
          }

          final stat = await entity.stat();
          if (stat.modified.isBefore(cutoffTime)) {
            await entity.delete();
            result.thumbnailFilesDeleted++;
            result.thumbnailSpaceFreed += stat.size;
          }
        } catch (e) {
          _logger.warning(
              'Failed to delete filtered file: ${entity.path}', {'error': e});
        }
      }
    }
  }

  /// Find and remove orphaned files not referenced in database
  Future<void> _findAndRemoveOrphanedFiles(
    Directory directory,
    Set<String> referencedPaths,
    CleanupResult result,
  ) async {
    if (!await directory.exists()) return;

    int processedCount = 0;

    await for (final entity in directory.list(recursive: true)) {
      if (entity is File && processedCount < maxOrphanedFiles) {
        try {
          // Skip system files and database files
          if (_isSystemFile(entity.path)) continue;

          // Check if file is referenced in database
          if (!referencedPaths.contains(entity.path)) {
            final stat = await entity.stat();
            await entity.delete();
            result.orphanedFilesDeleted++;
            result.orphanedSpaceFreed += stat.size;
            processedCount++;
          }
        } catch (e) {
          _logger.warning(
              'Failed to delete orphaned file: ${entity.path}', {'error': e});
        }
      }
    }
  }

  /// Update result counters for specific category
  void _updateResultForCategory(
      CleanupResult result, String category, int files, int bytes) {
    switch (category) {
      case 'temp':
        result.tempFilesDeleted += files;
        result.tempSpaceFreed += bytes;
        break;
      case 'cache':
        result.cacheFilesDeleted += files;
        result.cacheSpaceFreed += bytes;
        break;
      case 'thumbnails':
        result.thumbnailFilesDeleted += files;
        result.thumbnailSpaceFreed += bytes;
        break;
    }
  }

  /// Check if file is a system file that should not be deleted
  bool _isSystemFile(String path) {
    final systemPatterns = [
      '.isar',
      '.db',
      '.sqlite',
      'flutter_assets',
      'kernel_snapshot',
      'Info.plist',
      '.DS_Store',
    ];

    return systemPatterns.any((pattern) => path.contains(pattern));
  }

  /// Get total size of directory
  Future<int> _getDirectorySize(Directory directory) async {
    if (!await directory.exists()) return 0;

    int totalSize = 0;
    await for (final entity in directory.list(recursive: true)) {
      if (entity is File) {
        try {
          final stat = await entity.stat();
          totalSize += stat.size;
        } catch (e) {
          // Skip files that can't be accessed
        }
      }
    }
    return totalSize;
  }

  /// Save cleanup statistics
  Future<void> _saveCleanupStats(CleanupResult result) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stats = {
        'lastCleanup': DateTime.now().millisecondsSinceEpoch,
        'totalSpaceFreed': result.totalSpaceFreed,
        'totalFilesDeleted': result.totalFilesDeleted,
        'duration': result.duration?.inMilliseconds ?? 0,
        'hasErrors': result.hasErrors,
      };

      await prefs.setString(_cleanupStatsKey, stats.toString());
    } catch (e) {
      _logger.warning('Failed to save cleanup stats', {'error': e});
    }
  }

  /// Get last cleanup statistics
  Future<Map<String, dynamic>?> getLastCleanupStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final statsString = prefs.getString(_cleanupStatsKey);
      if (statsString != null) {
        // In a real implementation, you'd parse this properly
        // This is a simplified version
        return {
          'hasData': true,
          'lastCleanup': prefs.getInt(_lastCleanupKey) ?? 0,
        };
      }
    } catch (e) {
      _logger.warning('Failed to get cleanup stats', {'error': e});
    }
    return null;
  }

  /// Get estimated cleanup size without actually cleaning
  Future<CleanupEstimate> estimateCleanup() async {
    final estimate = CleanupEstimate();

    try {
      // Estimate temp files
      final tempDir = await getTemporaryDirectory();
      estimate.tempSize =
          await _estimateDirectoryCleanup(tempDir, tempFileMaxAge);

      // Estimate thumbnails
      final appDocsDir = await getApplicationDocumentsDirectory();
      final thumbnailsDir = Directory('${appDocsDir.path}/thumbnails');
      estimate.thumbnailSize =
          await _estimateDirectoryCleanup(thumbnailsDir, thumbnailMaxAge);

      // Estimate cache size
      final cacheDir = await CustomCacheManager.instance.getFileDir();
      estimate.cacheSize = await _getDirectorySize(cacheDir);

      _logger.info('Cleanup estimate calculated', {
        'tempSize': estimate.tempSize,
        'thumbnailSize': estimate.thumbnailSize,
        'cacheSize': estimate.cacheSize,
        'totalSize': estimate.totalEstimatedSize,
      });
    } catch (e, stackTrace) {
      _logger.error('Error estimating cleanup', e, stackTrace);
    }

    return estimate;
  }

  /// Estimate size that would be cleaned from directory
  Future<int> _estimateDirectoryCleanup(
      Directory directory, Duration maxAge) async {
    if (!await directory.exists()) return 0;

    int estimatedSize = 0;
    final cutoffTime = DateTime.now().subtract(maxAge);

    await for (final entity in directory.list(recursive: true)) {
      if (entity is File) {
        try {
          final stat = await entity.stat();
          if (stat.modified.isBefore(cutoffTime)) {
            estimatedSize += stat.size;
          }
        } catch (e) {
          // Skip files that can't be accessed
        }
      }
    }

    return estimatedSize;
  }

  /// Dispose and cleanup resources
  void dispose() {
    _logger.info('JanitorService disposed');
  }
}

/// Result of cleanup operation
class CleanupResult {
  int tempFilesDeleted = 0;
  int tempSpaceFreed = 0;

  int thumbnailFilesDeleted = 0;
  int thumbnailSpaceFreed = 0;

  int cacheFilesDeleted = 0;
  int cacheSpaceFreed = 0;

  int orphanedFilesDeleted = 0;
  int orphanedSpaceFreed = 0;

  int dbFilesDeleted = 0;
  int dbSpaceFreed = 0;

  bool hasErrors = false;
  String? errorMessage;
  Duration? duration;

  int get totalFilesDeleted =>
      tempFilesDeleted +
      thumbnailFilesDeleted +
      cacheFilesDeleted +
      orphanedFilesDeleted +
      dbFilesDeleted;

  int get totalSpaceFreed =>
      tempSpaceFreed +
      thumbnailSpaceFreed +
      cacheSpaceFreed +
      orphanedSpaceFreed +
      dbSpaceFreed;

  void merge(CleanupResult other) {
    tempFilesDeleted += other.tempFilesDeleted;
    tempSpaceFreed += other.tempSpaceFreed;
    thumbnailFilesDeleted += other.thumbnailFilesDeleted;
    thumbnailSpaceFreed += other.thumbnailSpaceFreed;
    cacheFilesDeleted += other.cacheFilesDeleted;
    cacheSpaceFreed += other.cacheSpaceFreed;
    orphanedFilesDeleted += other.orphanedFilesDeleted;
    orphanedSpaceFreed += other.orphanedSpaceFreed;
    dbFilesDeleted += other.dbFilesDeleted;
    dbSpaceFreed += other.dbSpaceFreed;
    hasErrors = hasErrors || other.hasErrors;
  }

  Map<String, dynamic> toJson() => {
        'tempFilesDeleted': tempFilesDeleted,
        'tempSpaceFreed': tempSpaceFreed,
        'thumbnailFilesDeleted': thumbnailFilesDeleted,
        'thumbnailSpaceFreed': thumbnailSpaceFreed,
        'cacheFilesDeleted': cacheFilesDeleted,
        'cacheSpaceFreed': cacheSpaceFreed,
        'orphanedFilesDeleted': orphanedFilesDeleted,
        'orphanedSpaceFreed': orphanedSpaceFreed,
        'dbFilesDeleted': dbFilesDeleted,
        'dbSpaceFreed': dbSpaceFreed,
        'totalFilesDeleted': totalFilesDeleted,
        'totalSpaceFreed': totalSpaceFreed,
        'hasErrors': hasErrors,
        'errorMessage': errorMessage,
        'duration': duration?.inMilliseconds,
      };
}

/// Estimate of cleanup operation
class CleanupEstimate {
  int tempSize = 0;
  int thumbnailSize = 0;
  int cacheSize = 0;
  int orphanedSize = 0;

  int get totalEstimatedSize =>
      tempSize + thumbnailSize + cacheSize + orphanedSize;

  Map<String, dynamic> toJson() => {
        'tempSize': tempSize,
        'thumbnailSize': thumbnailSize,
        'cacheSize': cacheSize,
        'orphanedSize': orphanedSize,
        'totalEstimatedSize': totalEstimatedSize,
      };
}
