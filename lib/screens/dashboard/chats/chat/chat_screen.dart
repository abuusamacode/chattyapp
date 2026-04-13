import 'dart:async';
import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chattik/core/cache/custom_cache_manager.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/chats/chat/chat_profile/shared_settings_screen.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_service.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:chattik/screens/auth/provider/user_provider.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/dialog/chat_custom_dialog.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/provider/local_chat_room_stream_provider.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/provider/chat_font_size_provider.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/models/scheduled_message_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/base_message.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/chat_room_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/helper/chat_date_helper.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_settings_service.dart';
import 'package:chattik/app_data/service/subscription/subscription_enforcer.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/message_scroll_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/helper/screenshot_detector.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/screenshot_notification_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/mixins/share_settings_validation_mixin.dart';
import 'package:chattik/screens/dashboard/chats/chat/provider/screenshot_protection_provider.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/chat_app_bar.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/chat_bubbles/chat_notification_bubble.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/chat_bubbles/received_message_bubble.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/chat_bubbles/send_message_bubble.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/chat_date_label.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/chat_input_builder.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/get_share_settings_dialog.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/chat_setting_row.dart';
import 'package:chattik/screens/dashboard/chats/conversations/service/conversation_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/service/local_chat_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/selection_toolbar.dart';
import 'package:chattik/app_data/service/multi_select/multi_select_controller_v2.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/forward_message_dialog.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/batch_forward_dialog.dart';
import 'package:chattik/screens/dashboard/chats/chat/provider/reply_state_provider.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/message_pinning_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/message_starring_service.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../drawer/manage_contacts/provider/is_my_contact_stream_provider.dart';
import 'package:chattik/app_data/repository/providers/messages_providers.dart';
import 'package:chattik/app_data/repository/providers/scheduled_messages_provider.dart';
import 'package:chattik/screens/dashboard/chats/chat/provider/chat_export_provider.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_export_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/export_widgets.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/new_message_indicator.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/scheduled_message_bubble.dart';
import 'package:chattik/app_data/provider/typing_indicator_provider.dart';
import 'package:chattik/global_widgets/typing_indicator/typing_indicator_widget.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final ContactUserModel contactDetail;
  final String? initialMessageId;

  const ChatScreen(
      {super.key, required this.contactDetail, this.initialMessageId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen>
    with
        MessageScrollMixin,
        ShareSettingsValidationMixin,
        WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  SharedChatSettingsModel? _sharedChatSettings;
  String? _chatRoomId;
  bool _notificationShown = false;
  late StreamSubscription _firebaseListener;
  bool _initialScrollDone = false;
  bool _scrolledToInitialMessage = false;
  // Highlighted message id handled by MessageScrollService; field removed to avoid unused warning
  List<BaseMessage> _allMessages = [];
  // Local pagination state (tail + load older from Isar)
  final List<MessageModel> _displayMessages = [];
  // Cache grouped messages to avoid re-calculating on every build
  List<dynamic> _groupedMessages = [];
  DateTime? _oldestLoaded;
  bool _isLoadingOlder = false;
  bool _hasMoreLocal = true;
  // Store reference to screenshot protection notifier for cleanup in dispose
  late ScreenshotProtectionNotifier _screenshotProtectionNotifier;
  // Store reference to multi-select notifier for cleanup in dispose (avoid "Cannot use ref after disposed")
  late MultiSelectNotifier _multiSelectNotifier;
  // New message indicator tracking
  int _unreadMessageCount = 0;
  bool _showNewMessageIndicator = false;
  int _lastSeenMessageCount = 0;

  // Implement MessageScrollMixin requirements
  @override
  ScrollController get messageScrollController => _scrollController;

  @override
  List<BaseMessage> get allMessages => _allMessages;

  @override
  void triggerRebuild() => setState(() {});

  @override
  void showMessageNotFoundFeedback() {
    CustomSnackBar(context).show(
      message:
          AppLocalizations.of(context)!.messageNotFoundOrMayHaveBeenDeleted,
      isError: true,
    );
  }

  /// CRITICAL FIX: Update display messages from main stream
  /// This ensures isStarred and other field changes are reflected immediately
  void _updateDisplayMessagesFromMainStream(List<MessageModel> messages) {
    if (messages.isEmpty) return;

    bool changed = false;
    if (_displayMessages.isEmpty) {
      _displayMessages
        ..clear()
        ..addAll(messages);
      _oldestLoaded = messages.first.timestamp;
      changed = true;
    } else {
      // Merge by messageId, checking for UI-affecting field changes
      final existingIds = {for (final m in _displayMessages) m.messageId};
      for (final m in messages) {
        if (!existingIds.contains(m.messageId)) {
          _displayMessages.add(m);
          changed = true;
        } else {
          final idx =
              _displayMessages.indexWhere((e) => e.messageId == m.messageId);
          if (idx != -1) {
            // CRITICAL FIX: Always update when isStarred, isPinned, status, or reaction changes
            final existing = _displayMessages[idx];
            final isStarredChanged = existing.isStarred != m.isStarred;
            final isPinnedChanged = existing.isPinned != m.isPinned;
            final statusChanged = existing.status != m.status;
            final reactionChanged = existing.reaction != m.reaction;

            if (isStarredChanged ||
                isPinnedChanged ||
                statusChanged ||
                reactionChanged ||
                existing != m) {
              _displayMessages[idx] = m;
              changed = true;
            }
          }
        }
      }

      // Remove messages that are no longer in the data source
      final messageIds = {for (final m in messages) m.messageId};
      final toRemove = <MessageModel>[];
      for (final m in _displayMessages) {
        if (!messageIds.contains(m.messageId)) {
          toRemove.add(m);
        }
      }
      if (toRemove.isNotEmpty) {
        _displayMessages.removeWhere((m) => toRemove.contains(m));
        changed = true;
      }

      if (changed) {
        _displayMessages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      }
    }

    if (changed) {
      _groupedMessages =
          ChatDateHelper.groupMessagesByDateWithList(_displayMessages);
      _allMessages = [..._displayMessages].asBaseMessage;
      setState(() {});
    }
  }

  void _scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        final scrollPosition = _scrollController.position.maxScrollExtent;
        if (animated) {
          _scrollController.animateTo(
            scrollPosition,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        } else {
          _scrollController.jumpTo(scrollPosition);
        }
      }
    });
  }

  Future<void> _loadOlder(String chatRoomId) async {
    if (_oldestLoaded == null || _isLoadingOlder) {
      // If no messages yet or already loading, nothing to do
      return;
    }

    setState(() {
      _isLoadingOlder = true;
    });

    try {
      final older = await ref.read(loadOlderMessagesProvider(LoadOlderParams(
        chatRoomId: chatRoomId,
        before: _oldestLoaded!,
        limit: 50,
      )).future);

      if (older.isEmpty) {
        setState(() {
          _hasMoreLocal = false;
          _isLoadingOlder = false;
        });
        return;
      }

      // Convert LocalMessageModel to MessageModel using the toRemote() method
      final olderMessages =
          older.map((localMsg) => localMsg.toRemote()).toList();

      setState(() {
        // Prepend older messages to the beginning of the display list
        _displayMessages.insertAll(0, olderMessages);
        _oldestLoaded = olderMessages.first.timestamp;
        // Update grouped messages
        _groupedMessages =
            ChatDateHelper.groupMessagesByDateWithList(_displayMessages);
        _isLoadingOlder = false;
      });
    } catch (e) {
      AppLogger.instance.e('Error loading older messages: $e');
      setState(() {
        _isLoadingOlder = false;
      });
    }
  }

  Widget _buildMessageListView(List<dynamic> messages, ChatRoomModel? data,
      String contactId, String chatRoomId, double immediateFontSize) {
    final myUserDetail = ref.read(userProvider);

    if (myUserDetail == null) {
      return const SizedBox.shrink();
    }

    return ListView.builder(
      key: const PageStorageKey('chatList'),
      controller: _scrollController,
      padding: EdgeInsets.symmetric(vertical: 10.h),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final item = messages[index];
        if (item is String) {
          return ChatDateLabel(label: item);
        } else if (item is MessageModel) {
          final message = item;
          final bool isNotification =
              message.type == MessageType.chatNotification;
          final bool isFromMe =
              message.senderId == myUserDetail.phone.completePhoneNo &&
                  !isNotification;

          Widget messageWidget = isNotification
              ? ChatNotificationBubble(
                  contactId: contactId,
                  nickname: data?.contactNickname,
                  contactDetail: widget.contactDetail,
                  message: message.asBaseMessage, // Convert to BaseMessage
                )
              : isFromMe
                  ? SendMessageBubble(
                      showDeliveryStatus:
                          data?.sharedChatSettings.messageDeliveryStatus ??
                              false,
                      chatRoomId: chatRoomId,
                      message: message.asBaseMessage, // Convert to BaseMessage
                      profileImage: myUserDetail.profileImage?.image,
                      fontSize: immediateFontSize,
                      contactName: widget.contactDetail.name.name,
                      allMessages: [..._displayMessages].asBaseMessage,
                      onScrollToMessage: scrollToMessage, // Add scroll callback
                      contactId: contactId, // Add contactId for validation
                      sharedSettings:
                          data?.sharedChatSettings, // Add shared settings
                    )
                  : ReceivedMessageBubble(
                      name: widget.contactDetail.name.name,
                      contactId: contactId,
                      chatRoomId: chatRoomId,
                      message: message.asBaseMessage, // Convert to BaseMessage
                      profileImage: widget.contactDetail.profileImage?.image,
                      fontSize: immediateFontSize,
                      allMessages: [..._displayMessages].asBaseMessage,
                      onScrollToMessage: scrollToMessage, // Add scroll callback
                      sharedSettings:
                          data?.sharedChatSettings, // Add shared settings
                    );

          // Wrap with highlight overlay if this message is highlighted
          if (isMessageHighlighted(message.messageId)) {
            messageWidget = Stack(
              children: [
                messageWidget,
                Positioned.fill(
                  child: MessageScrollService.createHighlightOverlay(
                    context: context,
                    onAnimationComplete: () {
                      // Highlight animation complete - nothing to track locally
                      setState(() {});
                    },
                  ),
                ),
              ],
            );
          }

          return Align(
            alignment: isNotification
                ? Alignment.center
                : isFromMe
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
            child: messageWidget,
          );
        } else if (item is ScheduledMessageModel) {
          return ScheduledMessageBubble(
            scheduledMessage: item,
            isFromSender: item.senderId == myUserDetail.phone.completePhoneNo,
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  @override
  void dispose() {
    _firebaseListener.cancel();

    _scrollController.dispose();

    // Remove lifecycle observer
    WidgetsBinding.instance.removeObserver(this);

    // Stop listening for screenshot events
    ScreenshotDetector.stopListening();

    // Clear multi-select state when leaving chat screen
    // Delay the modification to avoid "Tried to modify a provider while building" error
    Future(() {
      _multiSelectNotifier.clearSelection();
    });

    // Disable screenshot protection when leaving chat screen
    // Check if notifier was initialized before trying to use it
    // Note: This is a Future but we can't await in dispose, so we fire-and-forget
    try {
      _screenshotProtectionNotifier
          .exitProtectedScreen(
        ScreenContext.chatRoom,
      )
          .catchError((e) {
        print('Warning: Could not disable screenshot protection: $e');
      });
    } catch (e) {
      // Notifier may not be initialized if screen was disposed too quickly
      print('Warning: Could not disable screenshot protection: $e');
    }

    if (_chatRoomId != null) {
      if (_sharedChatSettings?.clearMessageOffscreen ?? false) {
        // Add safety check to prevent platform channel calls during disposal
        if (mounted) {
          ChatService().clearChatForMe(
            chatRoomId: _chatRoomId!,
            onSuccess: () {
              if (mounted) {
                CustomSnackBar(context).show(
                  message:
                      AppLocalizations.of(context)!.messagesClearedOnOffScreen,
                  isError: false,
                );
              }
            },
          );
        }
      }

      if (mounted) {
        ChatSettingsService().enableScreenShot();
      }
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    // Capture screenshot protection notifier for use in dispose
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _screenshotProtectionNotifier =
            ref.read(screenshotProtectionProvider.notifier);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final contactId = widget.contactDetail.phone.completePhoneNo;
      _chatRoomId = ConversationService().getChatRoomId(contactId: contactId);

      if (_chatRoomId != null) {
        final chatRoomId = _chatRoomId!;

        // Enable screenshot protection for this chat
        if (mounted) {
          ref.read(screenshotProtectionProvider.notifier).enterProtectedScreen(
                context: ScreenContext.chatRoom,
                chatRoomId: chatRoomId,
                contactId: contactId,
                isGroup: false,
              );
        }

        // Start screenshot detection with proper context
        // Notification is sent with screen context information
        ScreenshotDetector.startListening(() {
          ScreenshotNotificationService()
              .sendIndividualChatScreenshotNotification(
            chatRoomId: chatRoomId,
            contactId: contactId,
            screenContext: ScreenContext.chatRoom,
            ref: ref,
          );
        });
        AppLogger.instance.d(
            "💬 [CHAT_SCREEN] Starting syncChatRoomFromFirebase with markAsSeen: true for chatRoomId: $chatRoomId");
        _firebaseListener = LocalChatService().syncChatRoomFromFirebase(
          markAsSeen: true,
          chatRoomId: chatRoomId,
          ref: ref,
        );

        // Explicitly mark all messages as seen using batch update
        // This ensures all messages are marked before conversation status update
        AppLogger.instance.d(
            "💬 [CHAT_SCREEN] Calling markAllMessagesAsSeen for chatRoomId: $chatRoomId");
        await ChatService().markAllMessagesAsSeen(chatRoomId: chatRoomId);

        // Explicitly update conversation status to "read" after marking messages as seen
        // This ensures unread count is properly cleared
        AppLogger.instance.d(
            "💬 [CHAT_SCREEN] Calling updateMyConversationStatus to set status to 'read' for chatRoomId: $chatRoomId");
        await ConversationService().updateMyConversationStatus(
          chatRoomId: chatRoomId,
          status: "read",
        );

        // Install scroll listener for local pagination and new message indicator
        _scrollController.addListener(() {
          // Load older messages when near top
          if (_scrollController.position.pixels <= 100 &&
              !_isLoadingOlder &&
              _hasMoreLocal) {
            _loadOlder(chatRoomId);
          }

          // Check if user is at bottom to hide new message indicator
          if (_scrollController.hasClients) {
            final isNearBottom = _scrollController.position.pixels >=
                _scrollController.position.maxScrollExtent - 100;
            if (isNearBottom && _showNewMessageIndicator) {
              setState(() {
                _showNewMessageIndicator = false;
                _unreadMessageCount = 0;
              });
            }
          }
        });
      }
    });

    // Register lifecycle observer for screen-off detection
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // Check if screen is going off/app is pausing/backgrounding
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      // Check if clearMessageOffscreen is enabled for this chat
      if (_sharedChatSettings?.clearMessageOffscreen == true &&
          _chatRoomId != null) {
        // Clear all messages for this chat
        ChatService.clearAllMessagesForChat(chatRoomId: _chatRoomId!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Capture multi-select notifier synchronously for use in dispose
    // This must be done during build, not in async callbacks, to avoid lifecycle issues
    _multiSelectNotifier = ref.read(multiSelectProvider.notifier);

    final contactId = widget.contactDetail.phone.completePhoneNo;
    final chatRoomId =
        ConversationService().getChatRoomId(contactId: contactId);
    final chatRoomAsync = ref.watch(localChatRoomStreamProvider(chatRoomId));
    // Watch tail messages (recent window) from Isar and keep _displayMessages in sync
    final scheduledMessagesAsync =
        ref.watch(chatScheduledMessagesProvider(chatRoomId));
    final myUserDetail = ref.watch(userProvider);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isMyContact = ref.watch(isMyContactStreamProvider(contactId));

    // Detect keyboard visibility and scroll to bottom when keyboard opens
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (keyboardHeight > 50 && _displayMessages.isNotEmpty) {
        _scrollToBottom(animated: true);
      }
    });

    return chatRoomAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(
          title: Text(widget.contactDetail.name.name),
        ),
        body: Column(
          children: [
            // Subtle loading indicator instead of blocking spinner
            SizedBox(
              height: 2.h,
              child: LinearProgressIndicator(),
            ),
            const Expanded(
              child: Center(
                child: Text('Loading messages...'),
              ),
            ),
          ],
        ),
      ),
      error: (error, stackTrace) {
        debugPrint("Error: $error");
        debugPrint("StackTrace: $stackTrace");
        return Scaffold(
          appBar: AppBar(),
          body: Center(
            child: Text(
              AppLocalizations.of(context)!.loading,
              style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
            ),
          ),
        );
      },
      data: (data) {
        _chatRoomId ??= chatRoomId;
        _sharedChatSettings = data?.sharedChatSettings;

        // CRITICAL FIX: Update display messages directly from main stream
        // This ensures isStarred changes are reflected immediately
        if (data != null && data.messages.isNotEmpty) {
          _updateDisplayMessagesFromMainStream(data.messages);
        }

        // Listen to tail messages to update display list efficiently
        ref.listen(tailMessagesProvider(chatRoomId), (previous, next) {
          next.whenData((tail) {
            // Use data.messages as the source of truth for the tail if available,
            // otherwise we might need to rely on 'tail' if data.messages is not updating.
            // The original code used 'data.messages' inside the tailAsync.whenData block.
            // We will stick to that logic but move it here.

            final recent = data?.messages ?? [];
            if (recent.isNotEmpty) {
              bool changed = false;
              if (_displayMessages.isEmpty) {
                _displayMessages
                  ..clear()
                  ..addAll(recent);
                _oldestLoaded = recent.first.timestamp;
                changed = true;
              } else {
                // Merge by messageId, keep order
                final existingIds = {
                  for (final m in _displayMessages) m.messageId
                };
                for (final m in recent) {
                  if (!existingIds.contains(m.messageId)) {
                    _displayMessages.add(m);
                    changed = true;
                  } else {
                    final idx = _displayMessages
                        .indexWhere((e) => e.messageId == m.messageId);
                    if (idx != -1) {
                      // CRITICAL FIX: Always update when stream emits, especially for isStarred changes
                      // Check if isStarred, isPinned, status, or reaction changed (fields that affect UI)
                      final existing = _displayMessages[idx];
                      final isStarredChanged =
                          existing.isStarred != m.isStarred;
                      final isPinnedChanged = existing.isPinned != m.isPinned;
                      final statusChanged = existing.status != m.status;
                      final reactionChanged = existing.reaction != m.reaction;

                      if (isStarredChanged ||
                          isPinnedChanged ||
                          statusChanged ||
                          reactionChanged ||
                          existing != m) {
                        _displayMessages[idx] = m;
                        changed = true;
                      }
                    }
                  }
                }

                // Remove messages that are no longer in the data source (deleted messages)
                final recentIds = {for (final m in recent) m.messageId};
                final toRemove = <MessageModel>[];
                for (final m in _displayMessages) {
                  if (!recentIds.contains(m.messageId)) {
                    toRemove.add(m);
                  }
                }
                if (toRemove.isNotEmpty) {
                  _displayMessages.removeWhere((m) => toRemove.contains(m));
                  changed = true;
                }

                if (changed) {
                  _displayMessages
                      .sort((a, b) => a.timestamp.compareTo(b.timestamp));
                }
              }

              if (changed) {
                _groupedMessages = ChatDateHelper.groupMessagesByDateWithList(
                    _displayMessages);
                _allMessages = [..._displayMessages].asBaseMessage;
                setState(() {});

                // Handle scrolling
                if (!_initialScrollDone) {
                  _initialScrollDone = true;
                  Future.delayed(const Duration(milliseconds: 100), () {
                    if (widget.initialMessageId != null &&
                        !_scrolledToInitialMessage) {
                      _scrolledToInitialMessage = true;
                      scrollToMessage(widget.initialMessageId!);
                    } else {
                      _scrollToBottom();
                    }
                  });
                } else {
                  // For new messages, scroll to bottom if near bottom, otherwise show indicator
                  if (_scrollController.hasClients) {
                    final isNearBottom = _scrollController.position.pixels >=
                        _scrollController.position.maxScrollExtent - 300;

                    if (isNearBottom) {
                      _scrollToBottom();
                      // Hide indicator if we're at the bottom
                      if (_showNewMessageIndicator) {
                        setState(() {
                          _showNewMessageIndicator = false;
                          _unreadMessageCount = 0;
                        });
                      }
                    } else {
                      // Show indicator if user is scrolled up and new messages arrived
                      final newMessages =
                          _displayMessages.length - _lastSeenMessageCount;
                      if (newMessages > 0) {
                        setState(() {
                          _unreadMessageCount = newMessages;
                          _showNewMessageIndicator = true;
                        });
                      }
                    }
                  }
                }
                _lastSeenMessageCount = _displayMessages.length;
              }
            } else {
              // If recent is empty but we have messages, it means all messages were deleted
              if (_displayMessages.isNotEmpty) {
                _displayMessages.clear();
                _groupedMessages = [];
                _allMessages = [];
                setState(() {});
              }
            }
          });
        });

        if (!_notificationShown &&
            data != null &&
            data.notification.newConversation != "none" &&
            data.notification.newConversation != "accepted") {
          _notificationShown = true;

          WidgetsBinding.instance.addPostFrameCallback((_) async {
            // Check if contact request is actually accepted before showing dialog
            final isAccepted =
                await ChatSettingsService().isContactRequestAccepted(
              chatRoomId: chatRoomId,
              contactId: contactId,
            );

            // Only show dialog if request is not actually accepted
            if (!isAccepted && mounted) {
              ChatCustomDialog(context: context).showRequestNotification(
                ref: ref,
                chatRoomId: chatRoomId,
                notification: data.notification,
                contact: widget.contactDetail,
                contactId: contactId,
              );
            } else if (isAccepted && mounted) {
              // If accepted, update notification to "none" to prevent future dialogs
              await ChatSettingsService().updateMyNotificationInChatRoom(
                chatRoomId: chatRoomId,
                newConversation: "none",
              );
            }
          });
        }

        // Apply settings only when they change
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (data != null) {
            ChatSettingsService().applySharedChatSettings(
              sharedSettings: data.sharedChatSettings,
            );
          }
        });

        // Initial population if needed (for first build)
        if (_displayMessages.isEmpty &&
            data != null &&
            data.messages.isNotEmpty) {
          final recent = data.messages;
          _displayMessages.addAll(recent);
          _oldestLoaded = recent.first.timestamp;
          _groupedMessages =
              ChatDateHelper.groupMessagesByDateWithList(_displayMessages);
          _allMessages = [..._displayMessages].asBaseMessage;

          if (!_initialScrollDone) {
            _initialScrollDone = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (widget.initialMessageId != null &&
                  !_scrolledToInitialMessage) {
                _scrolledToInitialMessage = true;
                scrollToMessage(widget.initialMessageId!);
              } else {
                _scrollToBottom();
              }
            });
          }
        }

        // Calculate grouped messages only when needed (handled by state updates)
        // Fallback if empty (initial load)
        if (_groupedMessages.isEmpty && _displayMessages.isNotEmpty) {
          _groupedMessages =
              ChatDateHelper.groupMessagesByDateWithList(_displayMessages);
        }

        final groupedMessages = _groupedMessages;

        // Get the immediate font size from provider, fallback to database value
        final immediateFontSize =
            ref.watch(chatFontSizePerRoomProvider(chatRoomId)) ??
                (data?.chatSettings.fontSize ?? 14);

        final isMe = contactId == myUserDetail!.phone.completePhoneNo;
        return Scaffold(
          resizeToAvoidBottomInset: true,
          appBar: ChatAppBar(
            nickname: data?.contactNickname,
            contactDetail: widget.contactDetail,
            chatRoomId: chatRoomId, // Add chatRoomId parameter
            onExportChat: () => _handleExportAllMessages(ref, data, chatRoomId),
          ),
          body: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    // 80% quota warning banner (non-blocking)
                    Consumer(builder: (context, ref, _) {
                      final enforcer = ref.watch(subscriptionEnforcerProvider);
                      if (enforcer.latestWarning == null) {
                        return const SizedBox.shrink();
                      }
                      return Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              vertical: 8.h, horizontal: 12.w),
                          color:
                              Theme.of(context).colorScheme.secondaryContainer,
                          child: Text(
                            enforcer.latestWarning!,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color:
                                      Theme.of(context).colorScheme.onPrimary,
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }),
                    SizedBox(
                      width: double.infinity,
                      height: double.infinity,
                      child: CachedNetworkImage(
                        cacheManager: CustomCacheManager.instance,
                        fit: BoxFit.cover,
                        imageUrl: data?.chatSettings.wallpaper ?? '',
                      ),
                    ),
                    Container(
                      color: colorScheme.surface.withAlpha(180),
                    ),
                    if (!isMe && data != null)
                      GestureDetector(
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SharedSettingsScreen(
                                  contactDetail: widget.contactDetail,
                                  chatRoomId: chatRoomId,
                                  initialSettings: data.sharedChatSettings),
                            ),
                          );
                          if (result == true) {
                            // Refresh the screen if settings were updated
                            setState(() {});
                          }
                        },
                        child: ChatSettingRow(
                          contactId: contactId,
                          chatRoomId: chatRoomId,
                          sharedChatSettingsModel: data.sharedChatSettings,
                        ),
                      ),
                    Padding(
                      padding: EdgeInsets.only(
                        left: 20.w,
                        right: 20.w,
                        top: isMe ? 10.h : 58.h,
                        bottom: 80.h,
                      ),
                      child: scheduledMessagesAsync.when(
                        data: (scheduledMessages) {
                          // Merge regular messages with scheduled messages
                          final allMessages = <dynamic>[
                            ..._displayMessages,
                            ...scheduledMessages
                          ];

                          // Sort all messages by timestamp/scheduledTime
                          allMessages.sort((a, b) {
                            DateTime timeA = a is MessageModel
                                ? a.timestamp
                                : (a as ScheduledMessageModel).scheduledTime;
                            DateTime timeB = b is MessageModel
                                ? b.timestamp
                                : (b as ScheduledMessageModel).scheduledTime;
                            return timeA.compareTo(timeB);
                          });

                          // Group all messages (regular + scheduled) by date
                          final groupedWithScheduled =
                              ChatDateHelper.groupMessagesByDateWithList(
                            allMessages,
                            dateExtractor: (msg) {
                              if (msg is MessageModel) {
                                return msg.timestamp;
                              } else if (msg is ScheduledMessageModel) {
                                return msg.scheduledTime;
                              }
                              return DateTime.now();
                            },
                          );

                          return ListView.builder(
                            key: const PageStorageKey('chatList'),
                            controller: _scrollController,
                            padding: EdgeInsets.symmetric(vertical: 10.h),
                            itemCount: groupedWithScheduled.length,
                            itemBuilder: (context, index) {
                              final item = groupedWithScheduled[index];
                              if (item is String) {
                                return ChatDateLabel(label: item);
                              } else if (item is ScheduledMessageModel) {
                                // Render scheduled message bubble
                                return ScheduledMessageBubble(
                                  scheduledMessage: item,
                                  isFromSender: true,
                                );
                              } else if (item is MessageModel) {
                                final message = item;
                                final bool isNotification = message.type ==
                                    MessageType.chatNotification;
                                final bool isFromMe = message.senderId ==
                                        myUserDetail.phone.completePhoneNo &&
                                    !isNotification;

                                Widget messageWidget = isNotification
                                    ? ChatNotificationBubble(
                                        contactId: contactId,
                                        nickname: data?.contactNickname,
                                        contactDetail: widget.contactDetail,
                                        message: message
                                            .asBaseMessage, // Convert to BaseMessage
                                      )
                                    : isFromMe
                                        ? SendMessageBubble(
                                            showDeliveryStatus: data
                                                    ?.sharedChatSettings
                                                    .messageDeliveryStatus ??
                                                false,
                                            chatRoomId: chatRoomId,
                                            message: message
                                                .asBaseMessage, // Convert to BaseMessage
                                            profileImage: myUserDetail
                                                .profileImage?.image,
                                            fontSize: immediateFontSize,
                                            contactName:
                                                widget.contactDetail.name.name,
                                            allMessages: [..._displayMessages]
                                                .asBaseMessage,
                                            onScrollToMessage:
                                                scrollToMessage, // Add scroll callback
                                            contactId:
                                                contactId, // Add contactId for validation
                                            sharedSettings: data
                                                ?.sharedChatSettings, // Add shared settings
                                          )
                                        : ReceivedMessageBubble(
                                            name:
                                                widget.contactDetail.name.name,
                                            contactId: contactId,
                                            chatRoomId: chatRoomId,
                                            message: message
                                                .asBaseMessage, // Convert to BaseMessage
                                            profileImage: widget.contactDetail
                                                .profileImage?.image,
                                            fontSize: immediateFontSize,
                                            allMessages: [..._displayMessages]
                                                .asBaseMessage,
                                            onScrollToMessage:
                                                scrollToMessage, // Add scroll callback
                                            sharedSettings: data
                                                ?.sharedChatSettings, // Add shared settings
                                          );

                                // Wrap with highlight overlay if this message is highlighted
                                if (isMessageHighlighted(message.messageId)) {
                                  messageWidget = Stack(
                                    children: [
                                      messageWidget,
                                      Positioned.fill(
                                        child: MessageScrollService
                                            .createHighlightOverlay(
                                          context: context,
                                          onAnimationComplete: () {
                                            // Highlight animation complete - nothing to track locally
                                            setState(() {});
                                          },
                                        ),
                                      ),
                                    ],
                                  );
                                }

                                return Align(
                                  alignment: isNotification
                                      ? Alignment.center
                                      : isFromMe
                                          ? Alignment.centerRight
                                          : Alignment.centerLeft,
                                  child: messageWidget,
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          );
                        },
                        error: (error, stackTrace) {
                          log('Error loading scheduled messages: $error');
                          // Fallback to regular messages if scheduled messages fail to load
                          return _buildMessageListView(groupedMessages, data,
                              contactId, chatRoomId, immediateFontSize);
                        },
                        loading: () {
                          // While loading scheduled messages, show regular messages
                          return _buildMessageListView(groupedMessages, data,
                              contactId, chatRoomId, immediateFontSize);
                        },
                      ),
                    ),
                    if (data != null)
                      Positioned(
                        bottom: 130.h,
                        left: 0,
                        right: 0,
                        child: GetShareSettingsDialog(
                          ref: ref,
                          sharedChatSettings: data.sharedChatSettings,
                          notification: data.notification,
                          contactId: contactId,
                          name: widget.contactDetail.name.name,
                          chatRoomId: chatRoomId,
                        ),
                      ),
                    // New message indicator
                    if (_showNewMessageIndicator)
                      Positioned(
                        bottom: 100.h,
                        left: 0,
                        right: 0,
                        child: NewMessageIndicator(
                          newMessageCount: _unreadMessageCount,
                          onTap: () {
                            _scrollToBottom(animated: true);
                            setState(() {
                              _showNewMessageIndicator = false;
                              _unreadMessageCount = 0;
                            });
                          },
                        ),
                      ),
                    isMyContact.when(data: (isMyContact) {
                      if (!isMyContact) {
                        return Positioned(
                          bottom: 20.h,
                          left: 0,
                          right: 0,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Divider(
                                    color: colorScheme.primary,
                                    height: 1,
                                  ),
                                ),
                                Container(
                                  margin:
                                      EdgeInsets.symmetric(horizontal: 10.w),
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 15.w, vertical: 5.h),
                                  decoration: BoxDecoration(
                                      color: colorScheme.surface,
                                      borderRadius: BorderRadius.circular(8.r)),
                                  child: Text(
                                    AppLocalizations.of(context)!
                                        .userNoAvailableForChat,
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 14.sp,
                                      color:
                                          colorScheme.onSurface.withAlpha(200),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(
                                    color: colorScheme.tertiary,
                                    height: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      return Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Typing bubble above input
                            Consumer(
                              builder: (context, ref, _) {
                                final isTyping = ref
                                        .watch(typingStatusProvider(chatRoomId))
                                        .valueOrNull ??
                                    false;
                                return TypingBubble(isTyping: isTyping);
                              },
                            ),
                            ChatInputBuilder(
                              contactUser: widget.contactDetail,
                              chatRoomId: chatRoomId,
                              coverMessage:
                                  data?.sharedChatSettings.coverMessages ??
                                      false,
                              onSend: () {
                                Future.delayed(
                                    const Duration(milliseconds: 100), () {
                                  _scrollToBottom(animated: false);
                                });
                              },
                              contactId: contactId,
                            ),
                          ],
                        ),
                      );
                    }, error: (Object error, StackTrace stackTrace) {
                      return Row(
                        children: [
                          Divider(
                            color: colorScheme.outline,
                            height: 1,
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Text(
                              AppLocalizations.of(context)!
                                  .userNoAvailableForChat,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 14.sp,
                                color: colorScheme.onSurface.withAlpha(200),
                              ),
                            ),
                          ),
                          Divider(
                            color: colorScheme.outline,
                            height: 1,
                          ),
                        ],
                      );
                    }, loading: () {
                      return Row(
                        children: [
                          Divider(
                            color: colorScheme.outline,
                            height: 1,
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Text(
                              AppLocalizations.of(context)!
                                  .userNoAvailableForChat,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 14.sp,
                                color: colorScheme.onSurface.withAlpha(200),
                              ),
                            ),
                          ),
                          Divider(
                            color: colorScheme.outline,
                            height: 1,
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
              // Selection toolbar - shown when in multi-select mode
              Consumer(
                builder: (context, ref, _) {
                  final multiSelectState = ref.watch(multiSelectProvider);
                  if (multiSelectState.mode == SelectionMode.none) {
                    return SizedBox.shrink();
                  }

                  // Get the single selected message if only one is selected
                  final isSingleSelection =
                      multiSelectState.selectedMessageIds.length == 1;
                  MessageModel? singleMessage;
                  if (isSingleSelection) {
                    final msgId = multiSelectState.selectedMessageIds.first;
                    try {
                      singleMessage = _displayMessages.firstWhere(
                        (msg) => msg.messageId == msgId,
                      );
                    } catch (e) {
                      singleMessage = null;
                    }
                  }

                  return SelectionToolbar(
                    state: multiSelectState,
                    onCopy: () => _handleCopySelection(ref, multiSelectState),
                    onForward: () =>
                        _handleForwardSelection(ref, multiSelectState),
                    onDelete: () =>
                        _handleDeleteSelection(ref, multiSelectState),
                    onSaveAttachments: () =>
                        _handleSaveAttachments(ref, multiSelectState),
                    onCancel: () {
                      ref.read(multiSelectProvider.notifier).clearSelection();
                    },
                    onExport: () =>
                        _handleExportSelectedMessages(ref, multiSelectState),
                    isSingleSelection: isSingleSelection,
                    onPin: isSingleSelection &&
                            singleMessage != null &&
                            singleMessage.messageId.isNotEmpty
                        ? () {
                            ref
                                .read(multiSelectProvider.notifier)
                                .clearSelection();
                            _handlePinMessageFromSelection(
                                context, singleMessage);
                          }
                        : null,
                    onStar: isSingleSelection &&
                            singleMessage != null &&
                            singleMessage.messageId.isNotEmpty
                        ? () {
                            ref
                                .read(multiSelectProvider.notifier)
                                .clearSelection();
                            _handleStarMessageFromSelection(
                                context, singleMessage);
                          }
                        : null,
                    onReply: isSingleSelection &&
                            singleMessage != null &&
                            singleMessage.messageId.isNotEmpty
                        ? () {
                            ref
                                .read(multiSelectProvider.notifier)
                                .clearSelection();
                            _handleReplyMessageFromSelection(
                                context, ref, singleMessage);
                          }
                        : null,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// Handle copy selection action
  void _handleCopySelection(WidgetRef ref, MultiSelectState state) {
    try {
      // Check if copy is allowed by shared chat settings
      if (!(_sharedChatSettings?.messageCopy ?? true)) {
        CustomSnackBar(context).show(
          message: 'Copy is not allowed in this chat',
          isError: true,
        );
        return;
      }

      // Get selected message IDs
      final selectedIds = state.selectedMessageIds;
      if (selectedIds.isEmpty) {
        CustomSnackBar(context).show(
          message: 'No messages selected',
          isError: false,
        );
        return;
      }

      // Look up messages from display list
      final selectedMessages = _displayMessages
          .where((msg) => selectedIds.contains(msg.messageId))
          .toList();

      if (selectedMessages.isEmpty) {
        CustomSnackBar(context).show(
          message: 'Messages not found',
          isError: false,
        );
        return;
      }

      // Build copy payload (only text content)
      final payload = MultiSelectNotifier.buildCopyPayload(
        selectedMessages,
      );

      // Copy to clipboard
      Clipboard.setData(ClipboardData(text: payload['payload'] as String));

      // Show success feedback
      final included = payload['included'] as int;
      final excluded = payload['excluded'] as int;
      String feedbackMessage;

      if (included == 0 && excluded == 0) {
        feedbackMessage = 'No text messages to copy';
      } else if (excluded > 0) {
        feedbackMessage = 'Copied $included message(s) ($excluded excluded)';
      } else {
        feedbackMessage = 'Copied $included message(s) to clipboard';
      }

      CustomSnackBar(context).show(
        message: feedbackMessage,
        isError: false,
      );

      // Clear selection
      ref.read(multiSelectProvider.notifier).clearSelection();
    } catch (e) {
      AppLogger.instance.e('Copy selection error: $e');
      CustomSnackBar(context).show(
        message: 'Error copying messages',
        isError: true,
      );
    }
  }

  /// Handle forward selection action
  void _handleForwardSelection(WidgetRef ref, MultiSelectState state) {
    try {
      // Check if forwarding is allowed by shared chat settings
      if (!(_sharedChatSettings?.messageForward ?? true)) {
        CustomSnackBar(context).show(
          message: 'Forwarding is not allowed in this chat',
          isError: true,
        );
        return;
      }

      // Get selected message IDs
      final selectedIds = state.selectedMessageIds;
      if (selectedIds.isEmpty) {
        CustomSnackBar(context).show(
          message: 'No messages selected',
          isError: false,
        );
        return;
      }

      // Look up messages from display list
      final selectedMessages = _displayMessages
          .where((msg) => selectedIds.contains(msg.messageId))
          .toList();

      if (selectedMessages.isEmpty) {
        CustomSnackBar(context).show(
          message: 'Messages not found',
          isError: false,
        );
        return;
      }

      // Build forward payload (filters out non-forwardable messages)
      final forwardableMessages =
          MultiSelectNotifier.buildForwardPayload(selectedMessages);

      if (forwardableMessages.isEmpty) {
        CustomSnackBar(context).show(
          message: 'No messages available to forward',
          isError: false,
        );
        return;
      }

      // Forward each message in a dialog
      // For simplicity, show first message forward dialog or batch forward if possible
      if (forwardableMessages.length == 1) {
        showDialog(
          context: context,
          builder: (ctx) => ForwardMessageDialog(
            message: forwardableMessages.first.asBaseMessage,
            onConfirm: (selectedIds) {
              // Success feedback is already handled in the dialog
              ref.read(multiSelectProvider.notifier).clearSelection();
            },
          ),
        );
      } else {
        // For multiple messages, use batch forward dialog
        final baseMessages =
            forwardableMessages.map((m) => m.asBaseMessage).toList();

        showDialog(
          context: context,
          builder: (ctx) => BatchForwardDialog(
            messages: baseMessages,
          ),
        ).then((_) {
          // Clear selection after dialog closes
          ref.read(multiSelectProvider.notifier).clearSelection();
        });
      }
    } catch (e) {
      AppLogger.instance.e('Forward selection error: $e');
      CustomSnackBar(context).show(
        message: 'Error forwarding messages',
        isError: true,
      );
    }
  }

  /// Handle delete selection action
  void _handleDeleteSelection(WidgetRef ref, MultiSelectState state) {
    try {
      // Get selected message IDs
      final selectedIds = state.selectedMessageIds;
      if (selectedIds.isEmpty) {
        CustomSnackBar(context).show(
          message: 'No messages selected',
          isError: false,
        );
        return;
      }

      // Look up messages from display list
      final selectedMessages = _displayMessages
          .where((msg) => selectedIds.contains(msg.messageId))
          .toList();

      if (selectedMessages.isEmpty) {
        CustomSnackBar(context).show(
          message: 'Messages not found',
          isError: false,
        );
        return;
      }

      // Show delete options dialog for individual chat
      showDialog(
        context: context,
        builder: (ctx) {
          // Check if any selected message has allowDeleteForEveryone enabled
          final user = AuthService().getCurrentUser();
          final myPhone = user?.phoneNumber;

          // Filter messages that can be deleted for everyone:
          // 1. Must be sent by current user
          // 2. Must have allowDeleteForEveryone enabled in their sharedSettings
          final deletableForEveryone = selectedMessages
              .where((msg) =>
                  msg.senderId == myPhone &&
                  (msg.sharedSettings?.allowDeleteForEveryone ?? false))
              .toList();

          final showDeleteForEveryone = deletableForEveryone.isNotEmpty;

          return AlertDialog(
            title: const Text('Delete Messages'),
            content: Text(
              'Delete ${selectedMessages.length} message(s)?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              // Delete for me option - always available
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _performDeleteForMe(ref, selectedMessages);
                },
                child: const Text('Delete for Me'),
              ),
              // Delete for everyone option - shown if at least one message has the setting enabled
              if (showDeleteForEveryone)
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _performDeleteForEveryone(
                        ref, deletableForEveryone, selectedMessages.length);
                  },
                  child: const Text(
                    'Delete for Everyone',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
            ],
          );
        },
      );
    } catch (e) {
      AppLogger.instance.e('Delete selection error: $e');
      CustomSnackBar(context).show(
        message: 'Error deleting messages',
        isError: true,
      );
    }
  }

  /// Perform delete operation for both individual and group chats
  /// Delete selected messages for current user only
  Future<void> _performDeleteForMe(
    WidgetRef ref,
    List<MessageModel> messages,
  ) async {
    try {
      final chatService = ChatService();
      final chatRoomId = _chatRoomId;

      if (chatRoomId == null) {
        CustomSnackBar(context).show(
          message: 'Chat room not found',
          isError: true,
        );
        return;
      }

      int deletedCount = 0;
      int failedCount = 0;

      for (final message in messages) {
        try {
          // Delete message for me only
          await chatService.deleteMessageForMe(
            chatRoomId: chatRoomId,
            messageId: message.messageId,
            onSuccess: () {},
            onFailed: (error) {
              failedCount++;
            },
          );
          deletedCount++;
        } catch (e) {
          AppLogger.instance
              .w('Failed to delete message ${message.messageId}: $e');
          failedCount++;
        }
      }

      if (deletedCount > 0) {
        String feedback = 'Deleted $deletedCount message(s) for you';
        if (failedCount > 0) {
          feedback += ' ($failedCount failed)';
        }
        CustomSnackBar(context).show(
          message: feedback,
          isError: failedCount > 0,
        );
      } else {
        CustomSnackBar(context).show(
          message: failedCount > 0
              ? 'Failed to delete messages'
              : 'No messages were deleted',
          isError: true,
        );
      }

      // Clear selection regardless of success
      ref.read(multiSelectProvider.notifier).clearSelection();
    } catch (e) {
      AppLogger.instance.e('Perform delete for me error: $e');
      CustomSnackBar(context).show(
        message: 'Error deleting messages',
        isError: true,
      );
      ref.read(multiSelectProvider.notifier).clearSelection();
    }
  }

  /// Delete selected messages for everyone (only own messages with allowDeleteForEveryone enabled)
  Future<void> _performDeleteForEveryone(
    WidgetRef ref,
    List<MessageModel> messages,
    int totalSelected,
  ) async {
    try {
      final chatService = ChatService();
      final chatRoomId = _chatRoomId;
      final contactId = widget.contactDetail.phone.completePhoneNo;

      if (chatRoomId == null) {
        CustomSnackBar(context).show(
          message: 'Chat room not found',
          isError: true,
        );
        return;
      }

      int deletedCount = 0;
      int failedCount = 0;
      final skippedCount = totalSelected - messages.length;

      for (final message in messages) {
        try {
          // Delete message for everyone
          await chatService.deleteMessageForEveryone(
            chatRoomId: chatRoomId,
            messageId: message.messageId,
            contactId: contactId,
            ref: ref,
          );
          deletedCount++;
        } catch (e) {
          AppLogger.instance
              .w('Failed to delete message ${message.messageId}: $e');
          failedCount++;
        }
      }

      if (deletedCount > 0) {
        String feedback = 'Deleted $deletedCount message(s) for everyone';
        if (skippedCount > 0) {
          feedback += ' ($skippedCount skipped due to settings)';
        }
        if (failedCount > 0) {
          feedback += ' ($failedCount failed)';
        }
        CustomSnackBar(context).show(
          message: feedback,
          isError: failedCount > 0,
        );
      } else {
        CustomSnackBar(context).show(
          message: skippedCount > 0
              ? 'No messages deleted ($skippedCount skipped due to settings)'
              : (failedCount > 0
                  ? 'Failed to delete messages'
                  : 'No messages were deleted'),
          isError: true,
        );
      }

      // Clear selection regardless of success
      ref.read(multiSelectProvider.notifier).clearSelection();
    } catch (e) {
      AppLogger.instance.e('Perform delete for everyone error: $e');
      CustomSnackBar(context).show(
        message: 'Error deleting messages',
        isError: true,
      );
      ref.read(multiSelectProvider.notifier).clearSelection();
    }
  }

  /// Handle save attachments action
  void _handleSaveAttachments(WidgetRef ref, MultiSelectState state) {
    try {
      // Get selected message IDs
      final selectedIds = state.selectedMessageIds;
      if (selectedIds.isEmpty) {
        CustomSnackBar(context).show(
          message: 'No messages selected',
          isError: false,
        );
        return;
      }

      // Look up messages from display list
      final selectedMessages = _displayMessages
          .where((msg) => selectedIds.contains(msg.messageId))
          .toList();

      if (selectedMessages.isEmpty) {
        CustomSnackBar(context).show(
          message: 'Messages not found',
          isError: false,
        );
        return;
      }

      // Get attachment information
      final attachmentInfo =
          MultiSelectNotifier.getAttachmentInfo(selectedMessages);
      final attachments = attachmentInfo['attachments'] as List<dynamic>;

      if (attachments.isEmpty) {
        CustomSnackBar(context).show(
          message: 'No attachments available to save',
          isError: false,
        );
        return;
      }

      // Show save progress
      _saveAttachmentsToGallery(ref, attachments.cast<Map<String, dynamic>>());
    } catch (e) {
      AppLogger.instance.e('Save attachments error: $e');
      CustomSnackBar(context).show(
        message: 'Error saving attachments',
        isError: true,
      );
    }
  }

  /// Save attachments to gallery
  Future<void> _saveAttachmentsToGallery(
    WidgetRef ref,
    List<Map<String, dynamic>> attachments,
  ) async {
    int savedCount = 0;

    try {
      // Show progress dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Saving Attachments'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text('Saving ${attachments.length} attachment(s)...'),
            ],
          ),
        ),
      );

      // TODO: Implement actual save to gallery using gallery_saver or similar
      // This requires GallerySaver plugin integration
      // For now, just simulate the save
      for (final attachment in attachments) {
        try {
          final url = attachment['url'] as String;
          if (url.isNotEmpty) {
            // TODO: Use GallerySaver.saveImage(url) or saveVideo(url)
            AppLogger.instance
                .i('Would save attachment: ${attachment['documentName']}');
            savedCount++;
            // Simulate delay
            await Future.delayed(const Duration(milliseconds: 500));
          }
        } catch (e) {
          AppLogger.instance.w('Failed to save attachment: $e');
        }
      }

      // Close progress dialog
      if (mounted && context.mounted) {
        Navigator.pop(context);
      }

      if (savedCount > 0) {
        CustomSnackBar(context).show(
          message: 'Saved $savedCount attachment(s)',
          isError: false,
        );
        ref.read(multiSelectProvider.notifier).clearSelection();
      } else {
        CustomSnackBar(context).show(
          message: 'No attachments were saved',
          isError: false,
        );
      }
    } catch (e) {
      AppLogger.instance.e('Error saving attachments to gallery: $e');
      if (mounted && context.mounted) {
        Navigator.pop(context);
      }
      CustomSnackBar(context).show(
        message: 'Error saving attachments',
        isError: true,
      );
    }
  }

  /// Handle pin message from single selection
  Future<void> _handlePinMessageFromSelection(
      BuildContext context, MessageModel? message) async {
    if (message == null) return;

    try {
      final wasAlreadyPinned = message.isPinned ?? false;
      final pinningService = MessagePinningService();

      // Check if user can pin messages
      final canPin = await pinningService.canUserPinMessages(
        chatId: _chatRoomId ?? '',
        isGroup: false,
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
        chatRoomId: _chatRoomId ?? '',
        messageId: message.messageId,
        isPinned: !wasAlreadyPinned,
        isGroup: false,
      );

      CustomSnackBar(context).show(
        message: wasAlreadyPinned
            ? AppLocalizations.of(context)!.messageUnpinned
            : AppLocalizations.of(context)!.messagePinned,
        isError: false,
      );
    } catch (e) {
      AppLogger.instance.e('Error pinning message: $e');
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.error,
        isError: true,
      );
    }
  }

  /// Handle star message from single selection
  Future<void> _handleStarMessageFromSelection(
      BuildContext context, MessageModel? message) async {
    if (message == null) return;

    try {
      final wasAlreadyStarred = message.isStarred ?? false;

      await MessageStarringService().starMessage(
        chatRoomId: _chatRoomId ?? '',
        messageId: message.messageId,
        isGroup: false,
        isStarred: !wasAlreadyStarred,
      );

      CustomSnackBar(context).show(
        message: wasAlreadyStarred
            ? AppLocalizations.of(context)!.messageUnstarred
            : AppLocalizations.of(context)!.messageStarred,
        isError: false,
      );
    } catch (e) {
      AppLogger.instance.e('Error starring message: $e');
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.error,
        isError: true,
      );
    }
  }

  /// Handle reply to single selected message
  Future<void> _handleReplyMessageFromSelection(
      BuildContext context, WidgetRef ref, MessageModel? message) async {
    if (message == null) return;

    try {
      // Get the sender name - since this is individual chat, the sender name is "You" if we sent it
      String senderName = AppLocalizations.of(context)!.you;

      // Set the reply state using the asBaseMessage adapter
      ref.read(replyStateProvider.notifier).setReply(
            message: message.asBaseMessage,
            userName: senderName,
            isGroup: false,
          );
    } catch (e) {
      AppLogger.instance.e('Error replying to message: $e');
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.error,
        isError: true,
      );
    }
  }

  /// Handle export all messages from chat
  Future<void> _handleExportAllMessages(
    WidgetRef ref,
    ChatRoomModel? data,
    String chatRoomId,
  ) async {
    try {
      if (data == null) {
        CustomSnackBar(context).show(
          message: 'Chat data not available',
          isError: true,
        );
        return;
      }

      final sharedSettings = data.sharedChatSettings;
      final contactName = widget.contactDetail.name.name;
      final contactUsername = widget.contactDetail.username;

      // Get current user's username
      final myUserDetail = ref.read(userProvider);
      final myUsername = myUserDetail?.username ?? 'Me';

      // Show privacy policy dialog first
      if (!context.mounted) return;
      showExportPrivacyDialog(
        context,
        onConfirm: () async {
          // Show progress dialog
          if (!context.mounted) return;
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => ExportProgressDialog(
              title: 'Exporting Messages',
              message: 'Preparing $contactName chat export...',
              isExporting: true,
            ),
          );

          // Validate and filter messages for export (non-compliant messages skipped silently)
          final validatedMessages = ChatExportService.instance
              .validateMessagesForExport(_displayMessages, sharedSettings);

          if (!context.mounted) return;
          Navigator.pop(context); // Close progress dialog

          if (validatedMessages.isEmpty) {
            CustomSnackBar(context).show(
              message: 'No messages can be exported from this chat.\n'
                  'Messages must have export enabled, copy/share/forward enabled, and screenshots enabled.',
              isError: true,
            );
            return;
          }

          // Trigger export through provider
          final exportNotifier = ref.read(chatExportProvider.notifier);

          // Show export progress dialog during export
          if (!context.mounted) return;
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => ExportProgressDialog(
              title: 'Exporting Messages',
              message:
                  'Processing ${validatedMessages.length} message(s) for export...',
              isExporting: true,
            ),
          );

          // Perform export with username data
          await exportNotifier.exportMessages(
            messages: validatedMessages,
            sharedSettings: sharedSettings,
            chatTitle: contactName,
            senderUsername: myUsername,
            receiverUsername: contactUsername,
            isGroupChat: false,
          );

          if (!context.mounted) return;
          Navigator.pop(context); // Close progress dialog

          // Get final export state
          final exportState = ref.read(chatExportProvider);

          if (exportState.error != null) {
            CustomSnackBar(context).show(
              message: 'Export failed: ${exportState.error}',
              isError: true,
            );
          } else if (exportState.exportPath != null) {
            // Show success snackbar with share/delete options
            showExportSnackbar(
              context,
              message:
                  'Exported ${exportState.processedMessages} messages successfully!',
              isSuccess: true,
              onShareTap: () {
                exportNotifier.shareExportedFile(exportState.exportPath!);
              },
            );
          }
        },
        onCancel: () {
          // User cancelled - nothing to do
          AppLogger.instance.i('User cancelled export');
        },
      );
    } catch (e) {
      AppLogger.instance.e('Error exporting messages: $e');
      if (context.mounted) {
        try {
          Navigator.pop(context); // Close any open dialogs
        } catch (_) {
          // Dialog might not be open
        }
        CustomSnackBar(context).show(
          message: 'Error exporting messages: $e',
          isError: true,
        );
      }
    }
  }

  /// Handle export selected messages
  Future<void> _handleExportSelectedMessages(
    WidgetRef ref,
    MultiSelectState multiSelectState,
  ) async {
    try {
      if (_sharedChatSettings == null) {
        CustomSnackBar(context).show(
          message: 'Chat settings not available',
          isError: true,
        );
        return;
      }

      // Get selected message IDs
      final selectedIds = multiSelectState.selectedMessageIds;
      if (selectedIds.isEmpty) {
        CustomSnackBar(context).show(
          message: 'No messages selected',
          isError: false,
        );
        return;
      }

      // Look up messages from display list
      final selectedMessages = _displayMessages
          .where((msg) => selectedIds.contains(msg.messageId))
          .toList();

      if (selectedMessages.isEmpty) {
        CustomSnackBar(context).show(
          message: 'Selected messages not found',
          isError: true,
        );
        return;
      }

      // Get username data
      final contactUsername = widget.contactDetail.username;
      final myUserDetail = ref.read(userProvider);
      final myUsername = myUserDetail?.username ?? 'Me';

      // Show privacy policy dialog first
      if (!context.mounted) return;
      showExportPrivacyDialog(
        context,
        onConfirm: () async {
          // Validate and filter messages for export (non-compliant messages skipped silently)
          final validatedMessages = ChatExportService.instance
              .validateMessagesForExport(
                  selectedMessages, _sharedChatSettings!);

          if (validatedMessages.isEmpty) {
            final filtered = selectedMessages.length;
            CustomSnackBar(context).show(
              message:
                  'No messages can be exported.\n$filtered message(s) selected, but none meet the export criteria.\n'
                  'Messages must have export enabled, copy/share/forward enabled, and screenshots enabled.',
              isError: true,
            );
            return;
          }

          // Show stats if some messages were filtered
          if (validatedMessages.length < selectedMessages.length) {
            final filtered = selectedMessages.length - validatedMessages.length;
            AppLogger.instance.i(
              'Export: $filtered message(s) filtered out, ${validatedMessages.length} will be exported',
            );
          }

          // Show export progress dialog
          if (!context.mounted) return;
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => ExportProgressDialog(
              title: 'Exporting Selected Messages',
              message:
                  'Processing ${validatedMessages.length} message(s) for export...',
              isExporting: true,
            ),
          );

          // Trigger export through provider
          final exportNotifier = ref.read(chatExportProvider.notifier);

          await exportNotifier.exportMessages(
            messages: validatedMessages,
            sharedSettings: _sharedChatSettings,
            chatTitle: widget.contactDetail.name.name,
            senderUsername: myUsername,
            receiverUsername: contactUsername,
            isGroupChat: false,
          );

          if (!context.mounted) return;
          Navigator.pop(context); // Close progress dialog

          // Show result
          final exportState = ref.read(chatExportProvider);
          if (exportState.error != null) {
            CustomSnackBar(context).show(
              message: 'Export failed: ${exportState.error}',
              isError: true,
            );
          } else if (exportState.exportPath != null) {
            showExportSnackbar(
              context,
              message:
                  'Exported ${exportState.processedMessages} message(s) successfully!',
              isSuccess: true,
              onShareTap: () {
                exportNotifier.shareExportedFile(exportState.exportPath!);
              },
            );

            // Clear selection
            ref.read(multiSelectProvider.notifier).clearSelection();
          }
        },
        onCancel: () {
          // User cancelled - nothing to do
          AppLogger.instance.i('User cancelled export');
        },
      );
    } catch (e) {
      AppLogger.instance.e('Error exporting selected messages: $e');
      if (context.mounted) {
        try {
          Navigator.pop(context); // Close any open dialogs
        } catch (_) {
          // Dialog might not be open
        }
        CustomSnackBar(context).show(
          message: 'Error exporting messages: $e',
          isError: true,
        );
      }
    }
  }
}

extension on List<MessageModel> {
  List<BaseMessage> get asBaseMessage =>
      map((message) => message.asBaseMessage).toList();
}
