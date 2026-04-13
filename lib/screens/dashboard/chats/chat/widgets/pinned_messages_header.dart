import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_message_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../model/base_message.dart';
import '../model/message_model.dart';

/// Widget to display pinned messages at the top of chat screen
class PinnedMessagesHeader extends StatefulWidget {
  final List<BaseMessage> pinnedMessages;
  final VoidCallback? onTapViewAll;
  final Function(BaseMessage)? onTapMessage;
  final bool isGroup;

  const PinnedMessagesHeader({
    super.key,
    required this.pinnedMessages,
    this.onTapViewAll,
    this.onTapMessage,
    this.isGroup = false,
  });

  @override
  State<PinnedMessagesHeader> createState() => _PinnedMessagesHeaderState();
}

class _PinnedMessagesHeaderState extends State<PinnedMessagesHeader> {
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.pinnedMessages.isEmpty) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: colorScheme.primary.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Header with pin icon and count
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            child: Row(
              children: [
                Icon(
                  Icons.push_pin,
                  color: colorScheme.primary,
                  size: 16.sp,
                ),
                SizedBox(width: 6.w),
                Text(
                  AppLocalizations.of(context)!.pinnedMessages,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (widget.pinnedMessages.length > 1) ...[
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Text(
                      '${_currentIndex + 1}/${widget.pinnedMessages.length}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onPrimary,
                        fontSize: 10.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                ],
                if (widget.onTapViewAll != null)
                  GestureDetector(
                    onTap: widget.onTapViewAll,
                    child: Text(
                      AppLocalizations.of(context)!.viewAll,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Pinned message content
          SizedBox(
            height: 60.h,
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemCount: widget.pinnedMessages.length,
              itemBuilder: (context, index) {
                final message = widget.pinnedMessages[index];
                return GestureDetector(
                  onTap: () => widget.onTapMessage?.call(message),
                  child: Container(
                    margin:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: colorScheme.outline.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        // Message preview
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Sender name for group messages
                              if (widget.isGroup) ...[
                                Text(
                                  _getSenderName(message),
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11.sp,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 2.h),
                              ],

                              // Message content
                              Text(
                                _getMessagePreview(message),
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 13.sp,
                                ),
                                maxLines: widget.isGroup ? 1 : 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),

                        SizedBox(width: 8.w),

                        // Timestamp and arrow
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _formatTimestamp(message.timestamp),
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurface.withOpacity(0.6),
                                fontSize: 10.sp,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: colorScheme.onSurface.withOpacity(0.4),
                              size: 12.sp,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Page indicator dots (only show if more than 1 message)
          if (widget.pinnedMessages.length > 1)
            Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.pinnedMessages.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: EdgeInsets.symmetric(horizontal: 2.w),
                    height: 4.h,
                    width: _currentIndex == index ? 16.w : 4.w,
                    decoration: BoxDecoration(
                      color: _currentIndex == index
                          ? colorScheme.primary
                          : colorScheme.primary.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _getSenderName(BaseMessage message) {
    if (message is GroupMessageModel) {
      // You might want to get the actual display name from member data
      return message.senderId; // Placeholder - replace with actual name lookup
    }
    return message.senderId;
  }

  String _getMessagePreview(BaseMessage message) {
    switch (message.type) {
      case MessageType.text:
        return message.message;
      case MessageType.image:
        return AppLocalizations.of(context)!.photo;
      case MessageType.video:
        return AppLocalizations.of(context)!.video;
      case MessageType.audio:
        return AppLocalizations.of(context)!.audio;
      case MessageType.document:
        return AppLocalizations.of(context)!.document;

      default:
        return message.message.isNotEmpty
            ? message.message
            : AppLocalizations.of(context)!.message;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      if (difference.inDays == 1) {
        return AppLocalizations.of(context)!.yesterday;
      } else if (difference.inDays < 7) {
        return DateFormat('EEEE').format(timestamp);
      } else {
        return DateFormat('MMM dd').format(timestamp);
      }
    } else {
      return DateFormat('HH:mm').format(timestamp);
    }
  }
}
