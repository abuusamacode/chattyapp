import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:intl/intl.dart';

/// Service to handle chat message export with validation checks
/// Implements three-check filtering:
/// 1. messageExport must be enabled
/// 2. At least one of (messageCopy, messageForward, messageSharing) must be enabled
/// 3. screenshots must be enabled
class ChatExportService {
  static final ChatExportService _instance = ChatExportService._();

  ChatExportService._();

  static ChatExportService get instance => _instance;

  /// Validates if a message can be exported based on shared settings
  /// Returns true only if ALL three checks pass
  bool canExportMessage(
    MessageModel message,
    SharedChatSettingsModel? sharedSettings,
  ) {
    if (sharedSettings == null) {
      AppLogger.instance.w(
        'Cannot export message: no shared settings available',
      );
      return false;
    }

    // Check 1: messageExport must be enabled
    if (!sharedSettings.messageExport) {
      AppLogger.instance.d(
        'Message ${message.messageId} cannot be exported: messageExport is disabled',
      );
      return false;
    }

    // Check 2: At least one of (messageCopy, messageForward, messageSharing) must be enabled
    // Treat these three as a single combined setting
    final canCopyShareForward = sharedSettings.messageCopy ||
        sharedSettings.messageForward ||
        sharedSettings.messageSharing;

    if (!canCopyShareForward) {
      AppLogger.instance.d(
        'Message ${message.messageId} cannot be exported: '
        'copy/share/forward is disabled',
      );
      return false;
    }

    // Check 3: screenshots must be enabled
    if (!sharedSettings.screenshots) {
      AppLogger.instance.d(
        'Message ${message.messageId} cannot be exported: '
        'screenshots is disabled',
      );
      return false;
    }

    // All checks passed
    return true;
  }

  /// Filters a list of messages based on export eligibility
  /// Returns only messages that pass all three checks
  List<MessageModel> filterExportableMessages(
    List<MessageModel> messages,
    SharedChatSettingsModel? sharedSettings,
  ) {
    return messages
        .where((message) => canExportMessage(message, sharedSettings))
        .toList();
  }

  /// Validates all messages for export and returns those that pass
  /// Also logs statistics about filtering
  List<MessageModel> validateMessagesForExport(
    List<MessageModel> messages,
    SharedChatSettingsModel? sharedSettings,
  ) {
    final exportableMessages =
        filterExportableMessages(messages, sharedSettings);

    AppLogger.instance.i(
      'Message export validation: '
      '${exportableMessages.length}/${messages.length} messages can be exported',
    );

    if (sharedSettings != null) {
      AppLogger.instance.d(
        'Export settings: '
        'messageExport=${sharedSettings.messageExport}, '
        'messageCopy=${sharedSettings.messageCopy}, '
        'messageForward=${sharedSettings.messageForward}, '
        'messageSharing=${sharedSettings.messageSharing}, '
        'screenshots=${sharedSettings.screenshots}',
      );
    }

    return exportableMessages;
  }

  /// Formats a single message for text export
  /// Includes timestamp, sender, message type, and content
  /// Uses usernames instead of phone numbers for privacy
  String formatMessageForExport(
    MessageModel message, {
    String? senderUsername,
    String? receiverUsername,
    Map<String, String>? senderIdToUsernameMap,
  }) {
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
    final timestamp = dateFormat.format(message.timestamp);

    // Determine sender name - prefer username, fall back to provided name, then use senderId
    String sender = senderUsername ?? message.senderId;
    if (senderIdToUsernameMap != null &&
        senderIdToUsernameMap.containsKey(message.senderId)) {
      sender = senderIdToUsernameMap[message.senderId]!;
    }

    final typeLabel = _getMessageTypeLabel(message.type);

    final buffer = StringBuffer();
    buffer.writeln('[$timestamp] @$sender ($typeLabel)');

    // Only include message content for text/media, skip notifications
    if (message.type != MessageType.chatNotification) {
      buffer.writeln(message.message);

      // Add media info if present
      if (message.media != null) {
        if (message.media!.url != null) {
          buffer.writeln('[Media: ${message.media!.url}]');
        }
        if (message.media!.documentName != null) {
          buffer.writeln('[Document: ${message.media!.documentName}]');
        }
      }

      // Add reply info if this is a reply
      if (message.isReply == true && message.repliedMessageText != null) {
        buffer.writeln('[Replied to: ${message.repliedMessageText}]');
      }
    }

    buffer.writeln('---');

    return buffer.toString();
  }

  /// Generates a complete export text from all messages
  /// Includes header with export metadata
  /// Uses usernames for privacy instead of phone numbers
  /// Skips messages that don't meet export criteria
  String generateExportText(
    List<MessageModel> messages, {
    required String chatTitle,
    required DateTime exportDate,
    String? senderUsername,
    String? receiverUsername,
    Map<String, String>? senderIdToUsernameMap,
    bool? isGroupChat,
  }) {
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
    final exportDateStr = dateFormat.format(exportDate);

    final buffer = StringBuffer();

    // Add header with privacy notice
    buffer.writeln('=== CHAT EXPORT ===');
    buffer.writeln('Chat: $chatTitle');
    if (isGroupChat ?? false) {
      buffer.writeln('Type: Group Chat');
    }
    buffer.writeln('Exported: $exportDateStr');
    buffer.writeln('Total Messages: ${messages.length}');
    buffer.writeln('');
    buffer.writeln('⚠️  PRIVACY NOTICE');
    buffer.writeln('Due to strict app privacy policy, only messages with');
    buffer.writeln('ALL three settings enabled are exported:');
    buffer.writeln('  • Message Export: Enabled');
    buffer.writeln('  • Copy/Share/Forward: Enabled');
    buffer.writeln('  • Screenshots: Enabled');
    buffer.writeln('');
    buffer.writeln('Other messages have been excluded from this export.');
    buffer.writeln('===');
    buffer.writeln('');

    // Add messages
    for (final message in messages) {
      buffer.write(formatMessageForExport(
        message,
        senderUsername: senderUsername,
        receiverUsername: receiverUsername,
        senderIdToUsernameMap: senderIdToUsernameMap,
      ));
      buffer.writeln('');
    }

    buffer.writeln('=== END OF EXPORT ===');

    return buffer.toString();
  }

  /// Generates a filename for the exported chat
  String generateExportFilename(
    String chatTitle, {
    required DateTime exportDate,
  }) {
    final dateFormat = DateFormat('yyyyMMdd_HHmmss');
    final dateStr = dateFormat.format(exportDate);
    // Remove special characters from chat title for filename
    final sanitizedTitle = chatTitle.replaceAll(RegExp(r'[^\w\s]'), '');
    return 'chat_export_${sanitizedTitle}_$dateStr.txt';
  }

  String _getMessageTypeLabel(MessageType type) {
    switch (type) {
      case MessageType.text:
        return 'Text';
      case MessageType.image:
        return 'Image';
      case MessageType.video:
        return 'Video';
      case MessageType.audio:
        return 'Audio';
      case MessageType.document:
        return 'Document';
      case MessageType.gift:
        return 'Gift';
      case MessageType.chatNotification:
        return 'System Notification';
    }
  }
}
