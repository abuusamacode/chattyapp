import 'package:chattik/app_data/resources/resource.dart';
import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/global_widgets/form_field/custom_form_field.dart';
import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/global_widgets/switch/custom_switch.dart';
import 'package:chattik/global_widgets/popup_menu/custom_popup_menu.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/calls/provider/production_call_provider.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:chattik/screens/drawer/manage_groups/widgets/custom_cover_avatar.dart';
import 'package:chattik/screens/drawer/manage_groups/provider/group_info_permissions_provider.dart';
import 'package:chattik/screens/drawer/manage_groups/provider/group_shared_settings_provider.dart';
import 'package:chattik/screens/drawer/manage_groups/provider/group_custom_settings_provider.dart';
import 'dart:async';
import 'package:chattik/screens/drawer/manage_groups/widgets/group_wallpaper_selection_screen.dart';
import 'package:chattik/screens/drawer/manage_groups/screens/edit_group_profile_screen.dart';
import 'package:chattik/screens/drawer/manage_groups/screens/group_shared_settings_screen.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/chat_profile/chat_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/app_data/service/network/network_status_provider.dart';

import '../../../dashboard/calls/model/call_logs_model.dart' show CallType;
import 'package:chattik/screens/dashboard/chats/chat/media_links_docs/media_links_docs_screen.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/app_data/service/report/report_service.dart';

class GroupInfoScreen extends ConsumerStatefulWidget {
  final GroupChatModel groupModel;
  const GroupInfoScreen({super.key, required this.groupModel});

  @override
  ConsumerState<GroupInfoScreen> createState() => _GroupInfoScreenState();
}

class _GroupInfoScreenState extends ConsumerState<GroupInfoScreen> {
  late final StateNotifierProvider<GroupInfoPermissionsNotifier,
      GroupPermissionsState> _permissionsProvider;
  late final StateNotifierProvider<GroupSharedSettingsNotifier,
      GroupSharedSettingsState> _sharedSettingsProvider;

  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  List<ContactUserModel> _filteredMembers = [];

