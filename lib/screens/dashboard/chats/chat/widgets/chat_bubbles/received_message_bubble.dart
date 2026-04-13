import 'dart:io';

import 'package:chattik/app_data/service/encryption/strings_encryption_service.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/base_message.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_status_timestamps.dart';
import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/message_pinning_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/message_starring_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/share_settings_validator.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/forward_message_dialog.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_share_settings_validator.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_message_model.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/reply_indicator_widget.dart';
import 'package:chattik/screens/dashboard/chats/chat/provider/reply_state_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:chattik/app_data/service/multi_select/multi_select_controller_v2.dart';

import 'helper/revealable_widget.dart';
import 'media_preview_screen.dart';
import 'package:chattik/app_data/service/encryption/media_encryption_service.dart';
import '../../local_database/service/local_chat_service.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart';
import '../../local_database/provider/loacl_chat_room_meta_data_stream_provider.dart';

import '../../../../../../global_widgets/profile_avatar/custom_profile_avatar.dart';
import '../../../../../../app_data/model/user_custom_variables.dart';
import 'helper/media_bubble.dart';
import 'helper/text_bubble.dart';
import 'helper/group_reactions_bubble.dart';
import 'helper/swipe_to_reply_wrapper.dart';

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

class ReceivedMessageBubble extends ConsumerStatefulWidget {
  final BaseMessage message; // Changed to BaseMessage interface
  final Future<File?>? profileImage;
  final String name;
  final String chatRoomId;
  final String contactId;
  final double? fontSize;
  final bool isGroup;
  final List<BaseMessage>? allMessages;
  final Map<String, String>? memberNames; // For group reactions detail
  final List<ContactUserModel>? groupMembers; // For group message info
  final Function(String messageId)? onScrollToMessage; // Add scroll callback
  // Add these parameters for share settings validation
  final dynamic
      sharedSettings; // Can be SharedChatSettingsModel or GroupSharedSettings
  final PrivacyLevel? profilePrivacy;

  const ReceivedMessageBubble({
    super.key,
    required this.message,
    required this.profileImage,
    required this.contactId,
    required this.chatRoomId,
    required this.name,
    this.fontSize,
    this.isGroup = false,
    this.memberNames,
    this.groupMembers,
    this.allMessages,
    this.onScrollToMessage, // Add parameter
    this.sharedSettings, // Add parameter
    this.profilePrivacy,
  });

  // Helper constructor for MessageModel (backward compatibility)
  ReceivedMessageBubble.fromMessageModel({
    super.key,
    required MessageModel messageModel,
    required this.profileImage,
    required this.contactId,
    required this.chatRoomId,
    required this.name,
    this.fontSize,
    this.isGroup = false,
    this.memberNames,
    this.groupMembers,
    this.onScrollToMessage, // Add parameter
    required this.allMessages,
    this.sharedSettings, // Add parameter
  })  : message = messageModel.asBaseMessage,
        profilePrivacy = null;

  @override
  ReceivedMessageBubbleState createState() => ReceivedMessageBubbleState();
}

class ReceivedMessageBubbleState extends ConsumerState<ReceivedMessageBubble> {
  OverlayEntry? _emojiOverlay;

  // Static variable to track the currently active overlay globally
  static OverlayEntry? _currentGlobalOverlay;
  static ReceivedMessageBubbleState? _currentActiveState;

  // void _showMessageInfo(BuildContext context) {
  //   Navigator.of(context).push(
  //     MaterialPageRoute(
  //       builder: (context) => MessageInfoScreen(
  //         message: widget.message,
  //         isGroupMessage: widget.isGroup,
  //         groupMembers: widget.groupMembers,
  //       ),
  //     ),
  //   );
  // }

