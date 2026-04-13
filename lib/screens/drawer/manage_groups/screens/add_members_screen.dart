import 'dart:async';

import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/drawer/manage_groups/provider/add_members_provider.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app_data/resources/resource.dart';
import '../../../../global_widgets/buttons/custom_back_button.dart';
import '../../../../global_widgets/buttons/custom_outline_button.dart';
import '../../../../global_widgets/form_field/custom_form_field.dart';
import '../../../../global_widgets/loading_indicator/loading_indicator_dialog.dart';
import '../../../../global_widgets/shimmer/contact_tile_shimmer.dart';
import '../../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../../../global_widgets/profile_avatar/custom_profile_avatar.dart';
import '../../../auth/service/auth_service.dart';
import '../../manage_contacts/provider/my_contacts_stream_provider.dart';
import '../../manage_contacts/provider/search_my_contacts_stream_provider.dart';
import '../../../../app_data/model/user_custom_variables.dart';

class AddMembersScreen extends ConsumerStatefulWidget {
  final GroupChatModel groupModel;

  const AddMembersScreen({super.key, required this.groupModel});

  @override
  ConsumerState<AddMembersScreen> createState() => _AddMembersScreenState();
}

class _AddMembersScreenState extends ConsumerState<AddMembersScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  final List<String> _excludeContactIds = [];

  @override
  void initState() {
    super.initState();
    // Exclude current group members from the contact list
    _excludeContactIds.addAll(
      widget.groupModel.members.map((member) => member.phone.completePhoneNo),
    );
    // Also exclude current user
    _excludeContactIds.add(AuthService().getCurrentUser()!.phoneNumber!);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Use the updated providers with record syntax for parameters
    final searchContactsAsync = ref.watch(_searchController.text.trim().isEmpty
        ? myContactsStreamProvider((
            myId: AuthService().getCurrentUser()!.phoneNumber!,
            excludeIds: _excludeContactIds,
          ))
        : searchMyContactsStreamProvider((
            query: _searchController.text.trim(),
            myId: AuthService().getCurrentUser()!.phoneNumber!,
            excludeIds: _excludeContactIds,
          )));

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        ref.read(addMembersProvider.notifier).clearSelection();
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          leading: CustomBackButton(),
          title: Text(
            AppLocalizations.of(context)!.addMembers,
            style: textTheme.bodyLarge?.copyWith(
              fontSize: 20.sp,
            ),
          ),
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 30.h),

              // Group Info Card
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: R.decorations.getContainerBoxDecoration(
                  buildContext: context,
                  color: colorScheme.surface,
                ),
                child: Row(
                  children: [
                    CustomProfileAvatar(
                      image: widget.groupModel.groupImage?.image,
                      privacy: widget.groupModel.groupImage?.privacy,
                      size: 50.h,
                      name: widget.groupModel.groupName,
                      username: widget.groupModel.groupName,
                    ),
                    SizedBox(width: 12.w),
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
                          SizedBox(height: 4.h),
                          Text(
                            '${widget.groupModel.members.length} ${AppLocalizations.of(context)!.members}',
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 14.sp,
                              color: colorScheme.tertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20.h),

              // Search Field
              CustomFormField(
                keyboardType: TextInputType.text,
                controller: _searchController,
                showSuffixIcon: true,
                hintText: AppLocalizations.of(context)!.searchContactsToInvite,
                onChanged: _onSearchChanged,
              ),

              SizedBox(height: 15.h),

              // Selected Contacts Count
              Row(
                children: [
                  Icon(
                    Icons.people,
                    size: 20.sp,
                    color: colorScheme.primary,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    '${AppLocalizations.of(context)!.selected} ${ref.watch(addMembersProvider).length} ${AppLocalizations.of(context)!.contacts}',
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 15.h),

              // Contacts List
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: R.decorations.getContainerBoxDecoration(
                    buildContext: context,
                    color: colorScheme.surface,
                  ),
                  child: searchContactsAsync.when(
                    data: (contacts) {
                      if (contacts.isEmpty) {
                        return Center(
                          child: Text(
                            _searchController.text.trim().isEmpty
                                ? AppLocalizations.of(context)!
                                    .noContactsAvailableToAdd
                                : '${AppLocalizations.of(context)!.noContactsFoundFor}"${_searchController.text.trim()}"',
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 16.sp,
                              color: colorScheme.tertiary,
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: contacts.length,
                        itemBuilder: (context, index) {
                          final contact = contacts[index];
                          final isSelected = ref
                              .watch(addMembersProvider.notifier)
                              .isSelected(contact);

                          return InkWell(
                            onTap: () {
                              ref
                                  .read(addMembersProvider.notifier)
                                  .toggleContact(contact);
                            },
                            borderRadius: BorderRadius.circular(5.r),
                            child: Container(
                              margin: EdgeInsets.only(bottom: 10.h),
                              padding: EdgeInsets.only(
                                  left: 15.w,
                                  top: 5.h,
                                  right: 10.w,
                                  bottom: 5.h),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? colorScheme.primaryContainer
                                        .withValues(alpha: 0.3)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(5.r),
                                border: Border.all(
                                  color: isSelected
                                      ? colorScheme.primaryContainer
                                          .withValues(alpha: 0.3)
                                      : Colors.transparent,
                                  width: 1.w,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        CustomProfileAvatar(
                                          iconPadding: 10,
                                          size: 40,
                                          image: contact.profileImage?.image,
                                          privacy:
                                              contact.profileImage?.privacy,
                                          name: contact.name.name,
                                          username: contact.username,
                                          namePrivacy: contact.name.privacy,
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                contact.name.privacy !=
                                                        PrivacyLevel.private
                                                    ? contact.name.name
                                                    : '@${contact.username}',
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              SizedBox(height: 2.h),
                                              if (contact.name.privacy !=
                                                  PrivacyLevel.private)
                                                Text(
                                                  "@${contact.username}",
                                                  style: textTheme.bodySmall
                                                      ?.copyWith(
                                                    fontSize: 12.sp,
                                                    color: colorScheme.tertiary,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 24.w,
                                    height: 24.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected
                                          ? colorScheme.primary
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: isSelected
                                            ? colorScheme.primary
                                            : colorScheme.outline,
                                        width: 2.w,
                                      ),
                                    ),
                                    child: isSelected
                                        ? Icon(
                                            Icons.check,
                                            size: 16.sp,
                                            color: colorScheme.onPrimary,
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                    loading: () => Column(
                      children: [
                        ContactTileShimmer(),
                        SizedBox(height: 10.h),
                        ContactTileShimmer(),
                        SizedBox(height: 10.h),
                        ContactTileShimmer(),
                      ],
                    ),
                    error: (error, stack) => Center(
                      child: Text(
                        AppLocalizations.of(context)!.errorLoadingContacts,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 16.sp,
                          color: colorScheme.error,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 20.h),

              // Add Members Button
              SizedBox(
                width: double.infinity,
                child: CustomOutlineButton(
                  onTap: () async {
                    final selectedContacts = ref.read(addMembersProvider);

                    if (selectedContacts.isEmpty) {
                      CustomSnackBar(context).show(
                        message: AppLocalizations.of(context)!
                            .pleaseSelectAtLeastOneContactToInvite,
                      );
                      return;
                    }

                    LoadingIndicatorDialog(context).show();

                    // Add members using bulk method
                    final memberPhones = selectedContacts
                        .map((contact) => contact.phone.completePhoneNo)
                        .toList();

                    await GroupChatService().addMembersToGroup(
                      groupId: widget.groupModel.groupId,
                      memberPhones: memberPhones,
                      ref: ref,
                      onComplete: (successCount, failureCount) {
                        LoadingIndicatorDialog(context).hide();

                        // Show result message
                        if (successCount > 0) {
                          CustomSnackBar(context).show(
                            message: AppLocalizations.of(context)!
                                .successfullyInvitedMembers,
                            isError: false,
                          );
                        }

                        if (failureCount > 0) {
                          CustomSnackBar(context).show(
                            message: AppLocalizations.of(context)!
                                .failedToInviteMember,
                            isError: true,
                          );
                        }

                        // Clear selection and go back
                        ref.read(addMembersProvider.notifier).clearSelection();
                        Navigator.pop(context);
                      },
                      onFailed: (error) {
                        LoadingIndicatorDialog(context).hide();
                        CustomSnackBar(context).show(
                          message:
                              AppLocalizations.of(context)!.failedToAddMembers,
                          isError: true,
                        );
                      },
                    );
                  },
                  buttonText: AppLocalizations.of(context)!.addSelectedMembers,
                ),
              ),

              SizedBox(height: 30.h),
            ],
          ),
        ),
      ),
    );
  }
}
