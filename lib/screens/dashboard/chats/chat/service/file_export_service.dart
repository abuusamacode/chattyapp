import 'dart:io';
import 'dart:ui';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Service to handle file export operations
/// Handles creating files, saving to device storage, and sharing
class FileExportService {
  static final FileExportService _instance = FileExportService._();

  FileExportService._();

  static FileExportService get instance => _instance;

  /// Get the application documents directory
  Future<Directory> _getExportDirectory() async {
    final dir = await getApplicationDocumentsDirectory();
    final exportDir = Directory('${dir.path}/exports');

    // Create exports directory if it doesn't exist
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
      AppLogger.instance.i('Created export directory: ${exportDir.path}');
    }

    return exportDir;
  }

  /// Export text content to a file
  /// Returns the file path on success
  Future<String?> exportTextFile({
    required String filename,
    required String content,
  }) async {
    try {
      final exportDir = await _getExportDirectory();
      final file = File('${exportDir.path}/$filename');

      await file.writeAsString(content);
      AppLogger.instance.i('Text file exported to: ${file.path}');

      return file.path;
    } catch (e) {
      AppLogger.instance.e('Error exporting text file', e);
      rethrow;
    }
  }

  /// Export CSV content to a file
  /// Returns the file path on success
  Future<String?> exportCsvFile({
    required String filename,
    required String csvContent,
  }) async {
    try {
      final exportDir = await _getExportDirectory();
      final file = File('${exportDir.path}/$filename');

      await file.writeAsString(csvContent);
      AppLogger.instance.i('CSV file exported to: ${file.path}');

      return file.path;
    } catch (e) {
      AppLogger.instance.e('Error exporting CSV file', e);
      rethrow;
    }
  }

  /// Export JSON content to a file
  /// Returns the file path on success
  Future<String?> exportJsonFile({
    required String filename,
    required String jsonContent,
  }) async {
    try {
      final exportDir = await _getExportDirectory();
      final file = File('${exportDir.path}/$filename');

      await file.writeAsString(jsonContent);
      AppLogger.instance.i('JSON file exported to: ${file.path}');

      return file.path;
    } catch (e) {
      AppLogger.instance.e('Error exporting JSON file', e);
      rethrow;
    }
  }

  /// Share a file using the platform share dialog
  Future<void> shareFile(String filePath) async {
    try {
      await Share.shareXFiles(
        sharePositionOrigin: Rect.fromLTWH(0, 0, 100, 100),
        [XFile(filePath)],
        text: 'Exporting chat/data',
      );
      AppLogger.instance.i('File shared: $filePath');
    } catch (e) {
      AppLogger.instance.e('Error sharing file', e);
      rethrow;
    }
  }

  /// Delete an exported file
  Future<void> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        AppLogger.instance.i('File deleted: $filePath');
      }
    } catch (e) {
      AppLogger.instance.e('Error deleting file', e);
      rethrow;
    }
  }

  /// Get size of a file in bytes
  Future<int?> getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.length();
      }
    } catch (e) {
      AppLogger.instance.e('Error getting file size', e);
    }
    return null;
  }

  /// List all exported files
  Future<List<FileSystemEntity>> listExportedFiles() async {
    try {
      final exportDir = await _getExportDirectory();
      final files = await exportDir.list().toList();
      return files;
    } catch (e) {
      AppLogger.instance.e('Error listing exported files', e);
      return [];
    }
  }

  /// Clear all exported files
  Future<void> clearAllExports() async {
    try {
      final exportDir = await _getExportDirectory();
      if (await exportDir.exists()) {
        await exportDir.delete(recursive: true);
        AppLogger.instance.i('Cleared all exports');
      }
    } catch (e) {
      AppLogger.instance.e('Error clearing exports', e);
      rethrow;
    }
  }
}
