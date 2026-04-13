import 'dart:io';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/global_widgets/switch/custom_switch.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_shared_settings_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GroupSharedSettingsScreen extends ConsumerStatefulWidget {
  final GroupChatModel groupModel;

  const GroupSharedSettingsScreen({
    super.key,
    required this.groupModel,
  });

  @override
  ConsumerState<GroupSharedSettingsScreen> createState() =>
      _GroupSharedSettingsScreenState();
}

class _GroupSharedSettingsScreenState
    extends ConsumerState<GroupSharedSettingsScreen> {
  late GroupSharedSettings _currentSettings;
  late GroupSharedSettings _originalSettings;
  bool _hasChanges = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _currentSettings = widget.groupModel.sharedSettings;
    _originalSettings = widget.groupModel.sharedSettings;
  }

  void _updateSetting(String key, bool value) {
    setState(() {
      switch (key) {
        case 'screenShots':
          _currentSettings = _copyWith(screenShots: value);
          break;
        // Grouped behavior: toggling any of these will set all of them
        case 'messageCopy':
        case 'messageForwarding':
        case 'messageSharing':
        case 'messageExport':
          _currentSettings = _copyWith(
            messageCopy: value,
            messageForwarding: value,
            messageSharing: value,
            messageExport: value,
          );
          break;
        case 'messageDeliveryStatus':
          _currentSettings = _copyWith(messageDeliveryStatus: value);
          break;
        case 'saveMediaToGallery':
          _currentSettings = _copyWith(saveMediaToGallery: value);
          break;
      }
      _checkForChanges();
    });
  }

  GroupSharedSettings _copyWith({
    bool? screenShots,
    bool? messageCopy,
    bool? messageForwarding,
    bool? messageSharing,
    bool? messageExport,
    bool? messageDeliveryStatus,
    bool? saveMediaToGallery,
    bool? clearMessageOffscreen,
  }) {
    return GroupSharedSettings(
      screenShots: screenShots ?? _currentSettings.screenShots,
      messageCopy: messageCopy ?? _currentSettings.messageCopy,
      messageForwarding:
          messageForwarding ?? _currentSettings.messageForwarding,
      messageSharing: messageSharing ?? _currentSettings.messageSharing,
      messageExport: messageExport ?? _currentSettings.messageExport,
      messageDeliveryStatus:
          messageDeliveryStatus ?? _currentSettings.messageDeliveryStatus,
      saveMediaToGallery:
          saveMediaToGallery ?? _currentSettings.saveMediaToGallery,
      clearMessageOffscreen:
          clearMessageOffscreen ?? _currentSettings.clearMessageOffscreen,
    );
  }

  void _checkForChanges() {
    final hasChanges = _currentSettings.screenShots !=
            _originalSettings.screenShots ||
        _currentSettings.messageCopy != _originalSettings.messageCopy ||
        _currentSettings.messageForwarding !=
            _originalSettings.messageForwarding ||
        _currentSettings.messageSharing != _originalSettings.messageSharing ||
        _currentSettings.messageExport != _originalSettings.messageExport ||
        _currentSettings.messageDeliveryStatus !=
            _originalSettings.messageDeliveryStatus ||
        _currentSettings.saveMediaToGallery !=
            _originalSettings.saveMediaToGallery;

    setState(() {
      _hasChanges = hasChanges;
    });
  }

  Future<void> _requestSettingsChange() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final service = GroupSharedSettingsService();
      final myId = AuthService().getCurrentUser()?.phoneNumber;

      if (myId == null) {
        throw Exception("User not authenticated");
      }

      // Check if user is admin
      final isAdmin = widget.groupModel.groupAdmins.contains(myId);

      if (isAdmin) {
        // Apply changes immediately for admins by updating each setting individually
        for (final entry in {
          'screenShots': _currentSettings.screenShots,
          'messageCopy': _currentSettings.messageCopy,
          'messageForwarding': _currentSettings.messageForwarding,
          'messageSharing': _currentSettings.messageSharing,
          'messageExport': _currentSettings.messageExport,
          'messageDeliveryStatus': _currentSettings.messageDeliveryStatus,
          'saveMediaToGallery': _currentSettings.saveMediaToGallery,
        }.entries) {
          await service.requestSharedSettingChange(
            groupId: widget.groupModel.groupId,
            settingKey: entry.key,
            newValue: entry.value,
            context: context,
          );
        }

        // Update original settings to reflect applied state
        _originalSettings = _currentSettings;
        _checkForChanges();

        CustomSnackBar(context).show(
          message:
              AppLocalizations.of(context)!.sharedSettingsUpdatedSuccessfully,
          isError: false,
        );

        Navigator.pop(context, true); // Return true to indicate success
      } else {
        // For non-admins, send requests for each changed setting
        final changedSettings = <String, bool>{};

        if (_currentSettings.screenShots != _originalSettings.screenShots) {
          changedSettings['screenShots'] = _currentSettings.screenShots;
        }
        if (_currentSettings.messageCopy != _originalSettings.messageCopy) {
          changedSettings['messageCopy'] = _currentSettings.messageCopy;
        }
        if (_currentSettings.messageForwarding !=
            _originalSettings.messageForwarding) {
          changedSettings['messageForwarding'] =
              _currentSettings.messageForwarding;
        }
        if (_currentSettings.messageSharing !=
            _originalSettings.messageSharing) {
          changedSettings['messageSharing'] = _currentSettings.messageSharing;
        }
        if (_currentSettings.messageExport != _originalSettings.messageExport) {
          changedSettings['messageExport'] = _currentSettings.messageExport;
        }
        if (_currentSettings.messageDeliveryStatus !=
            _originalSettings.messageDeliveryStatus) {
          changedSettings['messageDeliveryStatus'] =
              _currentSettings.messageDeliveryStatus;
        }
        if (_currentSettings.saveMediaToGallery !=
            _originalSettings.saveMediaToGallery) {
          changedSettings['saveMediaToGallery'] =
              _currentSettings.saveMediaToGallery;
        }

        // Send requests for each changed setting
        for (final entry in changedSettings.entries) {
          await service.requestSharedSettingChange(
            groupId: widget.groupModel.groupId,
            settingKey: entry.key,
            newValue: entry.value,
            context: context,
          );
        }

        CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!
              .settingsChangeRequestsSentToGroupAdmins,
          isError: false,
        );

        Navigator.pop(context, true);
      }
    } catch (e) {
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.failedToUpdateSharedSettings,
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
        _currentSettings = GroupSharedSettings(
          screenShots: true,
          messageCopy: true,
          messageForwarding: true,
          messageSharing: true,
          messageExport: true,
          messageDeliveryStatus: true,
          saveMediaToGallery: true,
          clearMessageOffscreen: false,
        );
        _checkForChanges();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final myId = AuthService().getCurrentUser()?.phoneNumber;
    final isAdmin =
        myId != null && widget.groupModel.groupAdmins.contains(myId);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: CustomBackButton(),
        title: Text(
          AppLocalizations.of(context)!.groupSharedSettings,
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
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with group info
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
                      future: widget.groupModel.groupImage?.image,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return CircleAvatar(
                            radius: 24.r,
                            backgroundColor: colorScheme.primary,
                            child: Icon(
                              Icons.group,
                              color: colorScheme.onSurface,
                              size: 24.sp,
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
                          child: Icon(
                            Icons.group,
                            color: colorScheme.onSurface,
                            size: 24.sp,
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
                            widget.groupModel.groupName,
                            style: textTheme.bodyLarge?.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${widget.groupModel.members.length} ${AppLocalizations.of(context)!.member} • ${isAdmin ? AppLocalizations.of(context)!.admin : AppLocalizations.of(context)!.member}',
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

              // Admin notice for non-admins
              if (!isAdmin)
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: colorScheme.outline),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: colorScheme.primary,
                        size: 20.sp,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!
                              .youCanRequestChangesToTheseSettingsGroupAdminsWillReviewAndApproveYourRequests,
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 12.sp,
                            color: colorScheme.tertiaryFixed,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (!isAdmin) SizedBox(height: 20.h),

              // Privacy & Security Settings
              _buildSettingSection(
                context: context,
                title: AppLocalizations.of(context)!.privacySecurity,
                children: [
                  _buildToggleSetting(
                    context: context,
                    title: AppLocalizations.of(context)!.screenshots,
                    value: _currentSettings.screenShots,
                    onChanged: (value) => _updateSetting('screenShots', value),
                    description: AppLocalizations.of(context)!
                        .allowTakingScreenshotsOfThisGroupChat,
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
                              .allowCopyingMessagesFromThisGroupChat,
                        ),
                        SizedBox(height: 15.h),
                        _buildToggleSetting(
                          context: context,
                          title:
                              AppLocalizations.of(context)!.messageForwarding,
                          value: _currentSettings.messageForwarding,
                          onChanged: (value) =>
                              _updateSetting('messageForwarding', value),
                          description: AppLocalizations.of(context)!
                              .allowForwardingMessagesFromThisGroupChat,
                        ),
                        SizedBox(height: 15.h),
                        _buildToggleSetting(
                          context: context,
                          title: AppLocalizations.of(context)!.messageSharing,
                          value: _currentSettings.messageSharing,
                          onChanged: (value) =>
                              _updateSetting('messageSharing', value),
                          description: AppLocalizations.of(context)!
                              .allowSharingMessagesFromThisGroupChat,
                        ),
                        SizedBox(height: 15.h),
                        _buildToggleSetting(
                          context: context,
                          title: AppLocalizations.of(context)!.messageExport,
                          value: _currentSettings.messageExport,
                          onChanged: (value) =>
                              _updateSetting('messageExport', value),
                          description: AppLocalizations.of(context)!
                              .allowExportingMessagesFromThisGroupChat,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 15.h),
                  _buildToggleSetting(
                    context: context,
                    title: AppLocalizations.of(context)!.messageDeliveryStatus,
                    value: _currentSettings.messageDeliveryStatus,
                    onChanged: (value) =>
                        _updateSetting('messageDeliveryStatus', value),
                    description: AppLocalizations.of(context)!
                        .showMessageDeliveryStatusInThisGroupChat,
                  ),
                  SizedBox(height: 15.h),
                  _buildToggleSetting(
                    context: context,
                    title: AppLocalizations.of(context)!.saveMediaToGallery,
                    value: _currentSettings.saveMediaToGallery,
                    onChanged: (value) =>
                        _updateSetting('saveMediaToGallery', value),
                    description: AppLocalizations.of(context)!
                        .allowSavingMediaFromThisGroupChatToGallery,
                  ),
                ],
              ),
              SizedBox(height: 30.h),

              // Action Button
              if (_hasChanges)
                CustomMainButton(
                  buttonText: _isLoading
                      ? (isAdmin
                          ? AppLocalizations.of(context)!.updating
                          : AppLocalizations.of(context)!.sendingRequests)
                      : (isAdmin
                          ? AppLocalizations.of(context)!.updateSettings
                          : AppLocalizations.of(context)!.requestChanges),
                  onPressed: _isLoading ? null : _requestSettingsChange,
                ),
            ],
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
}
