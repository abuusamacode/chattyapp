import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_message_model.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';

class GroupReactionsBubble extends StatelessWidget {
  final GroupMessageModel message;
  final String groupId;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const GroupReactionsBubble({
    super.key,
    required this.message,
    required this.groupId,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final reactionCounts = message.getReactionCounts();

    if (reactionCounts.isEmpty) {
      return const SizedBox.shrink();
    }

    // Get current user ID
    final currentUserId = AuthService().getCurrentUser()?.phoneNumber ?? '';

    return Container(
      margin: EdgeInsets.only(top: 4.h),
      child: Wrap(
        spacing: 4.w,
        runSpacing: 2.h,
        children: reactionCounts.entries.map((entry) {
          final emoji = entry.key;
          final count = entry.value;
          final hasUserReacted = message.hasUserReacted(currentUserId, emoji);

          return GestureDetector(
            onTap: () => _onReactionTap(emoji, hasUserReacted),
            onLongPress: onLongPress,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: hasUserReacted
                    ? colorScheme.secondary.withValues(alpha: 0.2)
                    : colorScheme.surface,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: hasUserReacted
                      ? colorScheme.primary
                      : colorScheme.outline.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    emoji,
                    style: TextStyle(fontSize: 14.sp),
                  ),
                  if (count > 1) ...[
                    SizedBox(width: 4.w),
                    Text(
                      count.toString(),
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: hasUserReacted
                            ? colorScheme.primary
                            : colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _onReactionTap(String emoji, bool hasUserReacted) {
    // Remove reaction if user already reacted with this emoji, otherwise add it
    final newReaction = hasUserReacted ? null : emoji;

    GroupChatService().updateGroupMessageReaction(
      groupId: groupId,
      messageId: message.messageId,
      reaction: newReaction,
    );

    // Call optional onTap callback
    onTap?.call();
  }
}

/// Widget to show detailed reactions when tapped
class GroupReactionsDetailBottomSheet extends StatelessWidget {
  final GroupMessageModel message;
  final Map<String, String> memberNames; // memberId -> name mapping

  const GroupReactionsDetailBottomSheet({
    super.key,
    required this.message,
    required this.memberNames,
  });

  static void show(
    BuildContext context, {
    required GroupMessageModel message,
    required Map<String, String> memberNames,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => GroupReactionsDetailBottomSheet(
        message: message,
        memberNames: memberNames,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final reactionCounts = message.getReactionCounts();

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 12.h, bottom: 8.h),
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: colorScheme.outline.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),

          // Title
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
            child: Text(
              AppLocalizations.of(context)!.reactions,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Reactions list
          if (reactionCounts.isNotEmpty)
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                itemCount: reactionCounts.length,
                itemBuilder: (context, index) {
                  final emoji = reactionCounts.keys.elementAt(index);
                  final reactionsForEmoji = message.getReactionsForEmoji(emoji);

                  return Container(
                    margin: EdgeInsets.only(bottom: 12.h),
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Emoji and count header
                        Row(
                          children: [
                            Text(
                              emoji,
                              style: TextStyle(fontSize: 20.sp),
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              '${reactionsForEmoji.length}',
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 8.h),

                        // List of users who reacted
                        Wrap(
                          spacing: 8.w,
                          runSpacing: 4.h,
                          children: reactionsForEmoji.map((reaction) {
                            final memberName =
                                memberNames[reaction.userId] ?? AppLocalizations.of(context)!.unknown;
                            return Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.surface,
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color: colorScheme.outline
                                      .withValues(alpha: 0.2),
                                ),
                              ),
                              child: Text(
                                memberName,
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: 11.sp,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}
