import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Utility class for managing media file paths according to the app's media handling strategy
///
/// Rules:
/// - Pre-upload files from image_picker/file_picker remain in temporary/cache paths
/// - Only decrypted/derived files are persisted in getApplicationDocumentsDirectory
/// - No plaintext copies should be saved unnecessarily
class MediaPathHelper {
  /// Get temporary directory for pre-upload files
  /// Use this for files from image_picker, file_picker, or downloads that will be uploaded
  static Future<Directory> getTempDirectory() async {
    return await getTemporaryDirectory();
  }

  /// Get application documents directory for persistent decrypted/derived files
  /// Use this only for:
  /// - Decrypted media files from MediaEncryptionService
  /// - Generated thumbnails from VideoHelper
  /// - Downloaded PDFs or other documents for offline access
  /// - Other derived content that should be persisted
  static Future<Directory> getPersistentDirectory() async {
    return await getApplicationDocumentsDirectory();
  }

  /// Check if a file path is in temporary storage
  static Future<bool> isTemporaryFile(String filePath) async {
    final tempDir = await getTempDirectory();
    return filePath.startsWith(tempDir.path);
  }

  /// Check if a file path is in persistent storage
  static Future<bool> isPersistentFile(String filePath) async {
    final persistentDir = await getPersistentDirectory();
    return filePath.startsWith(persistentDir.path);
  }

  /// Generate a unique filename for temporary files
  static String generateTempFileName(String originalFileName) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final extension = originalFileName.contains('.')
        ? originalFileName.split('.').last
        : 'tmp';
    return 'temp_$timestamp.$extension';
  }

  /// Generate a unique filename for persistent files
  static String generatePersistentFileName(String prefix, String extension) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${prefix}_$timestamp.$extension';
  }

  /// Clean up old temporary files (call periodically)
  static Future<void> cleanupOldTempFiles(
      {Duration maxAge = const Duration(hours: 24)}) async {
    try {
      final tempDir = await getTempDirectory();
      final cutoffTime = DateTime.now().subtract(maxAge);

      await for (final entity in tempDir.list()) {
        if (entity is File) {
          final stat = await entity.stat();
          if (stat.modified.isBefore(cutoffTime)) {
            try {
              await entity.delete();
            } catch (e) {
              print('Failed to delete old temp file: ${entity.path}');
            }
          }
        }
      }
    } catch (e) {
      print('Error cleaning up temp files: $e');
    }
  }
}
