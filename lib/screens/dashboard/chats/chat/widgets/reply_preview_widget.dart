import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/base_message.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';

class ReplyPreviewWidget extends StatelessWidget {
  final BaseMessage repliedMessage;
  final String repliedToUserName;
  final VoidCallback onCancel;
  final bool isGroup;

  const ReplyPreviewWidget({
    super.key,
    required this.repliedMessage,
    required this.repliedToUserName,
    required this.onCancel,
    this.isGroup = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.3),
          width: 1.w,
        ),
      ),
      child: Row(
        children: [
          // Reply indicator line
          Container(
            width: 4.w,
            height: 40.h,
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(width: 12.w),

          // Reply content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // User name (for group chats)
                Text(
                  repliedToUserName,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 2.h),

                // Message preview
                Text(
                  _getMessagePreview(context),
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 14.sp,
                    //   color: colorScheme.onSurface.withOpacity(0.7),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Cancel button
          GestureDetector(
            onTap: onCancel,
            child: Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: colorScheme.outline.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.close,
                size: 16.sp,
                //  color: colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getMessagePreview(BuildContext context) {
    switch (repliedMessage.type) {
      case MessageType.text:
        return repliedMessage.message;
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
        return repliedMessage.message.isNotEmpty
            ? repliedMessage.message
            : 'Message';
    }
  }
}
