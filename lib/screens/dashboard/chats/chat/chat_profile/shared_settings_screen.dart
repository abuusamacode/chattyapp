import 'dart:io';
import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/global_widgets/switch/custom_switch.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_settings_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SharedSettingsScreen extends ConsumerStatefulWidget {
  final ContactUserModel contactDetail;
  final String chatRoomId;
  final SharedChatSettingsModel initialSettings;

  const SharedSettingsScreen({
    super.key,
    required this.contactDetail,
    required this.chatRoomId,
    required this.initialSettings,
  });

  @override
  ConsumerState<SharedSettingsScreen> createState() =>
      _SharedSettingsScreenState();
}

class _SharedSettingsScreenState extends ConsumerState<SharedSettingsScreen> {
  late SharedChatSettingsModel _currentSettings;
  late SharedChatSettingsModel _originalSettings;
  final _formKey = GlobalKey<FormState>();
  final _wipeMessagesController = TextEditingController();
  bool _hasChanges = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _currentSettings = widget.initialSettings;
    _originalSettings = widget.initialSettings;
    _wipeMessagesController.text = widget.initialSettings.wipeMessagesAfter;
  }

  @override
  void dispose() {
    _wipeMessagesController.dispose();
    super.dispose();
  }

  void _updateSetting(String key, dynamic value) {
    setState(() {
      switch (key) {
        case 'screenshots':
          _currentSettings =
              _currentSettings.copyWith(screenshots: value as bool);
          break;
        // Grouped behavior: toggling any of these will set all of them
        case 'messageCopy':
        case 'messageForward':
        case 'messageSharing':
        case 'messageExport':
          final bool v = value as bool;
          _currentSettings = _currentSettings.copyWith(
            messageCopy: v,
            messageForward: v,
            messageSharing: v,
            messageExport: v,
          );
          break;
        case 'messageDeliveryStatus':
          _currentSettings =
              _currentSettings.copyWith(messageDeliveryStatus: value as bool);
          break;
        case 'savedMediaToGallery':
          _currentSettings =
              _currentSettings.copyWith(savedMediaToGallery: value as bool);
          break;
        case 'coverMessages':
          _currentSettings =
              _currentSettings.copyWith(coverMessages: value as bool);
          break;
        case 'clearMessageOffscreen':
          _currentSettings =
              _currentSettings.copyWith(clearMessageOffscreen: value as bool);
          break;
        case 'wipeMessagesAfter':
          _currentSettings =
              _currentSettings.copyWith(wipeMessagesAfter: value as String);
          break;
        case 'allowDeleteForEveryone':
          _currentSettings =
              _currentSettings.copyWith(allowDeleteForEveryone: value as bool);
          break;
      }
      _checkForChanges();
    });
  }

  void _checkForChanges() {
    final hasChanges = _currentSettings.screenshots !=
            _originalSettings.screenshots ||
        _currentSettings.messageCopy != _originalSettings.messageCopy ||
        _currentSettings.messageForward != _originalSettings.messageForward ||
        _currentSettings.messageSharing != _originalSettings.messageSharing ||
        _currentSettings.messageExport != _originalSettings.messageExport ||
        _currentSettings.messageDeliveryStatus !=
            _originalSettings.messageDeliveryStatus ||
        _currentSettings.savedMediaToGallery !=
            _originalSettings.savedMediaToGallery ||
        _currentSettings.coverMessages != _originalSettings.coverMessages ||
        _currentSettings.clearMessageOffscreen !=
            _originalSettings.clearMessageOffscreen ||
        _currentSettings.wipeMessagesAfter !=
            _originalSettings.wipeMessagesAfter;
    // Include allowDeleteForEveryone in change detection
    final allowDeleteChanged = _currentSettings.allowDeleteForEveryone !=
        _originalSettings.allowDeleteForEveryone;

    setState(() {
      _hasChanges = hasChanges || allowDeleteChanged;
    });
  }

  Future<void> _requestSettingsChange() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final chatSettingsService = ChatSettingsService();

      // Check if contact request is accepted before allowing settings changes
      final isAccepted = await chatSettingsService.isContactRequestAccepted(
        chatRoomId: widget.chatRoomId,
        contactId: widget.contactDetail.phone.completePhoneNo,
      );

      if (!isAccepted) {
        CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!
              .contactRequestMustBeAcceptedBeforeChangingSharedSettings,
          isError: true,
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Create notification model with only changed settings
      final notification = SharedNotificationModel.create();

      // Map boolean values to status strings
      String getStatus(bool value) => value ? "enabled" : "disabled";

      // Only include settings that have actually changed
      final updatedNotification = notification.copyWith(
        wipeMessagesAfter: _currentSettings.wipeMessagesAfter !=
                _originalSettings.wipeMessagesAfter
            ? _currentSettings.wipeMessagesAfter
            : null,
        screenshots:
            _currentSettings.screenshots != _originalSettings.screenshots
                ? getStatus(_currentSettings.screenshots)
                : null,
        messageCopy:
            _currentSettings.messageCopy != _originalSettings.messageCopy
                ? getStatus(_currentSettings.messageCopy)
                : null,
        messageForward:
            _currentSettings.messageForward != _originalSettings.messageForward
                ? getStatus(_currentSettings.messageForward)
                : null,
        messageSharing:
            _currentSettings.messageSharing != _originalSettings.messageSharing
                ? getStatus(_currentSettings.messageSharing)
                : null,
        messageExport:
            _currentSettings.messageExport != _originalSettings.messageExport
                ? getStatus(_currentSettings.messageExport)
                : null,
        messageDeliveryStatus: _currentSettings.messageDeliveryStatus !=
                _originalSettings.messageDeliveryStatus
            ? getStatus(_currentSettings.messageDeliveryStatus)
            : null,
        savedMediaToGallery: _currentSettings.savedMediaToGallery !=
                _originalSettings.savedMediaToGallery
            ? getStatus(_currentSettings.savedMediaToGallery)
            : null,
        coverMessages:
            _currentSettings.coverMessages != _originalSettings.coverMessages
                ? getStatus(_currentSettings.coverMessages)
                : null,
        clearMessageOffscreen: _currentSettings.clearMessageOffscreen !=
                _originalSettings.clearMessageOffscreen
            ? getStatus(_currentSettings.clearMessageOffscreen)
            : null,
      );

      // Check if there are any actual changes to send
      final hasAnyChanges = _currentSettings.screenshots !=
              _originalSettings.screenshots ||
          _currentSettings.messageCopy != _originalSettings.messageCopy ||
          _currentSettings.messageForward != _originalSettings.messageForward ||
          _currentSettings.messageSharing != _originalSettings.messageSharing ||
          _currentSettings.messageExport != _originalSettings.messageExport ||
          _currentSettings.messageDeliveryStatus !=
              _originalSettings.messageDeliveryStatus ||
          _currentSettings.savedMediaToGallery !=
              _originalSettings.savedMediaToGallery ||
          _currentSettings.coverMessages != _originalSettings.coverMessages ||
          _currentSettings.clearMessageOffscreen !=
              _originalSettings.clearMessageOffscreen ||
          _currentSettings.wipeMessagesAfter !=
              _originalSettings.wipeMessagesAfter;

      if (hasAnyChanges) {
        // Send the notification to the contact with only changed settings
        await chatSettingsService.updateContactNotificationInChatRoom(
          chatRoomId: widget.chatRoomId,
          contactId: widget.contactDetail.phone.completePhoneNo,
          screenshots:
              _currentSettings.screenshots != _originalSettings.screenshots
                  ? updatedNotification.screenshots
                  : null,
          messageCopy:
              _currentSettings.messageCopy != _originalSettings.messageCopy
                  ? updatedNotification.messageCopy
                  : null,
          messageForward: _currentSettings.messageForward !=
                  _originalSettings.messageForward
              ? updatedNotification.messageForward
              : null,
          messageSharing: _currentSettings.messageSharing !=
                  _originalSettings.messageSharing
              ? updatedNotification.messageSharing
              : null,
          messageExport:
              _currentSettings.messageExport != _originalSettings.messageExport
                  ? updatedNotification.messageExport
                  : null,
          messageDeliveryStatus: _currentSettings.messageDeliveryStatus !=
                  _originalSettings.messageDeliveryStatus
              ? updatedNotification.messageDeliveryStatus
              : null,
          savedMediaToGallery: _currentSettings.savedMediaToGallery !=
                  _originalSettings.savedMediaToGallery
              ? updatedNotification.savedMediaToGallery
              : null,
          coverMessages:
              _currentSettings.coverMessages != _originalSettings.coverMessages
                  ? updatedNotification.coverMessages
                  : null,
          clearMessageOffscreen: _currentSettings.clearMessageOffscreen !=
                  _originalSettings.clearMessageOffscreen
              ? updatedNotification.clearMessageOffscreen
              : null,
          allowDeleteForEveryone: _currentSettings.allowDeleteForEveryone !=
                  _originalSettings.allowDeleteForEveryone
              ? getStatus(_currentSettings.allowDeleteForEveryone)
              : null,
        );
      }

      // Update original settings to reflect requested state
      _originalSettings = _currentSettings;
      _checkForChanges();

      if (hasAnyChanges) {
        CustomSnackBar(context).show(
          message:
              AppLocalizations.of(context)!.settingsChangeRequestSentToContact,
          isError: false,
        );
      } else {
        CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!.noChangesDetected,
          isError: false,
        );
      }

      Navigator.pop(context, true); // Return true to indicate success
    } catch (e) {
      CustomSnackBar(context).show(
        message:
            AppLocalizations.of(context)!.failedToSendSettingsChangeRequest,
        isError: true,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _resetToDefaults() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.resetToDefaults),
        content: Text(AppLocalizations.of(context)!
            .areYouSureYouWantToResetAllSharedSettingsToTheirDefaultValues),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)!.reset),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _currentSettings = SharedChatSettingsModel(
          wipeMessagesAfter: 'never',
          screenshots: true,
          messageCopy: true,
          messageForward: true,
          messageSharing: true,
          messageExport: true,
          messageDeliveryStatus: true,
          savedMediaToGallery: true,
          coverMessages: true,
          clearMessageOffscreen: true,
          allowDeleteForEveryone: false,
        );
        _checkForChanges();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: CustomBackButton(),
        title: Text(
          AppLocalizations.of(context)!.requestSharedSettings,
          style: textTheme.bodyLarge?.copyWith(fontSize: 20.sp),
        ),
        actions: [
          if (_hasChanges)
            TextButton(
              onPressed: _resetToDefaults,
              child: Text(
                AppLocalizations.of(context)!.reset,
                style: TextStyle(
                  color: colorScheme.error,
                  fontSize: 14.sp,
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with contact info
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: colorScheme.outline),
                  ),
                  child: Row(
                    children: [
                      FutureBuilder<File?>(
                        future: widget.contactDetail.profileImage?.image,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return CircleAvatar(
                              radius: 24.r,
                              backgroundColor: colorScheme.primary,
                              child: Text(
                                widget.contactDetail.name.name[0].toUpperCase(),
                                style: textTheme.headlineSmall?.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            );
                          }
                          if (snapshot.hasData && snapshot.data != null) {
                            return CircleAvatar(
                              radius: 24.r,
                              backgroundImage: FileImage(snapshot.data!),
                            );
                          }
                          return CircleAvatar(
                            radius: 24.r,
                            backgroundColor: colorScheme.primary,
                            child: Text(
                              widget.contactDetail.name.name[0].toUpperCase(),
                              style: textTheme.headlineSmall?.copyWith(
                                color: colorScheme.onSurface,
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.contactDetail.name.name,
                              style: textTheme.bodyLarge?.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              AppLocalizations.of(context)!
                                  .requestChangesToSharedSettings,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 12.sp,
                                color: colorScheme.tertiaryFixed,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),

                // Wipe Messages After Setting
                _buildSettingSection(
                  context: context,
                  title: AppLocalizations.of(context)!.messageCleanup,
                  children: [
                    _buildDropdownSetting(
                      context: context,
                      title: AppLocalizations.of(context)!.wipeMessagesAfter,
                      value: _currentSettings.wipeMessagesAfter,
                      choices: ['never', '1hr', '24hr', '7days', '1month'],
                      onChanged: (value) =>
                          _updateSetting('wipeMessagesAfter', value),
                    ),
                  ],
                ),
                SizedBox(height: 15.h),

                // Privacy Settings
                _buildSettingSection(
                  context: context,
                  title: AppLocalizations.of(context)!.privacySecurity,
                  children: [
                    _buildToggleSetting(
                      context: context,
                      title: AppLocalizations.of(context)!.screenshots,
                      value: _currentSettings.screenshots,
                      onChanged: (value) =>
                          _updateSetting('screenshots', value),
                      description: AppLocalizations.of(context)!
                          .allowTakingScreenshotsOfThisChat,
                    ),
                    SizedBox(height: 15.h),
                    // Grouped message action toggles (copy, forward, share, export)
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: colorScheme.outline),
                      ),
                      child: Column(
                        children: [
                          _buildToggleSetting(
                            context: context,
                            title: AppLocalizations.of(context)!.messageCopy,
                            value: _currentSettings.messageCopy,
                            onChanged: (value) =>
                                _updateSetting('messageCopy', value),
                            description: AppLocalizations.of(context)!
                                .allowCopyingMessagesFromThisChat,
                          ),
                          SizedBox(height: 15.h),
                          _buildToggleSetting(
                            context: context,
                            title:
                                AppLocalizations.of(context)!.messageForwarding,
                            value: _currentSettings.messageForward,
                            onChanged: (value) =>
                                _updateSetting('messageForward', value),
                            description: AppLocalizations.of(context)!
                                .allowForwardingMessagesFromThisChat,
                          ),
                          SizedBox(height: 15.h),
                          _buildToggleSetting(
                            context: context,
                            title: AppLocalizations.of(context)!.messageSharing,
                            value: _currentSettings.messageSharing,
                            onChanged: (value) =>
                                _updateSetting('messageSharing', value),
                            description: AppLocalizations.of(context)!
                                .allowSharingMessagesFromThisChat,
                          ),
                          SizedBox(height: 15.h),
                          _buildToggleSetting(
                            context: context,
                            title: AppLocalizations.of(context)!.messageExport,
                            value: _currentSettings.messageExport,
                            onChanged: (value) =>
                                _updateSetting('messageExport', value),
                            description: AppLocalizations.of(context)!
                                .allowExportingMessagesFromThisChat,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 15.h),
                    _buildToggleSetting(
                      context: context,
                      title:
                          AppLocalizations.of(context)!.messageDeliveryStatus,
                      value: _currentSettings.messageDeliveryStatus,
                      onChanged: (value) =>
                          _updateSetting('messageDeliveryStatus', value),
                      description: AppLocalizations.of(context)!
                          .showMessageDeliveryStatus,
                    ),
                    SizedBox(height: 15.h),
                    // Allow Delete For Everyone (shared)
                    _buildToggleSetting(
                      context: context,
                      title: 'Allow Delete For Everyone',
                      value: _currentSettings.allowDeleteForEveryone,
                      onChanged: (value) =>
                          _updateSetting('allowDeleteForEveryone', value),
                      description:
                          'Allow users to delete their own messages for everyone when enabled',
                    ),
                  ],
                ),
                SizedBox(height: 15.h),

                // Media Settings
                _buildSettingSection(
                  context: context,
                  title: AppLocalizations.of(context)!.mediaContent,
                  children: [
                    _buildToggleSetting(
                      context: context,
                      title: AppLocalizations.of(context)!.saveMediaToGallery,
                      value: _currentSettings.savedMediaToGallery,
                      onChanged: (value) =>
                          _updateSetting('savedMediaToGallery', value),
                      description: AppLocalizations.of(context)!
                          .allowSavingMediaFromThisChatToGallery,
                    ),
                    SizedBox(height: 15.h),
                    _buildToggleSetting(
                      context: context,
                      title: AppLocalizations.of(context)!.coverMessages,
                      value: _currentSettings.coverMessages,
                      onChanged: (value) =>
                          _updateSetting('coverMessages', value),
                      description: AppLocalizations.of(context)!
                          .allowCoveringSensitiveMessages,
                    ),
                    SizedBox(height: 15.h),
                    _buildToggleSetting(
                      context: context,
                      title:
                          AppLocalizations.of(context)!.clearMessagesOffScreen,
                      value: _currentSettings.clearMessageOffscreen,
                      onChanged: (value) =>
                          _updateSetting('clearMessageOffscreen', value),
                      description: AppLocalizations.of(context)!
                          .automaticallyClearMessagesWhenAppGoesToBackground,
                    ),
                  ],
                ),
                SizedBox(height: 30.h),

                // Request Button
                if (_hasChanges)
                  CustomMainButton(
                    buttonText: _isLoading
                        ? AppLocalizations.of(context)!.sendingRequest
                        : AppLocalizations.of(context)!.requestChanges,
                    onPressed: _isLoading ? null : _requestSettingsChange,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingSection({
    required BuildContext context,
    required String title,
    required List<Widget> children,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textTheme.bodyLarge?.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 16.h),
          ...children,
        ],
      ),
    );
  }

  Widget _buildToggleSetting({
    required BuildContext context,
    required String title,
    required bool value,
    required Function(bool) onChanged,
    String? description,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (description != null) ...[
                SizedBox(height: 4.h),
                Text(
                  description,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    color: colorScheme.tertiaryFixed,
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(width: 16.w),
        CustomSwitch(
          value: value,
          onTap: () => onChanged(!value),
        ),
      ],
    );
  }

  Widget _buildDropdownSetting({
    required BuildContext context,
    required String title,
    required String value,
    required List<String> choices,
    required Function(String) onChanged,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: textTheme.bodyMedium?.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: colorScheme.outline),
          ),
          child: DropdownButton<String>(
            value: value,
            underline: SizedBox.shrink(),
            items: choices.map((choice) {
              return DropdownMenuItem<String>(
                value: choice,
                child: Text(
                  choice == 'never' ? 'Never' : choice,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    color: colorScheme.tertiaryFixed,
                  ),
                ),
              );
            }).toList(),
            onChanged: (newValue) {
              if (newValue != null) {
                onChanged(newValue);
              }
            },
            icon: Icon(
              Icons.expand_more,
              size: 20.sp,
              color: colorScheme.tertiaryFixed,
            ),
          ),
        ),
      ],
    );
  }
}
