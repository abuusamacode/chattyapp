import 'package:chattik/app_data/local/mappers/user_profile_mapper.dart';
import 'package:chattik/app_data/resources/resource.dart';
import 'package:chattik/global_widgets/dialog_box/confirmation_dialog.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/popup_menu/custom_icon_popup_menu.dart';
import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/chat_profile/chat_profile_screen.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_service.dart';
import 'package:chattik/screens/dashboard/chats/conversations/provider/chat_filter_provider.dart';
import 'package:chattik/screens/dashboard/chats/conversations/service/conversation_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:chattik/screens/drawer/manage_groups/screens/group_info_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/screens/dashboard/chats/conversations/provider/local_conversation_provider.dart';
import 'package:chattik/screens/dashboard/chats/conversations/provider/filtered_conversations_provider.dart';
import 'package:chattik/screens/dashboard/chats/chat/chat_screen.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/drawer/manage_groups/screens/group_chat_screen.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/local_database/local_database_helper.dart';
import 'package:intl/intl.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LocalConversationTile extends ConsumerWidget {
  final LocalConversationItem conversation;

  const LocalConversationTile({
    super.key,
    required this.conversation,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Check if this conversation is archived
    final archiveFilter = ref.watch(archiveFilterProvider);
    final isArchived = archiveFilter != null &&
        archiveFilter.includedChatIds.contains(conversation.chatRoomId);

    // Create dynamic option list based on conversation type
    List<String> conversationOptions = conversation.isGroup
        ? List.from(R.lists.groupConversationOptionText)
        : List.from(R.lists.conversationOptionText);

    // Replace "Archive chat" with "Unarchive chat" if the chat is archived
    final archiveIndex = conversationOptions.indexOf("Archive chat");
    if (archiveIndex != -1) {
      conversationOptions[archiveIndex] =
          isArchived ? "Unarchive chat" : "Archive chat";
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: () => _navigateToChat(context),
          onLongPress: () {
            final renderBox = context.findRenderObject() as RenderBox;
            final position = renderBox.localToGlobal(Offset.zero);
            final adjustedPosition =
                Offset(position.dx + 100.0, position.dy + 20);
            CustomIconPopupMenu(context).show(
                position: adjustedPosition,
                optionText: conversationOptions,
                onChanged: (selected) {
                  _handleMenuAction(context, selected, ref);
                });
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
                      // Avatar (offline: no status dot, but same component)
                      CustomProfileAvatar(
                        size: 50,
                        image: null, // Offline tile: no remote image
                        name: conversation.contactName,
                        username: conversation.contactName,
                      ),
                      SizedBox(width: 15.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              conversation.contactName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 16.sp,
                              ),
                            ),
                            RichText(
                              overflow: TextOverflow.ellipsis,
                              text: TextSpan(
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: 14.sp,
                                  color: colorScheme.tertiaryFixed,
                                ),
                                children: [
                                  if (conversation.isFromMe)
                                    TextSpan(
                                      text: 'me: ',
                                      style: textTheme.bodySmall?.copyWith(
                                        fontSize: 12.sp,
                                        color: colorScheme.secondaryFixed,
                                      ),
                                    ),
                                  TextSpan(
                                    text: conversation.lastMessage,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 14.sp,
                                      color: colorScheme.tertiaryFixed,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text(
                      _formatTimestamp(conversation.timestamp),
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
                          ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (conversation.status != "read")
          Positioned(
            top: -8.h,
            right: 15.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: conversation.status == "unread"
                    ? const Color(0xffF29C1F)
                    : conversation.status == "new"
                        ? colorScheme.primary
                        : const Color(0xff0ED290),
                borderRadius: BorderRadius.circular(2.r),
              ),
              child: Center(
                child: Text(
                  conversation.status,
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

  void _handleMenuAction(BuildContext context, String action, WidgetRef ref) {
    switch (action) {
      case "Pin/Unpin":
        if (conversation.isGroup) {
          GroupChatService().pinUnpinGroupConversation(
            isPinned: !conversation.isPinned,
            groupId: conversation.contactId,
          );
        } else {
          ConversationService().pinUnpinConversation(
            isPinned: !conversation.isPinned,
            chatRoomId: conversation.chatRoomId,
          );
        }
        break;
      case "Delete chat":
        if (!conversation.isGroup) {
          ConfirmationDialog().show(
            context: context,
            title: "Delete Chat",
            description: "Are you sure you want to delete all messages",
            onConfirm: () async {
              Navigator.pop(context);
              LoadingIndicatorDialog(context).show();
              await ChatService().deleteChatForEveryone(
                chatRoomId: conversation.chatRoomId,
                contactId: conversation.contactId,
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
                },
              );
            },
          );
        }
        break;
      case "Clear chat":
        ConfirmationDialog().show(
          context: context,
          title: "Clear Chat",
          description: "Are you sure you want to clear all messages",
          onConfirm: () async {
            Navigator.pop(context);
            LoadingIndicatorDialog(context).show();
            if (conversation.isGroup) {
              await GroupChatService().clearGroupChatForMe(
                groupId: conversation.contactId,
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
                    message: error,
                    isError: true,
                  );
                },
              );
            } else {
              await ChatService().clearChatForMe(
                chatRoomId: conversation.chatRoomId,
                onSuccess: () {
                  LoadingIndicatorDialog(context).hide();
                  CustomSnackBar(context).show(
                    message: "Chat has been cleared",
                    isError: false,
                  );
                },
              );
            }
          },
        );
        break;
      case "Mark as read/unread":
        if (conversation.isGroup) {
          if (conversation.status == "read") {
            // Mark as unread for group - may need implementation
            CustomSnackBar(context).show(
              message: "Mark as unread for groups coming soon",
              isError: false,
            );
          } else {
            GroupChatService().markGroupConversationAsRead(
              groupId: conversation.contactId,
            );
          }
        } else {
          if (conversation.status == "read") {
            ConversationService().markReadUnreadConversation(
              markRead: false,
              chatRoomId: conversation.chatRoomId,
            );
          } else {
            ConversationService().markReadUnreadConversation(
              markRead: true,
              chatRoomId: conversation.chatRoomId,
            );
          }
        }
        break;
      case "Mute/Unmute chat":
        if (conversation.isGroup) {
          GroupChatService().muteGroupConversation(
            groupId: conversation.contactId,
            muteChat: !conversation.muteChat,
          );
        } else {
          ConversationService().muteChatConversation(
            chatRoomId: conversation.chatRoomId,
            muteChat: !conversation.muteChat,
          );
        }
        break;
      case "Block this contact":
        if (!conversation.isGroup) {
          ConfirmationDialog().show(
            context: context,
            title: "Block Contact",
            confirmButtonText: "Block",
            description: "Are you sure you want to block this contact",
            onConfirm: () async {
              Navigator.pop(context);
              LoadingIndicatorDialog(context).show();
              await ContactsService().blockContact(
                contactId: conversation.contactId,
                onSuccess: () {
                  LoadingIndicatorDialog(context).hide();
                  CustomSnackBar(context).show(
                    message: "Contact has been blocked",
                    isError: false,
                  );
                  ConversationService().deleteMyConversation(
                    chatRoomId: conversation.chatRoomId,
                  );
                },
                onError: (error) {
                  LoadingIndicatorDialog(context).hide();
                  CustomSnackBar(context).show(
                    message: "Failed to block contact",
                    isError: true,
                  );
                },
              );
            },
          );
        }
        break;
      case "View contact":
        if (!conversation.isGroup) {
          getLocalContactModel(conversation.contactId).then((contactModel) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ChatProfileScreen(
                  contactDetail: contactModel,
                ),
              ),
            );
          });
        }
        break;
      case "Leave group":
        if (conversation.isGroup) {
          getLocalGroupModel(conversation.contactId).then((groupModel) async {
            if (groupModel != null) {
              // Check if user is the only admin
              final currentUserPhone =
                  AuthService().getCurrentUser()?.phoneNumber;
              if (currentUserPhone != null &&
                  groupModel.groupAdmins.length == 1 &&
                  groupModel.groupAdmins.contains(currentUserPhone)) {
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
                builder: (BuildContext dialogContext) {
                  return AlertDialog(
                    title: Text(AppLocalizations.of(context)!.leaveGroup),
                    content: Text(
                      AppLocalizations.of(context)!
                          .areYouSureYouWantToLeaveTheGroup,
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: Text(AppLocalizations.of(context)!.cancel),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: Theme.of(context).colorScheme.error,
                        ),
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                          _performLeaveGroup(context, groupModel.groupId, ref);
                        },
                        child: Text(AppLocalizations.of(context)!.leave),
                      ),
                    ],
                  );
                },
              );
            }
          });
        }
        break;
      case "View group info":
        if (conversation.isGroup) {
          getLocalGroupModel(conversation.contactId).then((groupModel) {
            if (groupModel != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GroupInfoScreen(groupModel: groupModel),
                ),
              );
            }
          });
        }
        break;
      case "Archive chat":
        ConfirmationDialog().show(
          context: context,
          confirmButtonText: "Archive",
          title: "Archive Chat",
          description: "Are you sure you want to archive this chat?",
          onConfirm: () async {
            Navigator.pop(context);
            await ref
                .read(chatFilterNotifierProvider.notifier)
                .createOrAddToArchiveFilter(
                  chatRoomId: conversation.chatRoomId,
                  onSuccess: () {
                    CustomSnackBar(context).show(
                      message: "Chat has been archived",
                      isError: false,
                    );
                  },
                );
          },
        );
        break;
      case "Unarchive chat":
        ConfirmationDialog().show(
          context: context,
          confirmButtonText: "Unarchive",
          title: "Unarchive Chat",
          description: "Are you sure you want to unarchive this chat?",
          onConfirm: () async {
            Navigator.pop(context);
            await ref
                .read(chatFilterNotifierProvider.notifier)
                .removeFromArchiveFilter(
                  chatRoomId: conversation.chatRoomId,
                  onSuccess: () {
                    CustomSnackBar(context).show(
                      message: "Chat has been unarchived",
                      isError: false,
                    );
                  },
                );
          },
        );
        break;
    }
  }

  void _performLeaveGroup(BuildContext context, String groupId, WidgetRef ref) {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: CircularProgressIndicator(),
      ),
    );

    GroupChatService().leaveGroup(
      groupId: groupId,
      onSuccess: () {
        Navigator.of(context).pop(); // Close loading dialog

        // Send notification message
        GroupChatService().sendGroupMessage(
          groupId: groupId,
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

  void _navigateToChat(BuildContext context) async {
    try {
      if (conversation.isGroup) {
        // Navigate to group chat - ensure complete data with members
        GroupChatModel? groupModel =
            await getLocalGroupModel(conversation.contactId);

        // CRITICAL FIX: Check if group data is null, incomplete, or missing members
        // Fetch from Firebase if group name is empty OR members list is empty/incomplete
        if (groupModel == null ||
            groupModel.groupName.isEmpty ||
            groupModel.members.isEmpty) {
          try {
            groupModel =
                await GroupChatService().getGroupById(conversation.contactId);

            // Verify we got complete data with members
            if (groupModel == null || groupModel.members.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      AppLocalizations.of(context)!.groupChatNotFoundLocally),
                  backgroundColor: Colors.orange,
                ),
              );
              return;
            }

            // CRITICAL FIX: Cache the fetched complete data to local database
            await LocalGroupChatService.storeGroupChatRoomLocally(
              groupChatModel: groupModel,
            );
          } catch (e) {
            print('Error fetching group from Firebase: $e');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    AppLocalizations.of(context)!.groupChatNotFoundLocally),
                backgroundColor: Colors.orange,
              ),
            );
            return;
          }
        }

        if (groupModel.members.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GroupChatScreen(groupModel: groupModel!),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text(AppLocalizations.of(context)!.groupChatNotFoundLocally),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } else {
        // Navigate to individual chat - fetch from local database
        final contactModel = await getLocalContactModel(conversation.contactId);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(contactDetail: contactModel),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.errorNavigatingToChat),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<ContactUserModel> getLocalContactModel(String contactId) async {
    try {
      // Fetch from local Drift database first
      final db = LocalDatabaseHelper.database;
      final localProfile =
          await db.localUserProfileDao.getProfileById(contactId);

      if (localProfile != null) {
        // Convert LocalUserProfile (Drift) to ContactUserModel
        final contact =
            toContactUserModelFromDrift(localProfile, identifier: contactId);
        // Verify data is complete (not using phone number as name)
        if (contact.name.name != contactId && contact.name.name.isNotEmpty) {
          return contact;
        }
      }
    } catch (e) {
      print('Error fetching contact from local database: $e');
    }

    // Fetch from Firebase if local data not found or incomplete
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(contactId)
          .get();

      if (userDoc.exists) {
        return ContactUserModel.fromJson(
          json: userDoc.data()!,
          identifier: contactId,
        );
      }
    } catch (e) {
      print('Error fetching contact from Firebase: $e');
    }

    // Only use phone number as absolute last resort
    return ContactUserModel(
      username: contactId,
      email: EmailModel(
        email: '',
        privacy: PrivacyLevel.private,
        isVerified: false,
        canFind: false,
      ),
      phone: PhoneNoModel(
        number: contactId,
        dialCode: '',
        canFind: false,
      ),
      name: NameModel(
        name: contactId,
        privacy: PrivacyLevel.public,
      ),
      address: null,
      bio: null,
      dob: null,
      profileImage: null,
      gender: null,
      points: 0,
    );
  }

  Future<GroupChatModel?> getLocalGroupModel(String groupId) async {
    try {
      final db = LocalDatabaseHelper.database;
      final row = await db.localGroupChatRoomsDao.getGroupById(groupId);

      if (row != null) {
        final localGroup = LocalGroupChatRoomModel.fromDriftRow(row);
        return localGroup.toRemote();
      }
    } catch (e) {
      print('Error fetching group from local database: $e');
    }

    return null; // Return null if not found locally
  }

  String _formatTimestamp(DateTime dateTime) {
    final now = DateTime.now();
    final isToday = dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;

    if (isToday) {
      return DateFormat('hh:mm a').format(dateTime);
    } else {
      return DateFormat('dd/MM/yyyy').format(dateTime);
    }
  }
}
