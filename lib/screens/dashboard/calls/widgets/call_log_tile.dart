import 'dart:developer';

import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/calls/model/call_logs_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../app_data/resources/resource.dart';
import 'package:chattik/app_data/service/call/util/contact_cache.dart';
import 'package:chattik/app_data/service/call/util/group_cache.dart';

class CallLogTile extends StatelessWidget {
  final CallLogsModel callLogsModel;
  final VoidCallback? onCallPressed;
  final VoidCallback? onDeletePressed;
  final bool? isSelected;

  const CallLogTile({
    super.key,
    required this.callLogsModel,
    this.onCallPressed,
    this.onDeletePressed,
    this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Dismissible(
      key: Key(callLogsModel.callId),
      direction: DismissDirection.horizontal, // Allow both directions
      confirmDismiss: (direction) async {
        // Handle different dismiss directions
        if (direction == DismissDirection.endToStart) {
          // Swipe left to delete - show confirmation
          onDeletePressed?.call();
          return false; // Don't actually dismiss, let the callback handle it
        } else if (direction == DismissDirection.startToEnd) {
          // Swipe right to call - initiate call immediately
          onCallPressed?.call();
          return false; // Don't dismiss, just trigger the action
        }
        return false;
      },
      background: Container(
        alignment: Alignment.centerLeft,
        margin: EdgeInsets.only(bottom: 15.h),
        padding: EdgeInsets.fromLTRB(20.w, 15.h, 10.w, 15.h),
        decoration: BoxDecoration(
          color: colorScheme.primary,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: callLogsModel.isGroupCall
                ? colorScheme.primary.withValues(alpha: 0.3)
                : colorScheme.outline,
          ),
        ),
        child: Icon(
          callLogsModel.callType == CallType.video
              ? Icons.videocam
              : Icons.call,
          color: colorScheme.onPrimary,
        ),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        margin: EdgeInsets.only(bottom: 15.h),
        padding: EdgeInsets.fromLTRB(10.w, 15.h, 20.w, 15.h),
        decoration: BoxDecoration(
          color: colorScheme.error,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: callLogsModel.isGroupCall
                ? colorScheme.primary.withValues(alpha: 0.3)
                : colorScheme.outline,
          ),
        ),
        child: Icon(
          Icons.delete,
          color: colorScheme.onError,
        ),
      ),
      child: Container(
        margin: EdgeInsets.only(bottom: 15.h),
        padding: EdgeInsets.fromLTRB(10.w, 15.h, 20.w, 15.h),
        decoration: BoxDecoration(
          color: isSelected == true
              ? colorScheme.error.withValues(alpha: 0.1)
              : colorScheme.surface,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: isSelected == true
                ? colorScheme.error
                : callLogsModel.isGroupCall
                    ? colorScheme.primary.withValues(alpha: 0.3)
                    : colorScheme.outline,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                // Different avatar for group calls
                Container(
                    width: 40.w,
                    height: 40.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: callLogsModel.isGroupCall
                          ? colorScheme.primaryContainer
                          : Colors.transparent,
                    ),
                    child: callLogsModel.isGroupCall
                        ? Icon(
                            Icons.group,
                            size: 24.sp,
                            color: colorScheme.primary,
                          )
                        : _LogContactAvatar(callLogsModel: callLogsModel)),
                SizedBox(width: 15.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (!callLogsModel.isGroupCall) ...[
                          FutureBuilder(
                            future: ContactCache.instance.getContact(
                                callLogsModel.isOutgoing
                                    ? callLogsModel.receiverId
                                    : callLogsModel.callerId),
                            builder: (context, snapshot) {
                              final contact = snapshot.data;
                              final name = contact?.name;

                              // CRITICAL FIX: Ensure we don't show phone numbers as names
                              String displayName;
                              if (contact != null && name != null) {
                                if (name.privacy == PrivacyLevel.public &&
                                    name.name.isNotEmpty &&
                                    name.name !=
                                        (callLogsModel.isOutgoing
                                            ? callLogsModel.receiverId
                                            : callLogsModel.callerId)) {
                                  displayName = name.name;
                                } else if (contact.username.isNotEmpty) {
                                  displayName = "@${contact.username}";
                                } else {
                                  // Fallback to stored displayName if contact data incomplete
                                  displayName = callLogsModel.displayName;
                                }
                              } else {
                                // Use stored displayName if contact fetch failed
                                displayName = callLogsModel.displayName;
                              }

                              // Final check: don't show phone number as name
                              final contactId = callLogsModel.isOutgoing
                                  ? callLogsModel.receiverId
                                  : callLogsModel.callerId;
                              if (displayName == contactId ||
                                  displayName.isEmpty) {
                                displayName =
                                    callLogsModel.displayName.isNotEmpty
                                        ? callLogsModel.displayName
                                        : 'Unknown';
                              }

                              return Text(
                                displayName,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.normal,
                                ),
                              );
                            },
                          )
                        ] else ...[
                          // For group calls, resolve latest name via GroupCache (falls back to snapshot/displayName)
                          FutureBuilder<String?>(
                            future: GroupCache.instance
                                .getGroupName(groupId: callLogsModel.contactId),
                            builder: (context, snapshot) {
                              final groupName =
                                  snapshot.data ?? callLogsModel.displayName;
                              log('groupName: $groupName, displayName: ${callLogsModel.displayName}',
                                  name: 'CallLogTile');
                              return Text(
                                groupName,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 16.sp,
                                  fontWeight: callLogsModel.isGroupCall
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              );
                            },
                          ),
                        ],
                        if (callLogsModel.isGroupCall) ...[
                          SizedBox(width: 8.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child: Text(
                              AppLocalizations.of(context)!.group,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 10.sp,
                                color: colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 5.h),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        ImageIcon(
                          AssetImage(_getStatusIcon()),
                          size: 10.sp,
                          color: _getStatusColor(),
                        ),
                        SizedBox(width: 5.w),
                        SizedBox(
                          width: 200.w,
                          child: FittedBox(
                            alignment: Alignment.centerLeft,
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _getCallInfo(context),
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 12.sp,
                                height: 1,
                                color: colorScheme.secondaryFixed,
                              ),
                              textAlign: TextAlign.start,
                              overflow: TextOverflow.ellipsis,
                              softWrap: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            GestureDetector(
              onTap: onCallPressed, // Disable callback for group calls
              child: Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: callLogsModel.isGroupCall
                      ? colorScheme.outline.withValues(alpha: 0.3)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Icon(
                  callLogsModel.callType == CallType.video
                      ? Icons.videocam
                      : Icons.call,
                  size: 20.sp,
                  color: callLogsModel.isGroupCall
                      ? colorScheme.outline
                      : colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusIcon() {
    if (callLogsModel.isGroupCall) {
      // For group calls, use different icons based on direction
      if (callLogsModel.isMissed) {
        return R.images.arrowMissedIcon;
      } else if (callLogsModel.isIncoming) {
        return R.images.arrowIncomingIcon;
      } else {
        return R.images.arrowOutgoingIcon;
      }
    }

    // Original logic for individual calls
    if (callLogsModel.isMissed) {
      return R.images.arrowMissedIcon;
    } else if (callLogsModel.isIncoming) {
      return R.images.arrowIncomingIcon;
    } else {
      return R.images.arrowOutgoingIcon;
    }
  }

  Color _getStatusColor() {
    if (callLogsModel.isMissed) {
      return Color(0xFFFF5757); // Red for missed calls
    } else {
      return Color(0xFF46E204); // Green for completed calls
    }
  }

  String _getCallInfo(BuildContext context) {
    final statusText = callLogsModel.isGroupCall
        ? callLogsModel.statusText // Already includes "group call" text
        : callLogsModel.statusText;
    final timeAgo = _getTimeAgo(callLogsModel.timestamp, context);
    final duration = callLogsModel.formattedDuration;

    if (duration.isNotEmpty && !callLogsModel.isMissed) {
      return '$statusText - $timeAgo ($duration)';
    } else {
      return '$statusText - $timeAgo';
    }
  }

  String _getTimeAgo(DateTime dateTime, BuildContext context) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return AppLocalizations.of(context)!.justNow;
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ${AppLocalizations.of(context)!.ago}';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ${AppLocalizations.of(context)!.ago}';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ${AppLocalizations.of(context)!.ago}';
    } else {
      // Format as date
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}

class _LogContactAvatar extends StatelessWidget {
  final CallLogsModel callLogsModel;
  const _LogContactAvatar({required this.callLogsModel});

  @override
  Widget build(BuildContext context) {
    // Determine which userId avatar to show for 1:1 logs
    final String? targetUserId = callLogsModel.isIncoming
        ? callLogsModel.callerId
        : callLogsModel.receiverId;

    return FutureBuilder(
      future: ContactCache.instance.getContact(targetUserId),
      builder: (context, snapshot) {
        final profile = snapshot.data?.profileImage;
        return CustomProfileAvatar(
          size: 40.w,
          image: profile?.image, // Future<File?>?
          privacy: profile?.privacy,
          name: snapshot.data?.name.name,
          username: snapshot.data?.username,
          namePrivacy: snapshot.data?.name.privacy,
        );
      },
    );
  }
}