  Future<void> _handlePinMessage(BuildContext context) async {
    try {
      await MessagePinningService().pinMessage(
        chatRoomId: widget.chatRoomId,
        messageId: widget.message.messageId,
        isGroup: widget.isGroup,
        isPinned: !widget.message.isPinned,
      );

      CustomSnackBar(context).show(
        message: widget.message.isPinned
            ? AppLocalizations.of(context)!.messageUnpinned
            : AppLocalizations.of(context)!.messagePinned,
        isError: false,
      );
    } catch (e) {
      CustomSnackBar(context).show(
        message: e.toString().replaceAll('Exception: ', ''),
        isError: true,
      );
    }
  }

  Future<void> _handleStarMessage(BuildContext context) async {
    try {
      await MessageStarringService().starMessage(
        chatRoomId: widget.chatRoomId,
        messageId: widget.message.messageId,
        isGroup: widget.isGroup,
        isStarred: !widget.message.isStarred,
      );

      CustomSnackBar(context).show(
        message: widget.message.isStarred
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

  void _showMessageOptions(BuildContext context) {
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
              // Copy option with validation
              if (widget.message.type == MessageType.text)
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
                    widget.message.isPinned
                        ? Icons.push_pin
                        : Icons.push_pin_outlined,
                    color: colorScheme.primary),
                title: Text(
                    widget.message.isPinned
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
                leading: Icon(Icons.reply, color: colorScheme.primary),
                title: Text(AppLocalizations.of(context)!.reply,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                    )),
                onTap: () {
                  Navigator.pop(context);
                  _handleReplyMessage(context);
                },
              ),
              // Forward option with validation (not for gifts)
              if (widget.message.type != MessageType.gift)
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
                leading: Icon(
                    widget.message.isStarred ? Icons.star : Icons.star_border,
                    color: colorScheme.primary),
                title: Text(
                    widget.message.isStarred
                        ? AppLocalizations.of(context)!.unstar
                        : AppLocalizations.of(context)!.star,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                    )),
                onTap: () async {
                  Navigator.pop(context);
                  await _handleStarMessage(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.delete, color: colorScheme.error),
                title: Text(AppLocalizations.of(context)!.deleteForMe,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                    )),
                onTap: () {
                  _handleDeleteMessage(context);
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
    if (_isMessageDeleted()) {
      CustomSnackBar(context).show(
        message: 'Cannot copy deleted message',
        isError: true,
      );
      return;
    }

    if (widget.isGroup) {
      // For group chats, validate using GroupShareSettingsValidator
      if (widget.sharedSettings != null) {
        GroupShareSettingsValidator().validateAndPerform(
          sharedSettings: widget.sharedSettings,
          action: 'copy',
          context: context,
          onAllowed: () {
            Clipboard.setData(ClipboardData(text: widget.message.message));
            CustomSnackBar(context).show(
              message: AppLocalizations.of(context)!.messageCopied,
              isError: false,
            );
          },
        );
      } else {
        // Fallback: allow if no settings available
        Clipboard.setData(ClipboardData(text: widget.message.message));
      }
    } else {
      // For individual chats, prefer message snapshot, then fallback to chat-level settings
      final messageSnapshot = widget.message.sharedSettings;
      if (messageSnapshot != null) {
        // Use per-message snapshot (synchronous)
        ShareSettingsValidator().validateSnapshotAndPerform(
          snapshot: messageSnapshot,
          action: 'copy',
          context: context,
          onAllowed: () {
            Clipboard.setData(ClipboardData(text: widget.message.message));
            CustomSnackBar(context).show(
              message: AppLocalizations.of(context)!.messageCopied,
              isError: false,
            );
          },
        );
      } else {
        // Fallback: use chat-level settings (async)
        ShareSettingsValidator().validateAndPerform(
          chatRoomId: widget.chatRoomId,
          contactId: widget.contactId,
          action: 'copy',
          context: context,
          onAllowed: () {
            Clipboard.setData(ClipboardData(text: widget.message.message));
            CustomSnackBar(context).show(
              message: AppLocalizations.of(context)!.messageCopied,
              isError: false,
            );
          },
        );
      }
    }
  }

  /// Handle forward message with share settings validation
  void _handleForwardMessage(BuildContext context) {
    // Prevent forwarding deleted messages
    if (_isMessageDeleted()) {
      CustomSnackBar(context).show(
        message: 'Cannot forward deleted message',
        isError: true,
      );
      return;
    }

    if (widget.isGroup) {
      // For group chats, validate using GroupShareSettingsValidator
      if (widget.sharedSettings != null) {
        GroupShareSettingsValidator().validateAndPerform(
          sharedSettings: widget.sharedSettings,
          action: 'forward',
          context: context,
          onAllowed: () {
            showDialog(
              context: context,
              builder: (ctx) => ForwardMessageDialog(
                message: widget.message,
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
            message: widget.message,
            onConfirm: (selectedIds) {
              // Success feedback is already handled in the dialog
            },
          ),
        );
      }
    } else {
      // For individual chats, prefer message snapshot, then fallback to chat-level settings
      final messageSnapshot = widget.message.sharedSettings;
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
                message: widget.message,
                onConfirm: (selectedIds) {
                  // Success feedback is already handled in the dialog
                },
              ),
            );
          },
        );
      } else {
        // Fallback: use chat-level settings (async)
        ShareSettingsValidator().validateAndPerform(
          chatRoomId: widget.chatRoomId,
          contactId: widget.contactId,
          action: 'forward',
          context: context,
          onAllowed: () {
            showDialog(
              context: context,
              builder: (ctx) => ForwardMessageDialog(
                message: widget.message,
                onConfirm: (selectedIds) {
                  // Success feedback is already handled in the dialog
                },
              ),
            );
          },
        );
      }
    }
  }

  void _toggleEmojiOverlay(BuildContext context, Offset position) {
    // Close any existing global overlay first
    _closeCurrentGlobalOverlay();

    if (_emojiOverlay != null) {
      _hideEmojiOverlay();
    } else {
      _showEmojiOverlay(context, position);
    }
  }

  // Static method to close the currently active global overlay
  static void _closeCurrentGlobalOverlay() {
    if (_currentGlobalOverlay != null) {
      _currentGlobalOverlay!.remove();
      _currentGlobalOverlay = null;
    }
    if (_currentActiveState != null) {
      _currentActiveState!._emojiOverlay = null;
      _currentActiveState = null;
    }
  }

  void _showEmojiOverlay(BuildContext context, Offset position) {
    _emojiOverlay = OverlayEntry(
      builder: (context) => Stack(
        children: [
          // Full screen tap detector to close overlay when tapping outside
          Positioned.fill(
            child: GestureDetector(
              onVerticalDragDown: (details) {
                // Close the overlay if the user taps outside
                _hideEmojiOverlay();
              },
              onHorizontalDragDown: (details) {
                // Close the overlay if the user taps outside
                _hideEmojiOverlay();
              },
              onTapDown: (details) {
                // Close the overlay if the user taps outside
                _hideEmojiOverlay();
              },
              onTap: _hideEmojiOverlay,
              child: Container(
                color: Colors.transparent,
              ),
            ),
          ),
          // The actual emoji overlay
          Positioned(
            left: position.dx,
            top: position.dy - 50.h,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _emojiItem("😊"),
                    _emojiItem("😂"),
                    _emojiItem("❤️"),
                    _emojiItem("👍"),
                    _emojiItem("🔥"),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );

    // Set this overlay as the current global overlay
    _currentGlobalOverlay = _emojiOverlay;
    _currentActiveState = this;

    Overlay.of(context).insert(_emojiOverlay!);
  }

  void _hideEmojiOverlay() {
    _emojiOverlay?.remove();
    _emojiOverlay = null;

    // Clear global references if this was the active overlay
    if (_currentActiveState == this) {
      _currentGlobalOverlay = null;
      _currentActiveState = null;
    }
  }

  void _onEmojiSelected(String emoji) {
    final currentReaction = widget.message.reaction;

    final newReaction = (currentReaction == emoji) ? null : emoji;

    widget.isGroup
        ? GroupChatService().updateGroupMessageReaction(
            groupId: widget.chatRoomId,
            messageId: widget.message.messageId,
            reaction: newReaction)
        : ChatService().updateMessageReaction(
            contactId: widget.contactId,
            chatRoomId: widget.chatRoomId,
            messageId: widget.message.messageId,
            reaction: newReaction,
          );
    _hideEmojiOverlay();
  }

  Widget _emojiItem(String emoji) {
    return GestureDetector(
      onTap: () => _onEmojiSelected(emoji),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.w),
        child: Text(emoji, style: TextStyle(fontSize: 24.sp)),
      ),
    );
  }

  void _showGroupReactionsDetail() {
    if (widget.isGroup &&
        widget.message is GroupMessageModel &&
        widget.memberNames != null) {
      print(
          "Showing group reactions detail for message: ${widget.message.messageId}");
      GroupReactionsDetailBottomSheet.show(
        context,
        message: widget.message as GroupMessageModel,
        memberNames: widget.memberNames!,
      );
    }
  }

  void _handleReplyMessage(BuildContext context) {
    // Get the sender name for the reply
    String senderName = widget.name;
    if (widget.isGroup && widget.memberNames != null) {
      senderName = widget.memberNames![widget.message.senderId] ?? widget.name;
    }

    // Set the reply state
    ref.read(replyStateProvider.notifier).setReply(
          message: widget.message,
          userName: senderName,
          isGroup: widget.isGroup,
        );

    // Show feedback
    // CustomSnackBar(context).show(
    //   message: 'Replying to $senderName',
    //   isError: false,
    // );
  }

  BaseMessage? _getOriginalMessage(List<BaseMessage>? allMessages) {
    if (allMessages == null || widget.message.repliedToMessageId == null) {
      return null;
    }

    if (!widget.message.isReply || widget.message.repliedToMessageId == null) {
      return null;
    }

    try {
      return allMessages.firstWhere(
        (msg) => msg.messageId == widget.message.repliedToMessageId,
      );
    } catch (e) {
      return null;
    }
  }

  // Helper method to create a mock message from reply metadata when original is not found
  BaseMessage _createMockOriginalMessage() {
    // Decrypt the replied message text if it exists
    String decryptedText = 'Message';
    if (widget.message.repliedMessageText != null &&
        widget.message.repliedMessageText!.isNotEmpty) {
      try {
        decryptedText = StringEncryptionService.decryptData(
          encryptedData: widget.message.repliedMessageText!,
          identifier: widget.chatRoomId,
        );
      } catch (e) {
        // If decryption fails, fall back to the encrypted text or default
        decryptedText = widget.message.repliedMessageText ?? 'Message';
      }
    }

    return _ReplyMessageAdapter(
      messageText: decryptedText,
      messageType: widget.message.repliedToMessageType ?? MessageType.text,
      messageId: widget.message.repliedToMessageId ?? '',
      senderId: widget.message.repliedToSenderId ?? '',
    );
  }

  String _getRepliedToUserName() {
    if (widget.message.repliedToSenderId == null) return 'Unknown';

    if (widget.isGroup && widget.memberNames != null) {
      return widget.memberNames![widget.message.repliedToSenderId] ?? 'Unknown';
    }

    // For individual chats, determine if it's "You" or the contact name
    return widget.message.repliedToSenderId == widget.message.senderId
        ? widget.name
        : 'You';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isGroupMessage =
        widget.isGroup && widget.message is GroupMessageModel;

    // Watch multi-select state
    final multiSelectState = ref.watch(multiSelectProvider);
    final isSelected =
        multiSelectState.selectedMessageIds.contains(widget.message.messageId);
    final isInMultiSelectMode = multiSelectState.mode != SelectionMode.none;

    // CRITICAL FIX: Decide if this message must be covered
    // Priority: 1. Per-message snapshot (most authoritative), 2. Parent-provided sharedSettings, 3. Chat-level metadata stream
    final messageSnapshot = widget.message.sharedSettings;
    bool shouldCover = false;

    // Priority 1: Check per-message snapshot (captured at send time)
    if (messageSnapshot != null) {
      shouldCover = messageSnapshot.coverMessages == true;
    }
    // Priority 2: Check parent-provided sharedSettings (current chat-level settings)
    else if (widget.sharedSettings != null) {
      try {
        // Handle both SharedChatSettingsModel and dynamic types
        if (widget.sharedSettings is SharedChatSettingsModel) {
          shouldCover = (widget.sharedSettings as SharedChatSettingsModel)
                  .coverMessages ==
              true;
        } else {
          final dyn = widget.sharedSettings as dynamic;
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
        final metaAsync =
            ref.watch(chatRoomMetaDataStreamProvider(widget.chatRoomId));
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
      padding: EdgeInsets.only(top: 5.h, bottom: 25.h, right: 10.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          widget.isGroup
              ? CustomProfileAvatar(
                  size: 36,
                  image: widget.profileImage,
                  privacy: widget.profilePrivacy,
                  iconPadding: 8,
                  name: widget.name,
                  username: widget.name,
                )
              : SizedBox.shrink(),
          SizedBox(width: 10.w),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SwipeToReplyWrapper(
                      isFromMe: false,
                      onReply: () => _handleReplyMessage(context),
                      child: GestureDetector(
                        onLongPress: () {
                          // Prevent selecting or acting on messages that were deleted by system
                          if (_isMessageDeleted()) {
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
                                .enterMultiSelectMode(message: widget.message);
                          } else {
                            _showMessageOptions(context);
                          }
                        },
                        onTap: isInMultiSelectMode
                            ? () {
                                // Prevent selecting deleted messages
                                if (_isMessageDeleted()) {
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
                                    .toggleSelection(message: widget.message);
                              }
                            : null,
                        onLongPressStart: (details) => _toggleEmojiOverlay(
                            context, details.globalPosition),
                        onDoubleTapDown: (details) {
                          _toggleEmojiOverlay(context, details.globalPosition);
                        },
                        child: Container(
                            padding: EdgeInsets.only(
                                left: 9.w,
                                right: 9.w,
                                top: widget.isGroup ? 3.h : 9.h,
                                bottom: 15.h),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.only(
                                topRight: Radius.circular(12.r),
                                bottomRight: Radius.circular(12.r),
                                bottomLeft: Radius.circular(12.r),
                              ),
                              color: widget.isGroup
                                  ? colorScheme.primary.withValues(alpha: 0.3)
                                  : colorScheme.secondaryContainer,
                              border: widget.message.isPinned
                                  ? Border.all(
                                      color: colorScheme.primary,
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // If an individual deletion timestamp is set, show the scheduled
                                // deletion time above the message inside the bubble.
                                Builder(
                                  builder: (context) {
                                    // Prefer the typed MessageModel when available to avoid
                                    // calling missing getters on adapter objects.
                                    final messageModel =
                                        widget.message.asMessageModel;
                                    final deletionTs =
                                        messageModel?.deletionTimestamp;
                                    if (deletionTs == null) {
                                      return SizedBox.shrink();
                                    }

                                    // check if the message is deleted by system
                                    if (_isMessageDeleted()) {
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
                                                  .error
                                                  .withOpacity(0.9),
                                            ),
                                      ),
                                    );
                                  },
                                ),
                                if (widget.message.isPinned) ...[
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.push_pin,
                                        size: 12.sp,
                                        color: colorScheme.primary,
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        AppLocalizations.of(context)!.pinned,
                                        style: textTheme.bodySmall?.copyWith(
                                          fontSize: 10.sp,
                                          color: colorScheme.primary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4.h),
                                ],
                                // Show reply indicator if this is a reply
                                if (widget.message.isReply &&
                                    widget.message.repliedMessageText !=
                                        null) ...[
                                  ReplyIndicatorWidget(
                                    originalMessage: _getOriginalMessage(
                                            widget.allMessages) ??
                                        _createMockOriginalMessage(),
                                    repliedToUserName: _getRepliedToUserName(),
                                    isMyReply: false,
                                    onTap: widget.message.repliedToMessageId !=
                                                null &&
                                            widget.onScrollToMessage != null
                                        ? () => widget.onScrollToMessage!(
                                            widget.message.repliedToMessageId!)
                                        : null,
                                  ),
                                ],
                                if (widget.isGroup) ...[
                                  Text(
                                    widget.name,
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 10.sp,
                                    ),
                                  ),
                                  SizedBox(height: 5.h),
                                ],
                                // Check if message is deleted by system
                                if (_isMessageDeleted()) ...[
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

                                  if (widget.message.type ==
                                      MessageType.text) ...[
                                    // CRITICAL FIX: Only use Revealable when shouldCover is true
                                    // When coverMessages is false, show message directly without toggle
                                    if (shouldCover)
                                      Revealable(
                                        messageId: widget.message.messageId,
                                        isMedia: false,
                                        coveredChild: TextBubble(
                                            sender: true,
                                            time: formatTimestamp(
                                                widget.message.timestamp),
                                            message: widget.message.message,
                                            fontSize: widget.fontSize,
                                            isStarred:
                                                widget.message.isStarred),
                                        initiallyRevealed: false,
                                        child: TextBubble(
                                            sender: true,
                                            time: formatTimestamp(
                                                widget.message.timestamp),
                                            message: widget.message.message,
                                            fontSize: widget.fontSize,
                                            isStarred:
                                                widget.message.isStarred),
                                      )
                                    else
                                      TextBubble(
                                          sender: true,
                                          time: formatTimestamp(
                                              widget.message.timestamp),
                                          message: widget.message.message,
                                          fontSize: widget.fontSize,
                                          isStarred: widget.message.isStarred)
                                  ] else ...[
                                    // Media: keep compact; tapping covered media opens preview screen
                                    // CRITICAL FIX: Only use Revealable when shouldCover is true
                                    if (shouldCover)
                                      Revealable(
                                        messageId: widget.message.messageId,
                                        isMedia: true,
                                        coveredChild: MediaBubble(
                                          isGroup: widget.isGroup,
                                          sender: true,
                                          name: widget.name,
                                          message: widget.message,
                                          chatRoomId: widget.chatRoomId,
                                          fontSize: widget.fontSize,
                                        ),
                                        initiallyRevealed: !shouldCover,
                                        onMediaTap: () async {
                                          // Ensure local path exists then navigate to preview
                                          final media = widget.message.media;
                                          if (media == null) return;
                                          if (media.localPath != null) {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    MediaPreviewScreen(
                                                  name: widget.name,
                                                  media: media.localPath!,
                                                  type: widget.message.type
                                                      .toShortString(),
                                                  timestamp: formatTimestamp(
                                                      widget.message.timestamp),
                                                ),
                                              ),
                                            );
                                            return;
                                          }

                                          // decrypt then update local path
                                          setState(() {});
                                          await MediaEncryptionService()
                                              .decryptFromDownloadUrl(
                                            downloadUrl: media.url!,
                                            ivBase64: media.iv!,
                                            identifier: widget.chatRoomId,
                                            widgetRef: ref,
                                            onSuccess: (file) {
                                              if (widget.isGroup) {
                                                LocalGroupChatService
                                                    .updateGroupMediaLocalPath(
                                                        groupId:
                                                            widget.chatRoomId,
                                                        messageId: widget
                                                            .message.messageId,
                                                        localPath: file.path);
                                              } else {
                                                LocalChatService()
                                                    .updateMediaLocalPath(
                                                  chatRoomId: widget.chatRoomId,
                                                  messageId:
                                                      widget.message.messageId,
                                                  localPath: file.path,
                                                );
                                              }
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      MediaPreviewScreen(
                                                    name: widget.name,
                                                    media: file.path,
                                                    type: widget.message.type
                                                        .toShortString(),
                                                    timestamp: formatTimestamp(
                                                        widget
                                                            .message.timestamp),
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
                                          isGroup: widget.isGroup,
                                          sender: true,
                                          name: widget.name,
                                          message: widget.message,
                                          chatRoomId: widget.chatRoomId,
                                          fontSize: widget.fontSize,
                                        ),
                                      )
                                    else
                                      MediaBubble(
                                        isGroup: widget.isGroup,
                                        sender: true,
                                        name: widget.name,
                                        message: widget.message,
                                        chatRoomId: widget.chatRoomId,
                                        fontSize: widget.fontSize,
                                      ),
                                  ],
                                ],
                              ],
                            )),
                      ),
                    ),

                    // Show single reaction bubble for non-group messages
                    if (!isGroupMessage)
                      Positioned(
                        bottom: -12.h,
                        left: 10.w,
                        child: GestureDetector(
                          onTapDown: (TapDownDetails details) {
                            _toggleEmojiOverlay(
                                context, details.globalPosition);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                                color: colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(color: colorScheme.surface)),
                            child: Padding(
                              padding: EdgeInsets.all(2.h),
                              child: Text(
                                widget.message.reaction ?? " + ",
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: 12.sp,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Show selection checkbox when in multi-select mode
                    if (isInMultiSelectMode)
                      Positioned(
                        top: -8.h,
                        left: -8.w,
                        child: GestureDetector(
                          onTap: () {
                            ref
                                .read(multiSelectProvider.notifier)
                                .toggleSelection(message: widget.message);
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
                  GroupReactionsBubble(
                    message: widget.message as GroupMessageModel,
                    groupId: widget.chatRoomId,
                    onLongPress: _showGroupReactionsDetail,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _hideEmojiOverlay();
    super.dispose();
  }

  /// Check if message has been auto-deleted by the system
  bool _isMessageDeleted() {
    // Prefer reading from the typed MessageModel adapter when available.
    final messageModel = widget.message.asMessageModel;
    if (messageModel != null) {
      final systemDeleted = messageModel.systemDeleted ?? false;
      if (systemDeleted) return true;
      final deletionTimestamp = messageModel.deletionTimestamp;
      if (deletionTimestamp == null) return false;
      return DateTime.now().millisecondsSinceEpoch >= deletionTimestamp;
    }

    // Fallback: try dynamic access (covers other message implementations).
    try {
      final messageAsDynamic = widget.message as dynamic;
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

  /// Handle delete message for received messages (only "delete for me")
  void _handleDeleteMessage(BuildContext context) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.deleteMessage),
        content: Text(AppLocalizations.of(context)!
            .thisMessageWillBeDeletedFromYourChatOnly),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppLocalizations.of(context)!.delete,
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        if (widget.isGroup) {
          // Delete group message for me
          await GroupChatService().deleteGroupMessageForMe(
            groupId: widget.chatRoomId,
            messageId: widget.message.messageId,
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
        } else {
          // For individual chats - use ChatService deleteMessageForMe
          await ChatService().deleteMessageForMe(
            chatRoomId: widget.chatRoomId,
            messageId: widget.message.messageId,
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
        }
      } catch (e) {
        CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!.failedToDeleteMessage,
          isError: true,
        );
      }
      Navigator.pop(context);
    }
  }
}
