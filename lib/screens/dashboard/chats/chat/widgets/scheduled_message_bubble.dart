import 'package:chattik/app_data/repository/providers/scheduled_messages_provider.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/isolate_tasks/encryption_tasks.dart';
import 'package:chattik/models/scheduled_message_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

/// Widget to display scheduled messages in the chat
/// Shows messages that are pending with the scheduled time indicator
class ScheduledMessageBubble extends ConsumerWidget {
  final ScheduledMessageModel scheduledMessage;
  final bool isFromSender;

  const ScheduledMessageBubble({
    super.key,
    required this.scheduledMessage,
    required this.isFromSender,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final scheduledTime = scheduledMessage.scheduledTime;
    final now = DateTime.now();
    final timeRemaining = scheduledTime.difference(now);

    String timeDisplay;
    if (timeRemaining.inSeconds < 60) {
      timeDisplay = 'Sending soon...';
    } else if (timeRemaining.inMinutes < 60) {
      timeDisplay = 'In ${timeRemaining.inMinutes}m';
    } else if (timeRemaining.inHours < 24) {
      timeDisplay = 'In ${timeRemaining.inHours}h';
    } else {
      timeDisplay = DateFormat('MMM d, HH:mm').format(scheduledTime);
    }

    return Align(
      alignment: isFromSender ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: isFromSender
            ? () {
                _showCancelDialog(context, ref);
              }
            : null,
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
          padding: EdgeInsets.only(
            left: isFromSender ? 4.w : 9.w,
            right: isFromSender ? 9.w : 4.w,
            top: 9.h,
            bottom: 5.h,
          ),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(12.r),
              topRight: Radius.circular(12.r),
              bottomRight: Radius.circular(isFromSender ? 12.r : 12.r),
              bottomLeft: Radius.circular(isFromSender ? 12.r : 12.r),
            ),
            gradient: LinearGradient(
              colors: isFromSender
                  ? [colorScheme.secondary, colorScheme.primary]
                  : [
                      colorScheme.surfaceContainerHigh,
                      colorScheme.surfaceContainerHighest
                    ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            border: Border.all(
              color: colorScheme.primary.withAlpha(128),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: isFromSender
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Message preview with decryption
              FutureBuilder<String>(
                future: _getDecryptedMessagePreview(scheduledMessage),
                builder: (context, snapshot) {
                  String preview = '[Scheduled Message]';
                  if (snapshot.connectionState == ConnectionState.done) {
                    if (snapshot.hasData) {
                      preview = snapshot.data ?? '[Scheduled Message]';
                    } else if (snapshot.hasError) {
                      preview = '[Scheduled Message]';
                    }
                  }
                  return Text(
                    preview,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: isFromSender
                          ? colorScheme.tertiary
                          : colorScheme.onSurface,
                    ),
                  );
                },
              ),
              SizedBox(height: 8.h),

              // Scheduled time indicator
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.schedule,
                    size: 14.sp,
                    color: isFromSender
                        ? colorScheme.onPrimary
                        : colorScheme.primary,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    timeDisplay,
                    style: textTheme.labelSmall?.copyWith(
                      color: isFromSender
                          ? colorScheme.onPrimary
                          : colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Show cancel dialog on long press
  void _showCancelDialog(BuildContext context, WidgetRef ref) {
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Scheduled Message'),
        content: const Text(
          'Are you sure you want to cancel this scheduled message? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context, true);
              await _handleCancelMessage(
                  context, ref, scheduledMessage.messageId);
            },
            child: const Text(
              'Cancel Message',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  /// Decrypt and get message preview
  Future<String> _getDecryptedMessagePreview(
      ScheduledMessageModel scheduledMessage) async {
    try {
      final data = scheduledMessage.messageData;

      // Decrypt text message
      if (data['message'] != null && (data['message'] as String).isNotEmpty) {
        try {
          final encryptedMessage = data['message'] as String;
          final decrypted = await decryptStringOffMainIsolate(
            encryptedData: encryptedMessage,
            identifier: scheduledMessage.chatRoomId,
          );

          if (decrypted.isNotEmpty) {
            if (decrypted.length > 100) {
              return '${decrypted.substring(0, 100)}...';
            }
            return decrypted;
          }
        } catch (e) {
          AppLogger.instance.d('Failed to decrypt scheduled message text: $e');
        }
      }

      // Media message
      if (data['type'] != null) {
        return '[${data['type']}]';
      }

      // Reply
      if (data['isReply'] == true && data['repliedMessageText'] != null) {
        try {
          final encryptedReply = data['repliedMessageText'] as String;
          final decrypted = await decryptStringOffMainIsolate(
            encryptedData: encryptedReply,
            identifier: scheduledMessage.senderId,
          );
          if (decrypted.isNotEmpty) {
            return 'Reply: ${decrypted.substring(0, 50)}...';
          }
          return 'Reply: [Message]';
        } catch (e) {
          AppLogger.instance.d('Failed to decrypt reply text: $e');
          return 'Reply: [Message]';
        }
      }

      return '[Scheduled Message]';
    } catch (e) {
      AppLogger.instance.d('Error getting message preview: $e');
      return '[Scheduled Message]';
    }
  }

  /// Handle cancellation of scheduled message
  Future<void> _handleCancelMessage(
    BuildContext context,
    WidgetRef ref,
    String messageId,
  ) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Scheduled Message'),
        content: const Text(
          'Are you sure you want to cancel this scheduled message? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Cancel Message',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final service = ref.read(scheduledMessageServiceProvider);
      final success = await service.cancelScheduledMessage(messageId);

      if (context.mounted) {
        if (success) {
          CustomSnackBar(context).show(
            message: 'Scheduled message cancelled',
          );
        } else {
          CustomSnackBar(context).show(
            message: 'Failed to cancel scheduled message',
            isError: true,
          );
        }
      }
    } catch (e, stackTrace) {
      AppLogger.instance.e('Error cancelling scheduled message', e, stackTrace);
      if (context.mounted) {
        CustomSnackBar(context).show(
          message: 'Error cancelling message',
          isError: true,
        );
      }
    }
  }
}
