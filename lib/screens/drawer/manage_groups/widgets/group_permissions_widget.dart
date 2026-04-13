import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app_data/resources/resource.dart';
import '../../../../global_widgets/popup_menu/custom_popup_menu.dart';
import '../../../../global_widgets/switch/custom_switch.dart';
import '../provider/group_permissions_provider.dart';

class GroupPermissionsWidget extends ConsumerWidget {
  const GroupPermissionsWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isExpanded = ref.watch(permissionsExpansionProvider);
    final permissions = ref.watch(groupPermissionsProvider);

    return Container(
      decoration: R.decorations.getContainerBoxDecoration(
        buildContext: context,
        color: colorScheme.surface,
      ),
      child: ExpansionTile(
        shape: const Border(),
        initiallyExpanded: isExpanded,
        onExpansionChanged: (expanded) {
          ref.read(permissionsExpansionProvider.notifier).state = expanded;
        },
        leading: Icon(
          Icons.security,
          color: colorScheme.primary,
          size: 24.sp,
        ),
        title: Text(
          AppLocalizations.of(context)!.groupPermissions,
          style: textTheme.bodyLarge?.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: isExpanded
            ? null
            : Text(
                AppLocalizations.of(context)!.configureGroupMemberPermissions,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12.sp,
                  color: colorScheme.onSurface.withAlpha(150),
                ),
              ),
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
            child: Column(
              children: [
                // Allow Messages
                _buildPermissionRow(
                  context: context,
                  ref: ref,
                  title: AppLocalizations.of(context)!.sendMessages,
                  icon: Icons.message_outlined,
                  currentValue: permissions.allowMessages,
                  permissionKey: 'allowMessages',
                  options: ['Admin', 'Everyone'],
                ),

                SizedBox(height: 12.h),

                // Allow Audio Calls
                _buildPermissionRow(
                  context: context,
                  ref: ref,
                  title: AppLocalizations.of(context)!.audioCalls,
                  icon: Icons.call_outlined,
                  currentValue: permissions.allowAudioCalls,
                  permissionKey: 'allowAudioCalls',
                  options: ['Admin', 'Everyone'],
                ),

                SizedBox(height: 12.h),

                // Allow Video Calls
                _buildPermissionRow(
                  context: context,
                  ref: ref,
                  title: AppLocalizations.of(context)!.videoCalls,
                  icon: Icons.videocam_outlined,
                  currentValue: permissions.allowVideoCalls,
                  permissionKey: 'allowVideoCalls',
                  options: ['Admin', 'Everyone'],
                ),

                SizedBox(height: 12.h),

                // File Sharing
                _buildPermissionRow(
                  context: context,
                  ref: ref,
                  title: AppLocalizations.of(context)!.fileSharing,
                  icon: Icons.attach_file_outlined,
                  currentValue: permissions.fileSharing,
                  permissionKey: 'fileSharing',
                  options: ['Admin', 'Everyone'],
                ),

                SizedBox(height: 12.h),

                // Allow Links
                _buildPermissionRow(
                  context: context,
                  ref: ref,
                  title: AppLocalizations.of(context)!.shareLinks,
                  icon: Icons.link_outlined,
                  currentValue: permissions.allowLinks,
                  permissionKey: 'allowLinks',
                  options: ['Admin', 'Everyone'],
                ),

                SizedBox(height: 12.h),

                // Send Group Invitations
                _buildPermissionRow(
                  context: context,
                  ref: ref,
                  title: AppLocalizations.of(context)!.sendInvitations,
                  icon: Icons.person_add_outlined,
                  currentValue: permissions.sendGroupInvitation,
                  permissionKey: 'sendGroupInvitation',
                  options: ['Admin', 'Everyone'],
                ),

                SizedBox(height: 12.h),

                // Message Disappearing
                _buildPermissionRow(
                  context: context,
                  ref: ref,
                  title: AppLocalizations.of(context)!.messageDisappearing,
                  icon: Icons.timer_outlined,
                  currentValue: permissions.messageDisappearing,
                  permissionKey: 'messageDisappearing',
                  options: ['never', '24hr', '7days', '90days'],
                ),

                SizedBox(height: 12.h),

                // Delete Seen Messages
                _buildPermissionRow(
                  context: context,
                  ref: ref,
                  title: AppLocalizations.of(context)!.deleteSeenMessages,
                  icon: Icons.visibility_off_outlined,
                  currentValue: permissions.deleteSeenMessages,
                  permissionKey: 'deleteSeenMessages',
                  options: ['never', '24hr', '7days', '90days'],
                ),

                SizedBox(height: 12.h),

                // Delete Unsent Messages
                _buildPermissionRow(
                  context: context,
                  ref: ref,
                  title: AppLocalizations.of(context)!.deleteUnsentMessages,
                  icon: Icons.delete_outline,
                  currentValue: permissions.deleteUnSendMessages,
                  permissionKey: 'deleteUnSendMessages',
                  options: ['never', '24hr', '7days', '90days'],
                ),

                SizedBox(height: 12.h),

                // Clear Message on Screen Off
                _buildSwitchRow(
                  context: context,
                  ref: ref,
                  title: AppLocalizations.of(context)!.clearMessagesOnScreenOff,
                  icon: Icons.screen_lock_portrait_outlined,
                  currentValue: permissions.clearMessageOnScreenOff,
                  permissionKey: 'clearMessageOnScreenOff',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionRow({
    required BuildContext context,
    required WidgetRef ref,
    required String title,
    required IconData icon,
    required String currentValue,
    required String permissionKey,
    required List<String> options,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(
          icon,
          size: 20.sp,
          color: colorScheme.tertiary,
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            title,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14.sp,
            ),
          ),
        ),
        CustomPopupMenu(
          choices: options,
          onSelected: (value) {
            ref
                .read(groupPermissionsProvider.notifier)
                .updatePermission(permissionKey, value);
          },
          icon: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(6.r),
              border: Border.all(
                color: colorScheme.outline,
                width: 1.w,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  currentValue,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    color: colorScheme.primary,
                  ),
                ),
                SizedBox(width: 4.w),
                Icon(
                  Icons.expand_more,
                  size: 16.sp,
                  color: colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchRow({
    required BuildContext context,
    required WidgetRef ref,
    required String title,
    required IconData icon,
    required bool currentValue,
    required String permissionKey,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(
          icon,
          size: 20.sp,
          color: colorScheme.tertiary,
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            title,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14.sp,
            ),
          ),
        ),
        Transform.scale(
          scale: 0.8,
          child: CustomSwitch(
            value: currentValue,
            onTap: () {
              ref
                  .read(groupPermissionsProvider.notifier)
                  .updatePermission(permissionKey, !currentValue);
            },
          ),
        ),
      ],
    );
  }
}
