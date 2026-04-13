import 'dart:io';
import 'package:chattik/app_data/service/encryption/strings_encryption_service.dart';
import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/base_message.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_status_timestamps.dart';
import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/chat_bubbles/helper/text_bubble.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_message_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/message_info/message_info_screen.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/message_pinning_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/message_starring_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/share_settings_validator.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_share_settings_validator.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import 'helper/media_bubble.dart';
import 'helper/group_reactions_bubble.dart';
import 'helper/swipe_to_reply_wrapper.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/forward_message_dialog.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/reply_indicator_widget.dart';
import 'package:chattik/screens/dashboard/chats/chat/provider/reply_state_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/app_data/service/multi_select/multi_select_controller_v2.dart';
import 'helper/revealable_widget.dart';
import 'media_preview_screen.dart';
import 'package:chattik/app_data/service/encryption/media_encryption_service.dart';
import '../../local_database/service/local_chat_service.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart';
import '../../local_database/provider/loacl_chat_room_meta_data_stream_provider.dart';

/// Adapter class to create a mock BaseMessage from reply metadata
class _ReplyMessageAdapter implements BaseMessage {
  final String _messageText;
  final MessageType _messageType;
  final String _messageId;
  final String _senderId;

  _ReplyMessageAdapter({
    required String messageText,
    required MessageType messageType,
    required String messageId,
    required String senderId,
  })  : _messageText = messageText,
        _messageType = messageType,
        _messageId = messageId,
        _senderId = senderId;

  @override
  String? get chatRoomId => null;

  @override
  String get message => _messageText;

  @override
  MessageType get type => _messageType;

  @override
  String get senderId => _senderId;

  @override
  String? get receiverId => null;

  @override
  String get messageId => _messageId;

  @override
  String? get reaction => null;

  @override
  String get status => 'sent';

  @override
  int? get giftPoints => null;

  @override
  List<String> get deletedBy => [];

  @override
  DateTime get timestamp => DateTime.now();

  @override
  MediaModel? get media => null;

  @override
  bool get isPinned => false;

  @override
  bool get isStarred => false;

  @override
  String? get repliedToMessageId => null;

  @override
  String? get repliedMessageText => null;

  @override
  String? get repliedToSenderId => null;

  @override
  MessageType? get repliedToMessageType => null;

  @override
  bool get isReply => false;

  @override
  bool get hasIndividualStatusTimestamps => false;

  @override
  bool get hasGroupStatusTimestamps => false;

  @override
  MessageStatusTimestamps? get individualStatusTimestamps => null;

  @override
  GroupMessageStatusTimestamps? get groupStatusTimestamps => null;

  @override
  SharedChatSettingsModel? get sharedSettings => null;

  @override
  int? get sharedSettingsVersion => null;
}

class SendMessageBubble extends ConsumerWidget {
  final bool showDeliveryStatus;
  final String chatRoomId;
  final BaseMessage message; // Changed to BaseMessage interface
  final Future<File?>? profileImage;
  final String? contactName;
  final double? fontSize;
  final bool isGroup;
  final List<BaseMessage>? allMessages; // For reply indicator
  final Map<String, String>? memberNames; // For group reactions detail
  final List<ContactUserModel>? groupMembers; // For group message info
  final Function(String messageId)? onScrollToMessage; // Add scroll callback
  // Add these parameters for share settings validation
  final String? contactId; // For individual chat validation
  final dynamic
      sharedSettings; // Can be SharedChatSettingsModel or GroupSharedSettings

  const SendMessageBubble({
    super.key,
    required this.message,
    required this.profileImage,
    required this.showDeliveryStatus,
    required this.chatRoomId,
    this.isGroup = false,
    this.fontSize,
    this.memberNames,
    this.groupMembers,
    this.contactName,
    this.allMessages,
    this.onScrollToMessage, // Add parameter
    this.contactId, // Add parameter
    this.sharedSettings, // Add parameter
  });

  // Helper constructor for MessageModel (backward compatibility)
  SendMessageBubble.fromMessageModel({
    super.key,
    required MessageModel messageModel,
    required this.profileImage,
    required this.showDeliveryStatus,
    required this.chatRoomId,
    this.isGroup = false,
    this.fontSize,
    this.memberNames,
    this.groupMembers,
    this.contactName,
    this.allMessages,
    this.onScrollToMessage, // Add parameter
    this.contactId, // Add parameter
    this.sharedSettings, // Add parameter
  }) : message = messageModel.asBaseMessage;

  void _showGroupReactionsDetail(BuildContext context) {
    if (isGroup && message is GroupMessageModel && memberNames != null) {
      GroupReactionsDetailBottomSheet.show(
        context,
        message: message as GroupMessageModel,
        memberNames: memberNames!,
      );
    }
  }

