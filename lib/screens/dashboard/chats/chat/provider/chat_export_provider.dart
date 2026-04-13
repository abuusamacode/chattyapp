import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_export_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/file_export_service.dart';
import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Represents the state of a chat export operation
class ChatExportState {
  final bool isExporting;
  final String? exportPath;
  final String? error;
  final int processedMessages;
  final int totalMessages;

  ChatExportState({
    this.isExporting = false,
    this.exportPath,
    this.error,
    this.processedMessages = 0,
    this.totalMessages = 0,
  });

  ChatExportState copyWith({
    bool? isExporting,
    String? exportPath,
    String? error,
    int? processedMessages,
    int? totalMessages,
  }) {
    return ChatExportState(
      isExporting: isExporting ?? this.isExporting,
      exportPath: exportPath ?? this.exportPath,
      error: error ?? this.error,
      processedMessages: processedMessages ?? this.processedMessages,
      totalMessages: totalMessages ?? this.totalMessages,
    );
  }

  @override
  String toString() =>
      'ChatExportState(isExporting: $isExporting, exportPath: $exportPath, '
      'error: $error, processedMessages: $processedMessages, totalMessages: $totalMessages)';
}

/// Notifier for managing chat export state
class ChatExportNotifier extends StateNotifier<ChatExportState> {
  ChatExportNotifier() : super(ChatExportState());

  /// Export messages to a text file
  /// Validates messages before export and creates queued export file
  /// Skips non-compliant messages silently
  Future<String?> exportMessages({
    required List<MessageModel> messages,
    required SharedChatSettingsModel? sharedSettings,
    required String chatTitle,
    String? senderUsername,
    String? receiverUsername,
    Map<String, String>? senderIdToUsernameMap,
    bool isGroupChat = false,
  }) async {
    try {
      state = state.copyWith(isExporting: true, error: null);

      // Validate and filter messages - silently skip non-compliant
      final exportableMessages =
          ChatExportService.instance.validateMessagesForExport(
        messages,
        sharedSettings,
      );

      if (exportableMessages.isEmpty) {
        AppLogger.instance.w('No exportable messages found');
        state = state.copyWith(
          isExporting: false,
          error: 'No messages can be exported with current settings',
        );
        return null;
      }

      state = state.copyWith(totalMessages: exportableMessages.length);

      // Generate export text with username support and privacy notice
      final exportText = ChatExportService.instance.generateExportText(
        exportableMessages,
        chatTitle: chatTitle,
        exportDate: DateTime.now(),
        senderUsername: senderUsername,
        receiverUsername: receiverUsername,
        senderIdToUsernameMap: senderIdToUsernameMap,
        isGroupChat: isGroupChat,
      );

      // Generate filename
      final filename = ChatExportService.instance.generateExportFilename(
        chatTitle,
        exportDate: DateTime.now(),
      );

      // Export to file
      final filePath = await FileExportService.instance.exportTextFile(
        filename: filename,
        content: exportText,
      );

      state = state.copyWith(
        isExporting: false,
        exportPath: filePath,
        processedMessages: exportableMessages.length,
      );

      AppLogger.instance.i('Chat exported successfully to: $filePath');
      return filePath;
    } catch (e) {
      AppLogger.instance.e('Error exporting chat', e);
      state = state.copyWith(
        isExporting: false,
        error: e.toString(),
      );
      return null;
    }
  }

  /// Share the exported file
  Future<void> shareExportedFile(String filePath) async {
    try {
      await FileExportService.instance.shareFile(filePath);
    } catch (e) {
      AppLogger.instance.e('Error sharing exported file', e);
      state = state.copyWith(error: 'Failed to share file: ${e.toString()}');
      rethrow;
    }
  }

  /// Delete the exported file
  Future<void> deleteExportedFile(String filePath) async {
    try {
      await FileExportService.instance.deleteFile(filePath);
      state = state.copyWith(exportPath: null);
    } catch (e) {
      AppLogger.instance.e('Error deleting exported file', e);
      rethrow;
    }
  }

  /// Reset export state
  void resetState() {
    state = ChatExportState();
  }

  /// Clear error message
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Riverpod provider for chat export functionality
final chatExportProvider =
    StateNotifierProvider<ChatExportNotifier, ChatExportState>((ref) {
  return ChatExportNotifier();
});
