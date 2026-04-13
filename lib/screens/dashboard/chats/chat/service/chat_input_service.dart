import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/app_data/service/subscription/subscription_enforcer.dart';
import 'package:open_file/open_file.dart';
import 'package:flutter/foundation.dart';
import 'package:chattik/isolate_tasks/media_tasks.dart';
import 'package:chattik/core/perf/perf_timer.dart';
import 'package:chattik/app_data/service/sync/failure_metrics.dart';
import 'package:chattik/app_data/service/sync/workmanager_dispatcher.dart';

class ChatInputService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  static const int _maxConcurrentUploads = 2;
  final List<Future<void>> _inFlight = [];
  final StreamController<Map<String, dynamic>> _metricsController =
      StreamController.broadcast();

  Stream<Map<String, dynamic>> get metricsStream => _metricsController.stream;

  Future<String?> uploadEncryptedChatMedia({
    required String chatRoomId,
    required List<int> encryptedBytes,
    required String fileType,
    // Optional Riverpod ref so callers can provide enforcer context
    WidgetRef? widgetRef,
    // Progress callback: value from 0.0 to 1.0
    void Function(double progress)? onProgress,
  }) async {
    final timer = PerfTimer('uploadEncryptedChatMedia');
    try {
      // If a ref is provided, enforce storage quota before upload
      try {
        if (widgetRef != null) {
          final enforcer =
              widgetRef.read(subscriptionEnforcerProvider.notifier);
          final check = enforcer.canStoreFile(bytes: encryptedBytes.length);
          if (!check.allowed) {
            // Caller should handle null result as upload blocked by quota
            return null;
          }
        }
      } catch (_) {}
      final fileName =
          "${DateTime.now().millisecondsSinceEpoch}_encrypted.$fileType";
      final storageRef =
          _storage.ref().child("chat_media/$chatRoomId/$fileName");
      final uploadTask = storageRef.putData(Uint8List.fromList(encryptedBytes));

      // Listen to upload progress if callback provided
      if (onProgress != null) {
        uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
          final total = snapshot.totalBytes == 0 ? 1 : snapshot.totalBytes;
          final progress = snapshot.bytesTransferred / total;
          onProgress(progress);
        });
      }

      final taskSnapshot = await uploadTask;
      final downloadUrl = await taskSnapshot.ref.getDownloadURL();

      // Ensure final progress is 1.0
      onProgress?.call(1.0);

      // Record storage usage after successful upload
      try {
        if (widgetRef != null) {
          final enforcer =
              widgetRef.read(subscriptionEnforcerProvider.notifier);
          await enforcer.recordFileStored(bytes: encryptedBytes.length);
        }
      } catch (_) {}
      return downloadUrl;
    } catch (e) {
      if (kDebugMode) print("Error uploading encrypted file: $e");
      return null;
    } finally {
      timer.end();
    }
  }

  Future<String?> uploadEncryptedChatMediaResumable({
    required String chatRoomId,
    required List<int> encryptedBytes,
    required String fileType,
    WidgetRef? widgetRef,
  }) async {
    final timer = PerfTimer('uploadResumable');
    try {
      try {
        if (widgetRef != null) {
          final enforcer =
              widgetRef.read(subscriptionEnforcerProvider.notifier);
          final check = enforcer.canStoreFile(bytes: encryptedBytes.length);
          if (!check.allowed) return null;
        }
      } catch (_) {}
      final fileName =
          "${DateTime.now().millisecondsSinceEpoch}_encrypted.$fileType";
      final storageRef =
          _storage.ref().child("chat_media/$chatRoomId/$fileName");
      final task = storageRef.putData(Uint8List.fromList(encryptedBytes),
          SettableMetadata(contentType: 'application/octet-stream'));
      final snapshot = await task;
      final url = await snapshot.ref.getDownloadURL();

      try {
        if (widgetRef != null) {
          final enforcer =
              widgetRef.read(subscriptionEnforcerProvider.notifier);
          await enforcer.recordFileStored(bytes: encryptedBytes.length);
        }
      } catch (_) {}
      return url;
    } catch (e) {
      if (kDebugMode) print('Resumable upload failed: $e');
      return null;
    } finally {
      timer.end();
    }
  }

  Future<String?> _uploadEncryptedWithBackoff({
    required String chatRoomId,
    required List<int> encryptedBytes,
    required String fileType,
    int maxAttempts = 3,
  }) async {
    int attempt = 0;
    while (attempt < maxAttempts) {
      attempt++;
      final url = await uploadEncryptedChatMediaResumable(
        chatRoomId: chatRoomId,
        encryptedBytes: encryptedBytes,
        fileType: fileType,
      );
      if (url != null) {
        // Success: reset failure metrics for media task
        try {
          await TaskFailureMetricsProvider.reset(taskMediaRetry);
        } catch (_) {}
        return url;
      }

      // Failure: increment and wait adaptive backoff (bounded for in-session)
      Duration wait = const Duration(seconds: 2);
      try {
        await TaskFailureMetricsProvider.increment(taskMediaRetry);
        final metrics = await TaskFailureMetricsProvider.get(taskMediaRetry);
        // Use provider's backoff but cap in-session sleep to 20s to keep UX responsive
        final d = metrics.backoffDuration(
          base: const Duration(seconds: 5),
          max: const Duration(minutes: 2),
        );
        wait =
            d < const Duration(seconds: 20) ? d : const Duration(seconds: 20);
      } catch (_) {}
      await Future.delayed(wait);
    }
    return null;
  }

  Future<Uint8List> maybeCompressBytes(Uint8List input) {
    return maybeCompressImageOffIsolate(input: input);
  }

  Future<Uint8List?> generateThumbnail(Uint8List input,
      {int maxDimension = 320}) {
    return generateThumbnailOffIsolate(
        input: input, maxDimension: maxDimension);
  }

  Future<List<String?>> uploadMultipleEncrypted({
    required String chatRoomId,
    required List<List<int>> encryptedFiles,
    required String fileType,
  }) async {
    final results = List<String?>.filled(encryptedFiles.length, null);
    int index = 0;
    final completer = Completer<List<String?>>();

    Future<void> startNext() async {
      if (index >= encryptedFiles.length) {
        if (_inFlight.isEmpty && !completer.isCompleted) {
          completer.complete(results);
        }
        return;
      }
      final currentIdx = index++;
      final bytes = encryptedFiles[currentIdx];
      final f = () async {
        final t0 = DateTime.now();
        final url = await _uploadEncryptedWithBackoff(
          chatRoomId: chatRoomId,
          encryptedBytes: bytes,
          fileType: fileType,
        );
        results[currentIdx] = url;
        final ms = DateTime.now().difference(t0).inMilliseconds;
        _metricsController
            .add({'type': 'upload', 'ms': ms, 'size': bytes.length});
      }();
      _inFlight.add(f);
      f.whenComplete(() {
        _inFlight.remove(f);
        startNext();
      });
    }

    // Prime up to concurrency limit
    for (int i = 0;
        i < _maxConcurrentUploads && i < encryptedFiles.length;
        i++) {
      await startNext();
    }

    return completer.future;
  }

  Future<List<String>> pickMultipleDocuments() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );

    if (result != null) {
      return result.paths.whereType<String>().toList();
    }

    return [];
  }

  void openLocalDocument(String filePath) async {
    final result = await OpenFile.open(filePath);
    print("Result: ${result.message}");
  }
}