  void _showMessageInfo(BuildContext context) {
    if (showDeliveryStatus) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => MessageInfoScreen(
            message: message,
            isGroupMessage: isGroup,
            groupMembers: groupMembers,
          ),
        ),
      );
    } else {
      CustomSnackBar(context).show(
        message:
            AppLocalizations.of(context)!.deliveryStatusIsDisabledForThisChat,
        isError: true,
      );
    }
  }

  void _showMessageOptions(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.info_outline, color: colorScheme.primary),
                title: Text(AppLocalizations.of(context)!.messageInfo,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                    )),
                onTap: () {
                  Navigator.pop(context);
                  _showMessageInfo(context);
                },
              ),
              // Copy option with validation
              if (message.type == MessageType.text)
                ListTile(
                  leading: Icon(Icons.copy, color: colorScheme.primary),
                  title: Text(AppLocalizations.of(context)!.copy,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 14.sp,
                      )),
                  onTap: () {
                    Navigator.pop(context);
                    _handleCopyMessage(context);
                  },
                ),
              ListTile(
                leading: Icon(
                    message.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                    color: colorScheme.primary),
                title: Text(
                    message.isPinned
                        ? AppLocalizations.of(context)!.unpin
                        : AppLocalizations.of(context)!.pin,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                    )),
                onTap: () async {
                  Navigator.pop(context);
                  await _handlePinMessage(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.star, color: colorScheme.primary),
                title: Text(
                    message.isStarred
                        ? AppLocalizations.of(context)!.unstar
                        : AppLocalizations.of(context)!.star,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                    )),
                onTap: () async {
                  await _handleStarMessage(context);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.reply, color: colorScheme.primary),
                title: Text(AppLocalizations.of(context)!.reply,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                    )),
                onTap: () {
                  Navigator.pop(context);
                  _handleReplyMessage(context, ref);
                },
              ),
              // Forward option with validation
              if (message.status != 'failed' &&
                  message.type != MessageType.gift)
                ListTile(
                  leading: Icon(Icons.forward, color: colorScheme.primary),
                  title: Text(AppLocalizations.of(context)!.forward,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 14.sp,
                      )),
                  onTap: () {
                    Navigator.pop(context);
                    _handleForwardMessage(context);
                  },
                ),
              ListTile(
                leading: Icon(Icons.delete, color: colorScheme.error),
                title: Text(AppLocalizations.of(context)!.delete,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                    )),
                onTap: () {
                  Navigator.pop(context);
                  _handleDeleteMessage(context, ref);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// Handle copy message with share settings validation
  void _handleCopyMessage(BuildContext context) {
    // Prevent copying deleted messages
    if (_isMessageDeleted(message)) {
      CustomSnackBar(context).show(
        message: 'Cannot copy deleted message',
        isError: true,
      );
      return;
    }

    if (isGroup) {
      // For group chats, validate using GroupShareSettingsValidator
      if (sharedSettings != null) {
        GroupShareSettingsValidator().validateAndPerform(
          sharedSettings: sharedSettings,
          action: 'copy',
          context: context,
          onAllowed: () {
            Clipboard.setData(ClipboardData(text: message.message));
            CustomSnackBar(context).show(
              message: AppLocalizations.of(context)!.messageCopied,
              isError: false,
            );
          },
        );
      } else {
        // Fallback: allow if no settings available
        Clipboard.setData(ClipboardData(text: message.message));
        CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!.messageCopied,
          isError: false,
        );
      }
    } else {
      // For individual chats, prefer message snapshot, then fallback to chat-level settings
      final messageSnapshot = message.sharedSettings;
      if (messageSnapshot != null) {
        // Use per-message snapshot (synchronous)
        ShareSettingsValidator().validateSnapshotAndPerform(
          snapshot: messageSnapshot,
          action: 'copy',
          context: context,
          onAllowed: () {
            Clipboard.setData(ClipboardData(text: message.message));
            CustomSnackBar(context).show(
              message: AppLocalizations.of(context)!.messageCopied,
              isError: false,
            );
          },
        );
      } else if (contactId != null) {
        // Fallback: use chat-level settings (async)
        ShareSettingsValidator().validateAndPerform(
          chatRoomId: chatRoomId,
          contactId: contactId!,
          action: 'copy',
          context: context,
          onAllowed: () {
            Clipboard.setData(ClipboardData(text: message.message));
            CustomSnackBar(context).show(
              message: AppLocalizations.of(context)!.messageCopied,
              isError: false,
            );
          },
        );
      } else {
        // Fallback: allow if no contactId or snapshot available
        Clipboard.setData(ClipboardData(text: message.message));
        CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!.messageCopied,
          isError: false,
        );
      }
    }
  }

  /// Handle forward message with share settings validation
  void _handleForwardMessage(BuildContext context) {
    // Prevent forwarding deleted messages
    if (_isMessageDeleted(message)) {
      CustomSnackBar(context).show(
        message: 'Cannot forward deleted message',
        isError: true,
      );
      return;
    }

    if (isGroup) {
      // For group chats, validate using GroupShareSettingsValidator
      if (sharedSettings != null) {
        GroupShareSettingsValidator().validateAndPerform(
          sharedSettings: sharedSettings,
          action: 'forward',
          context: context,
          onAllowed: () {
            showDialog(
              context: context,
              builder: (ctx) => ForwardMessageDialog(
                message: message,
                onConfirm: (selectedIds) {
                  // Success feedback is already handled in the dialog
                },
              ),
            );
          },
        );
      } else {
        // Fallback: allow if no settings available
        showDialog(
          context: context,
          builder: (ctx) => ForwardMessageDialog(
            message: message,
            onConfirm: (selectedIds) {
              // Success feedback is already handled in the dialog
            },
          ),
        );
      }
    } else {
      // For individual chats, prefer message snapshot, then fallback to chat-level settings
      final messageSnapshot = message.sharedSettings;
      if (messageSnapshot != null) {
        // Use per-message snapshot (synchronous)
        ShareSettingsValidator().validateSnapshotAndPerform(
          snapshot: messageSnapshot,
          action: 'forward',
          context: context,
          onAllowed: () {
            showDialog(
              context: context,
              builder: (ctx) => ForwardMessageDialog(
                message: message,
                onConfirm: (selectedIds) {
                  // Success feedback is already handled in the dialog
                },
              ),
            );
          },
        );
      } else if (contactId != null) {
        // Fallback: use chat-level settings (async)
        ShareSettingsValidator().validateAndPerform(
          chatRoomId: chatRoomId,
          contactId: contactId!,
          action: 'forward',
          context: context,
          onAllowed: () {
            showDialog(
              context: context,
              builder: (ctx) => ForwardMessageDialog(
                message: message,
                onConfirm: (selectedIds) {
                  // Success feedback is already handled in the dialog
                },
              ),
            );
          },
        );
      } else {
        // Fallback: allow if no contactId or snapshot available
        showDialog(
          context: context,
          builder: (ctx) => ForwardMessageDialog(
            message: message,
            onConfirm: (selectedIds) {
              // Success feedback is already handled in the dialog
            },
          ),
        );
      }
    }
  }

  // void _showMessageInfo(BuildContext context) {
  //   print(groupMembers);
  //   Navigator.of(context).push(
  //     MaterialPageRoute(
  //       builder: (context) => MessageInfoScreen(
  //         message: message,
  //         isGroupMessage: isGroup,
  //         groupMembers: groupMembers,
  //       ),
  //     ),
  //   );
  // }

  // void _showGroupReactionsDetail(BuildContext context) {
  //   if (isGroup && message is GroupMessageModel && memberNames != null) {
  //     GroupReactionsDetailBottomSheet.show(
  //       context,
  //       message: message as GroupMessageModel,
  //       memberNames: memberNames!,
  //     );
  //   }
  // }

  Future<void> _handlePinMessage(BuildContext context) async {
    try {
      final pinningService = MessagePinningService();

      // Check if user can pin messages (especially for groups)
      final canPin = await pinningService.canUserPinMessages(
        chatId: chatRoomId,
        isGroup: isGroup,
      );

      if (!canPin) {
        CustomSnackBar(context).show(
          message:
              AppLocalizations.of(context)!.youDontHavePermissionToPinMessages,
          isError: true,
        );
        return;
      }

      await pinningService.pinMessage(
        chatRoomId: chatRoomId,
        messageId: message.messageId,
        isPinned: !message.isPinned,
        isGroup: isGroup,
      );

      CustomSnackBar(context).show(
        message: message.isPinned
            ? AppLocalizations.of(context)!.messageUnpinned
            : AppLocalizations.of(context)!.messagePinned,
        isError: false,
      );
    } catch (e) {
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.error,
        isError: true,
      );
    }
  }

  Future<void> _handleStarMessage(BuildContext context) async {
    try {
      await MessageStarringService().starMessage(
        chatRoomId: chatRoomId,
        messageId: message.messageId,
        isGroup: isGroup,
        isStarred: !message.isStarred,
      );

      CustomSnackBar(context).show(
        message: message.isStarred
            ? AppLocalizations.of(context)!.messageUnstarred
            : AppLocalizations.of(context)!.messageStarred,
        isError: false,
      );
    } catch (e) {
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.error,
        isError: true,
      );
    }
  }

  void _handleReplyMessage(BuildContext context, WidgetRef ref) {
    // Get the sender name for the reply
    String senderName = AppLocalizations.of(context)!.you;
    if (isGroup && memberNames != null) {
      senderName = memberNames![message.senderId] ??
          AppLocalizations.of(context)!.unknown;
    }

    // Set the reply state
    ref.read(replyStateProvider.notifier).setReply(
          message: message,
          userName: senderName,
          isGroup: isGroup,
        );

    // // Show feedback
    // CustomSnackBar(context).show(
    //   message: 'Replying to $senderName',
    //   isError: false,
    // );
  }

  // Helper method to get original message for reply indicator
  BaseMessage? _getOriginalMessage(List<BaseMessage>? allMessages) {
    if (allMessages == null || allMessages.isEmpty) return null;

    if (!message.isReply || message.repliedToMessageId == null) return null;

    try {
      return allMessages.firstWhere(
        (msg) => msg.messageId == message.repliedToMessageId,
      );
    } catch (e) {
      return null;
    }
  }

  // Helper method to create a mock message from reply metadata when original is not found
  BaseMessage _createMockOriginalMessage() {
    // Decrypt the replied message text if it exists
    String decryptedText = 'Message';
    if (message.repliedMessageText != null &&
        message.repliedMessageText!.isNotEmpty) {
      try {
        decryptedText = StringEncryptionService.decryptData(
          encryptedData: message.repliedMessageText!,
          identifier: chatRoomId,
        );
      } catch (e) {
        // If decryption fails, fall back to the encrypted text or default
        decryptedText = message.repliedMessageText ?? 'Message';
      }
    }

    return _ReplyMessageAdapter(
      messageText: decryptedText,
      messageType: message.repliedToMessageType ?? MessageType.text,
      messageId: message.repliedToMessageId ?? '',
      senderId: message.repliedToSenderId ?? '',
    );
  }

  String _getRepliedToUserName() {
    if (message.repliedToSenderId == null) return 'Unknown';

    if (isGroup && memberNames != null) {
      return memberNames![message.repliedToSenderId] ?? 'Unknown';
    }

    // For individual chats, determine if it's "You" or the contact name
    return message.repliedToSenderId == message.senderId
        ? 'You'
        : contactName ?? 'Contact';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isGroupMessage = isGroup && message is GroupMessageModel;

    // Watch multi-select state
    final multiSelectState = ref.watch(multiSelectProvider);
    final isSelected =
        multiSelectState.selectedMessageIds.contains(message.messageId);
    final isInMultiSelectMode = multiSelectState.mode != SelectionMode.none;

    // CRITICAL FIX: Decide if this message must be covered
    // Priority: 1. Per-message snapshot (most authoritative), 2. Parent-provided sharedSettings, 3. Chat-level metadata stream
    final messageSnapshot = message.sharedSettings;
    bool shouldCover = false;

    // Priority 1: Check per-message snapshot (captured at send time)
    if (messageSnapshot != null) {
      shouldCover = messageSnapshot.coverMessages == true;
    }
    // Priority 2: Check parent-provided sharedSettings (current chat-level settings)
    else if (sharedSettings != null) {
      try {
        // Handle both SharedChatSettingsModel and dynamic types
        if (sharedSettings is SharedChatSettingsModel) {
          shouldCover =
              (sharedSettings as SharedChatSettingsModel).coverMessages == true;
        } else {
          final dyn = sharedSettings as dynamic;
          shouldCover = dyn.coverMessages == true;
        }
      } catch (e) {
        // Fallback to false if parsing fails
        shouldCover = false;
      }
    }
    // Priority 3: Fallback to chat room metadata stream (for initial load)
    else {
      try {
        final metaAsync = ref.watch(chatRoomMetaDataStreamProvider(chatRoomId));
        if (metaAsync.asData != null && metaAsync.value != null) {
          final meta = metaAsync.value!;
          final shared = meta['sharedChatSettings'];
          if (shared != null) {
            if (shared is Map) {
              shouldCover = shared['coverMessages'] == true ||
                  shared['coverMessages'] == 'true';
            } else if (shared is SharedChatSettingsModel) {
              shouldCover = shared.coverMessages == true;
            } else {
              try {
                shouldCover = (shared as dynamic).coverMessages == true;
              } catch (_) {
                shouldCover = false;
              }
            }
          }
        }
      } catch (_) {
        shouldCover = false;
      }
    }

    return Padding(
      padding: EdgeInsets.only(top: 5.h, left: 20.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SwipeToReplyWrapper(
                      isFromMe: true,
                      onReply: () => _handleReplyMessage(context, ref),
                      child: GestureDetector(
                        onLongPress: () {
                          // Prevent selecting or acting on messages that were deleted by system
                          if (_isMessageDeleted(message)) {
                            CustomSnackBar(context).show(
                              message: 'Action unavailable for deleted message',
                              isError: true,
                            );
                            return;
                          }

                          if (!isInMultiSelectMode) {
                            // Enter multi-select mode on first long-press (works for both individual and group messages)
                            ref
                                .read(multiSelectProvider.notifier)
                                .enterMultiSelectMode(message: message);
                          } else {
                            _showMessageOptions(context, ref);
                          }
                        },
                        onTap: isInMultiSelectMode
                            ? () {
                                // Prevent selecting deleted messages
                                if (_isMessageDeleted(message)) {
                                  CustomSnackBar(context).show(
                                    message:
                                        'Action unavailable for deleted message',
                                    isError: true,
                                  );
                                  return;
                                }

                                // Toggle selection when in multi-select mode (works for both individual and group messages)
                                ref
                                    .read(multiSelectProvider.notifier)
                                    .toggleSelection(message: message);
                              }
                            : null,
                        child: Container(
                            padding: EdgeInsets.only(
                                left: 9.w, right: 9.w, top: 9.h, bottom: 5.h),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(12.r),
                                bottomRight: Radius.circular(12.r),
                                bottomLeft: Radius.circular(12.r),
                              ),
                              gradient: LinearGradient(
                                colors: [
                                  colorScheme.secondary,
                                  colorScheme.primary
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              border: message.isPinned
                                  ? Border.all(
                                      color: colorScheme.onSurface,
                                      width: 2.w,
                                    )
                                  : isSelected
                                      ? Border.all(
                                          color: Colors.blue,
                                          width: 2.w,
                                        )
                                      : null,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // If an individual deletion timestamp is set, show the scheduled
                                // deletion time above the message inside the bubble.
                                Builder(
                                  builder: (context) {
                                    // Prefer typed MessageModel when available to avoid adapter getter issues.
                                    final messageModel = message.asMessageModel;
                                    final deletionTs =
                                        messageModel?.deletionTimestamp;
                                    if (deletionTs == null) {
                                      return SizedBox.shrink();
                                    }

                                    // check if the message is deleted by system
                                    if (_isMessageDeleted(message)) {
                                      return SizedBox.shrink();
                                    }

                                    final dt =
                                        DateTime.fromMillisecondsSinceEpoch(
                                            deletionTs);

                                    // Format with date and time
                                    final now = DateTime.now();
                                    final difference = now.difference(dt);

                                    String formatted;
                                    if (difference.inDays == 0 &&
                                        dt.day == now.day) {
                                      // Today - show only time
                                      formatted =
                                          DateFormat('hh:mm a').format(dt);
                                    } else if (difference.inDays == -1 &&
                                        dt.day ==
                                            now.add(Duration(days: 1)).day) {
                                      // Tomorrow - show "Tomorrow at time"
                                      formatted =
                                          'Tomorrow ${DateFormat('hh:mm a').format(dt)}';
                                    } else if (difference.inDays.abs() < 7) {
                                      // This week - show day and time
                                      formatted =
                                          '${DateFormat('EEE').format(dt)} ${DateFormat('hh:mm a').format(dt)}';
                                    } else {
                                      // Older - show full date and time
                                      formatted =
                                          DateFormat('MMM d, y \'at\' hh:mm a')
                                              .format(dt);
                                    }

                                    return Padding(
                                      padding: EdgeInsets.only(bottom: 4.h),
                                      child: Text(
                                        'Deletes at $formatted',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                                fontSize: 11.sp,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .error),
                                        textAlign: TextAlign.right,
                                      ),
                                    );
                                  },
                                ),

                                if (message.isPinned) ...[
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.push_pin,
                                        size: 12.sp,
                                        color: colorScheme.onSurface,
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        AppLocalizations.of(context)!.pinned,
                                        style: textTheme.bodySmall?.copyWith(
                                          fontSize: 10.sp,
                                          color: colorScheme.onSurface,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4.h),
                                ],
                                // Show reply indicator if this is a reply
                                if (message.isReply &&
                                    message.repliedMessageText != null) ...[
                                  ReplyIndicatorWidget(
                                    originalMessage:
                                        _getOriginalMessage(allMessages) ??
                                            _createMockOriginalMessage(),
                                    repliedToUserName: _getRepliedToUserName(),
                                    isMyReply: true,
                                    onTap: message.repliedToMessageId != null &&
                                            onScrollToMessage != null
                                        ? () => onScrollToMessage!(
                                            message.repliedToMessageId!)
                                        : null,
                                  ),
                                ],
                                // Check if message is deleted by system
                                if (_isMessageDeleted(message)) ...[
                                  Text(
                                    "Message deleted by system",
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 12.sp,
                                      color: colorScheme.onSurfaceVariant,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ] else ...[
                                  // Show normal message content
                                  if (message.type == MessageType.text) ...[
                                    // CRITICAL FIX: Only use Revealable when shouldCover is true
                                    // When coverMessages is false, show message directly without toggle
                                    if (shouldCover)
                                      Revealable(
                                        messageId: message.messageId,
                                        isMedia: false,
                                        coveredChild: TextBubble(
                                            sender: false,
                                            time: formatTimestamp(
                                                message.timestamp),
                                            message: message.message,
                                            fontSize: fontSize,
                                            isStarred: message.isStarred),
                                        initiallyRevealed: false,
                                        child: TextBubble(
                                            sender: false,
                                            time: formatTimestamp(
                                                message.timestamp),
                                            message: message.message,
                                            fontSize: fontSize,
                                            isStarred: message.isStarred),
                                      )
                                    else
                                      TextBubble(
                                          sender: false,
                                          time: formatTimestamp(
                                              message.timestamp),
                                          message: message.message,
                                          fontSize: fontSize,
                                          isStarred: message.isStarred)
                                  ] else ...[
                                    // CRITICAL FIX: Only use Revealable when shouldCover is true
                                    if (shouldCover)
                                      Revealable(
                                        messageId: message.messageId,
                                        isMedia: true,
                                        coveredChild: MediaBubble(
                                          isGroup: isGroup,
                                          sender: false,
                                          name:
                                              AppLocalizations.of(context)!.you,
                                          message: message,
                                          chatRoomId: chatRoomId,
                                          fontSize: fontSize,
                                        ),
                                        initiallyRevealed: !shouldCover,
                                        onMediaTap: () async {
                                          final media = message.media;
                                          if (media == null) return;
                                          if (media.localPath != null) {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    MediaPreviewScreen(
                                                  name: AppLocalizations.of(
                                                          context)!
                                                      .you,
                                                  media: media.localPath!,
                                                  type: message.type
                                                      .toShortString(),
                                                  timestamp: formatTimestamp(
                                                      message.timestamp),
                                                ),
                                              ),
                                            );
                                            return;
                                          }

                                          await MediaEncryptionService()
                                              .decryptFromDownloadUrl(
                                            downloadUrl: media.url!,
                                            ivBase64: media.iv!,
                                            identifier: chatRoomId,
                                            widgetRef: ref,
                                            onSuccess: (file) {
                                              if (isGroup) {
                                                LocalGroupChatService
                                                    .updateGroupMediaLocalPath(
                                                        groupId: chatRoomId,
                                                        messageId:
                                                            message.messageId,
                                                        localPath: file.path);
                                              } else {
                                                LocalChatService()
                                                    .updateMediaLocalPath(
                                                  chatRoomId: chatRoomId,
                                                  messageId: message.messageId,
                                                  localPath: file.path,
                                                );
                                              }
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      MediaPreviewScreen(
                                                    name: AppLocalizations.of(
                                                            context)!
                                                        .you,
                                                    media: file.path,
                                                    type: message.type
                                                        .toShortString(),
                                                    timestamp: formatTimestamp(
                                                        message.timestamp),
                                                  ),
                                                ),
                                              );
                                            },
                                            onFailed: (error) {
                                              CustomSnackBar(context)
                                                  .show(message: error);
                                            },
                                          );
                                        },
                                        child: MediaBubble(
                                          isGroup: isGroup,
                                          sender: false,
                                          name:
                                              AppLocalizations.of(context)!.you,
                                          message: message,
                                          chatRoomId: chatRoomId,
                                          fontSize: fontSize,
                                        ),
                                      )
                                    else
                                      MediaBubble(
                                        isGroup: isGroup,
                                        sender: false,
                                        name: AppLocalizations.of(context)!.you,
                                        message: message,
                                        chatRoomId: chatRoomId,
                                        fontSize: fontSize,
                                      ),
                                  ],
                                ],
                                GestureDetector(
                                  onTap: () => _showMessageInfo(context),
                                  child: message.status == "uploading"
                                      ? Padding(
                                          padding: EdgeInsets.only(top: 5.h),
                                          child: SizedBox(
                                            width: 18.sp,
                                            height: 18.sp,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 1,
                                            ),
                                          ),
                                        )
                                      : Icon(
                                          () {
                                            if (showDeliveryStatus) {
                                              switch (message.status) {
                                                case "failed":
                                                  return Icons.error_outline;
                                                case "sent":
                                                  return Icons.done;
                                                case "delivered":
                                                  return Icons.done_all;
                                                case "seen":
                                                  return Icons.done_all;
                                                default:
                                                  return Icons.access_time;
                                              }
                                            } else {
                                              switch (message.status) {
                                                case "failed":
                                                  return Icons.error_outline;
                                                case "sent":
                                                  return Icons.done;
                                              }
                                            }
                                          }(),
                                          color: () {
                                            if (message.status == "seen") {
                                              return colorScheme.onPrimary;
                                            } else if (message.status ==
                                                "failed") {
                                              return colorScheme.error;
                                            } else {
                                              return colorScheme.secondaryFixed;
                                            }
                                          }(),
                                          size: 18.sp,
                                        ),
                                )
                              ],
                            )),
                      ),
                    ),

                    // Show single reaction for non-group messages
                    if (!isGroupMessage && message.reaction != null)
                      Positioned(
                        bottom: -15.h,
                        right: 23.w,
                        child: Container(
                          decoration: BoxDecoration(
                            color: colorScheme.onSurface,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(2.h),
                            child: Text(
                              message.reaction!,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 12.sp,
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Show selection checkbox when in multi-select mode (works for both individual and group messages)
                    if (isInMultiSelectMode)
                      Positioned(
                        top: -8.h,
                        right: -8.w,
                        child: GestureDetector(
                          onTap: () {
                            ref
                                .read(multiSelectProvider.notifier)
                                .toggleSelection(message: message);
                          },
                          child: Container(
                            width: 28.w,
                            height: 28.h,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? Colors.blue
                                    : Colors.grey.shade400,
                                width: 2.w,
                              ),
                              color: isSelected ? Colors.blue : Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: isSelected
                                ? Icon(Icons.check,
                                    size: 16.sp, color: Colors.white)
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),

                // Show WhatsApp-like multiple reactions for group messages
                if (isGroupMessage)
                  GestureDetector(
                    onLongPress: () => _showGroupReactionsDetail(context),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: GroupReactionsBubble(
                        message: message as GroupMessageModel,
                        groupId: chatRoomId,
                        onTap: () => _showGroupReactionsDetail(context),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          isGroup
              ? CustomProfileAvatar(
                  size: 36,
                  image: profileImage,
                  iconPadding: 8,
                  name: contactName,
                  username: contactName,
                )
              : SizedBox.shrink(),
        ],
      ),
    );
  }

  /// Check if message has been auto-deleted by the system
  bool _isMessageDeleted(BaseMessage message) {
    // Prefer the typed MessageModel when available.
    final messageModel = message.asMessageModel;
    if (messageModel != null) {
      final systemDeleted = messageModel.systemDeleted ?? false;
      if (systemDeleted) return true;
      final deletionTimestamp = messageModel.deletionTimestamp;
      if (deletionTimestamp == null) return false;
      return DateTime.now().millisecondsSinceEpoch >= deletionTimestamp;
    }

    // Fallback to dynamic access for other message implementations.
    try {
      final messageAsDynamic = message as dynamic;
      final systemDeleted = messageAsDynamic.systemDeleted as bool? ?? false;
      if (systemDeleted) return true;
      final deletionTimestamp = messageAsDynamic.deletionTimestamp as int?;
      if (deletionTimestamp == null) return false;
      return DateTime.now().millisecondsSinceEpoch >= deletionTimestamp;
    } catch (e) {
      return false;
    }
  }

  String formatTimestamp(DateTime dateTime) {
    return DateFormat('hh:mm a').format(dateTime);
  }

  /// Handle delete message with proper options
  void _handleDeleteMessage(BuildContext context, WidgetRef ref) async {
    if (isGroup) {
      // For group messages, show delete options dialog
      await _showGroupDeleteOptions(context, ref);
    } else {
      // For individual chats, show individual delete options
      await _showIndividualDeleteOptions(context, ref);
    }
  }

  /// Show delete options for group messages
  Future<void> _showGroupDeleteOptions(
      BuildContext context, WidgetRef ref) async {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    // Check if user can delete for everyone if it is his own message.
    final canDeleteForEveryone = await (() async {
      final myPhone = AuthService().getCurrentUser()?.phoneNumber;
      if (message.senderId != myPhone) return false;
      return await ChatService().canDeleteMessageForEveryone(
        chatRoomId: chatRoomId,
        messageId: message.messageId,
        senderId: message.senderId,
        messageTimestamp: message.timestamp,
      );
    })();

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Text(
                  AppLocalizations.of(context)!.deleteMessage,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
                      ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.delete_outline, color: colorScheme.error),
                title: Text(AppLocalizations.of(context)!.deleteForMe,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                    )),
                subtitle: Text(
                    AppLocalizations.of(context)!
                        .removeThisMessageFromYourChatOnly,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                    )),
                onTap: () {
                  Navigator.pop(context);
                  _deleteGroupMessageForMe(context);
                },
              ),
              if (canDeleteForEveryone)
                ListTile(
                  leading: Icon(Icons.delete_forever, color: colorScheme.error),
                  title: Text(AppLocalizations.of(context)!.deleteForEveryone,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 14.sp,
                        color: colorScheme.error,
                      )),
                  subtitle: Text(
                      AppLocalizations.of(context)!
                          .removeThisMessageForAllGroupMembers,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 12.sp,
                      )),
                  onTap: () {
                    Navigator.pop(context);
                    _deleteGroupMessageForEveryone(context, ref);
                  },
                ),
              ListTile(
                leading: Icon(Icons.cancel, color: colorScheme.primary),
                title: Text(AppLocalizations.of(context)!.cancel,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                    )),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Show delete options for individual messages
  Future<void> _showIndividualDeleteOptions(
      BuildContext context, WidgetRef ref) async {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    // Check if user can delete for everyone (may consult shared setting)
    final canDeleteForEveryone =
        await ChatService().canDeleteMessageForEveryone(
      chatRoomId: chatRoomId,
      messageId: message.messageId,
      senderId: message.senderId,
      messageTimestamp: message.timestamp,
    );

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Text(
                  AppLocalizations.of(context)!.deleteMessage,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.delete_outline, color: colorScheme.error),
                title: Text(AppLocalizations.of(context)!.deleteForMe,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                    )),
                subtitle: Text(
                    AppLocalizations.of(context)!
                        .removeThisMessageFromYourChatOnly,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                    )),
                onTap: () {
                  Navigator.pop(context);
                  _deleteIndividualMessageForMe(context);
                },
              ),
              // Show "Delete for everyone" option if within time limit
              if (canDeleteForEveryone)
                ListTile(
                  leading: Icon(Icons.delete_forever, color: colorScheme.error),
                  title: Text(AppLocalizations.of(context)!.deleteForEveryone,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 14.sp,
                        color: colorScheme.error,
                      )),
                  subtitle: Text(
                      AppLocalizations.of(context)!
                          .removeThisMessageForBothYouAndRecipient,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 12.sp,
                      )),
                  onTap: () {
                    Navigator.pop(context);
                    _deleteIndividualMessageForEveryone(context, ref);
                  },
                ),
              ListTile(
                leading: Icon(Icons.cancel),
                title: Text(AppLocalizations.of(context)!.cancel),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Delete group message for current user only
  void _deleteGroupMessageForMe(BuildContext context) async {
    try {
      await GroupChatService().deleteGroupMessageForMe(
        groupId: chatRoomId,
        messageId: message.messageId,
        onSuccess: () {
          CustomSnackBar(context).show(
            message: AppLocalizations.of(context)!.messageDeleted,
            isError: false,
          );
        },
        onFailed: (error) {
          CustomSnackBar(context).show(
            message: error,
            isError: true,
          );
        },
      );
    } catch (e) {
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.failedToDeleteMessage,
        isError: true,
      );
    }
  }

  /// Delete group message for everyone (admin only or within time limit)
  void _deleteGroupMessageForEveryone(
      BuildContext context, WidgetRef ref) async {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.deleteForEveryone,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14.sp,
            )),
        content: Text(
            AppLocalizations.of(context)!
                .thisMessageWillBeDeletedForAllGroupMembersThisActionCannotBeUndone,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
            )),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppLocalizations.of(context)!.cancel,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                )),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppLocalizations.of(context)!.delete,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  color: colorScheme.error,
                )),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await GroupChatService().deleteGroupMessageForEveryone(
          groupId: chatRoomId,
          messageId: message.messageId,
          ref: ref,
          onSuccess: () {
            CustomSnackBar(context).show(
              message: AppLocalizations.of(context)!.messageDeletedForEveryone,
              isError: false,
            );
          },
          onFailed: (error) {
            CustomSnackBar(context).show(
              message: error,
              isError: true,
            );
          },
        );
      } catch (e) {
        CustomSnackBar(context).show(
          message:
              AppLocalizations.of(context)!.failedToDeleteMessageForEveryone,
          isError: true,
        );
      }
    }
  }

  /// Delete individual message for current user only
  void _deleteIndividualMessageForMe(BuildContext context) async {
    try {
      await ChatService().deleteMessageForMe(
        chatRoomId: chatRoomId,
        messageId: message.messageId,
        onSuccess: () {
          CustomSnackBar(context).show(
            message: AppLocalizations.of(context)!.messageDeleted,
            isError: false,
          );
        },
        onFailed: (error) {
          CustomSnackBar(context).show(
            message: error,
            isError: true,
          );
        },
      );
    } catch (e) {
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.failedToDeleteMessage,
        isError: true,
      );
    }
  }

  /// Delete individual message for everyone (within 7 minutes)
  void _deleteIndividualMessageForEveryone(
      BuildContext context, WidgetRef ref) async {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.deleteForEveryone,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14.sp,
            )),
        content: Text(
            AppLocalizations.of(context)!
                .thisMessageWillBeDeletedForBothYouAndTheRecipientThisActionCannotBeUndone,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
            )),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppLocalizations.of(context)!.cancel,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                )),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppLocalizations.of(context)!.delete,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  color: colorScheme.error,
                )),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        // Get contact ID for the notification
        final contactId = this.contactId ?? message.receiverId;
        if (contactId == null) {
          CustomSnackBar(context).show(
            message:
                AppLocalizations.of(context)!.contactInformationNotAvailable,
            isError: true,
          );
          return;
        }

        await ChatService().deleteMessageForEveryone(
          chatRoomId: chatRoomId,
          messageId: message.messageId,
          contactId: contactId,
          ref: ref,
          onSuccess: () {
            CustomSnackBar(context).show(
              message: AppLocalizations.of(context)!.messageDeletedForEveryone,
              isError: false,
            );
          },
          onFailed: (error) {
            CustomSnackBar(context).show(
              message: error,
              isError: true,
            );
          },
        );
      } catch (e) {
        CustomSnackBar(context).show(
          message:
              AppLocalizations.of(context)!.failedToDeleteMessageForEveryone,
          isError: true,
        );
      }
    }

    ///Navigator.pop(context);
  }
}
