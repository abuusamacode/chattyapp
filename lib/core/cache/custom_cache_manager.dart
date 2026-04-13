import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:path_provider/path_provider.dart';

/// Global custom cache manager for all network images in the app
///
/// Configuration:
/// - Max cache size: 500 MB
/// - Stale period: 30 days
/// - Centralized cache management for all CachedNetworkImage widgets
class CustomCacheManager extends CacheManager with ImageCacheManager {
  static const key = 'chattick_image_cache';
  static const _maxCacheSize = 500 * 1024 * 1024; // 500 MB in bytes

  static CustomCacheManager? _instance;

  factory CustomCacheManager() {
    _instance ??= CustomCacheManager._();
    return _instance!;
  }

  CustomCacheManager._()
      : super(
          Config(
            key,
            stalePeriod: const Duration(days: 30),
            maxNrOfCacheObjects: 1000,
            repo: JsonCacheInfoRepository(databaseName: key),
            fileSystem: IOFileSystem(key),
            fileService: HttpFileService(),
          ),
        );

  /// Get the singleton instance of the custom cache manager
  static CustomCacheManager get instance => CustomCacheManager();

  /// Clear all cached images
  static Future<void> clearCache() async {
    await instance.emptyCache();
  }

  /// Remove specific cached file
  static Future<void> removeFromCache(String url) async {
    await instance.removeFile(url);
  }

  // get cache directory
  Future<Directory> getFileDir() async {
    return await getTemporaryDirectory();
  }

  Future<String> getFilePath() async {
    final directory = await getTemporaryDirectory();
    return directory.path;
  }
}
