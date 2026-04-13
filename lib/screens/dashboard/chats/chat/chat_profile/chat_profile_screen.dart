// ignore_for_file: unused_import, unused_element
import 'package:chattik/app_data/model/default_chat_room_settings_model.dart';
import 'package:chattik/app_data/provider/defualt_chat_room_settings_provider.dart';
import 'package:chattik/app_data/service/call/core/call_coordinator.dart';
import 'package:chattik/app_data/service/call/core/call_types.dart';
import 'package:chattik/app_data/validator/validator.dart';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/buttons/small_filled_button.dart';
import 'package:chattik/global_widgets/dialog_box/custom_dialog_box.dart';
import 'package:chattik/global_widgets/popup_menu/custom_popup_menu.dart';
import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/global_widgets/switch/custom_switch.dart';
import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/provider/user_provider.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/chat_profile/wallpaper/wallpaper_selection_screen.dart';
import 'package:chattik/screens/dashboard/chats/chat/gifts/send_gift_dialog.dart';
import 'package:chattik/screens/dashboard/chats/chat/chat_profile/shared_settings_screen.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/provider/loacl_chat_room_meta_data_stream_provider.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/provider/chat_font_size_provider.dart';
import 'package:chattik/screens/dashboard/chats/chat/pinned_messages/pinned_messages_screen.dart';
import 'package:chattik/screens/dashboard/chats/conversations/service/conversation_service.dart';
import 'package:chattik/app_data/service/report/report_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/helper/screenshot_detector.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/screenshot_notification_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/provider/screenshot_protection_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app_data/model/chat_room_custom_variable.dart';
import '../../../../../app_data/resources/resource.dart';
import '../../../../../global_widgets/dialog_box/confirmation_dialog.dart';
import '../../../../../global_widgets/form_field/custom_form_field.dart';
import '../../../../../global_widgets/loading_indicator/loading_indicator_dialog.dart';
import '../../../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../../../drawer/manage_contacts/model/contact_user_model.dart';
import '../../../../drawer/manage_contacts/service/contacts_service.dart';
import '../service/chat_settings_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/media_links_docs/media_links_docs_screen.dart';
import 'package:chattik/app_data/service/network/network_status_provider.dart';

class ChatProfileScreen extends ConsumerStatefulWidget {
  final ContactUserModel contactDetail;

  const ChatProfileScreen({super.key, required this.contactDetail});

  @override
  ConsumerState<ChatProfileScreen> createState() => _ChatProfileScreenState();
}

class _ChatProfileScreenState extends ConsumerState<ChatProfileScreen> {
  final _nicknameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // Store reference to screenshot protection notifier for cleanup in dispose
  late ScreenshotProtectionNotifier _screenshotProtectionNotifier;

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

    // Enable screenshot protection for this chat profile
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final chatRoomId = ConversationService().getChatRoomId(
          contactId: widget.contactDetail.phone.completePhoneNo,
        );
        ref.read(screenshotProtectionProvider.notifier).enterProtectedScreen(
              context: ScreenContext.chatProfile,
              chatRoomId: chatRoomId,
              contactId: widget.contactDetail.phone.completePhoneNo,
              isGroup: false,
            );

