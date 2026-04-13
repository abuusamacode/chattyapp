import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:chattik/core/cache/custom_cache_manager.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/provider/user_provider.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/base_message.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/helper/chat_date_helper.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/helper/screenshot_detector.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/screenshot_notification_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/message_scroll_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/mixins/share_settings_validation_mixin.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/chat_date_label.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/chat_bubbles/chat_notification_bubble.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/chat_bubbles/received_message_bubble.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/chat_bubbles/send_message_bubble.dart';
import 'package:chattik/screens/dashboard/chats/chat/dialog/chat_custom_dialog.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_message_model.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_shared_settings_service.dart';
import 'package:chattik/local_database/local_database_helper.dart';
import 'package:chattik/screens/drawer/manage_groups/widgets/group_chat_app_bar.dart';
import 'package:chattik/screens/drawer/manage_groups/widgets/group_chat_input_builder.dart';
import 'package:chattik/screens/drawer/manage_groups/widgets/get_group_share_settings_dialog.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/provider/local_group_chat_room_stream_provider.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart';
import 'package:chattik/screens/drawer/manage_groups/provider/group_custom_settings_provider.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/app_data/service/multi_select/multi_select_controller_v2.dart';
import 'package:chattik/app_data/repository/providers/messages_providers.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/selection_toolbar.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/forward_message_dialog.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/batch_forward_dialog.dart';
import 'package:chattik/screens/dashboard/chats/chat/provider/chat_export_provider.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/export_widgets.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/new_message_indicator.dart';
import 'package:chattik/screens/dashboard/chats/chat/provider/screenshot_protection_provider.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/app_data/provider/typing_indicator_provider.dart';
import 'package:chattik/global_widgets/typing_indicator/typing_indicator_widget.dart';

class GroupChatScreen extends ConsumerStatefulWidget {
  final GroupChatModel groupModel;

  const GroupChatScreen({super.key, required this.groupModel});

  @override
  ConsumerState<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends ConsumerState<GroupChatScreen>
    with
        MessageScrollMixin,
        ShareSettingsValidationMixin,
        WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  final GroupChatService _groupChatService = GroupChatService();
  final GroupSharedSettingsService _groupSharedSettingsService =
      GroupSharedSettingsService();
  StreamSubscription? _firebaseListener;
  StreamSubscription? _sharedSettingsListener;
  bool _initialScrollDone = false;
  bool _notificationShown = false;
  bool _sharedSettingsDialogShown = false;
  String? _highlightedMessageId;
  List<BaseMessage> _allMessages = [];
  // Local pagination state for group chat
  final List<BaseMessage> _displayMessages = [];
  DateTime? _oldestLoaded;
  bool _isLoadingOlder = false;
  bool _hasMoreLocal = true;
  // Store reference to multi-select notifier for cleanup in dispose (avoid "Cannot use ref after disposed")
  late MultiSelectNotifier _multiSelectNotifier;
  // Store reference to screenshot protection notifier for cleanup in dispose
  late ScreenshotProtectionNotifier _screenshotProtectionNotifier;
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

