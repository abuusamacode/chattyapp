import 'package:chattik/app_data/model/user_visibility_status.dart';
import 'package:chattik/app_data/provider/user_visibility_provider.dart';
import 'package:chattik/app_data/provider/typing_indicator_provider.dart';
import 'package:chattik/app_data/service/typing/typing_indicator_service.dart';
import 'package:chattik/global_widgets/dialog_box/confirmation_dialog.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/l10n/app_localizations.dart' show AppLocalizations;
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/chat_screen.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/dashboard/chats/conversations/provider/chat_filter_provider.dart';
import 'package:chattik/screens/dashboard/chats/conversations/provider/conversation_stream_provider.dart';
import 'package:chattik/screens/dashboard/chats/conversations/provider/filtered_conversations_provider.dart';
import 'package:chattik/screens/dashboard/chats/conversations/service/conversation_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/drawer/manage_groups/screens/group_chat_screen.dart';
import 'package:chattik/screens/drawer/manage_groups/screens/group_info_screen.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../../app_data/resources/resource.dart';
import '../../../../../global_widgets/popup_menu/custom_icon_popup_menu.dart';
import '../../../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../chat/chat_profile/chat_profile_screen.dart';
import '../../chat/service/chat_service.dart';
import 'package:chattik/local_database/local_database_helper.dart';

class ConversationTile extends ConsumerWidget {
  final ConversationItem conversation;

  const ConversationTile({super.key, required this.conversation});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Type checking to access specific properties
    final isRegularConversation = conversation is RegularConversationItem;
    final isGroupConversation = conversation is GroupConversationItem;

    // Get specific data based on conversation type
    final regularConv = isRegularConversation
        ? (conversation as RegularConversationItem).conversation
        : null;
    final groupConv = isGroupConversation
        ? (conversation as GroupConversationItem).groupConversation
        : null;

    // Get properties that might be specific to each type
    final contactDetail = regularConv?.contactDetail;
    final groupDetails = groupConv?.groupDetails;
    final contactNickname = regularConv?.contactNickname;
    final chatRoomId = regularConv?.chatRoomId ?? groupConv?.groupId ?? '';
    final status = regularConv?.status ?? groupConv?.status ?? '';
    final isChatRoomHaveAnyMessage =
        regularConv?.isChatRoomHaveAnyMessage ?? true;

    // Watch draft for this chat (if any)
    final draftAsync = ref.watch(localDraftStreamProvider(chatRoomId));

    final isMe = contactDetail?.phone.completePhoneNo ==
        AuthService().getCurrentUser()!.phoneNumber;

    // Check if this conversation is archived
    final archiveFilter = ref.watch(archiveFilterProvider);
    final isArchived = archiveFilter != null &&
        archiveFilter.includedChatIds.contains(chatRoomId);

    // Create dynamic option list based on archive status
    List<String> conversationOptions =
        List.from(R.lists.conversationOptionText);
    // Use group-specific options but ensure destructive "Delete chat"
    // option is not available for groups.
    List<String> groupConversationOptions =
        List.from(R.lists.groupConversationOptionText)
          ..removeWhere((opt) => opt.trim().toLowerCase() == 'delete chat');

    // Replace "Archive chat" with "Unarchive chat" if the chat is archived
    final archiveIndex = conversationOptions.indexOf("Archive chat");
    if (archiveIndex != -1) {
      conversationOptions[archiveIndex] =
          isArchived ? "Unarchive chat" : "Archive chat";
    }

    /// Perform the actual leave group action
    void performLeaveGroup() {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(
          child: CircularProgressIndicator(),
        ),
      );

