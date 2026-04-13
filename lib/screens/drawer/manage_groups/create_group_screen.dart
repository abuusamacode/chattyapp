import 'dart:async';
import 'dart:io';

import 'package:chattik/app_data/validator/validator.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app_data/resources/resource.dart';
import '../../../global_widgets/buttons/custom_back_button.dart';
import '../../../global_widgets/buttons/custom_outline_button.dart';
import '../../../global_widgets/form_field/custom_form_field.dart';
import '../../../global_widgets/loading_indicator/loading_indicator_dialog.dart';
import '../../../global_widgets/shimmer/contact_tile_shimmer.dart';
import '../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../auth/service/auth_service.dart';
import '../manage_contacts/provider/my_contacts_stream_provider.dart';
import '../manage_contacts/provider/search_my_contacts_stream_provider.dart';
import '../manage_contacts/provider/selected_contacts_provider.dart';
import '../manage_contacts/widgets/contact_list_tile.dart';
import 'provider/group_permissions_provider.dart';
import 'widgets/group_permissions_widget.dart';

class CreateGroupScreen extends ConsumerStatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  ConsumerState<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends ConsumerState<CreateGroupScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _groupNameController = TextEditingController();
  final TextEditingController _groupDescriptionController =
      TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  Timer? _debounce;
  File? _groupImage;
  final ImagePicker _imagePicker = ImagePicker();
  final List<String> _excludeContactIds = [
    AuthService().getCurrentUser()!.phoneNumber!
  ];

  Future<void> _pickGroupImage() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        setState(() {
          _groupImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.failedToPickImage,
      );
    }
  }

  Future<void> _takeGroupPhoto() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        setState(() {
          _groupImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.failedToTakePhoto,
      );
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text(AppLocalizations.of(context)!.chooseFromGallery),
                onTap: () {
                  Navigator.pop(context);
                  _pickGroupImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text(AppLocalizations.of(context)!.takePhoto),
                onTap: () {
                  Navigator.pop(context);
                  _takeGroupPhoto();
                },
              ),
              if (_groupImage != null)
                ListTile(
                  leading: Icon(Icons.delete, color: Colors.red),
                  title: Text(AppLocalizations.of(context)!.removePhoto,
                      style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _groupImage = null;
                    });
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _groupNameController.dispose();
    _groupDescriptionController.dispose();
    _debounce?.cancel();
    super.dispose();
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
        ref.read(selectedContactsProvider.notifier).clearSelection();
        ref.read(groupPermissionsProvider.notifier).resetToDefault();
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          leading: CustomBackButton(),
          title: Text(
            AppLocalizations.of(context)!.createNewGroup,
            style: textTheme.bodyLarge?.copyWith(
              fontSize: 20.sp,
            ),
          ),
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 20.h),

                  // Group Profile Picture Section
                  Center(
                    child: GestureDetector(
                      onTap: _showImagePickerOptions,
                      child: Container(
                        width: 100.w,
                        height: 100.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colorScheme.surface,
                          border: Border.all(
                            color: colorScheme.primary.withAlpha(100),
                            width: 2,
                          ),
                        ),
                        child: _groupImage != null
                            ? ClipOval(
                                child: Image.file(
                                  _groupImage!,
                                  fit: BoxFit.cover,
                                  width: 100.w,
                                  height: 100.w,
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_a_photo,
                                    size: 30.sp,
                                    color: colorScheme.primary,
                                  ),
                                  SizedBox(height: 5.h),
                                  Text(
                                    AppLocalizations.of(context)!.addPhoto,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 12.sp,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),

                  SizedBox(height: 25.h),

                  // Group Name Field
                  CustomFormField(
                    hintText: AppLocalizations.of(context)!.groupName,
                    keyboardType: TextInputType.text,
                    controller: _groupNameController,
                    validator: Validator().emptyValidator,
                  ),

                  SizedBox(height: 15.h),

                  // Group Description Field
                  CustomFormField(
                    hintText:
                        AppLocalizations.of(context)!.groupDescriptionOptional,
                    keyboardType: TextInputType.multiline,
                    controller: _groupDescriptionController,
                  ),

                  SizedBox(height: 15.h),

                  // Contact Search Field
                  CustomFormField(
                    keyboardType: TextInputType.text,
                    controller: _searchController,
                    showSuffixIcon: true,
                    hintText:
                        AppLocalizations.of(context)!.searchContactsToInvite,
                    onChanged: _onSearchChanged,
                  ),
                  SizedBox(height: 15.h),

                  // Group Permissions Widget
                  const GroupPermissionsWidget(),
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
                        '${AppLocalizations.of(context)!.selected} ${ref.watch(selectedContactsProvider).length} ${AppLocalizations.of(context)!.contacts}',
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 10.h),

                  Container(
                    margin: EdgeInsets.symmetric(vertical: 15.h),
                    padding: EdgeInsets.only(top: 15.h),
                    decoration: R.decorations.getContainerBoxDecoration(
                      buildContext: context,
                      color: colorScheme.surface,
                    ),
                    child: searchContactsAsync.when(
                      data: (contacts) {
                        if (contacts.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 40.h),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.search,
                                    size: 50.sp,
                                    color: colorScheme.onSurface.withAlpha(100),
                                  ),
                                  SizedBox(height: 16.h),
                                  Text(
                                    _searchController.text.trim().isEmpty
                                        ? AppLocalizations.of(context)!
                                            .searchForContactsToInvite
                                        : AppLocalizations.of(context)!
                                            .noContactsFound,
                                    style: textTheme.bodyMedium
                                        ?.copyWith(fontSize: 16.sp),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: contacts.length,
                          itemBuilder: (context, index) {
                            return ContactListTile(
                              contact: contacts[index],
                            );
                          },
                        );
                      },
                      loading: () => Column(
                        children: [
                          ContactTileShimmer(),
                          SizedBox(height: 10.h),
                          ContactTileShimmer(),
                        ],
                      ),
                      error: (e, _) => Center(
                        child: Text(
                          AppLocalizations.of(context)!.errorLoadingContacts,
                          style:
                              textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
                        ),
                      ),
                    ),
                  ),

                  // Create Group Button
                  SizedBox(
                    width: double.infinity,
                    child: CustomOutlineButton(
                        onTap: () async {
                          final selectedContacts =
                              ref.read(selectedContactsProvider);
                          final groupPermissions =
                              ref.read(groupPermissionsProvider);

                          if (!_formKey.currentState!.validate()) {
                            return;
                          }

                          if (selectedContacts.isEmpty) {
                            CustomSnackBar(context).show(
                              message: AppLocalizations.of(context)!
                                  .pleaseSelectAtLeastOneContactToInvite,
                            );
                            return;
                          }

                          LoadingIndicatorDialog(context).show();

                          await GroupChatService().createGroupChat(
                              ref: ref,
                              groupName: _groupNameController.text.trim(),
                              groupDescription:
                                  _groupDescriptionController.text.trim(),
                              groupImage: _groupImage?.path,
                              members: selectedContacts,
                              permissions: groupPermissions.toJson(),
                              onSuccess: () {
                                LoadingIndicatorDialog(context).hide();
                                CustomSnackBar(context).show(
                                  message: AppLocalizations.of(context)!
                                      .groupCreatedAndInvitationsSentSuccessfully,
                                  isError: false,
                                );
                                ref
                                    .read(selectedContactsProvider.notifier)
                                    .clearSelection();
                                ref
                                    .read(groupPermissionsProvider.notifier)
                                    .resetToDefault();
                                Navigator.pop(context);
                              },
                              onError: (error) {
                                LoadingIndicatorDialog(context).hide();
                                CustomSnackBar(context).show(
                                  message: AppLocalizations.of(context)!
                                      .failedToCreateGroup,
                                );
                              });
                        },
                        buttonText: AppLocalizations.of(context)!.createGroup),
                  ),
                  SizedBox(height: 30.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) {
      _debounce?.cancel();
    }
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(
          () {}); // Trigger rebuild when the query has stopped changing for 500ms
    });
  }
}
