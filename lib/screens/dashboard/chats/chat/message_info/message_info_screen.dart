import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../../global_widgets/profile_avatar/custom_profile_avatar.dart';
import '../../../../../app_data/model/user_custom_variables.dart';
import '../../../../drawer/manage_contacts/model/contact_user_model.dart';
import '../../../../drawer/manage_groups/model/group_message_model.dart';
import '../model/message_model.dart';
import '../model/base_message.dart';
import '../model/message_status_timestamps.dart';

class MessageInfoScreen extends ConsumerWidget {
  final BaseMessage message;
  final bool isGroupMessage;
  final List<ContactUserModel>? groupMembers; // For group messages

  const MessageInfoScreen({
    super.key,
    required this.message,
    this.isGroupMessage = false,
    this.groupMembers,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.messageInfo,
          style: textTheme.bodyMedium?.copyWith(fontSize: 20.sp),
        ),
        leading: BackButton(
          color: colorScheme.primary,
        ),
        backgroundColor: colorScheme.surface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Message bubble preview
            _buildMessagePreview(context),

            SizedBox(height: 24.h),

            if (isGroupMessage)
              _buildGroupMessageInfo(context, message)
            else
              _buildIndividualMessageInfo(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMessagePreview(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colorScheme.secondary,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (message.type != MessageType.text)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: colorScheme.secondary,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                _getMessageTypeLabel(),
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          if (message.type != MessageType.text) SizedBox(height: 8.h),
          if (message.message.isNotEmpty)
            Text(
              message.message,
              style: textTheme.bodyMedium,
            ),
          SizedBox(height: 8.h),
          Text(
            _formatTimestamp(message.timestamp),
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.tertiaryFixedDim,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndividualMessageInfo(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // Use polymorphic approach instead of casting
    if (!message.hasIndividualStatusTimestamps) {
      return _buildFallbackInfo(context);
    }

    final statusTimestamps = message.individualStatusTimestamps;

    if (statusTimestamps == null) {
      return _buildFallbackInfo(context);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.deliveryStatus,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 16.h),
        _buildStatusItem(
          context,
          icon: Icons.send,
          label: AppLocalizations.of(context)!.sent,
          timestamp: statusTimestamps.sentAt,
        ),
        if (statusTimestamps.deliveredAt != null)
          _buildStatusItem(
            context,
            icon: Icons.done_all,
            label: AppLocalizations.of(context)!.delivered,
            timestamp: statusTimestamps.deliveredAt!,
          ),
        if (statusTimestamps.seenAt != null)
          _buildStatusItem(
            context,
            icon: Icons.done_all,
            label: AppLocalizations.of(context)!.read,
            timestamp: statusTimestamps.seenAt!,
            isRead: true,
          ),
        if (statusTimestamps.failedAt != null)
          _buildStatusItem(
            context,
            icon: Icons.error_outline,
            label: AppLocalizations.of(context)!.failed,
            timestamp: statusTimestamps.failedAt!,
            isError: true,
          ),
      ],
    );
  }

  Widget _buildGroupMessageInfo(
      BuildContext context, BaseMessage groupMessage) {
    final textTheme = Theme.of(context).textTheme;

    // Use polymorphic approach instead of casting
    if (!message.hasGroupStatusTimestamps) {
      return _buildFallbackGroupInfo(
          context, groupMessage as GroupMessageModel);
    }

    final statusTimestamps = groupMessage.groupStatusTimestamps;

    if (statusTimestamps == null) {
      print('Group message status timestamps are null, showing fallback info');
      return _buildFallbackGroupInfo(
          context, groupMessage as GroupMessageModel);
    }

    // Separate members by status
    final seenMembers = <ContactUserModel>[];
    final deliveredMembers = <ContactUserModel>[];
    final sentMembers = <ContactUserModel>[];

    for (final member in groupMembers!) {
      final memberId = member.phone.completePhoneNo;
      if (memberId == groupMessage.senderId) continue; // Skip sender

      final memberTimestamps =
          statusTimestamps.getTimestampsForMember(memberId);
      if (memberTimestamps == null) {
        sentMembers.add(member);
        continue;
      }

      if (memberTimestamps.seenAt != null) {
        seenMembers.add(member);
      } else if (memberTimestamps.deliveredAt != null) {
        deliveredMembers.add(member);
      } else {
        sentMembers.add(member);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.groupDeliveryStatus,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 16.h),
        if (seenMembers.isNotEmpty) ...[
          _buildMemberStatusSection(
            context,
            title:
                '${AppLocalizations.of(context)!.readBy} ${seenMembers.length}',
            members: seenMembers,
            icon: Icons.done_all,
            iconColor: Theme.of(context).colorScheme.primary,
            statusTimestamps: statusTimestamps,
            statusType: 'seen',
          ),
          SizedBox(height: 16.h),
        ],
        if (deliveredMembers.isNotEmpty) ...[
          _buildMemberStatusSection(
            context,
            title:
                '${AppLocalizations.of(context)!.deliveredTo} ${deliveredMembers.length}',
            members: deliveredMembers,
            icon: Icons.done_all,
            iconColor: Theme.of(context).colorScheme.tertiaryFixedDim,
            statusTimestamps: statusTimestamps,
            statusType: 'delivered',
          ),
          SizedBox(height: 16.h),
        ],
        if (sentMembers.isNotEmpty) ...[
          _buildMemberStatusSection(
            context,
            title:
                '${AppLocalizations.of(context)!.sentTo} ${sentMembers.length}',
            members: sentMembers,
            icon: Icons.schedule,
            iconColor: Theme.of(context).colorScheme.tertiaryFixedDim,
            statusTimestamps: statusTimestamps,
            statusType: 'sent',
          ),
        ],
      ],
    );
  }

  Widget _buildMemberStatusSection(
    BuildContext context, {
    required String title,
    required List<ContactUserModel> members,
    required IconData icon,
    required Color iconColor,
    required GroupMessageStatusTimestamps statusTimestamps,
    required String statusType,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20.sp, color: iconColor),
            SizedBox(width: 8.w),
            Text(
              title,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        ...members.map((member) {
          final memberId = member.phone.completePhoneNo;
          final memberTimestamps =
              statusTimestamps.getTimestampsForMember(memberId);

          DateTime? relevantTimestamp;
          switch (statusType) {
            case 'seen':
              relevantTimestamp = memberTimestamps?.seenAt;
              break;
            case 'delivered':
              relevantTimestamp = memberTimestamps?.deliveredAt;
              break;
            case 'sent':
              relevantTimestamp = memberTimestamps?.sentAt;
              break;
          }

          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Row(
              children: [
                CustomProfileAvatar(
                  size: 40,
                  image: member.profileImage?.image,
                  privacy: member.profileImage?.privacy,
                  iconPadding: 8,
                  name: member.name.name,
                  username: member.username,
                  namePrivacy: member.name.privacy,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name.privacy != PrivacyLevel.private
                            ? member.name.name
                            : '@${member.username}',
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (relevantTimestamp != null)
                        Text(
                          _formatDetailedTimestamp(relevantTimestamp,
                              context: context),
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.tertiaryFixedDim,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStatusItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required DateTime timestamp,
    bool isRead = false,
    bool isError = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Color iconColor = colorScheme.onSurface.withOpacity(0.6);
    if (isRead) iconColor = colorScheme.primary;
    if (isError) iconColor = colorScheme.error;

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        children: [
          Icon(icon, size: 24.sp, color: iconColor),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  _formatDetailedTimestamp(timestamp, context: context),
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.tertiaryFixedDim,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackInfo(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.status,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 16.h),
        Text(
          '${AppLocalizations.of(context)!.status}: ${message.status}',
          style: textTheme.bodyMedium,
        ),
        Text(
          '${AppLocalizations.of(context)!.time}: ${_formatDetailedTimestamp(message.timestamp, context: context)}',
          style: textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildFallbackGroupInfo(
      BuildContext context, GroupMessageModel groupMessage) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.basicGroupStatus,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 16.h),
        Text(
          '${AppLocalizations.of(context)!.overallStatus}: ${groupMessage.getOverallStatus()}',
          style: textTheme.bodyMedium,
        ),
        Text(
          '${AppLocalizations.of(context)!.time}: ${_formatDetailedTimestamp(message.timestamp, context: context)}',
          style: textTheme.bodyMedium,
        ),
        if (groupMessage.memberStatuses.isNotEmpty) ...[
          SizedBox(height: 16.h),
          Text(
            AppLocalizations.of(context)!.memberStatuses,
            style: textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8.h),
          ...groupMessage.memberStatuses.entries.map((entry) {
            ContactUserModel? member;
            if (groupMembers != null) {
              try {
                member = groupMembers!.firstWhere(
                  (m) => m.phone.completePhoneNo == entry.key,
                );
              } catch (e) {
                member = null;
              }
            }

            return Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Text(
                '${member?.name.name ?? entry.key}: ${entry.value}',
                style: textTheme.bodySmall,
              ),
            );
          }),
        ],
      ],
    );
  }

  String _getMessageTypeLabel() {
    switch (message.type) {
      case MessageType.image:
        return 'Photo';
      case MessageType.video:
        return 'Video';
      case MessageType.audio:
        return 'Voice message';
      case MessageType.document:
        return 'Document';
      case MessageType.gift:
        return 'Gift';
      default:
        return 'Message';
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    return DateFormat('MMM d, y \'at\' h:mm a').format(timestamp);
  }

  String _formatDetailedTimestamp(DateTime timestamp,
      {required BuildContext context}) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      // Today - show time with "Today"
      return '${AppLocalizations.of(context)!.today} ${DateFormat('h:mm a').format(timestamp)}';
    } else if (difference.inDays == 1) {
      // Yesterday
      return '${AppLocalizations.of(context)!.yesterday} ${DateFormat('h:mm a').format(timestamp)}';
    } else if (difference.inDays < 7) {
      // This week - show day and time
      return '${DateFormat('EEEE').format(timestamp)} ${DateFormat('h:mm a').format(timestamp)}';
    } else {
      // Older - show full date and time
      return DateFormat('MMM d, y \'at\' h:mm a').format(timestamp);
    }
  }
}
