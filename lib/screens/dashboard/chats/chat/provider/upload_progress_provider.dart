import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks upload progress for a specific message
class UploadProgressState {
  final String messageId;
  final double progress; // 0.0 to 1.0
  final String fileName;
  final String? error;
  final bool isUploading;

  UploadProgressState({
    required this.messageId,
    required this.progress,
    required this.fileName,
    this.error,
    this.isUploading = false,
  });

  UploadProgressState copyWith({
    String? messageId,
    double? progress,
    String? fileName,
    String? error,
    bool? isUploading,
  }) {
    return UploadProgressState(
      messageId: messageId ?? this.messageId,
      progress: progress ?? this.progress,
      fileName: fileName ?? this.fileName,
      error: error ?? this.error,
      isUploading: isUploading ?? this.isUploading,
    );
  }
}

/// Manages upload progress for multiple messages
class UploadProgressNotifier
    extends StateNotifier<Map<String, UploadProgressState>> {
  UploadProgressNotifier() : super({});

  /// Start tracking an upload
  void startUpload(String messageId, String fileName) {
    state = {
      ...state,
      messageId: UploadProgressState(
        messageId: messageId,
        progress: 0.0,
        fileName: fileName,
        isUploading: true,
      ),
    };
  }

  /// Update progress for a message
  void updateProgress(String messageId, double progress) {
    final current = state[messageId];
    if (current != null) {
      state = {
        ...state,
        messageId: current.copyWith(progress: progress),
      };
    }
  }

  /// Complete upload successfully
  void completeUpload(String messageId) {
    final current = state[messageId];
    if (current != null) {
      state = {
        ...state,
        messageId: current.copyWith(
          progress: 1.0,
          isUploading: false,
          error: null,
        ),
      };
      // Remove after a delay
      Future.delayed(Duration(seconds: 2), () {
        removeProgress(messageId);
      });
    }
  }

  /// Mark upload as failed
  void failUpload(String messageId, String error) {
    final current = state[messageId];
    if (current != null) {
      state = {
        ...state,
        messageId: current.copyWith(
          isUploading: false,
          error: error,
          progress: 0.0,
        ),
      };
    }
  }

  /// Remove progress tracking for a message
  void removeProgress(String messageId) {
    state = {
      ...state,
    }..remove(messageId);
  }

  /// Clear all progress
  void clearAll() {
    state = {};
  }

  /// Get progress for a specific message
  UploadProgressState? getProgress(String messageId) => state[messageId];

  /// Check if any upload is in progress
  bool get hasActiveUploads =>
      state.values.any((progress) => progress.isUploading);

  /// Get all messages currently uploading
  List<String> get activeMessageIds => state.entries
      .where((e) => e.value.isUploading)
      .map((e) => e.key)
      .toList();
}

/// Provider for upload progress management
final uploadProgressProvider = StateNotifierProvider<UploadProgressNotifier,
    Map<String, UploadProgressState>>(
  (ref) => UploadProgressNotifier(),
);

/// Watch progress for a specific message
final uploadProgressForMessageProvider =
    Provider.family<UploadProgressState?, String>((ref, messageId) {
  final progressMap = ref.watch(uploadProgressProvider);
  return progressMap[messageId];
});

/// Watch if any uploads are active in the chat room
final hasActiveUploadsProvider = Provider<bool>((ref) {
  final progressMap = ref.watch(uploadProgressProvider);
  return progressMap.values.any((progress) => progress.isUploading);
});
