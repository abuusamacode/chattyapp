import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/pinned_messages/pinned_messages_screen.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/drawer/manage_groups/screens/group_info_screen.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/message_pinning_service.dart';
import 'package:chattik/app_data/provider/typing_indicator_provider.dart';
import 'package:chattik/app_data/service/typing/typing_indicator_service.dart';
import 'package:chattik/global_widgets/typing_indicator/typing_indicator_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/screens/dashboard/calls/provider/production_call_provider.dart';
import 'package:chattik/screens/dashboard/calls/model/call_logs_model.dart';
import 'package:chattik/app_data/service/network/network_status_provider.dart';

import '../../../../global_widgets/buttons/custom_back_button.dart';
import '../../../../app_data/resources/resource.dart';

class GroupChatAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final GroupChatModel groupModel;
  final VoidCallback? onExportChat;

  const GroupChatAppBar({
    super.key,
    required this.groupModel,
    this.onExportChat,
  });

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final myId = AuthService().getCurrentUser()!.phoneNumber!;
    final isAdmin = groupModel.groupAdmins.contains(myId);
    // final currentUser = ref.read(userProvider);

    return AppBar(
      leadingWidth: 100.w,
      leading: Row(
        children: [
          CustomBackButton(),
          InkWell(
            onTap: () {
              // Navigate to group info/settings screen
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GroupInfoScreen(groupModel: groupModel),
                ),
              );
            },
            child: CustomProfileAvatar(
              iconPadding: 5,
              size: 38,
              image: groupModel.groupImage?.image,
              privacy: groupModel.groupImage?.privacy,
              name: groupModel.groupName,
              username: groupModel.groupName,
            ),
          ),
        ],
      ),
      title: InkWell(
        onTap: () {
          // Navigate to group info/settings screen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GroupInfoScreen(groupModel: groupModel),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              groupModel.groupName,
              style: textTheme.bodyLarge?.copyWith(fontSize: 16.sp),
              overflow: TextOverflow.ellipsis,
            ),
            // Typing indicator or member count
            Consumer(
              builder: (context, ref, child) {
                final typingUsersAsync = ref.watch(
                  groupTypingUsersProvider(groupModel.groupId),
                );

                return typingUsersAsync.when(
                  data: (typingUsers) {
                    if (typingUsers.isEmpty) {
                      // No one is typing, show member count
                      return Text(
                        "${groupModel.members.length} members",
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 12.sp,
                          height: 1,
                        ),
                      );
                    }

                    // Someone is typing, use smooth transition
                    final typingText =
                        TypingIndicatorService.formatGroupTypingText(
                            typingUsers);
                    return TypingIndicatorContainer(
                      isTyping: true,
                      typingWidget: TypingIndicatorText(
                        text: typingText,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 12.sp,
                          height: 1,
                          color: colorScheme.primary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      normalWidget: Text(
                        "${groupModel.members.length} members",
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 12.sp,
                          height: 1,
                        ),
                      ),
                    );
                  },
                  loading: () => Text(
                    "${groupModel.members.length} members",
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 12.sp,
                      height: 1,
                    ),
                  ),
                  error: (_, __) => Text(
                    "${groupModel.members.length} members",
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 12.sp,
                      height: 1,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      actions: [
        // Pinned Messages Button
        FutureBuilder<List<dynamic>>(
          future: MessagePinningService().getPinnedMessages(
            chatId: groupModel.groupId,
            isGroup: true,
          ),
          builder: (context, snapshot) {
            final pinnedCount = snapshot.data?.length ?? 0;
            if (pinnedCount > 0) {
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PinnedMessagesScreen(
                        chatId: groupModel.groupId,
                        isGroup: true,
                        chatTitle: groupModel.groupName,
                      ),
                    ),
                  );
                },
                child: Container(
                  margin: EdgeInsets.only(right: 8.w),
                  padding: EdgeInsets.all(8.w),
                  child: Stack(
                    children: [
                      Icon(
                        Icons.push_pin,
                        color: colorScheme.tertiary,
                        size: 20.sp,
                      ),
                      if (pinnedCount > 1)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            constraints:
                                BoxConstraints(minWidth: 16.w, minHeight: 16.h),
                            child: Text(
                              pinnedCount.toString(),
                              style: TextStyle(
                                color: colorScheme.onPrimary,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }
            return SizedBox.shrink();
          },
        ),

        // Export Messages Button
        InkWell(
          onTap: onExportChat,
          child: Container(
            margin: EdgeInsets.only(right: 8.w),
            padding: EdgeInsets.all(8.w),
            child: Icon(
              Icons.download,
              color: colorScheme.tertiary,
              size: 20.sp,
            ),
          ),
        ),

        // Group video call
        InkWell(
          onTap: () async {
            // Check network status before initiating call
            final networkStatus = ref.read(NetworkStatusProvider);
            // Be lenient: allow call if we have any connectivity type other than 'none'.
            // The active internet probe can be false-negative on some networks.
            final isDisconnected =
                networkStatus.connectionType == NetworkConnectionType.none;
            if (isDisconnected) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppLocalizations.of(context)!
                      .cannotStartVideoCallNoNetworkConnection),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
              );
              return;
            }

            // Check permissions first
            if (groupModel.permissions.allowVideoCalls == 'Admin' && !isAdmin) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(AppLocalizations.of(context)!
                        .onlyAdminsCanStartVideoCalls)),
              );
              return;
            }

            await ref
                .read(unifiedCallStateNotifierProvider.notifier)
                .initiateGroupCall(
                  groupModel: groupModel,
                  callType: CallType.video,
                );
            // Surface any error reported by the call state
            final err = ref.read(unifiedCallStateNotifierProvider).error;
            if (err != null && err.isNotEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(err),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
              );
            }
          },
          child: ImageIcon(
            AssetImage(R.images.videoCallIcon),
            color: colorScheme.tertiary,
            size: 25.sp,
          ),
        ),
        SizedBox(width: 20.w),

        // Group voice call
        InkWell(
          onTap: () async {
            // Check network status before initiating call
            final networkStatus = ref.read(NetworkStatusProvider);
            final isDisconnected =
                networkStatus.connectionType == NetworkConnectionType.none;
            if (isDisconnected) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppLocalizations.of(context)!
                      .cannotStartVoiceCallNoNetworkConnection),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
              );
              return;
            }

            // Check permissions first
            if (groupModel.permissions.allowAudioCalls == 'Admin' && !isAdmin) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(AppLocalizations.of(context)!
                        .onlyAdminsCanStartVoiceCalls)),
              );
              return;
            }

            // Start group voice call
            await ref
                .read(unifiedCallStateNotifierProvider.notifier)
                .initiateGroupCall(
                  groupModel: groupModel,
                  callType: CallType.voice,
                );
            // Surface any error reported by the call state
            final err = ref.read(unifiedCallStateNotifierProvider).error;
            if (err != null && err.isNotEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(err),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
              );
            }
          },
          child: ImageIcon(
            AssetImage(R.images.callIcon),
            color: colorScheme.tertiary,
            size: 18.sp,
          ),
        ),

        // // More options menu
        // PopupMenuButton<String>(
        //   onSelected: (value) {
        //     switch (value) {
        //       case 'group_info':
        //         // Navigate to group info
        //         break;
        //       case 'add_member':
        //         if (isAdmin) {
        //           // Navigate to add member screen
        //         } else {
        //           ScaffoldMessenger.of(context).showSnackBar(
        //             SnackBar(content: Text("Only admins can add members")),
        //           );
        //         }
        //         break;
        //       case 'leave_group':
        //         // Show leave group confirmation
        //         _showLeaveGroupDialog(context);
        //         break;
        //       case 'group_settings':
        //         if (isAdmin) {
        //           // Navigate to group settings
        //         } else {
        //           ScaffoldMessenger.of(context).showSnackBar(
        //             SnackBar(content: Text("Only admins can change settings")),
        //           );
        //         }
        //         break;
        //     }
        //   },
        //   itemBuilder: (BuildContext context) {
        //     return [
        //       PopupMenuItem(
        //         value: 'group_info',
        //         child: Row(
        //           children: [
        //             Icon(Icons.info_outline),
        //             SizedBox(width: 12.w),
        //             Text('Group info'),
        //           ],
        //         ),
        //       ),
        //       if (isAdmin)
        //         PopupMenuItem(
        //           value: 'add_member',
        //           child: Row(
        //             children: [
        //               Icon(Icons.person_add),
        //               SizedBox(width: 12.w),
        //               Text('Add member'),
        //             ],
        //           ),
        //         ),
        //       if (isAdmin)
        //         PopupMenuItem(
        //           value: 'group_settings',
        //           child: Row(
        //             children: [
        //               Icon(Icons.settings),
        //               SizedBox(width: 12.w),
        //               Text('Group settings'),
        //             ],
        //           ),
        //         ),
        //       PopupMenuItem(
        //         value: 'leave_group',
        //         child: Row(
        //           children: [
        //             Icon(Icons.exit_to_app, color: Colors.red),
        //             SizedBox(width: 12.w),
        //             Text('Leave group', style: TextStyle(color: Colors.red)),
        //           ],
        //         ),
        //       ),
        //     ];
        //   },
        //   icon: const Icon(Icons.more_vert),
        // ),
        SizedBox(width: 20.w),
      ],
    );
  }
}