  // Add method to check if message is highlighted
  @override
  bool isMessageHighlighted(String messageId) {
    return _highlightedMessageId == messageId;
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

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // Check if screen is going off/app is pausing/backgrounding
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      // Check if clearMessageOffscreen is enabled for this group
      if (widget.groupModel.sharedSettings.clearMessageOffscreen == true) {
        // Clear all messages for this group
        GroupChatService.clearAllMessagesForGroupChat(
          groupId: widget.groupModel.groupId,
        );
      }
    }
  }

  @override
  void dispose() {
    _firebaseListener?.cancel();
    _sharedSettingsListener?.cancel();
    _scrollController.dispose();

    // Remove lifecycle observer
    WidgetsBinding.instance.removeObserver(this);

    // Stop listening for screenshot events
    ScreenshotDetector.stopListening();

    // Clear multi-select state when leaving group chat screen
    // Delay the modification to avoid "Tried to modify a provider while building" error
    Future(() {
      _multiSelectNotifier.clearSelection();
    });

    // Disable screenshot protection when leaving group chat screen
    // Note: This is a Future but we can't await in dispose, so we fire-and-forget
    try {
      _screenshotProtectionNotifier
          .exitProtectedScreen(
        ScreenContext.groupChat,
      )
          .catchError((e) {
        print('Warning: Could not disable screenshot protection: $e');
      });
    } catch (e) {
      // Notifier may not be initialized if screen was disposed too quickly
      print('Warning: Could not disable screenshot protection: $e');
    }

    // Clear messages on screen off if enabled
    if (widget.groupModel.permissions.clearMessageOnScreenOff) {
      _groupChatService.clearGroupChatForMe(
        groupId: widget.groupModel.groupId,
        onSuccess: () {
          print("Group chat cleared on screen off");
        },
      );
    }
    if (widget.groupModel.sharedSettings.screenShots) {
      // Enable screenshots when leaving
      // You can implement screenshot settings here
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

    // Start syncing group chat from Firebase to local database
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final groupId = widget.groupModel.groupId;

      // Enable screenshot protection for this group chat
      if (mounted) {
        ref.read(screenshotProtectionProvider.notifier).enterProtectedScreen(
              context: ScreenContext.groupChat,
              chatRoomId: groupId,
              isGroup: true,
            );
      }

      // Start screenshot detection with proper context
      // Notification is sent with screen context information
      ScreenshotDetector.startListening(() {
        ScreenshotNotificationService().sendGroupScreenshotNotification(
          groupId: groupId,
          screenContext: ScreenContext.groupChat,
          ref: ref,
        );
      });

      _firebaseListener = LocalGroupChatService.syncGroupChatFromFirebase(
        markAsSeen: true,
        groupId: groupId,
        ref: ref,
      );

      // Install scroll listener for local pagination and new message indicator
      _scrollController.addListener(() {
        // Load older messages when near top
        if (_scrollController.position.pixels <= 100 &&
            !_isLoadingOlder &&
            _hasMoreLocal) {
          _loadOlder(groupId);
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

      // Listen for shared settings requests (admins only)
      final myUserDetail = ref.read(userProvider);
      if (myUserDetail != null) {
        final currentUserPhone = myUserDetail.phone.completePhoneNo;
        final isAdmin =
            widget.groupModel.groupAdmins.contains(currentUserPhone);

        if (isAdmin) {
          _sharedSettingsListener = _groupSharedSettingsService
              .getPendingSharedSettingsRequests(groupId)
              .listen((requests) {
            if (requests.isNotEmpty && !_sharedSettingsDialogShown) {
              _sharedSettingsDialogShown = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _showSharedSettingsApprovalDialog(requests);
              });
            } else if (requests.isEmpty) {
              _sharedSettingsDialogShown = false;
            }
          });
        }
      }
    });

    // Register lifecycle observer for screen-off detection
    WidgetsBinding.instance.addObserver(this);
  }

  void _showGroupNotification(
      BuildContext context, String notification, groupChatRoom) {
    // Use the same dialog as the regular chat screen
    ChatCustomDialog(context: context).showGroupNotification(
      groupName: widget.groupModel.groupName,
      notification: notification,
      ref: ref,
      groupId: widget.groupModel.groupId,
      onStatusUpdate: _updateGroupNotificationStatus,
    );
  }

  Future<void> _loadOlder(String groupId) async {
    if (_oldestLoaded == null || _isLoadingOlder) return;

    setState(() {
      _isLoadingOlder = true;
    });

    try {
      final older = await ref.read(
        loadGroupOlderMessagesProvider(LoadGroupOlderParams(
          groupId: groupId,
          before: _oldestLoaded!,
          limit: 50,
        )).future,
      );

      if (older.isEmpty) {
        setState(() {
          _hasMoreLocal = false;
          _isLoadingOlder = false;
        });
        return;
      }

      // Convert to BaseMessage (GroupMessageModel implements BaseMessage)
      final asRemote = older.map((e) => e.toRemote() as BaseMessage).toList();

      setState(() {
        _displayMessages.insertAll(0, asRemote);
        _oldestLoaded = asRemote.first.timestamp;
        _allMessages = [..._displayMessages];
        _isLoadingOlder = false;
      });
    } catch (e) {
      AppLogger.instance.e('Error loading older group messages: $e');
      setState(() {
        _isLoadingOlder = false;
      });
    }
  }

  void _updateGroupNotificationStatus(String status) {
    // Update the notification status in the database
    final user = ref.read(userProvider);
    if (user?.phone.completePhoneNo != null) {
      GroupChatService().updateMemberNotificationStatus(
        groupId: widget.groupModel.groupId,
        memberPhone: user!.phone.completePhoneNo,
        status: status,
      );

      // Send chat notification based on status
      if (status == "joined") {
        // Send notification that user joined the group
        GroupChatService().sendGroupMessage(
          groupId: widget.groupModel.groupId,
          message: "joined the group",
          type: MessageType.chatNotification.toShortString(),
          ref: ref,
          onFailed: (error) {
            print("Failed to send join notification: $error");
          },
        );
      } else if (status == "declined") {
        // Send notification that user declined the group invitation
        GroupChatService().sendGroupMessage(
          groupId: widget.groupModel.groupId,
          message: "declined the group invitation",
          type: MessageType.chatNotification.toShortString(),
          ref: ref,
          onFailed: (error) {
            print("Failed to send decline notification: $error");
          },
        );
      }
    }
  }

  void _showSharedSettingsApprovalDialog(List<Map<String, dynamic>> requests) {
    // Check if there are any requests
    if (requests.isEmpty) return;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GetGroupShareSettingsDialog(
          requests: requests,
          sharedSettings: widget.groupModel.sharedSettings,
          groupId: widget.groupModel.groupId,
          groupMembers: widget.groupModel.members,
          ref: ref,
        ),
      ),
    ).then((_) {
      // Reset the dialog shown flag when dialog is dismissed
      _sharedSettingsDialogShown = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Capture multi-select notifier synchronously for use in dispose
    // This must be done during build, not in async callbacks, to avoid lifecycle issues
    _multiSelectNotifier = ref.read(multiSelectProvider.notifier);

    final groupId = widget.groupModel.groupId;
    final groupChatRoomAsync =
        ref.watch(localGroupChatRoomStreamProvider(groupId));
    final myUserDetail = ref.watch(userProvider);
    final colorScheme = Theme.of(context).colorScheme;

    // Watch custom settings provider for real-time updates
    final customSettingsProvider = groupCustomSettingsProvider((
      groupId: groupId,
      initialSettings: widget.groupModel.customSettings,
    ));
    final customSettingsState = ref.watch(customSettingsProvider);

    // Get current custom settings with real-time updates
    final currentCustomSettings = customSettingsState.customSettings;

    // Get immediate font size from provider for instant UI feedback
    final immediateFontSize =
        ref.watch(groupChatFontSizePerGroupProvider(groupId)) ??
            currentCustomSettings.fontSize;

    // Get immediate wallpaper from provider for instant UI feedback
    final immediateWallpaper =
        ref.watch(groupChatWallpaperPerGroupProvider(groupId)) ??
            currentCustomSettings.wallpaper;

    // Detect keyboard visibility and scroll to bottom when keyboard opens
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (keyboardHeight > 50 && _displayMessages.isNotEmpty) {
        _scrollToBottom(animated: true);
      }
    });

    return groupChatRoomAsync.when(
      loading: () => Scaffold(
        appBar: GroupChatAppBar(groupModel: widget.groupModel),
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
      error: (error, stack) {
        logger.e('Error loading group chat room: $error', error, stack);
        return Scaffold(
          appBar: GroupChatAppBar(groupModel: widget.groupModel),
          body: Center(
            child: Text(AppLocalizations.of(context)!.error),
          ),
        );
      },
      data: (groupChatRoom) {
        final messages = groupChatRoom?.messages ?? [];

        // Update all messages for scroll service
        if (messages.isNotEmpty) {
          // Initialize display window on first data
          if (_displayMessages.isEmpty) {
            _displayMessages
              ..clear()
              ..addAll(messages);
            _oldestLoaded = messages.first.timestamp;
          } else {
            // Merge tail updates by messageId
            final existingIds = {for (final m in _displayMessages) m.messageId};
            for (final m in messages) {
              if (!existingIds.contains(m.messageId)) {
                _displayMessages.add(m);
              } else {
                final idx = _displayMessages
                    .indexWhere((e) => e.messageId == m.messageId);
                if (idx != -1) {
                  // CRITICAL FIX: Always update when stream emits, especially for isStarred changes
                  // Check if isStarred, isPinned, status, or reaction changed (fields that affect UI)
                  final existing = _displayMessages[idx];
                  final isStarredChanged = existing.isStarred != m.isStarred;
                  final isPinnedChanged = existing.isPinned != m.isPinned;
                  final statusChanged = existing.status != m.status;

                  // Always update if UI-affecting fields changed, or if objects are different
                  if (isStarredChanged ||
                      isPinnedChanged ||
                      statusChanged ||
                      existing != m) {
                    _displayMessages[idx] = m;
                  }
                }
              }
            }

            // Remove messages that are no longer in the data source (deleted messages)
            final messageIds = {for (final m in messages) m.messageId};
            final toRemove = <BaseMessage>[];
            for (final m in _displayMessages) {
              if (!messageIds.contains(m.messageId)) {
                toRemove.add(m);
              }
            }
            if (toRemove.isNotEmpty) {
              _displayMessages.removeWhere((m) => toRemove.contains(m));
            }

            _displayMessages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
          }
          _allMessages = [..._displayMessages];

          // Handle new message indicator
          if (_scrollController.hasClients) {
            final isNearBottom = _scrollController.position.pixels >=
                _scrollController.position.maxScrollExtent - 300;

            if (isNearBottom) {
              // User is at bottom, hide indicator if shown
              if (_showNewMessageIndicator) {
                setState(() {
                  _showNewMessageIndicator = false;
                  _unreadMessageCount = 0;
                });
              }
            } else {
              // User is scrolled up, show indicator for new messages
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
          _lastSeenMessageCount = _displayMessages.length;
        } else {
          // If messages is empty but we have display messages, all were deleted
          if (_displayMessages.isNotEmpty) {
            _displayMessages.clear();
            _allMessages = [];
          }
        }

        // Check for group invitations and other notifications
        if (groupChatRoom != null && myUserDetail != null) {
          final notification = groupChatRoom.groupChatModel.notification;
          final currentUserPhone = myUserDetail.phone.completePhoneNo;
          final isAdmin =
              widget.groupModel.groupAdmins.contains(currentUserPhone);

          print(
              'DEBUG: Current notification status: $notification'); // Debug log
          print('DEBUG: Is current user admin: $isAdmin'); // Debug log

          if (notification == "invited") {
            if (isAdmin && !_notificationShown) {
              // CRITICAL FIX: Check if admin has already joined before sending notification
              // Look through existing messages to see if this user already sent a "joined" notification
              bool hasAlreadyJoined = false;
              for (final message in messages) {
                if (message.type == MessageType.chatNotification &&
                    message.message == "joined the group" &&
                    message.senderId == currentUserPhone) {
                  hasAlreadyJoined = true;
                  print(
                      'DEBUG: Admin already sent join notification, skipping');
                  break;
                }
              }

              if (!hasAlreadyJoined) {
                // If user is admin and hasn't joined yet, automatically set to joined
                print('DEBUG: Auto-joining admin user to group');
                _notificationShown = true;
                _updateGroupNotificationStatus("joined");
              } else {
                // Mark as shown to prevent dialog from appearing
                _notificationShown = true;
              }
            } else if (!isAdmin && !_notificationShown) {
              // Show invitation dialog for non-admin users
              _notificationShown = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _showGroupNotification(context, notification, groupChatRoom);
              });
            }
          } else if (notification == "joined" || notification == "declined") {
            // pop the dialog if it was shown
            if (_notificationShown && !isAdmin) {
              _notificationShown = false;
              Navigator.of(context).pop();
            }

            if (notification == "declined") {
              // user should be removed from the group
              _groupChatService.leaveGroup(
                groupId: widget.groupModel.groupId,
                onSuccess: () {
                  Navigator.of(context).pop();
                  CustomSnackBar(context).show(
                      message: AppLocalizations.of(context)!
                          .youHaveDeclinedTheGroupInvitation,
                      isError: false);
                },
                onFailed: (error) {
                  print("Failed to leave group: $error");
                  CustomSnackBar(context).show(
                      message: AppLocalizations.of(context)!.failedToLeaveGroup,
                      isError: true);
                },
              );
            }
          }
        }

        // Auto-scroll on first load or new messages
        if (!_initialScrollDone && messages.isNotEmpty) {
          _initialScrollDone = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollToBottom(animated: false);
          });
        }

        // Group messages by date (render from display window)
        final groupedMessages =
            ChatDateHelper.groupMessagesByDateWithList(_displayMessages);

        return Scaffold(
          resizeToAvoidBottomInset: true,
          appBar: GroupChatAppBar(
            groupModel: widget.groupModel,
            onExportChat: _handleExportAllMessages,
          ),
          body: Stack(
            children: [
              // Dynamic background wallpaper
              SizedBox(
                width: double.infinity,
                height: double.infinity,
                child: immediateWallpaper.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: immediateWallpaper,
                        cacheManager: CustomCacheManager.instance,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        color: colorScheme.surface,
                      ),
              ),

              // Semi-transparent overlay
              Container(
                color: colorScheme.surface.withAlpha(180),
              ),

              // Chat messages list
              Padding(
                padding: EdgeInsets.only(
                  left: 20.w,
                  right: 20.w,
                  top: 10.h,
                  bottom: 80.h,
                ),
                child: ListView.builder(
                  key: const PageStorageKey('groupChatList'),
                  controller: _scrollController,
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                  itemCount: groupedMessages.length,
                  itemBuilder: (context, index) {
                    final item = groupedMessages[index];
                    if (item is String) {
                      return ChatDateLabel(label: item);
                    } else if (item is BaseMessage) {
                      final message = item;
                      final bool isNotification =
                          message.type == MessageType.chatNotification;
                      final bool isFromMe = message.senderId ==
                              myUserDetail!.phone.completePhoneNo &&
                          !isNotification;

                      // Find sender info for group messages - with proper fallback
                      final senderUser = widget.groupModel.members.isNotEmpty
                          ? widget.groupModel.members.firstWhere(
                              (member) =>
                                  member.phone.completePhoneNo ==
                                  message.senderId,
                              orElse: () => widget.groupModel.members.first,
                            )
                          : null;

                      // Create fallback contact if sender not found in members
                      final displaySender = senderUser ??
                          ContactUserModel(
                            username: message.senderId,
                            email: EmailModel(
                              email: '',
                              privacy: PrivacyLevel.private,
                              isVerified: false,
                              canFind: false,
                            ),
                            phone: PhoneNoModel(
                              number: message.senderId,
                              dialCode: '',
                              canFind: false,
                            ),
                            name: NameModel(
                              name: message
                                  .senderId, // Use phone number as fallback name
                              privacy: PrivacyLevel.public,
                            ),
                            address: null,
                            bio: null,
                            dob: null,
                            profileImage: null,
                            gender: null,
                            points: 0,
                          );

                      final displaySenderName =
                          displaySender.name.privacy != PrivacyLevel.private
                              ? displaySender.name.name
                              : '@${displaySender.username}';

                      Widget messageWidget = isNotification
                          ? ChatNotificationBubble(
                              contactId: message.senderId,
                              nickname: displaySenderName,
                              contactDetail: displaySender,
                              message:
                                  message, // GroupMessageModel already implements BaseMessage
                            )
                          : isFromMe
                              ? SendMessageBubble(
                                  isGroup: true,
                                  showDeliveryStatus: widget.groupModel
                                      .sharedSettings.messageDeliveryStatus,
                                  chatRoomId: widget.groupModel.groupId,
                                  message:
                                      message, // GroupMessageModel already implements BaseMessage
                                  profileImage:
                                      myUserDetail.profileImage?.image,
                                  fontSize: immediateFontSize
                                      .toDouble(), // Use dynamic font size
                                  memberNames: widget.groupModel.members
                                      .asMap()
                                      .map((index, member) => MapEntry(
                                            member.phone.completePhoneNo,
                                            member.name.privacy !=
                                                    PrivacyLevel.private
                                                ? member.name.name
                                                : '@${member.username}',
                                          )),
                                  groupMembers: widget.groupModel.members,
                                  allMessages: const [], // Pass all messages for reply handling
                                  onScrollToMessage:
                                      scrollToMessage, // Add scroll callback
                                  sharedSettings: widget.groupModel
                                      .sharedSettings, // Add shared settings
                                )
                              : ReceivedMessageBubble(
                                  isGroup: true,
                                  name: displaySenderName,
                                  contactId: message.senderId,
                                  chatRoomId: widget.groupModel.groupId,
                                  message:
                                      message, // GroupMessageModel already implements BaseMessage
                                  profileImage:
                                      displaySender.profileImage?.image,
                                  profilePrivacy:
                                      displaySender.profileImage?.privacy,
                                  fontSize: immediateFontSize
                                      .toDouble(), // Use dynamic font size
                                  // map of all members memeberId->member name
                                  memberNames: widget.groupModel.members
                                      .asMap()
                                      .map((index, member) => MapEntry(
                                            member.phone.completePhoneNo,
                                            member.name.privacy !=
                                                    PrivacyLevel.private
                                                ? member.name.name
                                                : '@${member.username}',
                                          )),
                                  onScrollToMessage:
                                      scrollToMessage, // Add scroll callback
                                  allMessages: const [], // Pass all messages for reply handling
                                  sharedSettings: widget.groupModel
                                      .sharedSettings, // Add shared settings
                                );

                      // Wrap with highlight overlay if this message is highlighted
                      if (isMessageHighlighted(message.messageId)) {
                        messageWidget = Stack(
                          children: [
                            messageWidget,
                            Positioned.fill(
                              child:
                                  MessageScrollService.createHighlightOverlay(
                                context: context,
                                onAnimationComplete: () {
                                  setState(() {
                                    _highlightedMessageId = null;
                                  });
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
                ),
              ),

              // Selection toolbar - shown when in multi-select mode
              Consumer(
                builder: (context, ref, _) {
                  final multiSelectState = ref.watch(multiSelectProvider);
                  if (multiSelectState.mode == SelectionMode.none) {
                    return SizedBox.shrink();
                  }

                  return SelectionToolbar(
                    state: multiSelectState,
                    onCopy: () => _handleCopySelection(ref, multiSelectState),
                    onForward: () =>
                        _handleForwardSelection(ref, multiSelectState),
                    onDelete: () =>
                        _handleDeleteSelection(ref, multiSelectState),
                    onSaveAttachments: () {
                      // Not supported for group chat
                      CustomSnackBar(context).show(
                        message:
                            'Save attachments not available in group chats',
                        isError: false,
                      );
                    },
                    onCancel: () {
                      ref.read(multiSelectProvider.notifier).clearSelection();
                    },
                    onExport: () =>
                        _handleExportSelectedMessages(multiSelectState),
                  );
                },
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

              // Chat input with typing bubble
              Positioned(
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
                        final typingUsersAsync = ref.watch(
                          groupTypingUsersProvider(widget.groupModel.groupId),
                        );
                        final isTyping =
                            typingUsersAsync.valueOrNull?.isNotEmpty ?? false;
                        return TypingBubble(isTyping: isTyping);
                      },
                    ),
                    GroupChatInputBuilder(
                      groupModel: widget.groupModel,
                      onSend: () {
                        Future.delayed(const Duration(milliseconds: 100), () {
                          _scrollToBottom(animated: false);
                        });
                      },
                    ),
                  ],
                ),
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
      // Check if copy is allowed by group shared settings
      if (!widget.groupModel.sharedSettings.messageCopy) {
        CustomSnackBar(context).show(
          message: 'Copy is not allowed in this group',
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

      // Build copy payload (only text content from group messages)
      final textContent = selectedMessages
          .map((msg) => msg.message)
          .where((msg) => msg.isNotEmpty)
          .join('\n');

      if (textContent.isEmpty) {
        CustomSnackBar(context).show(
          message: 'No text content to copy',
          isError: false,
        );
        return;
      }

      // Copy to clipboard
      Clipboard.setData(ClipboardData(text: textContent));
      CustomSnackBar(context).show(
        message: 'Copied ${selectedMessages.length} message(s)',
        isError: false,
      );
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
      // Check if forwarding is allowed by group shared settings
      if (!widget.groupModel.sharedSettings.messageForwarding) {
        CustomSnackBar(context).show(
          message: 'Forwarding is not allowed in this group',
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

      if (selectedMessages.isEmpty) return;

      // For single message, use existing dialog
      if (selectedMessages.length == 1) {
        showDialog(
          context: context,
          builder: (ctx) => ForwardMessageDialog(
            message: selectedMessages.first,
            onConfirm: (selectedIds) {
              // Success feedback is already handled in the dialog
              ref.read(multiSelectProvider.notifier).clearSelection();
            },
          ),
        );
      } else {
        // For multiple messages, use batch forward dialog
        showDialog(
          context: context,
          builder: (ctx) => BatchForwardDialog(
            messages: selectedMessages,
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

      // Show delete options dialog for group chat
      showDialog(
        context: context,
        builder: (ctx) {
          // Check if any selected message has allowDeleteForEveryone enabled
          final user = ref.read(userProvider);
          final myPhone = user?.phone.completePhoneNo;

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
                  _performGroupDeleteForMe(ref, selectedMessages);
                },
                child: const Text('Delete for Me'),
              ),
              // Delete for everyone option - shown if at least one message has the setting enabled
              if (showDeleteForEveryone)
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _performGroupDeleteForEveryone(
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

  /// Delete group messages for current user only
  Future<void> _performGroupDeleteForMe(
    WidgetRef ref,
    List<BaseMessage> messages,
  ) async {
    try {
      int deletedCount = 0;
      int failedCount = 0;

      for (final message in messages) {
        try {
          // Delete message from Drift local DB for current user only
          final db = LocalDatabaseHelper.database;
          final rowsAffected =
              await db.localGroupMessagesDao.deleteMessage(message.messageId);
          if (rowsAffected > 0) deletedCount++;
        } catch (e) {
          AppLogger.instance.w('Failed to delete message: $e');
          failedCount++;
        }
      }

      if (mounted) {
        String feedback = 'Deleted $deletedCount message(s) for you';
        if (failedCount > 0) {
          feedback += ' ($failedCount failed)';
        }
        CustomSnackBar(context).show(
          message: feedback,
          isError: failedCount > 0,
        );
      }

      ref.read(multiSelectProvider.notifier).clearSelection();
    } catch (e) {
      AppLogger.instance.e('Group delete for me error: $e');
      CustomSnackBar(context).show(
        message: 'Error deleting messages',
        isError: true,
      );
      ref.read(multiSelectProvider.notifier).clearSelection();
    }
  }

  /// Delete group messages for everyone (only own messages with allowDeleteForEveryone enabled)
  Future<void> _performGroupDeleteForEveryone(
    WidgetRef ref,
    List<BaseMessage> messages,
    int totalSelected,
  ) async {
    try {
      final groupChatService = GroupChatService();
      int deletedCount = 0;
      int failedCount = 0;
      final skippedCount = totalSelected - messages.length;

      for (final message in messages) {
        try {
          // Delete message from Firebase for everyone
          // Note: This removes from the server, local deletion happens automatically via sync
          await groupChatService.deleteGroupMessageForEveryone(
            groupId: widget.groupModel.groupId,
            messageId: message.messageId,
            ref: ref,
          );
          deletedCount++;
        } catch (e) {
          AppLogger.instance.w('Failed to delete message for everyone: $e');
          failedCount++;
        }
      }

      if (mounted) {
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
      }

      ref.read(multiSelectProvider.notifier).clearSelection();
    } catch (e) {
      AppLogger.instance.e('Group delete for everyone error: $e');
      CustomSnackBar(context).show(
        message: 'Error deleting messages',
        isError: true,
      );
      ref.read(multiSelectProvider.notifier).clearSelection();
    }
  }

  /// Handle export all group messages
  void _handleExportAllMessages() {
    try {
      // Show privacy dialog first
      showExportPrivacyDialog(
        context,
        onConfirm: () async {
          // User confirmed export - proceed
          await _performGroupExportAll();
        },
        onCancel: () {
          // User cancelled export
          if (mounted) {
            CustomSnackBar(context).show(
              message: 'Export cancelled',
              isError: false,
            );
          }
        },
      );
    } catch (e) {
      AppLogger.instance.e('Error in export all handler: $e');
      CustomSnackBar(context).show(
        message: 'Error preparing export',
        isError: true,
      );
    }
  }

  /// Perform the actual export of all group messages
  Future<void> _performGroupExportAll() async {
    try {
      if (!mounted) return;

      // Show progress dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Exporting messages...'),
            ],
          ),
        ),
      );

      // Get current user for context
      final myUserDetail = ref.read(userProvider);
      if (myUserDetail == null) {
        if (mounted) Navigator.pop(context);
        CustomSnackBar(context).show(
          message: 'User not found',
          isError: true,
        );
        return;
      }

      // Build sender username map for all group members
      Map<String, String> senderIdToUsernameMap = {};
      for (final member in widget.groupModel.members) {
        senderIdToUsernameMap[member.phone.completePhoneNo] = member.username;
      }

      // Convert GroupMessageModel to MessageModel for export service
      final messagesToExport = _displayMessages
          .whereType<GroupMessageModel>()
          .map((msg) => MessageModel(
                messageId: msg.messageId,
                senderId: msg.senderId,
                message: msg.message,
                timestamp: msg.timestamp,
                type: msg.type,
                media: msg.media,
                isReply: msg.isReply,
                repliedMessageText: msg.repliedMessageText,
                giftPoints: null,
                reaction: null,
                status: 'sent',
                deletedBy: [],
              ))
          .toList();

      if (messagesToExport.isEmpty) {
        if (mounted) Navigator.pop(context);
        CustomSnackBar(context).show(
          message: 'No messages to export',
          isError: true,
        );
        return;
      }

      // Call export service with group parameters
      final filePath = await ref
          .read(chatExportProvider.notifier)
          .exportMessages(
            messages: messagesToExport,
            sharedSettings: SharedChatSettingsModel(
              wipeMessagesAfter: 'never',
              screenshots: widget.groupModel.sharedSettings.screenShots,
              messageCopy: widget.groupModel.sharedSettings.messageCopy,
              messageForward:
                  widget.groupModel.sharedSettings.messageForwarding,
              messageSharing: widget.groupModel.sharedSettings.messageSharing,
              messageExport: widget.groupModel.sharedSettings.messageExport,
              messageDeliveryStatus:
                  widget.groupModel.sharedSettings.messageDeliveryStatus,
              savedMediaToGallery:
                  widget.groupModel.sharedSettings.saveMediaToGallery,
              coverMessages: false,
              clearMessageOffscreen:
                  widget.groupModel.sharedSettings.clearMessageOffscreen,
            ),
            chatTitle: widget.groupModel.groupName,
            senderUsername: myUserDetail.username,
            receiverUsername: widget.groupModel.groupName,
            senderIdToUsernameMap: senderIdToUsernameMap,
            isGroupChat: true,
          );

      if (mounted) {
        Navigator.pop(context); // Close progress dialog

        if (filePath != null) {
          // Show success with option to share
          showExportSnackbar(
            context,
            message: 'Exported ${messagesToExport.length} messages',
            isSuccess: true,
            onShareTap: () async {
              await ref
                  .read(chatExportProvider.notifier)
                  .shareExportedFile(filePath);
            },
          );
        } else {
          CustomSnackBar(context).show(
            message: 'No exportable messages found',
            isError: true,
          );
        }
      }
    } catch (e) {
      AppLogger.instance.e('Error exporting all group messages: $e');
      if (mounted) {
        Navigator.pop(context);
        CustomSnackBar(context).show(
          message: 'Error exporting messages: $e',
          isError: true,
        );
      }
    }
  }

  /// Handle export selected group messages
  void _handleExportSelectedMessages(MultiSelectState state) {
    try {
      // Show privacy dialog first
      showExportPrivacyDialog(
        context,
        onConfirm: () async {
          // User confirmed export - proceed
          await _performGroupExportSelected(state);
        },
        onCancel: () {
          // User cancelled export
          if (mounted) {
            CustomSnackBar(context).show(
              message: 'Export cancelled',
              isError: false,
            );
          }
        },
      );
    } catch (e) {
      AppLogger.instance.e('Error in export selected handler: $e');
      CustomSnackBar(context).show(
        message: 'Error preparing export',
        isError: true,
      );
    }
  }

  /// Perform the actual export of selected group messages
  Future<void> _performGroupExportSelected(MultiSelectState state) async {
    try {
      if (!mounted) return;

      // Get selected message IDs
      final selectedIds = state.selectedMessageIds;
      if (selectedIds.isEmpty) {
        CustomSnackBar(context).show(
          message: 'No messages selected',
          isError: false,
        );
        return;
      }

      // Show progress dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Exporting selected messages...'),
            ],
          ),
        ),
      );

      // Get current user for context
      final myUserDetail = ref.read(userProvider);
      if (myUserDetail == null) {
        if (mounted) Navigator.pop(context);
        CustomSnackBar(context).show(
          message: 'User not found',
          isError: true,
        );
        return;
      }

      // Build sender username map for all group members
      Map<String, String> senderIdToUsernameMap = {};
      for (final member in widget.groupModel.members) {
        senderIdToUsernameMap[member.phone.completePhoneNo] = member.username;
      }

      // Get selected messages and convert to MessageModel
      final selectedMessages = _displayMessages
          .where((msg) => selectedIds.contains(msg.messageId))
          .whereType<GroupMessageModel>()
          .map((msg) => MessageModel(
                messageId: msg.messageId,
                senderId: msg.senderId,
                message: msg.message,
                timestamp: msg.timestamp,
                type: msg.type,
                media: msg.media,
                isReply: msg.isReply,
                repliedMessageText: msg.repliedMessageText,
                giftPoints: null,
                reaction: null,
                status: 'sent',
                deletedBy: [],
              ))
          .toList();

      if (selectedMessages.isEmpty) {
        if (mounted) Navigator.pop(context);
        CustomSnackBar(context).show(
          message: 'No valid messages selected',
          isError: true,
        );
        return;
      }

      // Call export service with group parameters
      final filePath = await ref
          .read(chatExportProvider.notifier)
          .exportMessages(
            messages: selectedMessages,
            sharedSettings: SharedChatSettingsModel(
              wipeMessagesAfter: 'never',
              screenshots: widget.groupModel.sharedSettings.screenShots,
              messageCopy: widget.groupModel.sharedSettings.messageCopy,
              messageForward:
                  widget.groupModel.sharedSettings.messageForwarding,
              messageSharing: widget.groupModel.sharedSettings.messageSharing,
              messageExport: widget.groupModel.sharedSettings.messageExport,
              messageDeliveryStatus:
                  widget.groupModel.sharedSettings.messageDeliveryStatus,
              savedMediaToGallery:
                  widget.groupModel.sharedSettings.saveMediaToGallery,
              coverMessages: false,
              clearMessageOffscreen:
                  widget.groupModel.sharedSettings.clearMessageOffscreen,
            ),
            chatTitle: widget.groupModel.groupName,
            senderUsername: myUserDetail.username,
            receiverUsername: widget.groupModel.groupName,
            senderIdToUsernameMap: senderIdToUsernameMap,
            isGroupChat: true,
          );

      if (mounted) {
        Navigator.pop(context); // Close progress dialog

        if (filePath != null) {
          // Show success with option to share
          showExportSnackbar(
            context,
            message: 'Exported ${selectedMessages.length} selected messages',
            isSuccess: true,
            onShareTap: () async {
              await ref
                  .read(chatExportProvider.notifier)
                  .shareExportedFile(filePath);
            },
          );

          // Clear selection on success
          ref.read(multiSelectProvider.notifier).clearSelection();
        } else {
          CustomSnackBar(context).show(
            message: 'No exportable messages found',
            isError: true,
          );
        }
      }
    } catch (e) {
      AppLogger.instance.e('Error exporting selected group messages: $e');
      if (mounted) {
        Navigator.pop(context);
        CustomSnackBar(context).show(
          message: 'Error exporting messages: $e',
          isError: true,
        );
      }
    }
  }
}

// class GroupChatScreen extends ConsumerStatefulWidget {
//   final GroupChatModel groupModel;

//   const GroupChatScreen({super.key, required this.groupModel});

//   @override
//   ConsumerState<GroupChatScreen> createState() => _GroupChatScreenState();
// }

// class _GroupChatScreenState extends ConsumerState<GroupChatScreen>
//     with MessageScrollMixin, ShareSettingsValidationMixin {
//   final ScrollController _scrollController = ScrollController();
//   final GroupChatService _groupChatService = GroupChatService();
//   final GroupSharedSettingsService _groupSharedSettingsService =
//       GroupSharedSettingsService();
//   StreamSubscription? _firebaseListener;
//   StreamSubscription? _sharedSettingsListener;
//   bool _initialScrollDone = false;
//   bool _notificationShown = false;
//   bool _sharedSettingsDialogShown = false;
//   String? _highlightedMessageId;
//   List<BaseMessage> _allMessages = [];

//   // Implement MessageScrollMixin requirements
//   @override
//   ScrollController get messageScrollController => _scrollController;

//   @override
//   List<BaseMessage> get allMessages => _allMessages;

//   @override
//   void triggerRebuild() => setState(() {});

//   @override
//   void showMessageNotFoundFeedback() {
//     CustomSnackBar(context).show(
//       message: "Message not found or may have been deleted",
//       isError: true,
//     );
//   }

//   // Add method to check if message is highlighted
//   @override
//   bool isMessageHighlighted(String messageId) {
//     return _highlightedMessageId == messageId;
//   }

//   void _scrollToBottom({bool animated = true}) {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (_scrollController.hasClients) {
//         final scrollPosition = _scrollController.position.maxScrollExtent;
//         if (animated) {
//           _scrollController.animateTo(
//             scrollPosition,
//             duration: const Duration(milliseconds: 300),
//             curve: Curves.easeOut,
//           );
//         } else {
//           _scrollController.jumpTo(scrollPosition);
//         }
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _firebaseListener?.cancel();
//     _sharedSettingsListener?.cancel();
//     _scrollController.dispose();

//     // Clear messages on screen off if enabled
//     if (widget.groupModel.permissions.clearMessageOnScreenOff) {
//       _groupChatService.clearGroupChatForMe(
//         groupId: widget.groupModel.groupId,
//         onSuccess: () {
//           print("Group chat cleared on screen off");
//         },
//       );
//     }
//     if (widget.groupModel.sharedSettings.screenShots) {
//       // Enable screenshots when leaving
//       // You can implement screenshot settings here
//     }

//     super.dispose();
//   }

//   @override
//   void initState() {
//     super.initState();

//     // Start screenshot detection
//     ScreenshotDetector.startListening(() {
//       _groupChatService.sendGroupMessage(
//         groupId: widget.groupModel.groupId,
//         message: "took screenshot",
//         type: MessageType.chatNotification.toShortString(),
//         ref: ref,
//         onFailed: (error) {
//           print("Failed to send screenshot notification: $error");
//         },
//       );
//     });

//     // Start syncing group chat from Firebase to local database
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final groupId = widget.groupModel.groupId;
//       _firebaseListener = LocalGroupChatService.syncGroupChatFromFirebase(
//         markAsSeen: true,
//         groupId: groupId,
//         ref: ref,
//       );

//       // Listen for shared settings requests (admins only)
//       final myUserDetail = ref.read(userProvider);
//       if (myUserDetail != null) {
//         final currentUserPhone = myUserDetail.phone.completePhoneNo;
//         final isAdmin =
//             widget.groupModel.groupAdmins.contains(currentUserPhone);

//         if (isAdmin) {
//           _sharedSettingsListener = _groupSharedSettingsService
//               .getPendingSharedSettingsRequests(groupId)
//               .listen((requests) {
//             if (requests.isNotEmpty && !_sharedSettingsDialogShown) {
//               _sharedSettingsDialogShown = true;
//               WidgetsBinding.instance.addPostFrameCallback((_) {
//                 _showSharedSettingsApprovalDialog(requests);
//               });
//             } else if (requests.isEmpty) {
//               _sharedSettingsDialogShown = false;
//             }
//           });
//         }
//       }
//     });
//   }

//   void _showGroupNotification(
//       BuildContext context, String notification, groupChatRoom) {
//     // Use the same dialog as the regular chat screen
//     ChatCustomDialog(context: context).showGroupNotification(
//       groupName: widget.groupModel.groupName,
//       notification: notification,
//       ref: ref,
//       groupId: widget.groupModel.groupId,
//       onStatusUpdate: _updateGroupNotificationStatus,
//     );
//   }

//   void _updateGroupNotificationStatus(String status) {
//     // Update the notification status in the database
//     final user = ref.read(userProvider);
//     if (user?.phone.completePhoneNo != null) {
//       GroupChatService().updateMemberNotificationStatus(
//         groupId: widget.groupModel.groupId,
//         memberPhone: user!.phone.completePhoneNo,
//         status: status,
//       );

//       // Send chat notification based on status
//       if (status == "joined") {
//         // Send notification that user joined the group
//         GroupChatService().sendGroupMessage(
//           groupId: widget.groupModel.groupId,
//           message: "joined the group",
//           type: MessageType.chatNotification.toShortString(),
//           ref: ref,
//           onFailed: (error) {
//             print("Failed to send join notification: $error");
//           },
//         );
//       } else if (status == "declined") {
//         // Send notification that user declined the group invitation
//         GroupChatService().sendGroupMessage(
//           groupId: widget.groupModel.groupId,
//           message: "declined the group invitation",
//           type: MessageType.chatNotification.toShortString(),
//           ref: ref,
//           onFailed: (error) {
//             print("Failed to send decline notification: $error");
//           },
//         );
//       }
//     }
//   }

//   void _showSharedSettingsApprovalDialog(List<Map<String, dynamic>> requests) {
//     // Check if there are any requests
//     if (requests.isEmpty) return;

//     showDialog(
//       context: context,
//       barrierDismissible: true,
//       builder: (context) => Dialog(
//         backgroundColor: Colors.transparent,
//         child: GetGroupShareSettingsDialog(
//           requests: requests,
//           sharedSettings: widget.groupModel.sharedSettings,
//           groupId: widget.groupModel.groupId,
//           groupMembers: widget.groupModel.members,
//           ref: ref,
//         ),
//       ),
//     ).then((_) {
//       // Reset the dialog shown flag when dialog is dismissed
//       _sharedSettingsDialogShown = false;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final groupId = widget.groupModel.groupId;
//     final groupChatRoomAsync =
//         ref.watch(localGroupChatRoomStreamProvider(groupId));
//     final myUserDetail = ref.watch(userProvider);
//     final textTheme = Theme.of(context).textTheme;
//     final colorScheme = Theme.of(context).colorScheme;

//     // Watch custom settings provider for real-time updates
//     final customSettingsProvider = groupCustomSettingsProvider((
//       groupId: groupId,
//       initialSettings: widget.groupModel.customSettings,
//     ));
//     final customSettingsState = ref.watch(customSettingsProvider);

//     // Get current custom settings with real-time updates
//     final currentCustomSettings = customSettingsState.customSettings;

//     // Get immediate font size from provider for instant UI feedback
//     final immediateFontSize =
//         ref.watch(groupChatFontSizePerGroupProvider(groupId)) ??
//             currentCustomSettings.fontSize;

//     // Get immediate wallpaper from provider for instant UI feedback
//     final immediateWallpaper =
//         ref.watch(groupChatWallpaperPerGroupProvider(groupId)) ??
//             currentCustomSettings.wallpaper;

//     return groupChatRoomAsync.when(
//       loading: () => Scaffold(
//         appBar: GroupChatAppBar(groupModel: widget.groupModel),
//         body: Center(
//           child: CircularProgressIndicator(),
//         ),
//       ),
//       error: (error, stack) => Scaffold(
//         appBar: GroupChatAppBar(groupModel: widget.groupModel),
//         body: Center(
//           child: Text('Error: $error'),
//         ),
//       ),
//       data: (groupChatRoom) {
//         final messages = groupChatRoom?.messages ?? [];

//         // Update all messages for scroll service
//         if (messages.isNotEmpty) {
//           _allMessages = [...messages].cast<BaseMessage>();
//         }

//         // Check for group invitations and other notifications
//         if (groupChatRoom != null && myUserDetail != null) {
//           final notification = groupChatRoom.groupChatModel.notification;
//           final currentUserPhone = myUserDetail.phone.completePhoneNo;
//           final isAdmin =
//               widget.groupModel.groupAdmins.contains(currentUserPhone);

//           print(
//               'DEBUG: Current notification status: $notification'); // Debug log
//           print('DEBUG: Is current user admin: $isAdmin'); // Debug log

//           if (notification == "invited") {
//             if (isAdmin && !_notificationShown) {
//               // If user is admin, automatically set to joined without showing dialog
//               print('DEBUG: Auto-joining admin user to group');
//               _notificationShown = true;
//               _updateGroupNotificationStatus("joined");
//             } else if (!isAdmin && !_notificationShown) {
//               // Show invitation dialog for non-admin users
//               _notificationShown = true;
//               WidgetsBinding.instance.addPostFrameCallback((_) {
//                 _showGroupNotification(context, notification, groupChatRoom);
//               });
//             }
//           } else if (notification == "joined" || notification == "declined") {
//             // pop the dialog if it was shown
//             if (_notificationShown && !isAdmin) {
//               _notificationShown = false;
//               Navigator.of(context).pop();
//             }

//             if (notification == "declined") {
//               // user should be removed from the group
//               _groupChatService.leaveGroup(
//                 groupId: widget.groupModel.groupId,
//                 onSuccess: () {
//                   Navigator.of(context).pop();
//                   CustomSnackBar(context).show(
//                       message: "You have declined the group invitation",
//                       isError: false);
//                 },
//                 onFailed: (error) {
//                   print("Failed to leave group: $error");
//                   CustomSnackBar(context)
//                       .show(message: "Failed to leave group", isError: true);
//                 },
//               );
//             }
//           }
//         }

//         // Auto-scroll on first load or new messages
//         if (!_initialScrollDone && messages.isNotEmpty) {
//           _initialScrollDone = true;
//           WidgetsBinding.instance.addPostFrameCallback((_) {
//             _scrollToBottom(animated: false);
//           });
//         }

//         // Group messages by date
//         final groupedMessages = ChatDateHelper.groupMessagesByDate(
//           messages,
//           (msg) => msg.timestamp,
//         );

//         // Build chat items list with dynamic font size
//         final List<Widget> chatItems = [];
//         groupedMessages.forEach((dateLabel, dayMessages) {
//           chatItems.add(ChatDateLabel(label: dateLabel));
//           for (var message in dayMessages) {
//             final bool isNotification =
//                 message.type == MessageType.chatNotification;
//             final bool isFromMe =
//                 message.senderId == myUserDetail!.phone.completePhoneNo &&
//                     !isNotification;

//             // Find sender info for group messages - with proper fallback
//             final senderUser = widget.groupModel.members.isNotEmpty
//                 ? widget.groupModel.members.firstWhere(
//                     (member) =>
//                         member.phone.completePhoneNo == message.senderId,
//                     orElse: () => widget.groupModel.members.first,
//                   )
//                 : null;

//             // Create fallback contact if sender not found in members
//             final displaySender = senderUser ??
//                 ContactUserModel(
//                   username: message.senderId,
//                   email: EmailModel(
//                     email: '',
//                     privacy: PrivacyLevel.private,
//                     isVerified: false,
//                     canFind: false,
//                   ),
//                   phone: PhoneNoModel(
//                     number: message.senderId,
//                     dialCode: '',
//                     canFind: false,
//                   ),
//                   name: NameModel(
//                     name: message.senderId, // Use phone number as fallback name
//                     privacy: PrivacyLevel.public,
//                   ),
//                   address: null,
//                   bio: null,
//                   dob: null,
//                   profileImage: null,
//                   gender: null,
//                   points: 0,
//                 );

//             Widget messageWidget = isNotification
//                 ? ChatNotificationBubble(
//                     contactId: message.senderId,
//                     nickname: displaySender.name.name,
//                     contactDetail: displaySender,
//                     message:
//                         message, // GroupMessageModel already implements BaseMessage
//                   )
//                 : isFromMe
//                     ? SendMessageBubble(
//                         isGroup: true,
//                         showDeliveryStatus: widget
//                             .groupModel.sharedSettings.messageDeliveryStatus,
//                         chatRoomId: widget.groupModel.groupId,
//                         message:
//                             message, // GroupMessageModel already implements BaseMessage
//                         profileImage: myUserDetail.profileImage?.image,
//                         fontSize: immediateFontSize
//                             .toDouble(), // Use dynamic font size
//                         memberNames: widget.groupModel.members
//                             .asMap()
//                             .map((index, member) => MapEntry(
//                                   member.phone.completePhoneNo,
//                                   member.name.name,
//                                 )),
//                         groupMembers: widget.groupModel.members,
//                         allMessages: [
//                           ...messages
//                         ], // Pass all messages for reply handling
//                         onScrollToMessage:
//                             scrollToMessage, // Add scroll callback
//                         sharedSettings: widget
//                             .groupModel.sharedSettings, // Add shared settings
//                       )
//                     : ReceivedMessageBubble(
//                         isGroup: true,
//                         name: displaySender.name.name,
//                         contactId: message.senderId,
//                         chatRoomId: widget.groupModel.groupId,
//                         message:
//                             message, // GroupMessageModel already implements BaseMessage
//                         profileImage: displaySender.profileImage?.image,
//                         fontSize: immediateFontSize
//                             .toDouble(), // Use dynamic font size
//                         // map of all members memeberId->member name
//                         memberNames: widget.groupModel.members
//                             .asMap()
//                             .map((index, member) => MapEntry(
//                                   member.phone.completePhoneNo,
//                                   member.name.name,
//                                 )),
//                         onScrollToMessage:
//                             scrollToMessage, // Add scroll callback
//                         allMessages: [
//                           ...messages
//                         ], // Pass all messages for reply handling
//                         sharedSettings: widget
//                             .groupModel.sharedSettings, // Add shared settings
//                       );

//             // Wrap with highlight overlay if this message is highlighted
//             if (isMessageHighlighted(message.messageId)) {
//               messageWidget = Stack(
//                 children: [
//                   messageWidget,
//                   Positioned.fill(
//                     child: MessageScrollService.createHighlightOverlay(
//                       context: context,
//                       onAnimationComplete: () {
//                         setState(() {
//                           _highlightedMessageId = null;
//                         });
//                       },
//                     ),
//                   ),
//                 ],
//               );
//             }

//             chatItems.add(
//               Align(
//                 alignment: isNotification
//                     ? Alignment.center
//                     : isFromMe
//                         ? Alignment.centerRight
//                         : Alignment.centerLeft,
//                 child: messageWidget,
//               ),
//             );
//           }
//         });

//         return Scaffold(
//           resizeToAvoidBottomInset: true,
//           appBar: GroupChatAppBar(
//             groupModel: widget.groupModel,
//           ),
//           body: Stack(
//             children: [
//               // Dynamic background wallpaper
//               SizedBox(
//                 width: double.infinity,
//                 height: double.infinity,
//                 child: immediateWallpaper.isNotEmpty
//                     ? CachedNetworkImage(
//                         imageUrl: immediateWallpaper,
//                         cacheManager: CustomCacheManager.instance,
//                         fit: BoxFit.cover,
//                       )
//                     : Container(
//                         color: colorScheme.surface,
//                       ),
//               ),

//               // Semi-transparent overlay
//               Container(
//                 color: colorScheme.surface.withAlpha(180),
//               ),

//               // Chat messages list
//               Padding(
//                 padding: EdgeInsets.only(
//                   left: 20.w,
//                   right: 20.w,
//                   top: 10.h,
//                   bottom: 80.h,
//                 ),
//                 child: ListView(
//                   key: PageStorageKey('groupChatList'),
//                   controller: _scrollController,
//                   padding: EdgeInsets.symmetric(vertical: 10.h),
//                   children: chatItems.isEmpty
//                       ? [
//                           Center(
//                             child: Padding(
//                               padding: EdgeInsets.only(top: 100.h),
//                               child: Column(
//                                 children: [
//                                   Icon(
//                                     Icons.group_outlined,
//                                     size: 80.sp,
//                                     color: colorScheme.onSurface.withAlpha(100),
//                                   ),
//                                   SizedBox(height: 16.h),
//                                   Text(
//                                     "Start the conversation",
//                                     style: textTheme.bodyLarge?.copyWith(
//                                       color:
//                                           colorScheme.onSurface.withAlpha(150),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ]
//                       : chatItems,
//                 ),
//               ),

//               // Chat input
//               Positioned(
//                 bottom: 0,
//                 left: 0,
//                 right: 0,
//                 child: GroupChatInputBuilder(
//                   groupModel: widget.groupModel,
//                   onSend: () {
//                     Future.delayed(Duration(milliseconds: 100), () {
//                       _scrollToBottom(animated: false);
//                     });
//                   },
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
