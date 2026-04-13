import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/base_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../model/message_model.dart';

class ChatNotificationBubble extends StatelessWidget {
  final BaseMessage message; // Changed to BaseMessage interface
  final String contactId;
  final ContactUserModel contactDetail;
  final String? nickname;

  const ChatNotificationBubble({
    super.key,
    required this.message,
    required this.contactId,
    required this.contactDetail,
    this.nickname,
  });

  // Helper constructor for MessageModel (backward compatibility)
  ChatNotificationBubble.fromMessageModel({
    super.key,
    required MessageModel messageModel,
    required this.contactId,
    required this.contactDetail,
    this.nickname,
  }) : message = messageModel.asBaseMessage;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isFromMe = message.senderId != contactId;
    return Container(
      margin: EdgeInsets.symmetric(vertical: 5.h),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: isFromMe
            ? colorScheme.primary.withValues(alpha: 0.7)
            : colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        isFromMe
            ? "You ${message.message}"
            : "${nickname != null ? nickname! : contactDetail.name.privacy != PrivacyLevel.private ? contactDetail.name.name.split(" ").first : "@${contactDetail.username}"} ${message.message}",
        style: textTheme.bodySmall?.copyWith(
          fontSize: 12.sp,
          color: isFromMe ? colorScheme.onSurface : colorScheme.tertiaryFixed,
        ),
      ),
    );
  }
}