      GroupChatService().leaveGroup(
        groupId: groupConv!.groupId,
        onSuccess: () {
          Navigator.of(context).pop(); // Close loading dialog

          // Send notification message
          GroupChatService().sendGroupMessage(
            groupId: groupConv.groupId,
            message: "left the group",
            type: MessageType.chatNotification.toShortString(),
            ref: ref,
            onFailed: (error) {
              print("Failed to send leave notification: $error");
            },
          );

          CustomSnackBar(context).show(
            message: "You have left the group",
            isError: false,
          );

          // Navigate back to the previous screen
          Navigator.pop(context);
        },
        onFailed: (error) {
          Navigator.of(context).pop(); // Close loading dialog
          CustomSnackBar(context).show(
            message: error,
            isError: true,
          );
        },
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onLongPress: () {
            final renderBox =
                context.findRenderObject() as RenderBox; // Cast to RenderBox
            final position =
                renderBox.localToGlobal(Offset.zero); // Get global position
            final adjustedPosition =
                Offset(position.dx + 100.0, position.dy + 20);
            CustomIconPopupMenu(context).show(
                position: adjustedPosition,
                optionText: isGroupConversation
                    ? groupConversationOptions
                    : conversationOptions,
                onChanged: (selected) {
                  switch (selected) {
                    case "Pin/Unpin":
                      if (isRegularConversation && regularConv != null) {
                        if (conversation.isPinned) {
                          ConversationService().pinUnpinConversation(
                              isPinned: false,
                              chatRoomId: regularConv.chatRoomId);
                        } else {
                          ConversationService().pinUnpinConversation(
                              isPinned: true,
                              chatRoomId: regularConv.chatRoomId);
                        }
                      } else if (isGroupConversation && groupConv != null) {
                        // Handle group conversation pin/unpin
                        if (conversation.isPinned) {
                          GroupChatService().pinUnpinGroupConversation(
                              isPinned: false, groupId: groupConv.groupId);
                        } else {
                          GroupChatService().pinUnpinGroupConversation(
                              isPinned: true, groupId: groupConv.groupId);
                        }
                      }
                      break;
                    case "Delete chat":
                      if (isRegularConversation && regularConv != null) {
                        ConfirmationDialog().show(
                            context: context,
                            title: "Delete Chat",
                            description:
                                "Are you sure you want to delete all messages",
                            onConfirm: () async {
                              Navigator.pop(context);
                              LoadingIndicatorDialog(context).show();
                              await ChatService().deleteChatForEveryone(
                                  chatRoomId: regularConv.chatRoomId,
                                  contactId: regularConv.contactId,
                                  ref: ref,
                                  onSuccess: () {
                                    LoadingIndicatorDialog(context).hide();
                                    CustomSnackBar(context).show(
                                      message: "Chat has been deleted",
                                      isError: false,
                                    );
                                  },
                                  onFailed: (error) {
                                    LoadingIndicatorDialog(context).hide();
                                    CustomSnackBar(context).show(
                                      message: "Failed to delete chat",
                                      isError: true,
                                    );
                                  });
                            });
                      }
                      break;
                    case "Clear chat":
                      if (isRegularConversation && regularConv != null) {
                        // Show confirmation dialog
                        ConfirmationDialog().show(
                            context: context,
                            title: "Clear Chat",
                            description:
                                "Are you sure you want to clear all messages",
                            onConfirm: () async {
                              Navigator.pop(context);
                              LoadingIndicatorDialog(context).show();
                              await ChatService().clearChatForMe(
                                chatRoomId: regularConv.chatRoomId,
                                onSuccess: () {
                                  CustomSnackBar(context).show(
                                    message: "Chat has been cleared",
                                    isError: false,
                                  );
                                },
                              );
                              if (context.mounted) {
                                LoadingIndicatorDialog(context).hide();
                              }
                            });
                      } else if (isGroupConversation && groupConv != null) {
                        // Show confirmation dialog
                        ConfirmationDialog().show(
                            context: context,
                            title: "Clear Chat",
                            description:
                                "Are you sure you want to clear all messages",
                            onConfirm: () async {
                              Navigator.pop(context);
                              LoadingIndicatorDialog(context).show();
                              await GroupChatService().clearGroupChatForMe(
                                groupId: groupConv.groupId,
                                onSuccess: () {
                                  LoadingIndicatorDialog(context).hide();
                                  CustomSnackBar(context).show(
                                    message: "Chat has been cleared",
                                    isError: false,
                                  );
                                },
                                onError: (error) {
                                  LoadingIndicatorDialog(context).hide();
                                  CustomSnackBar(context).show(
                                    message: "Failed to clear chat",
                                    isError: true,
                                  );
                                },
                              );
                            });
                      }

                      break;
                    case "Mark as read/unread":
                      if (isRegularConversation && regularConv != null) {
                        if (regularConv.status == "read") {
                          ConversationService().markReadUnreadConversation(
                              markRead: false,
                              chatRoomId: regularConv.chatRoomId);
                        } else {
                          ConversationService().markReadUnreadConversation(
                              markRead: true,
                              chatRoomId: regularConv.chatRoomId);
                        }
                      } else if (isGroupConversation && groupConv != null) {
                        // Handle group conversation read/unread
                        if (groupConv.status == "read") {
                          // Mark as unread - you might need to implement this in GroupChatService
                        } else {
                          GroupChatService().markGroupConversationAsRead(
                              groupId: groupConv.groupId);
                        }
                      }
                      break;
                    case "Mute/Unmute chat":
                      if (isRegularConversation && regularConv != null) {
                        if (conversation.muteChat) {
                          ConversationService().muteChatConversation(
                              chatRoomId: regularConv.chatRoomId,
                              muteChat: false);
                        } else {
                          ConversationService().muteChatConversation(
                              chatRoomId: regularConv.chatRoomId,
                              muteChat: true);
                        }
                      } else if (isGroupConversation && groupConv != null) {
                        // Handle group conversation mute/unmute
                        if (conversation.muteChat) {
                          GroupChatService().muteGroupConversation(
                              groupId: groupConv.groupId, muteChat: false);
                        } else {
                          GroupChatService().muteGroupConversation(
                              groupId: groupConv.groupId, muteChat: true);
                        }
                      }
                      break;
                    case "Block this contact":
                      if (isRegularConversation &&
                          regularConv != null &&
                          !isMe) {
                        ConfirmationDialog().show(
                            context: context,
                            title: "Block Contact",
                            confirmButtonText: "Block",
                            description:
                                "Are you sure you want to block this contact",
                            onConfirm: () async {
                              Navigator.pop(context);
                              LoadingIndicatorDialog(context).show();
                              await ContactsService().blockContact(
                                  contactId: regularConv.contactId,
                                  onSuccess: () {
                                    LoadingIndicatorDialog(context).hide();
                                    CustomSnackBar(context).show(
                                      message: "Contact has been blocked",
                                      isError: false,
                                    );
                                    ConversationService().deleteMyConversation(
                                        chatRoomId: regularConv.chatRoomId);
                                  },
                                  onError: (error) {
                                    LoadingIndicatorDialog(context).hide();
                                    CustomSnackBar(context).show(
                                      message: "Failed to block contact",
                                      isError: true,
                                    );
                                  });
                            });
                      } else if (isMe) {
                        CustomSnackBar(context).show(
                          message: "You cannot block yourself",
                          isError: true,
                        );
                      } else {
                        CustomSnackBar(context).show(
                          message:
                              "Groups cannot be blocked. Leave the group instead.",
                          isError: true,
                        );
                      }
                      // Note: Blocking doesn't apply to group conversations
                      break;
                    case "View contact":
                      if (isRegularConversation && regularConv != null) {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatProfileScreen(
                                contactDetail: regularConv.contactDetail,
                              ),
                            ));
                      } else if (isGroupConversation && groupConv != null) {
                        // Navigate to group info screen
                        // Navigator.push(context, MaterialPageRoute(
                        //   builder: (context) => GroupInfoScreen(groupModel: groupConv.groupDetails)
                        // ));
                      }
                      break;
                    case "Leave group":
                      if (isGroupConversation && groupConv != null) {
                        /// Handle leaving the group with admin validation

                        // Admins cannot leave the group directly
                        if (groupConv.groupDetails.groupAdmins.length == 1 &&
                            groupConv.groupDetails.groupAdmins.contains(
                                AuthService().getCurrentUser()!.phoneNumber!)) {
                          CustomSnackBar(context).show(
                            message:
                                "As the only admin, you cannot leave the group. Please appoint a new admin first.",
                            isError: true,
                          );
                          return;
                        }

                        // Show confirmation dialog
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: Text(
                                  AppLocalizations.of(context)!.leaveGroup),
                              content: Text(
                                AppLocalizations.of(context)!
                                    .areYouSureYouWantToLeaveTheGroup,
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: Text(
                                      AppLocalizations.of(context)!.cancel),
                                ),
                                TextButton(
                                  style: TextButton.styleFrom(
                                    foregroundColor:
                                        Theme.of(context).colorScheme.error,
                                  ),
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    performLeaveGroup();
                                  },
                                  child:
                                      Text(AppLocalizations.of(context)!.leave),
                                ),
                              ],
                            );
                          },
                        );
                      }
                      break;
                    case "View group info":
                      if (isGroupConversation && groupConv != null) {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => GroupInfoScreen(
                                  groupModel: groupConv.groupDetails),
                            ));
                      }
                      break;

                    case "Archive chat":
                      ConfirmationDialog().show(
                          context: context,
                          confirmButtonText: "Archive",
                          title: "Archive Chat",
                          description:
                              "Are you sure you want to archive this chat?",
                          onConfirm: () async {
                            Navigator.pop(context);
                            // LoadingIndicatorDialog(context).show();
                            await ref
                                .read(chatFilterNotifierProvider.notifier)
                                .createOrAddToArchiveFilter(
                                  chatRoomId: chatRoomId,
                                  onSuccess: () {
                                    //   LoadingIndicatorDialog(context).hide();
                                    CustomSnackBar(context).show(
                                      message: "Chat has been archived",
                                      isError: false,
                                    );
                                  },
                                  onFailed: (error) {
                                    print('Failed to archive chat: $error');
                                    //   LoadingIndicatorDialog(context).hide();
                                    CustomSnackBar(context).show(
                                      message: "Failed to archive chat",
                                      isError: true,
                                    );
                                  },
                                );
                          });
                      break;

                    case "Unarchive chat":
                      ConfirmationDialog().show(
                          context: context,
                          confirmButtonText: "Unarchive",
                          title: "Unarchive Chat",
                          description:
                              "Are you sure you want to unarchive this chat?",
                          onConfirm: () async {
                            Navigator.pop(context);
                            // LoadingIndicatorDialog(context).show();
                            await ref
                                .read(chatFilterNotifierProvider.notifier)
                                .removeFromArchiveFilter(
                                  chatRoomId: chatRoomId,
                                  onSuccess: () {
                                    //  LoadingIndicatorDialog(context).hide();
                                    CustomSnackBar(context).show(
                                      message: "Chat has been unarchived",
                                      isError: false,
                                    );
                                  },
                                  onFailed: (error) {
                                    //  LoadingIndicatorDialog(context).hide();
                                    CustomSnackBar(context).show(
                                      message: "Failed to unarchive chat",
                                      isError: true,
                                    );
                                  },
                                );
                          });
                      break;
                  }
                });
          },
          onTap: () {
            if (isRegularConversation && regularConv != null) {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => ChatScreen(
                          contactDetail: regularConv.contactDetail)));
            } else if (isGroupConversation && groupConv != null) {
              // Navigate to group chat screen
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          GroupChatScreen(groupModel: groupConv.groupDetails)));
            }
          },
          child: Container(
            margin: EdgeInsets.only(bottom: 15.h),
            padding: EdgeInsets.only(
                top: 10.h, bottom: 10.h, right: 10.w, left: 15.w),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: colorScheme.outline),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Stack(
                        children: [
                          CustomProfileAvatar(
                            size: 50,
                            image: isRegularConversation
                                ? contactDetail?.profileImage?.image
                                : groupDetails?.groupImage?.image,
                            privacy: isRegularConversation
                                ? contactDetail?.profileImage?.privacy
                                : groupDetails?.groupImage?.privacy,
                            forceShow: isRegularConversation ? (isMe) : false,
                            name: isRegularConversation
                                ? contactDetail?.name.name
                                : null,
                            username: isRegularConversation
                                ? contactDetail?.username
                                : null,
                            namePrivacy: isRegularConversation
                                ? contactDetail?.name.privacy
                                : null,
                          ),
                          if (isRegularConversation &&
                              contactDetail != null &&
                              !isMe)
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

                                      final status =
                                          VisibilityStatus.fromString(
                                        statusData['status'] ?? 'offline',
                                      );
                                      // final lastSeen = statusData['lastSeen'] != null
                                      //     ? DateTime.fromMillisecondsSinceEpoch(
                                      //         statusData['lastSeen'])
                                      //     : null;

                                      // // Determine the actual display status
                                      // final displayStatus =
                                      //     _getDisplayStatus(status, lastSeen);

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
                          // Positioned(
                          //   top: 0,
                          //   right: 0,
                          //   child: Container(
                          //     width: 15.h,
                          //     height: 15.h,
                          //     decoration: BoxDecoration(
                          //         color: colorScheme.surface,
                          //         border: Border.all(
                          //             color: Color(0xff0ED290), width: 4),
                          //         shape: BoxShape.circle),
                          //   ),
                          // ),
                        ],
                      ),
                      SizedBox(width: 15.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getDisplayName(
                                isRegularConversation: isRegularConversation,
                                isMe: isMe,
                                contactNickname: contactNickname,
                                contactDetail: contactDetail,
                                groupDetails: groupDetails,
                              ),
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 16.sp,
                              ),
                            ),
                            // Subtitle with typing indicator priority
                            Consumer(
                              builder: (context, ref, child) {
                                // Watch typing status based on conversation type
                                final typingAsync = isGroupConversation
                                    ? ref.watch(
                                        groupTypingUsersProvider(chatRoomId))
                                    : ref.watch(
                                        typingStatusProvider(chatRoomId));

                                // Determine if someone is typing
                                bool isTyping = false;
                                String typingText = 'typing...';

                                if (isGroupConversation) {
                                  final users = typingAsync.valueOrNull
                                          as List<dynamic>? ??
                                      [];
                                  if (users.isNotEmpty) {
                                    isTyping = true;
                                    typingText = TypingIndicatorService
                                        .formatGroupTypingText(
                                      users.cast(),
                                    );
                                  }
                                } else {
                                  isTyping =
                                      (typingAsync.valueOrNull as bool?) ??
                                          false;
                                }

                                // Show typing indicator if active
                                if (isTyping) {
                                  return AnimatedOpacity(
                                    opacity: 1.0,
                                    duration: const Duration(milliseconds: 200),
                                    child: Text(
                                      typingText,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodySmall?.copyWith(
                                        fontSize: 14.sp,
                                        color: colorScheme.primary,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  );
                                }

                                // Show normal last message
                                return RichText(
                                  overflow: TextOverflow.ellipsis,
                                  text: TextSpan(
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 14.sp,
                                      color: colorScheme.tertiaryFixed,
                                    ),
                                    children: [
                                      if (isRegularConversation &&
                                          !isChatRoomHaveAnyMessage)
                                        ...[]
                                      else ...[
                                        if (conversation.isFromMe)
                                          TextSpan(
                                            text: 'me: ',
                                            style:
                                                textTheme.bodySmall?.copyWith(
                                              fontSize: 12.sp,
                                              color: colorScheme.secondaryFixed,
                                            ),
                                          ),
                                        // If a draft exists for this chat, show it in place of lastMessage
                                        if (draftAsync.asData?.value != null)
                                          TextSpan(
                                            text:
                                                'Draft: ${draftAsync.asData!.value!.messageText}',
                                            style:
                                                textTheme.bodySmall?.copyWith(
                                              fontSize: 14.sp,
                                              color: colorScheme.tertiaryFixed,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          )
                                        else
                                          TextSpan(
                                            text: conversation.lastMessage,
                                            style:
                                                textTheme.bodySmall?.copyWith(
                                              fontSize: 14.sp,
                                              color: colorScheme.tertiaryFixed,
                                            ),
                                          ),
                                      ]
                                    ],
                                  ),
                                );
                              },
                            )
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text(
                      formatTimestamp(conversation.timestamp),
                      // conversation.time,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 12.sp,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(5.h),
                          decoration: BoxDecoration(
                            color: conversation.unreadMessageCount != 0
                                ? colorScheme.primary
                                : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              conversation.unreadMessageCount != 0
                                  ? "${conversation.unreadMessageCount}+"
                                  : "",
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 10.sp,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                        if (conversation.isPinned)
                          Icon(
                            Icons.push_pin_outlined,
                            size: 23.sp,
                          ),
                        if (conversation.muteChat)
                          Icon(
                            Icons.notifications_off_outlined,
                            size: 23.sp,
                          )
                      ],
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
        if (status != "read")
          Positioned(
            top: -8.h,
            right: 15.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: status == "unread"
                    ? Color(0xffF29C1F)
                    : status == "new"
                        ? colorScheme.primary
                        : Color(0xff0ED290),
                borderRadius: BorderRadius.circular(2.r),
              ),
              child: Center(
                child: Text(
                  status,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 9.sp,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  String formatTimestamp(DateTime dateTime) {
    final now = DateTime.now();
    final isToday = dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;

    if (isToday) {
      return DateFormat('hh:mm a').format(dateTime); // e.g., 08:30 PM
    } else {
      return DateFormat('dd/MM/yyyy').format(dateTime); // e.g., 31/01/2025
    }
  }

  String _getDisplayName({
    required bool isRegularConversation,
    required bool isMe,
    required String? contactNickname,
    required ContactUserModel? contactDetail,
    required GroupChatModel? groupDetails,
  }) {
    if (isRegularConversation) {
      return _getContactDisplayName(
        isMe: isMe,
        contactNickname: contactNickname,
        contactDetail: contactDetail,
      );
    } else {
      return groupDetails?.groupName ?? 'Group Chat';
    }
  }

  String _getContactDisplayName({
    required bool isMe,
    required String? contactNickname,
    required ContactUserModel? contactDetail,
  }) {
    if (contactDetail == null) return 'Unknown Contact';

    final displayName = contactNickname ?? _getContactName(contactDetail);
    return isMe ? '$displayName (You)' : displayName;
  }

  String _getContactName(ContactUserModel contactDetail) {
    final hasPublicName = contactDetail.name.privacy != PrivacyLevel.private;
    return hasPublicName
        ? contactDetail.name.name
        : '@${contactDetail.username}';
  }
}
