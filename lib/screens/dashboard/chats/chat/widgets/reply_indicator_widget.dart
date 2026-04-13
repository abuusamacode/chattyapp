import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/base_message.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';

class ReplyIndicatorWidget extends StatelessWidget {
  final BaseMessage originalMessage;
  final String repliedToUserName;
  final bool isMyReply;
  final VoidCallback? onTap;

  const ReplyIndicatorWidget({
    super.key,
    required this.originalMessage,
    required this.repliedToUserName,
    this.isMyReply = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: isMyReply
              ? colorScheme.surface.withOpacity(0.3)
              : colorScheme.primaryContainer.withOpacity(0.3),
          borderRadius: BorderRadius.circular(8.r),
          border: Border(
            left: BorderSide(
              color: colorScheme.primary,
              width: 3.w,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // User name
            Text(
              repliedToUserName,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
                fontSize: 11.sp,
              ),
            ),
            SizedBox(height: 2.h),

            // Message preview
            Text(
              _getMessagePreview(context),
              style: textTheme.bodySmall?.copyWith(
                fontSize: 12.sp,
                color: isMyReply
                    ? colorScheme.onSurface.withOpacity(0.8)
                    : colorScheme.onPrimaryContainer.withOpacity(0.8),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  String _getMessagePreview(BuildContext context) {
    switch (originalMessage.type) {
      case MessageType.text:
        return originalMessage.message;
      case MessageType.image:
        return AppLocalizations.of(context)!.photo;
      case MessageType.video:
        return AppLocalizations.of(context)!.video;
      case MessageType.audio:
        return AppLocalizations.of(context)!.audio;
      case MessageType.document:
        return AppLocalizations.of(context)!.document;
      case MessageType.gift:
        return AppLocalizations.of(context)!.gift;
      default:
        return originalMessage.message.isNotEmpty
            ? originalMessage.message
            : AppLocalizations.of(context)!.message;
    }
  }
}
