import 'dart:io';

import 'package:get_thumbnail_video/index.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:chattik/app_data/service/media/media_path_helper.dart';
import 'dart:typed_data';

class VideoHelper {
  /// Generate thumbnail from video and save to persistent storage
  /// Video thumbnails are derived content that should be persisted
  Future<File?> generateThumbnail(String videoPath) async {
    try {
      // Generate thumbnail data from video
      final Uint8List thumbnailData = await VideoThumbnail.thumbnailData(
        video: videoPath,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 190,
        quality: 50,
      );

      // Save thumbnail to persistent app documents directory
      // Thumbnails are derived content that should be kept for performance
      final directory = await MediaPathHelper.getPersistentDirectory();
      final fileName =
          MediaPathHelper.generatePersistentFileName('thumbnail', 'jpg');
      final thumbnailFile = File('${directory.path}/$fileName');

      // Write the thumbnail data to persistent storage
      await thumbnailFile.writeAsBytes(thumbnailData);

      return thumbnailFile;
    } catch (e) {
      print('Error generating thumbnail: $e');
      return null;
    }
  }

  /// Get or create a cached thumbnail with a deterministic filename.
  /// Use a stable [cacheKey] like the messageId to reuse across sessions.
  Future<File?> getOrCreateCachedThumbnail({
    required String videoPath,
    required String cacheKey,
    int maxWidth = 190,
    int quality = 50,
  }) async {
    try {
      final directory = await MediaPathHelper.getPersistentDirectory();
      // Sanitize the cache key for filesystem usage
      final safeKey = cacheKey.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final fileName = 'thumb_$safeKey.jpg';
      final thumbnailFile = File('${directory.path}/$fileName');

      if (await thumbnailFile.exists()) {
        return thumbnailFile;
      }

      final Uint8List data = await VideoThumbnail.thumbnailData(
        video: videoPath,
        imageFormat: ImageFormat.WEBP,
        maxWidth: maxWidth,
        quality: quality,
      );

      await thumbnailFile.writeAsBytes(data);
      return thumbnailFile;
    } catch (e) {
      print('Error generating cached thumbnail: $e');
      return null;
    }
  }
}