  @override
  void initState() {
    super.initState();
    // Initialize the permissions provider with current group permissions
    _permissionsProvider = groupInfoPermissionsProvider((
      groupId: widget.groupModel.groupId,
      initialPermissions: widget.groupModel.permissions,
    ));

    // Initialize the shared settings provider
    _sharedSettingsProvider = groupSharedSettingsProvider((
      groupId: widget.groupModel.groupId,
      initialSettings: widget.groupModel.sharedSettings,
    ));

    // Initialize filtered members with all members
    _filteredMembers = List.from(widget.groupModel.members);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() {
        if (value.trim().isEmpty) {
          _filteredMembers = List.from(widget.groupModel.members);
        } else {
          _filteredMembers = widget.groupModel.members
              .where((member) =>
                  member.name.name.toLowerCase().contains(value.toLowerCase()))
              .toList();
        }
      });
    });
  }

  /// Show report dialog and report group messages (last 10) to Firestore.
  void _showReportGroupDialog() {
    final reasons = ['Spam', 'Harassment', 'Inappropriate', 'Other'];
    String? selectedReason = reasons.first;
    final otherController = TextEditingController();
    bool agreed = false;
    final reporterId = AuthService().getCurrentUser()!.phoneNumber!;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          title: Text('Report Group'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...reasons.map((r) => RadioListTile<String>(
                      title: Text(r),
                      value: r,
                      groupValue: selectedReason,
                      onChanged: (v) => setState(() => selectedReason = v),
                    )),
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
                        onChanged: (v) => setState(() => agreed = v ?? false)),
                    Expanded(
                        child: Text(
                            'I confirm that this report is truthful and I understand the consequences of false reports.'))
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
                  ReportService.reportGroup(
                    groupId: widget.groupModel.groupId,
                    reporterId: reporterId,
                    reason: reason,
                    details: details,
                    onSuccess: () {
                      CustomSnackBar(context).show(
                          message: 'Group reported successfully',
                          isError: false);
                    },
                    onError: (error) {
                      CustomSnackBar(context).show(
                          message: 'Failed to report group', isError: true);
                    },
                  );
                },
                child: Text('Report'))
          ],
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final myId = AuthService().getCurrentUser()!.phoneNumber!;
    final isAdmin = widget.groupModel.groupAdmins.contains(myId);

    // Watch the permissions provider for real-time updates
    final permissionsState = ref.watch(_permissionsProvider);
    final permissionsNotifier = ref.read(_permissionsProvider.notifier);

    // Watch the shared settings provider for real-time updates
    final sharedSettingsState = ref.watch(_sharedSettingsProvider);
    final sharedSettingsNotifier = ref.read(_sharedSettingsProvider.notifier);

    // Listen for permission update errors
    ref.listen(_permissionsProvider, (previous, current) {
      if (current.error != null) {
        CustomSnackBar(context).show(
          message: current.error!,
          isError: true,
        );
        // Clear the error after showing
        permissionsNotifier.clearError();
      }
    });

    // Listen for shared settings update errors
    ref.listen(_sharedSettingsProvider, (previous, current) {
      if (current.error != null) {
        CustomSnackBar(context).show(
          message: current.error!,
          isError: true,
        );
        // Clear the error after showing
        sharedSettingsNotifier.clearError();
      }
    });

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: CustomBackButton(),
        title: Text(AppLocalizations.of(context)!.groupInfo,
            style: textTheme.bodyLarge?.copyWith(
              fontSize: 20.sp,
            )),
        actions: [
          // Add edit button for admins
          if (isAdmin)
            IconButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditGroupProfileScreen(
                      groupModel: widget.groupModel,
                    ),
                  ),
                );

                // Refresh the screen if profile was updated
                if (result == true) {
                  setState(() {
                    // Trigger a rebuild to reflect changes
                  });
                }
              },
              icon: Icon(Icons.edit, color: colorScheme.primary),
              tooltip: AppLocalizations.of(context)!.editGroupProfile,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomGroupAvatar(
                height: 228.0,
                coverImage: widget.groupModel.groupCover?.image,
                groupImage: widget.groupModel.groupImage?.image,
                groupName: widget.groupModel.groupName,
                memberCount: widget.groupModel.members.length.toString(),
              ),
              SizedBox(height: 130.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  widget.groupModel.groupDescription ??
                      AppLocalizations.of(context)!.noDescription,
                  style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
                ),
              ),
              SizedBox(height: 20.h),
              Row(
                children: [
                  Expanded(
                      child: _squareIconTile(
                          context: context,
                          onTap: () {
                            if (isAdmin) {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.addMembersScreen,
                                arguments: widget.groupModel,
                              );
                            } else {
                              CustomSnackBar(context).show(
                                message: AppLocalizations.of(context)!
                                    .onlyAdminsCanAddMembers,
                                isError: true,
                              );
                            }
                          },
                          icon: R.images.addMemberIcon,
                          title: AppLocalizations.of(context)!.addMember)),
                  SizedBox(width: 10.w),
                  Expanded(
                      child: _squareIconTile(
                          context: context,
                          onTap: () async {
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

                            if (widget.groupModel.permissions.allowVideoCalls ==
                                    'Admin' &&
                                !isAdmin) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(AppLocalizations.of(context)!
                                        .onlyAdminsCanStartVoiceCalls)),
                              );
                              return;
                            }

                            await ref
                                .read(unifiedCallStateNotifierProvider.notifier)
                                .initiateGroupCall(
                                  groupModel: widget.groupModel,
                                  callType: CallType.voice,
                                );
                          },
                          icon: R.images.voiceCallIcon,
                          title: AppLocalizations.of(context)!.audio)),
                  SizedBox(width: 10.w),
                  Expanded(
                      child: _squareIconTile(
                          context: context,
                          onTap: () async {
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

                            if (widget.groupModel.permissions.allowVideoCalls ==
                                    'Admin' &&
                                !isAdmin) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(AppLocalizations.of(context)!
                                        .onlyAdminsCanStartVideoCalls)),
                              );
                              return;
                            }

                            await ref
                                .read(unifiedCallStateNotifierProvider.notifier)
                                .initiateGroupCall(
                                  groupModel: widget.groupModel,
                                  callType: CallType.video,
                                );
                          },
                          icon: R.images.videoCallIcon,
                          title: "Video")),
                ],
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
                          chatId: widget.groupModel.groupId,
                          isGroup: true,
                          chatTitle: widget.groupModel.groupName,
                        ),
                      ),
                    );
                  }),
              SizedBox(height: 15.h),
              // Members section
              Container(
                padding: EdgeInsets.only(top: 16.h),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: colorScheme.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with Add Members button for admins
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${AppLocalizations.of(context)!.members} (${widget.groupModel.members.length})',
                            style: textTheme.bodyLarge?.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (isAdmin)
                            TextButton.icon(
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.addMembersScreen,
                                  arguments: widget.groupModel,
                                );
                              },
                              icon: Icon(
                                Icons.person_add,
                                size: 18.sp,
                                color: colorScheme.primary,
                              ),
                              label: Text(
                                AppLocalizations.of(context)!.addMembers,
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: 14.sp,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),
                    // Search field
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: CustomFormField(
                        controller: _searchController,
                        hintText: AppLocalizations.of(context)!.searchMembers,
                        suffixIcon:
                            Icon(Icons.search, color: colorScheme.primary),
                        showSuffixIcon: true,
                        onChanged: _onSearchChanged,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    ...(() {
                      // Separate admins and regular members from filtered list
                      final admins = _filteredMembers
                          .where((member) => widget.groupModel.groupAdmins
                              .contains(member.phone.completePhoneNo))
                          .toList();
                      final regularMembers = _filteredMembers
                          .where((member) => !widget.groupModel.groupAdmins
                              .contains(member.phone.completePhoneNo))
                          .toList();

                      // Combine admins first, then regular members
                      final sortedMembers = [...admins, ...regularMembers];

                      // Show all filtered members (or first 6 if no search)
                      final membersToShow =
                          _searchController.text.trim().isEmpty
                              ? sortedMembers.take(6).toList()
                              : sortedMembers;

                      return membersToShow.map((member) {
                        final isAdmin = widget.groupModel.groupAdmins
                            .contains(member.phone.completePhoneNo);

                        return ListTile(
                          onTap: () => _viewMemberProfile(member),
                          leading: InkWell(
                            onTap: () => _viewMemberProfile(member),
                            borderRadius: BorderRadius.circular(50),
                            child: CustomProfileAvatar(
                              image: member.profileImage?.image,
                              privacy: member.profileImage?.privacy,
                              size: 50.h,
                              name: member.name.name,
                              username: member.username,
                              namePrivacy: member.name.privacy,
                            ),
                          ),
                          title: InkWell(
                            onTap: () => _viewMemberProfile(member),
                            child: Text(
                              member.name.privacy != PrivacyLevel.private
                                  ? member.name.name
                                  : '@${member.username}',
                              style: textTheme.bodyMedium
                                  ?.copyWith(fontSize: 14.sp),
                            ),
                          ),
                          trailing: isAdmin
                              ? Container(
                                  decoration: BoxDecoration(
                                    color: colorScheme.secondaryContainer,
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8.w, vertical: 4.h),
                                  child: Text(
                                    AppLocalizations.of(context)!.admin,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 12.sp,
                                      color: colorScheme.primary,
                                    ),
                                  ))
                              : (!isAdmin &&
                                      member.phone.completePhoneNo != myId)
                                  ? CustomPopupMenu(
                                      choices: [
                                          AppLocalizations.of(context)!
                                              .removeMember,
                                          AppLocalizations.of(context)!
                                              .makeAdmin
                                        ],
                                      onSelected: (choice) {
                                        if (choice ==
                                            AppLocalizations.of(context)!
                                                .removeMember) {
                                          _removeMemberFromGroup(member);
                                        }
                                        if (choice ==
                                            AppLocalizations.of(context)!
                                                .makeAdmin) {
                                          _makeMemberAdmin(member);
                                        }
                                      })
                                  : null,
                        );
                      });
                    })(),
                    // Show "View All" button only if there are more than 6 members and no search
                    if (widget.groupModel.members.length > 6 &&
                        _searchController.text.trim().isEmpty)
                      Container(
                        alignment: Alignment.center,
                        child: TextButton(
                          onPressed: () {
                            // Navigate to all members screen
                          },
                          style: TextButton.styleFrom(
                            textStyle: textTheme.bodySmall?.copyWith(
                              fontSize: 14.sp,
                            ),
                          ),
                          child: Text(AppLocalizations.of(context)!.viewAll),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 15.h),

              // Group Permissions Settings (Admin only)
              if (isAdmin) ...[
                _groupPermissionsSettingsTile(
                  context: context,
                  permissions: permissionsState.permissions,
                  isLoading: permissionsState.isLoading,
                  onPermissionChanged: permissionsNotifier.updatePermission,
                  onBooleanPermissionChanged:
                      permissionsNotifier.updateBooleanPermission,
                ),
                SizedBox(height: 15.h),
              ],

              // Group Shared Settings with admin approval workflow
              _groupSharedSettingsTile(
                context: context,
                sharedSettings: sharedSettingsState.sharedSettings,
                isLoading: sharedSettingsState.isLoading,
                onSharedSettingChanged:
                    sharedSettingsNotifier.requestSettingChange,
              ),
              SizedBox(height: 15.h),

              // Group Custom Settings
              _groupCustomSettingsTile(
                context: context,
                customSettings: widget.groupModel.customSettings,
              ),
              SizedBox(height: 40.h),
              // Leave and Report Group Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: CustomMainButton(
                      buttonColor: colorScheme.error.withValues(alpha: 0.3),
                      textColor: colorScheme.error,
                      buttonText: "",
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout,
                              color: colorScheme.error, size: 20.sp),
                          SizedBox(width: 5.w),
                          Text(AppLocalizations.of(context)!.leaveGroup,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 14.sp,
                                color: colorScheme.error,
                              )),
                        ],
                      ),
                      onPressed: () {
                        // Handle leave group action with admin validation
                        _handleLeaveGroup();
                      },
                    ),
                  ),
                  SizedBox(width: 15.w),
                  Expanded(
                    child: CustomMainButton(
                      buttonColor: Color(0xFFFFE2B9).withValues(alpha: 0.3),
                      textColor: Color(0xFFFFE2B9),
                      buttonText: "",
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.report,
                              color: Color(0xFFFFE2B9), size: 20.sp),
                          SizedBox(width: 5.w),
                          Text(AppLocalizations.of(context)!.reportGroup,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 14.sp,
                                color: Color(0xFFFFE2B9),
                              )),
                        ],
                      ),
                      onPressed: () {
                        // Handle report group action
                        _showReportGroupDialog();
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
            ],
          ),
        ),
      ),
    );
  }

  /// Navigate to member profile view
  void _viewMemberProfile(ContactUserModel member) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatProfileScreen(
          contactDetail: member,
        ),
      ),
    );
  }

  /// Handle removing a member from the group (admin only)
  void _removeMemberFromGroup(ContactUserModel member) {
    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.removeMember),
          content: Text(
            '${AppLocalizations.of(context)!.areYouSureYouWantToRemove} ${member.name.name} ${AppLocalizations.of(context)!.fromTheGroup}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () {
                Navigator.of(context).pop();
                _performMemberRemoval(member);
              },
              child: Text(AppLocalizations.of(context)!.remove),
            ),
          ],
        );
      },
    );
  }

  /// Perform the actual member removal
  void _performMemberRemoval(ContactUserModel member) {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: CircularProgressIndicator(),
      ),
    );

    GroupChatService().removeMemberFromGroup(
      groupId: widget.groupModel.groupId,
      memberPhone: member.phone.completePhoneNo,
      onSuccess: () {
        Navigator.of(context).pop(); // Close loading dialog

        // Send notification message
        GroupChatService().sendGroupMessage(
          groupId: widget.groupModel.groupId,
          message:
              "${AppLocalizations.of(context)!.removed} ${member.name.name} ${AppLocalizations.of(context)!.fromGroup}",
          type: MessageType.chatNotification.toShortString(),
          ref: ref,
          onFailed: (error) {
            print("Failed to send removal notification: $error");
          },
        );

        CustomSnackBar(context).show(
          message:
              "${member.name.name} ${AppLocalizations.of(context)!.hasBeenRemovedFromTheGroup}",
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

  /// Handle making a member an admin (admin only)
  void _makeMemberAdmin(ContactUserModel member) {
    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.makeAdmin),
          content: Text(
            '${AppLocalizations.of(context)!.areYouSureYouWantToMake} ${member.name.name} ${AppLocalizations.of(context)!.anAdmin}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
              ),
              onPressed: () {
                Navigator.of(context).pop();
                _performMakeAdmin(member);
              },
              child: Text(AppLocalizations.of(context)!.makeAdmin),
            ),
          ],
        );
      },
    );
  }

  /// Perform the actual admin promotion
  void _performMakeAdmin(ContactUserModel member) {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: CircularProgressIndicator(),
      ),
    );

    GroupChatService().makeMemberAdmin(
      groupId: widget.groupModel.groupId,
      memberPhone: member.phone.completePhoneNo,
      onSuccess: () {
        Navigator.of(context).pop(); // Close loading dialog

        // Send notification message
        GroupChatService().sendGroupMessage(
          groupId: widget.groupModel.groupId,
          message:
              "${AppLocalizations.of(context)!.made} ${member.name.name} ${AppLocalizations.of(context)!.anAdmin}",
          type: MessageType.chatNotification.toShortString(),
          ref: ref,
          onFailed: (error) {
            print("Failed to send admin promotion notification: $error");
          },
        );

        CustomSnackBar(context).show(
          message:
              "${member.name.name} ${AppLocalizations.of(context)!.isNowAnAdmin}",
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

  Widget _verticalTile(
      {required BuildContext context,
      required String image,
      required String title,
      String? subtitle,
      Function()? onTap}) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 23.h),
        decoration: BoxDecoration(
          color: colorScheme.surface,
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
                Image.asset(
                  image,
                  height: 36.h,
                  width: 36.w,
                ),
                SizedBox(width: 14.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 14.sp,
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
              color: colorScheme.secondaryFixed,
            ),
          ],
        ),
      ),
    );
  }

  Widget _groupPermissionsSettingsTile({
    required BuildContext context,
    required GroupPermissionsSettings permissions,
    required bool isLoading,
    required Future<void> Function(String key, String value)
        onPermissionChanged,
    required Future<void> Function(String key, bool value)
        onBooleanPermissionChanged,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(AppLocalizations.of(context)!.groupPermissions,
                style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp)),
            if (isLoading) ...[
              SizedBox(width: 10.w),
              SizedBox(
                width: 16.w,
                height: 16.h,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ],
        ),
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
              _permissionDropdown(
                context: context,
                title: AppLocalizations.of(context)!.allowMessages,
                value: permissions.allowMessages,
                choices: ["Admin", "Everyone"],
                onSelected: (value) =>
                    onPermissionChanged('allowMessages', value),
              ),
              SizedBox(height: 15.h),
              _permissionDropdown(
                context: context,
                title: AppLocalizations.of(context)!.allowAudioCalls,
                value: permissions.allowAudioCalls,
                choices: ["Admin", "Everyone"],
                onSelected: (value) =>
                    onPermissionChanged('allowAudioCalls', value),
              ),
              SizedBox(height: 15.h),
              _permissionDropdown(
                context: context,
                title: AppLocalizations.of(context)!.allowVideoCalls,
                value: permissions.allowVideoCalls,
                choices: ["Admin", "Everyone"],
                onSelected: (value) =>
                    onPermissionChanged('allowVideoCalls', value),
              ),
              SizedBox(height: 15.h),
              _permissionDropdown(
                context: context,
                title: AppLocalizations.of(context)!.fileSharing,
                value: permissions.fileSharing,
                choices: ["Admin", "Everyone"],
                onSelected: (value) =>
                    onPermissionChanged('fileSharing', value),
              ),
              SizedBox(height: 15.h),
              _permissionDropdown(
                context: context,
                title: AppLocalizations.of(context)!.allowLinks,
                value: permissions.allowLinks,
                choices: ["Admin", "Everyone"],
                onSelected: (value) => onPermissionChanged('allowLinks', value),
              ),
              SizedBox(height: 15.h),
              _permissionDropdown(
                context: context,
                title: AppLocalizations.of(context)!.sendGroupInvitation,
                value: permissions.sendGroupInvitation,
                choices: ["Admin", "Everyone"],
                onSelected: (value) =>
                    onPermissionChanged('sendGroupInvitation', value),
              ),
              SizedBox(height: 15.h),
              _permissionDropdown(
                context: context,
                title: AppLocalizations.of(context)!.deleteSeenMessages,
                value: permissions.deleteSeenMessages,
                choices: ["Instant", "1hr", "24hr", "7days", "1month", "never"],
                onSelected: (value) =>
                    onPermissionChanged('deleteSeenMessages', value),
              ),
              SizedBox(height: 15.h),
              _permissionDropdown(
                context: context,
                title: AppLocalizations.of(context)!.deleteUnsentMessages,
                value: permissions.deleteUnSendMessages,
                choices: ["24hr", "7days", "90days", "never"],
                onSelected: (value) =>
                    onPermissionChanged('deleteUnSendMessages', value),
              ),
              SizedBox(height: 15.h),
              _permissionDropdown(
                context: context,
                title: AppLocalizations.of(context)!.messageDisappearing,
                value: permissions.messageDisappearing,
                choices: ["24hr", "7days", "90days", "never"],
                onSelected: (value) =>
                    onPermissionChanged('messageDisappearing', value),
              ),
              SizedBox(height: 15.h),
              _toggle(
                context: context,
                title: AppLocalizations.of(context)!.clearMessagesOffScreen,
                value: permissions.clearMessageOnScreenOff,
                onTap: () => onBooleanPermissionChanged(
                    'clearMessageOnScreenOff',
                    !permissions.clearMessageOnScreenOff),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _groupSharedSettingsTile({
    required BuildContext context,
    required GroupSharedSettings sharedSettings,
    required bool isLoading,
    required Future<void> Function({
      required String settingKey,
      required bool newValue,
      required BuildContext context,
    }) onSharedSettingChanged,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppLocalizations.of(context)!.groupSharedSettings,
                style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp)),
            if (isLoading) ...[
              SizedBox(width: 10.w),
              SizedBox(
                width: 16.w,
                height: 16.h,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colorScheme.primary,
                ),
              ),
            ] else ...[
              TextButton(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GroupSharedSettingsScreen(
                        groupModel: widget.groupModel,
                      ),
                    ),
                  );
                  if (result == true) {
                    // Refresh the screen if settings were updated
                    setState(() {});
                  }
                },
                child: Text(AppLocalizations.of(context)!.manage),
              )
            ],
          ],
        ),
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
              _toggle(
                context: context,
                title: AppLocalizations.of(context)!.screenshots,
                value: sharedSettings.screenShots,
                onTap: () => onSharedSettingChanged(
                  settingKey: 'screenShots',
                  newValue: !sharedSettings.screenShots,
                  context: context,
                ),
              ),
              SizedBox(height: 15.h),
              _toggle(
                context: context,
                title: AppLocalizations.of(context)!.messageCopy,
                value: sharedSettings.messageCopy,
                onTap: () => onSharedSettingChanged(
                  settingKey: 'messageCopy',
                  newValue: !sharedSettings.messageCopy,
                  context: context,
                ),
              ),
              SizedBox(height: 15.h),
              _toggle(
                context: context,
                title: AppLocalizations.of(context)!.messageForwarding,
                value: sharedSettings.messageForwarding,
                onTap: () => onSharedSettingChanged(
                  settingKey: 'messageForwarding',
                  newValue: !sharedSettings.messageForwarding,
                  context: context,
                ),
              ),
              SizedBox(height: 15.h),
              _toggle(
                context: context,
                title: AppLocalizations.of(context)!.messageSharing,
                value: sharedSettings.messageSharing,
                onTap: () => onSharedSettingChanged(
                  settingKey: 'messageSharing',
                  newValue: !sharedSettings.messageSharing,
                  context: context,
                ),
              ),
              SizedBox(height: 15.h),
              _toggle(
                context: context,
                title: AppLocalizations.of(context)!.messageExport,
                value: sharedSettings.messageExport,
                onTap: () => onSharedSettingChanged(
                  settingKey: 'messageExport',
                  newValue: !sharedSettings.messageExport,
                  context: context,
                ),
              ),
              SizedBox(height: 15.h),
              _toggle(
                context: context,
                title: AppLocalizations.of(context)!.messageDeliveryStatus,
                value: sharedSettings.messageDeliveryStatus,
                onTap: () => onSharedSettingChanged(
                  settingKey: 'messageDeliveryStatus',
                  newValue: !sharedSettings.messageDeliveryStatus,
                  context: context,
                ),
              ),
              SizedBox(height: 15.h),
              _toggle(
                context: context,
                title: AppLocalizations.of(context)!.saveMediaToGallery,
                value: sharedSettings.saveMediaToGallery,
                onTap: () => onSharedSettingChanged(
                  settingKey: 'saveMediaToGallery',
                  newValue: !sharedSettings.saveMediaToGallery,
                  context: context,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _groupCustomSettingsTile({
    required BuildContext context,
    required CustomGroupSettings customSettings,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    // Initialize and watch the custom settings provider
    final customSettingsProvider = groupCustomSettingsProvider((
      groupId: widget.groupModel.groupId,
      initialSettings: customSettings,
    ));

    final customSettingsState = ref.watch(customSettingsProvider);
    final customSettingsNotifier = ref.read(customSettingsProvider.notifier);

    // Listen for custom settings update errors
    ref.listen(customSettingsProvider, (previous, current) {
      if (current.error != null) {
        CustomSnackBar(context).show(
          message: current.error!,
          isError: true,
        );
        customSettingsNotifier.clearError();
      }
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(AppLocalizations.of(context)!.customGroupSettings,
                style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp)),
            if (customSettingsState.isLoading) ...[
              SizedBox(width: 10.w),
              SizedBox(
                width: 16.w,
                height: 16.h,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ],
        ),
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
                          builder: (context) => GroupWallpaperSelectionScreen(
                            currentWallpaper:
                                customSettingsState.customSettings.wallpaper,
                            onWallpaperSelected: (newWallpaper) {
                              // Update both the provider and immediate UI feedback
                              customSettingsNotifier
                                  .updateWallpaper(newWallpaper);
                              ref
                                  .read(groupChatWallpaperProvider.notifier)
                                  .updateWallpaper(
                                      widget.groupModel.groupId, newWallpaper);
                            },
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
              SizedBox(height: 15.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context)!.fontSize,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp)),
                  CustomPopupMenu(
                    choices: ["12", "14", "16", "18", "20"],
                    onSelected: (value) {
                      final fontSize = int.tryParse(value) ?? 14;
                      // Update both the provider and immediate UI feedback
                      customSettingsNotifier.updateFontSize(fontSize);
                      ref
                          .read(groupChatFontSizeProvider.notifier)
                          .updateFontSize(widget.groupModel.groupId, fontSize);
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
                              "${customSettingsState.customSettings.fontSize}px",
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
              _toggle(
                context: context,
                title: AppLocalizations.of(context)!.muteVoiceCalls,
                value: customSettingsState.customSettings.muteVoiceCalls,
                onTap: () {
                  customSettingsNotifier.updateMuteSettings(
                    muteVoiceCalls:
                        !customSettingsState.customSettings.muteVoiceCalls,
                  );
                },
              ),
              SizedBox(height: 15.h),
              _toggle(
                context: context,
                title: AppLocalizations.of(context)!.muteVideoCalls,
                value: customSettingsState.customSettings.muteVideoCalls,
                onTap: () {
                  customSettingsNotifier.updateMuteSettings(
                    muteVideoCalls:
                        !customSettingsState.customSettings.muteVideoCalls,
                  );
                },
              ),
              SizedBox(height: 15.h),
              _toggle(
                context: context,
                title: AppLocalizations.of(context)!.muteMessages,
                value: customSettingsState.customSettings.muteMessages,
                onTap: () {
                  customSettingsNotifier.updateMuteSettings(
                    muteMessages:
                        !customSettingsState.customSettings.muteMessages,
                  );

                  // Also update the immediate mute provider for UI feedback
                  ref.read(groupChatMuteProvider.notifier).updateMuteSettings(
                        widget.groupModel.groupId,
                        GroupMuteSettings(
                          muteMessages:
                              !customSettingsState.customSettings.muteMessages,
                          muteVoiceCalls:
                              customSettingsState.customSettings.muteVoiceCalls,
                          muteVideoCalls:
                              customSettingsState.customSettings.muteVideoCalls,
                        ),
                      );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _permissionDropdown({
    required BuildContext context,
    required String title,
    required String value,
    required List<String> choices,
    required Future<void> Function(String) onSelected,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp)),
        CustomPopupMenu(
          choices: choices,
          onSelected: onSelected,
          icon: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.w),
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
                    value,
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
    );
  }

  Widget _toggle({
    required BuildContext context,
    required String title,
    required bool value,
    required Function()? onTap,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp)),
        CustomSwitch(value: value, onTap: onTap),
      ],
    );
  }

  /// Handle leaving the group with admin validation
  void _handleLeaveGroup() {
    // Admins cannot leave the group directly
    if (widget.groupModel.groupAdmins.length == 1 &&
        widget.groupModel.groupAdmins
            .contains(AuthService().getCurrentUser()!.phoneNumber!)) {
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!
            .asTheOnlyAdminYouCannotLeaveTheGroupPleaseAppointANewAdminFirst,
        isError: true,
      );
      return;
    }

    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.leaveGroup),
          content: Text(
            AppLocalizations.of(context)!.areYouSureYouWantToLeaveTheGroup,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () {
                Navigator.of(context).pop();
                performLeaveGroup();
              },
              child: Text(AppLocalizations.of(context)!.leave),
            ),
          ],
        );
      },
    );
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
      groupId: widget.groupModel.groupId,
      onSuccess: () {
        Navigator.of(context).pop(); // Close loading dialog

        // Send notification message
        GroupChatService().sendGroupMessage(
          groupId: widget.groupModel.groupId,
          message: AppLocalizations.of(context)!.leftTheGroup,
          type: MessageType.chatNotification.toShortString(),
          ref: ref,
          onFailed: (error) {
            print("Failed to send leave notification: $error");
          },
        );

        CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!.youHaveLeftTheGroup,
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
}