        // Start screenshot detection with proper context
        ScreenshotDetector.startListening(() {
          ScreenshotNotificationService()
              .sendIndividualChatScreenshotNotification(
            chatRoomId: chatRoomId,
            contactId: widget.contactDetail.phone.completePhoneNo,
            screenContext: ScreenContext.chatProfile,
            ref: ref,
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _formKey.currentState?.dispose();

    // Stop listening for screenshot events
    ScreenshotDetector.stopListening();

    // Disable screenshot protection when leaving chat profile
    // Note: This is a Future but we can't await in dispose, so we fire-and-forget
    try {
      _screenshotProtectionNotifier
          .exitProtectedScreen(
        ScreenContext.chatProfile,
      )
          .catchError((e) {
        print('Warning: Could not disable screenshot protection: $e');
      });
    } catch (e) {
      // Notifier may not be initialized if screen was disposed too quickly
      print('Warning: Could not disable screenshot protection: $e');
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final callCoordinator = CallCoordinator.instance;
    final defaultChatSettings = ref.watch(defaultChatRoomSettingsProvider);
    final chatRoomId = ConversationService()
        .getChatRoomId(contactId: widget.contactDetail.phone.completePhoneNo);
    final chatMetaData = ref.watch(chatRoomMetaDataStreamProvider(chatRoomId));
    final isMe = widget.contactDetail.phone.completePhoneNo ==
        AuthService().getCurrentUser()!.phoneNumber;
    final currentUserP = ref.read(userProvider);
    final callerPhotoUrl = currentUserP?.profileImage;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: CustomBackButton(),
        title: Text(
          widget.contactDetail.name.privacy != PrivacyLevel.private
              ? widget.contactDetail.name.name
              : "@${widget.contactDetail.username}",
          style: textTheme.bodyMedium?.copyWith(fontSize: 20.sp),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: chatMetaData.when(data: (data) {
            final nickName = data?['contactNickname'] as String?;
            final chatSettings = data?['chatSettings'] as ChatSettingsModel?;
            final sharedChatSetting =
                data?['sharedChatSettings'] as SharedChatSettingsModel?;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      CustomProfileAvatar(
                          size: 120,
                          image: widget.contactDetail.profileImage?.image,
                          privacy: widget.contactDetail.profileImage?.privacy,
                          forceShow: isMe,
                          name: widget.contactDetail.name.name,
                          username: widget.contactDetail.username,
                          namePrivacy: widget.contactDetail.name.privacy),
                      SizedBox(height: 10.h),
                      Text(
                        isMe
                            ? (widget.contactDetail.name.privacy !=
                                    PrivacyLevel.private
                                ? "${widget.contactDetail.name.name} (You)"
                                : "@${widget.contactDetail.username} (You)")
                            : (widget.contactDetail.name.privacy !=
                                    PrivacyLevel.private
                                ? widget.contactDetail.name.name
                                : "@${widget.contactDetail.username}"),
                        style: textTheme.bodyLarge?.copyWith(fontSize: 22.sp),
                      ),
                      InkWell(
                        onTap: () {
                          _nicknameController.text = nickName ?? "";
                          _showNicknameDialog(
                              chatRoomId: chatRoomId, nickname: nickName);
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              nickName ??
                                  AppLocalizations.of(context)!.setNickname,
                              style: textTheme.bodySmall?.copyWith(
                                  fontSize: 14.sp,
                                  color: colorScheme.tertiaryFixed),
                            ),
                            SizedBox(width: 5.w),
                            Container(
                              padding: EdgeInsets.all(6.h),
                              decoration: BoxDecoration(
                                color: colorScheme.surface,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: colorScheme.shadow
                                        .withValues(alpha: 0.1),
                                    blurRadius: 6,
                                    spreadRadius: -2,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ImageIcon(
                                AssetImage(R.images.editIcon),
                                color: colorScheme.tertiary,
                                size: 14.sp,
                              ),
                            )
                          ],
                        ),
                      ),
                      Text(
                        isMe
                            ? widget.contactDetail.phone.completePhoneNo
                            : (widget.contactDetail.phone.canFind
                                ? widget.contactDetail.phone.completePhoneNo
                                : "*******"),
                        style: textTheme.bodySmall?.copyWith(
                            fontSize: 14.sp, color: colorScheme.tertiaryFixed),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Expanded(
                        child: _squareIconTile(
                            context: context,
                            onTap: () {
                              Navigator.pop(context);
                            },
                            icon: R.images.quickChatIcon,
                            title: AppLocalizations.of(context)!.message)),
                    SizedBox(width: 10.w),
                    Expanded(
                        child: _squareIconTile(
                            context: context,
                            onTap: () async {
                              // CRITICAL FIX: Check if contact request is accepted before allowing call
                              final chatSettingsService = ChatSettingsService();
                              final isAccepted = await chatSettingsService
                                  .isContactRequestAccepted(
                                chatRoomId: chatRoomId,
                                contactId:
                                    widget.contactDetail.phone.completePhoneNo,
                              );

                              if (!isAccepted) {
                                CustomSnackBar(context).show(
                                  message:
                                      "Contact request must be accepted before calling",
                                  isError: true,
                                );
                                return;
                              }

                              // Check network status before initiating call
                              final networkStatus =
                                  ref.read(NetworkStatusProvider);
                              if (!networkStatus.hasInternet) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(AppLocalizations.of(context)!
                                        .cannotStartVoiceCallNoInternetConnection),
                                    backgroundColor:
                                        Theme.of(context).colorScheme.error,
                                  ),
                                );
                                return;
                              }

                              await callCoordinator.initiateCall(
                                callerPhotoUrl: callerPhotoUrl,
                                contactId:
                                    widget.contactDetail.phone.completePhoneNo,
                                contactName:
                                    (widget.contactDetail.name.privacy !=
                                            PrivacyLevel.private
                                        ? widget.contactDetail.name.name
                                        : widget.contactDetail.username),
                                callType: CallType.voice,
                                isGroupCall: false,
                              );
                            },
                            icon: R.images.voiceCallIcon,
                            title: AppLocalizations.of(context)!.audio)),
                    SizedBox(width: 10.w),
                    Expanded(
                        child: _squareIconTile(
                            context: context,
                            onTap: () async {
                              // CRITICAL FIX: Check if contact request is accepted before allowing call
                              final chatSettingsService = ChatSettingsService();
                              final isAccepted = await chatSettingsService
                                  .isContactRequestAccepted(
                                chatRoomId: chatRoomId,
                                contactId:
                                    widget.contactDetail.phone.completePhoneNo,
                              );

                              if (!isAccepted) {
                                CustomSnackBar(context).show(
                                  message:
                                      "Contact request must be accepted before calling",
                                  isError: true,
                                );
                                return;
                              }

                              // Check network status before initiating call
                              final networkStatus =
                                  ref.read(NetworkStatusProvider);
                              if (!networkStatus.hasInternet) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(AppLocalizations.of(context)!
                                        .cannotStartVideoCallNoInternetConnection),
                                    backgroundColor:
                                        Theme.of(context).colorScheme.error,
                                  ),
                                );
                                return;
                              }

                              await callCoordinator.initiateCall(
                                callerPhotoUrl: callerPhotoUrl,
                                contactId:
                                    widget.contactDetail.phone.completePhoneNo,
                                contactName:
                                    (widget.contactDetail.name.privacy !=
                                            PrivacyLevel.private
                                        ? widget.contactDetail.name.name
                                        : widget.contactDetail.username),
                                callType: CallType.video,
                                isGroupCall: false,
                              );
                            },
                            icon: R.images.videoCallIcon,
                            title: AppLocalizations.of(context)!.video)),
                  ],
                ),
                SizedBox(height: 15.h),
                _verticalTile(
                    context: context,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PinnedMessagesScreen(
                            chatId: chatRoomId,
                            isGroup: false,
                            chatTitle: (widget.contactDetail.name.privacy !=
                                    PrivacyLevel.private
                                ? widget.contactDetail.name.name
                                : '@${widget.contactDetail.username}'),
                          ),
                        ),
                      );
                    },
                    image: R.images.padlock,
                    title: AppLocalizations.of(context)!.pinnedMessages,
                    subtitle:
                        AppLocalizations.of(context)!.viewAllPinnedMessages),
                SizedBox(height: 15.h),
                StreamBuilder<bool>(
                  stream: ChatSettingsService().isContactRequestAcceptedStream(
                    chatRoomId: chatRoomId,
                    contactId: widget.contactDetail.phone.completePhoneNo,
                  ),
                  builder: (context, snapshot) {
                    final isContactRequestAccepted = snapshot.data ?? false;
                    final isLoading =
                        snapshot.connectionState == ConnectionState.waiting;

                    return _verticalTile(
                      context: context,
                      onTap: isLoading
                          ? null
                          : isContactRequestAccepted
                              ? () {
                                  SendGiftDialog(context).show(
                                      contactUser: widget.contactDetail,
                                      ref: ref);
                                }
                              : () {
                                  CustomSnackBar(context).show(
                                    message: AppLocalizations.of(context)!
                                        .contactRequestMustBeAcceptedBeforeSendingGifts,
                                    isError: true,
                                  );
                                },
                      image: R.images.giftWrap,
                      title: AppLocalizations.of(context)!.sendAGift,
                      subtitle: isLoading
                          ? AppLocalizations.of(context)!.loading
                          : !isContactRequestAccepted
                              ? AppLocalizations.of(context)!.unavailable
                              : null,
                      isDisabled: !isContactRequestAccepted || isLoading,
                    );
                  },
                ),
                SizedBox(height: 15.h),
                _verticalTile(
                    context: context,
                    image: R.images.mediaDocs,
                    title: AppLocalizations.of(context)!.mediaLinksAndDocs,
                    subtitle: null,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MediaLinksDocsScreen(
                            chatId: chatRoomId,
                            isGroup: false,
                            chatTitle: (widget.contactDetail.name.privacy !=
                                    PrivacyLevel.private
                                ? widget.contactDetail.name.name
                                : '@${widget.contactDetail.username}'),
                          ),
                        ),
                      );
                    }),
                SizedBox(height: 15.h),
                _moreInfoBuilder(
                    context: context, contactDetail: widget.contactDetail),
                SizedBox(
                  height: 30.h,
                ),
                // Text(
                //   'Common Groups',
                //   style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp),
                // ),
                // SizedBox(height: 10.h),
                // Container(
                //   padding: EdgeInsets.only(top: 16.h, left: 16.w, right: 16.w),
                //   decoration: R.decorations.getContainerBoxDecoration(
                //       buildContext: context, color: colorScheme.surface),
                //   child: Column(
                //     // Wrap ListView.builder in a Column
                //     children: R.lists.manageGroupList.map((group) {
                //       return Padding(
                //         padding: EdgeInsets.only(bottom: 15.h),
                //         child: ManageGroupTile(
                //           group: group,
                //         ),
                //       );
                //     }).toList(),
                //   ),
                // ),
                // SizedBox(height: 15.h),
                //_contactListTile(),
                // SizedBox(height: 15.h),
                //  _shareGiftTile(
                //    context: context,
                //  ),
                //  SizedBox(height: 15.h),
                _chatSettingsTile(
                  chatRoomId: chatRoomId,
                  context: context,
                  defaultChatSettings: defaultChatSettings,
                  chatSettings:
                      chatSettings ?? defaultChatSettings!.chatSettings,
                ),
                SizedBox(height: 15.h),
                if (!isMe) ...[
                  _shareSettingTile(
                    contactId: widget.contactDetail.phone.completePhoneNo,
                    chatRoomId: chatRoomId,
                    context: context,
                    sharedChatSetting: sharedChatSetting ??
                        defaultChatSettings!.sharedChatSettings,
                  ),
                  SizedBox(height: 15.h),
                  // Report button
                  Center(
                    child: InkWell(
                      onTap: () {
                        _showReportOnlyDialog(chatRoomId: chatRoomId);
                      },
                      borderRadius: BorderRadius.circular(10.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 33.w, vertical: 22.h),
                        decoration: BoxDecoration(
                          color: Color(0xffFFF3CD),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.flag,
                              color: Color(0xffFFC107),
                              size: 20.sp,
                            ),
                            SizedBox(width: 5.w),
                            Text(
                              'Report Contact',
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 14.sp,
                                color: Color(0xffFFC107),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  // Block button
                  Center(
                    child: InkWell(
                      onTap: () {
                        _showBlockConfirmation();
                      },
                      borderRadius: BorderRadius.circular(10.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 33.w, vertical: 22.h),
                        decoration: BoxDecoration(
                          color: Color(0xffFFD3D3),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.person_off,
                              color: colorScheme.error,
                              size: 20.sp,
                            ),
                            SizedBox(width: 5.w),
                            Text(
                              AppLocalizations.of(context)!.blockContact,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 14.sp,
                                color: colorScheme.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                SizedBox(height: 40.h),
              ],
            );
          }, error: (Object error, StackTrace stackTrace) {
            return Center(
              child: Text(
                AppLocalizations.of(context)!.errorLoadingData,
                style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
              ),
            );
          }, loading: () {
            return Center(
              child: CircularProgressIndicator(),
            );
          }),
        ),
      ),
    );
  }

  void _showNicknameDialog(
      {required String chatRoomId, required String? nickname}) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    CustomDialogBox(context).show(
        height: 280,
        title: AppLocalizations.of(context)!.customNickname,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomFormField(
                validator: Validator().emptyValidator,
                controller: _nicknameController,
                hintText: AppLocalizations.of(context)!.enterNickname,
                keyboardType: TextInputType.text,
              ),
              Spacer(),
              Row(
                children: [
                  if (nickname != null) ...[
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          ConversationService()
                              .removeContactNickname(chatRoomId: chatRoomId);
                          Navigator.pop(context);
                        },
                        borderRadius: BorderRadius.circular(10.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 15.h),
                          decoration: BoxDecoration(
                            color: colorScheme.error,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Center(
                            child: Text(
                              AppLocalizations.of(context)!.remove,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 16.sp,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 10.w,
                    ),
                  ],
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        if (_formKey.currentState!.validate()) {
                          ConversationService().setContactNickname(
                              chatRoomId: chatRoomId,
                              nickname: _nicknameController.text.trim());
                          Navigator.pop(context);
                        }
                      },
                      borderRadius: BorderRadius.circular(10.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 15.h),
                        decoration: BoxDecoration(
                          color: colorScheme.secondary,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Center(
                          child: Text(
                            AppLocalizations.of(context)!.save,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 16.sp,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
        ));
  }

  /// Show report-only dialog (background reporting, no blocking).
  void _showReportOnlyDialog({required String chatRoomId}) {
    final textTheme = Theme.of(context).textTheme;
    final reporterId = AuthService().getCurrentUser()!.phoneNumber!;

    final reasons = ['Spam', 'Harassment', 'Inappropriate', 'Other'];

    String? selectedReason = reasons.first;
    final otherController = TextEditingController();
    bool agreed = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          title: Text('Report Contact'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...reasons.map((r) {
                  return RadioListTile<String>(
                    title: Text(r),
                    value: r,
                    groupValue: selectedReason,
                    onChanged: (v) => setState(() => selectedReason = v),
                  );
                }),
                if (selectedReason == 'Other')
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: TextField(
                      controller: otherController,
                      decoration: InputDecoration(
                        labelText: 'Please specify',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Checkbox(
                      value: agreed,
                      onChanged: (v) => setState(() => agreed = v ?? false),
                    ),
                    Expanded(
                      child: Text(
                        'I confirm that this report is truthful and I understand the consequences of false reports.',
                        style: textTheme.bodySmall,
                      ),
                    )
                  ],
                )
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context), child: Text('Cancel')),
            FilledButton(
                onPressed: () {
                  final reason = selectedReason ?? reasons.first;
                  final details =
                      reason == 'Other' ? otherController.text.trim() : null;

                  if (reason == 'Other' &&
                      (details == null || details.isEmpty)) {
                    CustomSnackBar(context).show(
                        message: 'Please describe the reason', isError: true);
                    return;
                  }

                  if (!agreed) {
                    CustomSnackBar(context).show(
                        message: 'You must agree to the conditions to report',
                        isError: true);
                    return;
                  }

                  Navigator.pop(context);

                  // Fire-and-forget reporting in background
                  ReportService.reportChat(
                    chatRoomId: chatRoomId,
                    reporterId: reporterId,
                    reason: reason,
                    details: details,
                    onSuccess: () {
                      CustomSnackBar(context).show(
                        message: 'Contact reported successfully',
                        isError: false,
                      );
                    },
                    onError: (error) {
                      CustomSnackBar(context).show(
                        message: 'Failed to report contact',
                        isError: true,
                      );
                    },
                  );
                },
                child: Text('Report'))
          ],
        );
      }),
    );
  }

  /// Show block confirmation dialog.
  void _showBlockConfirmation() {
    final chatRoomId = ConversationService()
        .getChatRoomId(contactId: widget.contactDetail.phone.completePhoneNo);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Block Contact'),
        content: Text(
          'Are you sure you want to block this contact? You will not receive messages or calls from them.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          FilledButton(
              onPressed: () async {
                Navigator.pop(context);
                LoadingIndicatorDialog(context).show();
                try {
                  await ContactsService().blockContact(
                      contactId: widget.contactDetail.phone.completePhoneNo,
                      onSuccess: () {
                        LoadingIndicatorDialog(context).hide();
                        CustomSnackBar(context).show(
                          message: AppLocalizations.of(context)!
                              .contactHasBeenBlocked,
                          isError: false,
                        );
                        Navigator.pop(context);
                        Navigator.pop(context);
                        ConversationService()
                            .deleteMyConversation(chatRoomId: chatRoomId);
                      },
                      onError: (error) {
                        LoadingIndicatorDialog(context).hide();
                        CustomSnackBar(context).show(
                          message: AppLocalizations.of(context)!
                              .failedToBlockContact,
                          isError: true,
                        );
                      });
                } catch (e) {
                  LoadingIndicatorDialog(context).hide();
                  CustomSnackBar(context).show(
                    message: 'Failed to block contact',
                    isError: true,
                  );
                }
              },
              child: Text('Block'))
        ],
      ),
    );
  }

  Widget _shareSettingTile({
    required BuildContext context,
    required SharedChatSettingsModel sharedChatSetting,
    required String chatRoomId,
    required String contactId,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return StreamBuilder<bool>(
      stream: ChatSettingsService().isContactRequestAcceptedStream(
        chatRoomId: chatRoomId,
        contactId: contactId,
      ),
      builder: (context, snapshot) {
        final isContactRequestAccepted = snapshot.data ?? true;
        final isLoading = snapshot.connectionState == ConnectionState.waiting;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppLocalizations.of(context)!.shareSettings,
                    style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp)),
                if (!isContactRequestAccepted && !isLoading) ...[
                  SizedBox(width: 8.w),
                  Icon(Icons.lock, color: colorScheme.outline, size: 16.sp),
                ],
                if (isContactRequestAccepted) ...[
                  TextButton(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SharedSettingsScreen(
                                contactDetail: widget.contactDetail,
                                chatRoomId: chatRoomId,
                                initialSettings: sharedChatSetting),
                          ),
                        );
                        if (result == true) {
                          // Refresh the screen if settings were updated
                          setState(() {});
                        }
                      },
                      child: Text(
                        AppLocalizations.of(context)!.allSettings,
                      ))
                ],
              ],
            ),
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
              decoration: BoxDecoration(
                color: isContactRequestAccepted
                    ? colorScheme.surface
                    : colorScheme.surface.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: colorScheme.outline),
              ),
              child: isLoading
                  ? Center(child: CircularProgressIndicator())
                  : !isContactRequestAccepted
                      ? Column(
                          children: [
                            Icon(Icons.lock,
                                color: colorScheme.outline, size: 32.sp),
                            SizedBox(height: 16.h),
                            Text(
                              AppLocalizations.of(context)!
                                  .sharedSettingsWillBeAvailableAfterContactRequestAcceptance,
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 14.sp,
                                color: colorScheme.outline,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            _toggle(
                              context: context,
                              title: AppLocalizations.of(context)!.screenshots,
                              value: sharedChatSetting.screenshots,
                              onTap: () =>
                                  ChatSettingsService().onSettingToggle(
                                context: context,
                                settingKey: 'screenshots',
                                chatRoomId: chatRoomId,
                                contactId: contactId,
                                currentValue: sharedChatSetting.screenshots,
                              ),
                            ),
                            SizedBox(height: 15.h),
                            _toggle(
                              context: context,
                              title: AppLocalizations.of(context)!
                                  .messageForwarding,
                              value: sharedChatSetting.messageForward,
                              onTap: () =>
                                  ChatSettingsService().onSettingToggle(
                                context: context,
                                settingKey: 'messageForward',
                                chatRoomId: chatRoomId,
                                contactId: contactId,
                                currentValue: sharedChatSetting.messageForward,
                              ),
                            ),
                            SizedBox(height: 15.h),
                            _toggle(
                              context: context,
                              title:
                                  AppLocalizations.of(context)!.messageSharing,
                              value: sharedChatSetting.messageSharing,
                              onTap: () =>
                                  ChatSettingsService().onSettingToggle(
                                context: context,
                                settingKey: 'messageSharing',
                                chatRoomId: chatRoomId,
                                contactId: contactId,
                                currentValue: sharedChatSetting.messageSharing,
                              ),
                            ),
                            SizedBox(height: 15.h),
                            _toggle(
                              context: context,
                              title:
                                  AppLocalizations.of(context)!.messageExport,
                              value: sharedChatSetting.messageExport,
                              onTap: () =>
                                  ChatSettingsService().onSettingToggle(
                                context: context,
                                settingKey: 'messageExport',
                                chatRoomId: chatRoomId,
                                contactId: contactId,
                                currentValue: sharedChatSetting.messageExport,
                              ),
                            ),
                            SizedBox(height: 15.h),
                            _toggle(
                              context: context,
                              title: AppLocalizations.of(context)!
                                  .messageDeliveryStatus,
                              value: sharedChatSetting.messageDeliveryStatus,
                              onTap: () =>
                                  ChatSettingsService().onSettingToggle(
                                context: context,
                                settingKey: 'messageDeliveryStatus',
                                chatRoomId: chatRoomId,
                                contactId: contactId,
                                currentValue:
                                    sharedChatSetting.messageDeliveryStatus,
                              ),
                            ),
                            SizedBox(height: 15.h),
                            _toggle(
                              context: context,
                              title: AppLocalizations.of(context)!
                                  .saveMediaToGallery,
                              value: sharedChatSetting.savedMediaToGallery,
                              onTap: () =>
                                  ChatSettingsService().onSettingToggle(
                                context: context,
                                settingKey: 'savedMediaToGallery',
                                chatRoomId: chatRoomId,
                                contactId: contactId,
                                currentValue:
                                    sharedChatSetting.savedMediaToGallery,
                              ),
                            ),
                            SizedBox(height: 15.h),
                            _toggle(
                              context: context,
                              title:
                                  AppLocalizations.of(context)!.coverMessages,
                              value: sharedChatSetting.coverMessages,
                              onTap: () =>
                                  ChatSettingsService().onSettingToggle(
                                context: context,
                                settingKey: 'coverMessages',
                                chatRoomId: chatRoomId,
                                contactId: contactId,
                                currentValue: sharedChatSetting.coverMessages,
                              ),
                            ),
                            SizedBox(height: 15.h),
                            _toggle(
                              context: context,
                              title: AppLocalizations.of(context)!
                                  .clearMessagesOffScreen,
                              value: sharedChatSetting.clearMessageOffscreen,
                              onTap: () =>
                                  ChatSettingsService().onSettingToggle(
                                context: context,
                                settingKey: 'clearMessageOffscreen',
                                chatRoomId: chatRoomId,
                                contactId: contactId,
                                currentValue:
                                    sharedChatSetting.clearMessageOffscreen,
                              ),
                            ),
                          ],
                        ),
            ),
          ],
        );
      },
    );
  }

  Widget _toggle(
      {required BuildContext context,
      required String title,
      required bool value,
      required Function()? onTap}) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp)),
        CustomSwitch(value: value, onTap: onTap),
      ],
    );
  }

  Widget _buildMessageDeletionSection({
    required BuildContext context,
    required String chatRoomId,
    required ChatSettingsModel chatSettings,
    required DefaultChatRoomSettingsModel? defaultChatSettings,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    // Convert milliseconds to human-readable format, using effective duration
    String getDurationDisplay() {
      // First, check if user has set a custom duration
      int effectiveDuration;
      bool isUsingDefault = false;

      if (chatSettings.messageDeletionDuration != null &&
          chatSettings.messageDeletionDuration! > 0) {
        // User has set a custom duration
        effectiveDuration = chatSettings.messageDeletionDuration!;
      } else {
        // Use default from defaultChatSettings if available
        final defaultDuration =
            defaultChatSettings?.chatSettings.defaultMessageDeletionDuration;
        if (defaultDuration != null && defaultDuration > 0) {
          effectiveDuration = defaultDuration;
          isUsingDefault = true;
        } else {
          // Fallback to 24 hours if no default is set
          effectiveDuration = 24 * 60 * 60 * 1000;
          isUsingDefault = true;
        }
      }

      final ms = effectiveDuration;
      final days = ms ~/ (24 * 60 * 60 * 1000);
      final hours = (ms % (24 * 60 * 60 * 1000)) ~/ (60 * 60 * 1000);
      final minutes = (ms % (60 * 60 * 1000)) ~/ (60 * 1000);

      String duration = "";
      if (days > 0) {
        duration = "$days day${days > 1 ? 's' : ''}";
      } else if (hours > 0) {
        duration = "$hours hour${hours > 1 ? 's' : ''}";
      } else if (minutes > 0) {
        duration = "$minutes min${minutes > 1 ? 's' : ''}";
      } else {
        // If less than a minute, show in seconds
        final seconds = ms ~/ 1000;
        duration = "$seconds sec${seconds > 1 ? 's' : ''}";
      }

      // Show "(default)" if using default value
      if (isUsingDefault) {
        return "$duration (default)";
      }
      return duration;
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "Auto-delete messages after",
                style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
              ),
            ),
            InkWell(
              onTap: () => _showDurationPicker(
                context: context,
                chatRoomId: chatRoomId,
                chatSettings: chatSettings,
                defaultChatSettings: defaultChatSettings,
              ),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.w),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(6.r),
                  border: Border.all(
                    color: colorScheme.outline,
                    width: 1.w,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      getDurationDisplay(),
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 14.sp,
                        color: colorScheme.tertiaryFixed,
                      ),
                    ),
                    SizedBox(width: 5.w),
                    Icon(
                      Icons.edit,
                      size: 16.sp,
                      color: colorScheme.tertiaryFixed,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showDurationPicker({
    required BuildContext context,
    required String chatRoomId,
    required ChatSettingsModel chatSettings,
    required DefaultChatRoomSettingsModel? defaultChatSettings,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Extract current duration values if user has set a custom duration
    int initialDays = 0;
    int initialHours = 0;
    int initialMinutes = 0;

    if (chatSettings.messageDeletionDuration != null &&
        chatSettings.messageDeletionDuration! > 0) {
      final ms = chatSettings.messageDeletionDuration!;
      initialDays = ms ~/ (24 * 60 * 60 * 1000);
      initialHours = (ms % (24 * 60 * 60 * 1000)) ~/ (60 * 60 * 1000);
      initialMinutes = (ms % (60 * 60 * 1000)) ~/ (60 * 1000);
    }

    // Controllers for input fields - pre-filled with current values
    final daysController = TextEditingController(text: initialDays.toString());
    final hoursController =
        TextEditingController(text: initialHours.toString());
    final minutesController =
        TextEditingController(text: initialMinutes.toString());

    // Helper function to format default duration display
    String getDefaultDurationText() {
      // Use chatSettings default if available, otherwise fall back to global default
      final defaultDuration = chatSettings.defaultMessageDeletionDuration ??
          defaultChatSettings?.chatSettings.defaultMessageDeletionDuration;
      if (defaultDuration == null || defaultDuration == 0) {
        return "No default set";
      }

      final ms = defaultDuration;
      final days = ms ~/ (24 * 60 * 60 * 1000);
      final hours = (ms % (24 * 60 * 60 * 1000)) ~/ (60 * 60 * 1000);
      final minutes = (ms % (60 * 60 * 1000)) ~/ (60 * 1000);

      if (days > 0) {
        return "$days day${days > 1 ? 's' : ''}";
      } else if (hours > 0) {
        return "$hours hour${hours > 1 ? 's' : ''}";
      } else if (minutes > 0) {
        return "$minutes min${minutes > 1 ? 's' : ''}";
      }
      return "No default set";
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          "Set Auto-Delete Duration",
          style: textTheme.bodyMedium,
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Messages will be automatically deleted after this duration",
                style: textTheme.bodySmall?.copyWith(),
              ),
              SizedBox(height: 16.h),

              // Days input
              TextField(
                controller: daysController,
                keyboardType: TextInputType.number,
                style: textTheme.bodyMedium,
                decoration: InputDecoration(
                  labelStyle: textTheme.bodySmall,
                  labelText: "Days",
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                ),
              ),
              SizedBox(height: 12.h),

              // Hours input
              TextField(
                controller: hoursController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelStyle: textTheme.bodySmall,
                  labelText: "Hours",
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                ),
              ),
              SizedBox(height: 12.h),

              // Minutes input
              TextField(
                controller: minutesController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelStyle: textTheme.bodySmall,
                  labelText: "Minutes",
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              // Info about setting to 0 using default and mandatory auto-delete
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: colorScheme.outline,
                    width: 0.5.w,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "⚠️ Auto-Delete is Mandatory",
                      style: textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.primary,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      "Messages will always be auto-deleted. If you set all values to 0, the default duration (${getDefaultDurationText()}) will be applied.",
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),

              Text(
                "Set a custom duration or leave all at 0 to use the default",
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                  fontStyle: FontStyle.italic,
                  fontSize: 11.sp,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          FilledButton(
            onPressed: () {
              // Calculate total milliseconds
              final days = int.tryParse(daysController.text) ?? 0;
              final hours = int.tryParse(hoursController.text) ?? 0;
              final minutes = int.tryParse(minutesController.text) ?? 0;

              final totalMs = (days * 24 * 60 * 60 * 1000) +
                  (hours * 60 * 60 * 1000) +
                  (minutes * 60 * 1000);
              print('🎯 [UI] Setting deletion duration:');
              print('   Days: $days, Hours: $hours, Minutes: $minutes');
              print('   Total MS: $totalMs');
              print('   ChatRoomId: $chatRoomId');

              // Update settings
              ChatSettingsService()
                  .updateMyChatSettings(
                chatRoomId: chatRoomId,
                chatSettings: chatSettings.copyWith(
                  messageDeletionDuration: totalMs == 0 ? null : totalMs,
                  resetMessageDeletionDuration: true,
                ),
              )
                  .then((_) {
                print('✅ [UI] Settings saved successfully');
              }).catchError((e) {
                print('❌ [UI] Error saving settings: $e');
              });

              Navigator.pop(context);

              // Show confirmation
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    totalMs == 0
                        ? "Auto-delete set to default (${getDefaultDurationText()})"
                        : "Messages will auto-delete after set duration",
                  ),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: Text("Save"),
          ),
        ],
      ),
    );
  }

  Widget _chatSettingsTile(
      {required BuildContext context,
      required ChatSettingsModel chatSettings,
      required DefaultChatRoomSettingsModel? defaultChatSettings,
      required String chatRoomId}) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppLocalizations.of(context)!.chatSettings,
            style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp)),
        SizedBox(height: 10.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: colorScheme.outline),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.wallpaper,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp)),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => WallpaperSelectionScreen(
                            chatRoomId: chatRoomId,
                            chatSettings: chatSettings,
                          ),
                        ),
                      );
                    },
                    child: Text(AppLocalizations.of(context)!.select,
                        style: textTheme.bodySmall?.copyWith(
                            fontSize: 14.sp, color: colorScheme.primary)),
                  ),
                ],
              ),
              SizedBox(height: 5.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.fontSize,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp)),
                  CustomPopupMenu(
                    choices: ["12", "14", "16"],
                    onSelected: (value) {
                      final double selectedSize =
                          double.tryParse(value) ?? chatSettings.fontSize;
                      // Update the provider immediately for instant UI feedback
                      ref
                          .read(chatFontSizeProvider.notifier)
                          .updateFontSize(chatRoomId, selectedSize);
                      // Update the database for persistence
                      ChatSettingsService().updateMyChatSettings(
                          chatRoomId: chatRoomId,
                          chatSettings:
                              chatSettings.copyWith(fontSize: selectedSize));
                    },
                    icon: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.w),
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(
                          color: colorScheme.outline,
                          width: 1.w,
                        ),
                      ),
                      child: Center(
                        child: Row(
                          children: [
                            Text(
                              "${chatSettings.fontSize.round()}px",
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 14.sp,
                                color: colorScheme.tertiaryFixed,
                              ),
                            ),
                            SizedBox(width: 5.w),
                            Icon(
                              Icons.expand_more,
                              size: 20.sp,
                              color: colorScheme.tertiaryFixed,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // COMMENTED OUT: Old delete seen messages control - replaced with messageDeletionDuration
              /*
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.deleteSeenMessages,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp)),
                  CustomPopupMenu(
                    choices: [
                      "Instant",
                      "1hr",
                      "24hr",
                      "7days",
                      "1month",
                      "never"
                    ],
                    onSelected: (value) {
                      ChatSettingsService().updateMyChatSettings(
                          chatRoomId: chatRoomId,
                          chatSettings:
                              chatSettings.copyWith(deleteSeenMessages: value));
                    },
                    icon: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.w),
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(
                          color: colorScheme.outline,
                          width: 1.w,
                        ),
                      ),
                      child: Center(
                        child: Row(
                          children: [
                            Text(
                              chatSettings.deleteSeenMessages,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 14.sp,
                                color: colorScheme.tertiaryFixed,
                              ),
                            ),
                            SizedBox(width: 5.w),
                            Icon(
                              Icons.expand_more,
                              size: 20.sp,
                              color: colorScheme.tertiaryFixed,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              */
              // COMMENTED OUT: Old delete unseen messages control - replaced with messageDeletionDuration
              /*
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.deleteUnseenMessages,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp)),
                  CustomPopupMenu(
                    choices: ["24hr", "7days", "90days", "never"],
                    onSelected: (value) {
                      ChatSettingsService().updateMyChatSettings(
                          chatRoomId: chatRoomId,
                          chatSettings: chatSettings.copyWith(
                              deleteUnseenMessages: value));
                    },
                    icon: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.w),
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(
                          color: colorScheme.outline,
                          width: 1.w,
                        ),
                      ),
                      child: Center(
                        child: Row(
                          children: [
                            Text(
                              chatSettings.deleteUnseenMessages,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 14.sp,
                                color: colorScheme.tertiaryFixed,
                              ),
                            ),
                            SizedBox(width: 5.w),
                            Icon(
                              Icons.expand_more,
                              size: 20.sp,
                              color: colorScheme.tertiaryFixed,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              */
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.messageDisappearing,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp)),
                  CustomPopupMenu(
                    choices: ["24hr", "7days", "90days", "never"],
                    onSelected: (value) {
                      ChatSettingsService().updateMyChatSettings(
                          chatRoomId: chatRoomId,
                          chatSettings: chatSettings.copyWith(
                              messageDisappearing: value));
                    },
                    icon: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.w),
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(
                          color: colorScheme.outline,
                          width: 1.w,
                        ),
                      ),
                      child: Center(
                        child: Row(
                          children: [
                            Text(
                              chatSettings.messageDisappearing,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 14.sp,
                                color: colorScheme.tertiaryFixed,
                              ),
                            ),
                            SizedBox(width: 5.w),
                            Icon(
                              Icons.expand_more,
                              size: 20.sp,
                              color: colorScheme.tertiaryFixed,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15.h),

              // Message Auto-Delete Duration Picker
              _buildMessageDeletionSection(
                context: context,
                chatRoomId: chatRoomId,
                chatSettings: chatSettings,
                defaultChatSettings: defaultChatSettings,
                colorScheme: colorScheme,
                textTheme: textTheme,
              ),

              SizedBox(height: 5.h),
              _toggle(
                  context: context,
                  title: AppLocalizations.of(context)!.muteMessages,
                  value: chatSettings.muteMessages,
                  onTap: () {
                    ChatSettingsService().updateMyChatSettings(
                        chatRoomId: chatRoomId,
                        chatSettings: chatSettings.copyWith(
                          muteMessages: !chatSettings.muteMessages,
                        ));
                  }),
              SizedBox(height: 15.h),
              _toggle(
                  context: context,
                  title: AppLocalizations.of(context)!.muteVoiceCalls,
                  value: chatSettings.muteVoiceCalls,
                  onTap: () {
                    ChatSettingsService().updateMyChatSettings(
                        chatRoomId: chatRoomId,
                        chatSettings: chatSettings.copyWith(
                          muteVoiceCalls: !chatSettings.muteVoiceCalls,
                        ));
                  }),
              SizedBox(height: 15.h),
              _toggle(
                  context: context,
                  title: AppLocalizations.of(context)!.muteVideoCalls,
                  value: chatSettings.muteVideoCalls,
                  onTap: () {
                    ChatSettingsService().updateMyChatSettings(
                        chatRoomId: chatRoomId,
                        chatSettings: chatSettings.copyWith(
                          muteVideoCalls: !chatSettings.muteVideoCalls,
                        ));
                  }),
              SizedBox(height: 15.h),
              _toggle(
                  context: context,
                  title: AppLocalizations.of(context)!.lockChat,
                  value: chatSettings.lockChat,
                  onTap: () {
                    ChatSettingsService().updateMyChatSettings(
                        chatRoomId: chatRoomId,
                        chatSettings: chatSettings.copyWith(
                          lockChat: !chatSettings.lockChat,
                        ));
                  }),
            ],
          ),
        )
      ],
    );
  }

  Widget _shareGiftTile({
    required BuildContext context,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppLocalizations.of(context)!.sharedGifts,
            style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp)),
        SizedBox(height: 10.h),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 18.w,
            vertical: 20.h,
          ),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: colorScheme.outline),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 114.w,
                    height: 97.h,
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Image.asset(
                      R.images.giftReceived,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Container(
                    width: 114.w,
                    height: 97.h,
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Image.asset(
                      R.images.giftSent,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Container(
                    width: 114.w,
                    height: 97.h,
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Image.asset(
                      R.images.giftReceived,
                      fit: BoxFit.cover,
                    ),
                  )
                ],
              ),
              SizedBox(height: 10.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 114.w,
                    height: 97.h,
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Image.asset(
                      R.images.giftReceived,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Container(
                    width: 114.w,
                    height: 97.h,
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Image.asset(
                      R.images.giftSent,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Container(
                    width: 114.w,
                    height: 97.h,
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Image.asset(
                      R.images.giftReceived,
                      fit: BoxFit.cover,
                    ),
                  )
                ],
              ),
              SizedBox(height: 10.h),
              Center(
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: Color(0xffFFD3D3),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ImageIcon(
                        AssetImage(R.images.delete),
                        color: colorScheme.error,
                        size: 20.sp,
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        AppLocalizations.of(context)!.delete,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          color: colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            ],
          ),
        )
      ],
    );
  }

  Widget _contactListTile({
    required BuildContext context,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Part of Contact List (1)",
            style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp)),
        SizedBox(height: 10.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: colorScheme.outline),
          ),
          child: Row(
            children: [
              SmallFilledButton(
                height: 35,
                horizontalPadding: 10,
                borderRadius: 10,
                text: "Family (55)",
                fontSize: 14,
              ),
              SizedBox(width: 10.w),
              SmallFilledButton(
                filled: false,
                height: 35,
                horizontalPadding: 10,
                borderRadius: 10,
                widget: Center(
                  child: Icon(
                    Icons.add,
                    size: 20.sp,
                  ),
                ),
                text: '',
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget _moreInfoBuilder({
    required BuildContext context,
    required ContactUserModel contactDetail,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outline),
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context)!.email,
              style: textTheme.bodySmall?.copyWith(
                  fontSize: 14.sp, color: colorScheme.secondaryFixed)),
          Text(
              contactDetail.email.privacy != PrivacyLevel.private
                  ? contactDetail.email.email
                  : "*******",
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 16.sp,
              )),
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocalizations.of(context)!.pointsEarnedTillNow,
                      style: textTheme.bodySmall?.copyWith(
                          fontSize: 14.sp, color: colorScheme.secondaryFixed)),
                  Text(contactDetail.points.toString(),
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 16.sp,
                      )),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocalizations.of(context)!.username,
                      style: textTheme.bodySmall?.copyWith(
                          fontSize: 14.sp, color: colorScheme.secondaryFixed)),
                  Text("@${contactDetail.username}",
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 16.sp,
                      )),
                ],
              )
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocalizations.of(context)!.gender,
                      style: textTheme.bodySmall?.copyWith(
                          fontSize: 14.sp, color: colorScheme.secondaryFixed)),
                  Text(
                      contactDetail.gender != null
                          ? contactDetail.gender!.privacy !=
                                  PrivacyLevel.private
                              ? contactDetail.gender!.gender
                              : "*******"
                          : "-",
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 16.sp,
                      )),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocalizations.of(context)!.dob,
                      style: textTheme.bodySmall?.copyWith(
                          fontSize: 14.sp, color: colorScheme.secondaryFixed)),
                  Text(
                      contactDetail.dob != null
                          ? contactDetail.dob!.privacy != PrivacyLevel.private
                              ? contactDetail.dob!.dob
                              : "*******"
                          : "-",
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 16.sp,
                      )),
                ],
              )
            ],
          ),
          SizedBox(height: 20.h),
          contactDetail.bio != null && contactDetail.bio!.bio.isNotEmpty
              ? Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
                  decoration: BoxDecoration(
                    border: Border.all(color: colorScheme.outline),
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          contactDetail.bio!.privacy != PrivacyLevel.private
                              ? contactDetail.bio!.bio
                              : "*******",
                          style: textTheme.bodySmall?.copyWith(
                              fontSize: 14.sp,
                              color: colorScheme.tertiaryFixed),
                        ),
                      ),
                    ],
                  ),
                )
              : SizedBox.shrink()
        ],
      ),
    );
  }

  Widget _verticalTile(
      {required BuildContext context,
      required String image,
      required String title,
      String? subtitle,
      Function()? onTap,
      bool isDisabled = false}) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: isDisabled ? null : onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 23.h),
        decoration: BoxDecoration(
          color: isDisabled
              ? colorScheme.surface.withValues(alpha: 0.5)
              : colorScheme.surface,
          border: Border.all(color: colorScheme.outline),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                isDisabled
                    ? Row(
                        children: [
                          Icon(Icons.lock,
                              color: colorScheme.outline, size: 24.sp),
                          SizedBox(width: 12.w),
                        ],
                      )
                    : Row(
                        children: [
                          Image.asset(
                            image,
                            height: 36.h,
                            width: 36.w,
                            color: isDisabled ? colorScheme.outline : null,
                          ),
                          SizedBox(width: 14.w),
                        ],
                      ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 14.sp,
                        color: isDisabled ? colorScheme.outline : null,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 14.sp,
                          color: colorScheme.tertiaryFixed,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            Icon(
              Icons.arrow_forward_ios,
              color:
                  isDisabled ? colorScheme.outline : colorScheme.secondaryFixed,
            ),
          ],
        ),
      ),
    );
  }

  Widget _squareIconTile(
      {required BuildContext context,
      required String icon,
      required String title,
      Function()? onTap}) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        height: 82.h,
        decoration: BoxDecoration(
          border: Border.all(color: colorScheme.outline),
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ImageIcon(
              AssetImage(icon),
              color: colorScheme.primary,
              size: 25.sp,
            ),
            SizedBox(height: 10.h),
            Text(
              title,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 14.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
