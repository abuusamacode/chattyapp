import 'package:chattik/app_data/model/user_visibility_status.dart';
import 'package:chattik/app_data/provider/user_visibility_provider.dart';
import 'package:chattik/app_data/provider/typing_indicator_provider.dart';
import 'package:chattik/global_widgets/typing_indicator/typing_indicator_widget.dart';
import 'package:chattik/app_data/resources/resource.dart';
import 'package:chattik/app_data/service/call/core/call_coordinator.dart';
import 'package:chattik/app_data/service/call/core/call_types.dart'
    show CallType;
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/provider/user_provider.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/chat_profile/chat_profile_screen.dart';
import 'package:chattik/screens/dashboard/chats/chat/pinned_messages/pinned_messages_screen.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/message_pinning_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/app_data/service/network/network_status_provider.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_settings_service.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';

class ChatAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final ContactUserModel contactDetail;
  final String? nickname;
  final String? chatRoomId;
  final VoidCallback? onExportChat;

  const ChatAppBar({
    super.key,
    required this.contactDetail,
    required this.nickname,
    this.chatRoomId,
    this.onExportChat,
  });

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final callCoordinator = CallCoordinator.instance;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final currentUser = AuthService().getCurrentUser();
    final isMe =
        contactDetail.phone.completePhoneNo == currentUser?.phoneNumber;
    final currentUserP = ref.read(userProvider);
    final callerPhotoUrl = currentUserP?.profileImage;

    return AppBar(
      leadingWidth: 100.w,
      leading: Row(
        children: [
          CustomBackButton(),
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => ChatProfileScreen(
                          contactDetail: contactDetail,
                        )),
              );
            },
            child: Stack(
              children: [
                CustomProfileAvatar(
                    iconPadding: 5,
                    size: 38,
                    image: contactDetail.profileImage?.image!,
                    privacy: contactDetail.profileImage?.privacy,
                    forceShow: isMe,
                    name: contactDetail.name.name,
                    username: contactDetail.username,
                    namePrivacy: contactDetail.name.privacy),
                // Real-time status indicator
                if (!isMe)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Consumer(
                      builder: (context, ref, child) {
                        final statusStream = ref.watch(
                          userRealtimeStatusProvider(
                              contactDetail.phone.completePhoneNo),
                        );

                        return statusStream.when(
                          data: (statusData) {
                            if (statusData.isEmpty) {
                              return Container(
                                width: 10.h,
                                height: 10.h,
                                decoration: BoxDecoration(
                                  color: colorScheme.surface,
                                  border: Border.all(
                                    color: const Color(
                                        0xFF757575), // Grey for offline
                                    width: 3,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              );
                            }

                            final status = VisibilityStatus.fromString(
                              statusData['status'] ?? 'offline',
                            );

                            return Container(
                              width: 10.h,
                              height: 10.h,
                              decoration: BoxDecoration(
                                color: colorScheme.surface,
                                border: Border.all(
                                  color: status.statusColor,
                                  width: 3,
                                ),
                                shape: BoxShape.circle,
                              ),
                            );
                          },
                          loading: () => Container(
                            width: 10.h,
                            height: 10.h,
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              border: Border.all(
                                color: const Color(0xFF757575),
                                width: 3,
                              ),
                              shape: BoxShape.circle,
                            ),
                          ),
                          error: (error, stack) => Container(
                            width: 10.h,
                            height: 10.h,
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              border: Border.all(
                                color: const Color(0xFF757575),
                                width: 3,
                              ),
                              shape: BoxShape.circle,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                // For self, just show online indicator
                if (isMe)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      width: 10.h,
                      height: 10.h,
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        border: Border.all(
                          color: const Color(0xff0ED290),
                          width: 3,
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      title: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => ChatProfileScreen(
                      contactDetail: contactDetail,
                    )),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isMe
                  ? (nickname != null
                      ? "${nickname!} (You)"
                      : contactDetail.name.privacy != PrivacyLevel.private
                          ? "${contactDetail.name.name} (You)"
                          : "@${contactDetail.username} (You)")
                  : (nickname != null
                      ? nickname!
                      : contactDetail.name.privacy != PrivacyLevel.private
                          ? contactDetail.name.name
                          : "@${contactDetail.username}"),
              style: textTheme.bodyLarge?.copyWith(fontSize: 16.sp),
            ),
            // Real-time status text with typing indicator priority
            if (!isMe)
              Consumer(
                builder: (context, ref, child) {
                  // First check if contact is typing (only if chatRoomId exists)
                  final isTyping = chatRoomId != null
                      ? ref.watch(typingStatusProvider(chatRoomId!))
                      : const AsyncValue<bool>.data(false);

                  final statusStream = ref.watch(
                    userRealtimeStatusProvider(
                        contactDetail.phone.completePhoneNo),
                  );

                  // Build the status widget (used when not typing)
                  Widget buildStatusWidget() {
                    return statusStream.when(
                      data: (statusData) {
                        if (statusData.isEmpty) {
                          return Text(
                            "Offline",
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 12.sp,
                              height: 1,
                              color: const Color(0xFF757575),
                            ),
                          );
                        }

                        final status = VisibilityStatus.fromString(
                          statusData['status'] ?? 'offline',
                        );
                        final lastSeen = statusData['lastSeen'] != null
                            ? DateTime.fromMillisecondsSinceEpoch(
                                statusData['lastSeen'])
                            : null;

                        final statusText =
                            _getStatusText(status, lastSeen, context);

                        return Text(
                          statusText,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 12.sp,
                            height: 1,
                            color: status.statusColor,
                          ),
                        );
                      },
                      loading: () => Text(
                        AppLocalizations.of(context)!.loading,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 12.sp,
                          height: 1,
                          color: const Color(0xFF757575),
                        ),
                      ),
                      error: (error, stack) => Text(
                        AppLocalizations.of(context)!.offline,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 12.sp,
                          height: 1,
                          color: const Color(0xFF757575),
                        ),
                      ),
                    );
                  }

                  // Use TypingIndicatorContainer for smooth transitions
                  final typing = isTyping.valueOrNull ?? false;
                  return TypingIndicatorContainer(
                    isTyping: typing,
                    typingWidget: TypingIndicatorWidget(
                      textStyle: textTheme.bodyMedium?.copyWith(
                        fontSize: 12.sp,
                        height: 1,
                        color: colorScheme.primary,
                        fontStyle: FontStyle.italic,
                      ),
                      color: colorScheme.primary,
                    ),
                    normalWidget: buildStatusWidget(),
                  );
                },
              ),
            // For self, just show "You"
            if (isMe)
              Text(
                AppLocalizations.of(context)!.you,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 12.sp,
                  height: 1,
                  color: const Color(0xff14A423),
                ),
              ),
          ],
        ),
      ),
      actions: [
        // Export Chat Button
        if (onExportChat != null)
          InkWell(
            onTap: onExportChat,
            child: Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: Icon(
                Icons.download_outlined,
                color: colorScheme.tertiary,
                size: 20.sp,
              ),
            ),
          ),

        // Pinned Messages Button
        if (chatRoomId != null)
          FutureBuilder<List<dynamic>>(
            future: MessagePinningService().getPinnedMessages(
              chatId: chatRoomId!,
              isGroup: false,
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
                          chatId: chatRoomId!,
                          isGroup: false,
                          chatTitle: nickname ??
                              (contactDetail.name.privacy !=
                                      PrivacyLevel.private
                                  ? contactDetail.name.name
                                  : '@${contactDetail.username}'),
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
                              constraints: BoxConstraints(
                                  minWidth: 16.w, minHeight: 16.h),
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

        // Video Call Button
        InkWell(
          onTap: isMe
              ? null
              : () async {
                  // CRITICAL FIX: Check if contact request is accepted before allowing call
                  if (chatRoomId != null) {
                    final chatSettingsService = ChatSettingsService();
                    final isAccepted =
                        await chatSettingsService.isContactRequestAccepted(
                      chatRoomId: chatRoomId!,
                      contactId: contactDetail.phone.completePhoneNo,
                    );

                    if (!isAccepted) {
                      CustomSnackBar(context).show(
                        message:
                            "Contact request must be accepted before calling",
                        isError: true,
                      );
                      return;
                    }
                  }

                  // Check network status before initiating call
                  final networkStatus = ref.read(NetworkStatusProvider);
                  if (!networkStatus.hasInternet) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(AppLocalizations.of(context)!
                            .cannotStartVideoCallNoInternetConnection),
                        backgroundColor: Theme.of(context).colorScheme.error,
                      ),
                    );
                    return;
                  }

                  await callCoordinator.initiateCall(
                    callerPhotoUrl: callerPhotoUrl,
                    contactId: contactDetail.phone.completePhoneNo,
                    contactName: nickname ??
                        (contactDetail.name.privacy != PrivacyLevel.private
                            ? contactDetail.name.name
                            : contactDetail.username),
                    callType: CallType.video,
                    isGroupCall: false,
                  );
                },
          child: ImageIcon(
            AssetImage(R.images.videoCallIcon),
            color: isMe ? colorScheme.outline : colorScheme.tertiary,
            size: 25.sp,
          ),
        ),
        SizedBox(width: 20.w),

        // Voice Call Button
        InkWell(
          onTap: isMe
              ? null
              : () async {
                  // CRITICAL FIX: Check if contact request is accepted before allowing call
                  if (chatRoomId != null) {
                    final chatSettingsService = ChatSettingsService();
                    final isAccepted =
                        await chatSettingsService.isContactRequestAccepted(
                      chatRoomId: chatRoomId!,
                      contactId: contactDetail.phone.completePhoneNo,
                    );

                    if (!isAccepted) {
                      CustomSnackBar(context).show(
                        message:
                            "Contact request must be accepted before calling",
                        isError: true,
                      );
                      return;
                    }
                  }

                  // Check network status before initiating call
                  final networkStatus = ref.read(NetworkStatusProvider);
                  if (!networkStatus.hasInternet) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(AppLocalizations.of(context)!
                            .cannotStartVoiceCallNoInternetConnection),
                        backgroundColor: Theme.of(context).colorScheme.error,
                      ),
                    );
                    return;
                  }

                  await callCoordinator.initiateCall(
                    callerPhotoUrl: callerPhotoUrl,
                    contactId: contactDetail.phone.completePhoneNo,
                    contactName: nickname ??
                        (contactDetail.name.privacy != PrivacyLevel.private
                            ? contactDetail.name.name
                            : contactDetail.username),
                    callType: CallType.voice,
                    isGroupCall: false,
                  );
                },
          child: ImageIcon(
            AssetImage(R.images.callIcon),
            color: isMe ? colorScheme.outline : colorScheme.tertiary,
            size: 18.sp,
          ),
        ),
        SizedBox(width: 20.w),
      ],
    );
  }

  /// Get the status text to display
  String _getStatusText(
      VisibilityStatus status, DateTime? lastSeen, BuildContext context) {
    switch (status) {
      case VisibilityStatus.online:
        return AppLocalizations.of(context)!.online;
      case VisibilityStatus.away:
        return AppLocalizations.of(context)!.away;
      case VisibilityStatus.doNotDisturb:
        return AppLocalizations.of(context)!.doNotDisturb;
      case VisibilityStatus.offline:
        if (lastSeen != null) {
          final difference = DateTime.now().difference(lastSeen);
          if (difference.inMinutes < 60) {
            return '${AppLocalizations.of(context)!.lastSeen} ${difference.inMinutes}m ${AppLocalizations.of(context)!.ago}';
          } else if (difference.inHours < 24) {
            return '${AppLocalizations.of(context)!.lastSeen} ${difference.inHours}h ${AppLocalizations.of(context)!.ago}';
          } else {
            return '${AppLocalizations.of(context)!.lastSeen} ${difference.inDays}d ${AppLocalizations.of(context)!.ago}';
          }
        }
        return AppLocalizations.of(context)!.offline;
      default:
        return AppLocalizations.of(context)!.offline;
    }
  }
}
