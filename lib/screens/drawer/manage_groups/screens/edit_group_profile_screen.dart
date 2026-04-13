import 'dart:io';

import 'package:chattik/app_data/validator/validator.dart';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/global_widgets/form_field/custom_form_field.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:chattik/screens/drawer/manage_groups/widgets/custom_cover_avatar.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/helper/screenshot_detector.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/screenshot_notification_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/provider/screenshot_protection_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class EditGroupProfileScreen extends ConsumerStatefulWidget {
  final GroupChatModel groupModel;

  const EditGroupProfileScreen({super.key, required this.groupModel});

  @override
  ConsumerState<EditGroupProfileScreen> createState() =>
      _EditGroupProfileScreenState();
}

class _EditGroupProfileScreenState
    extends ConsumerState<EditGroupProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _groupNameController = TextEditingController();
  final TextEditingController _groupDescriptionController =
      TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  File? _newGroupImage;
  File? _newCoverImage;
  bool _isLoading = false;

  // Store reference to screenshot protection notifier for cleanup in dispose
  late ScreenshotProtectionNotifier _screenshotProtectionNotifier;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with current group data
    _groupNameController.text = widget.groupModel.groupName;
    _groupDescriptionController.text = widget.groupModel.groupDescription ?? '';

    // Capture screenshot protection notifier for use in dispose
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _screenshotProtectionNotifier =
            ref.read(screenshotProtectionProvider.notifier);
      }
    });

    // Enable screenshot protection for group profile
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(screenshotProtectionProvider.notifier).enterProtectedScreen(
              context: ScreenContext.groupChatProfile,
              chatRoomId: widget.groupModel.groupId,
              isGroup: true,
            );

        // Start screenshot detection with proper context
        ScreenshotDetector.startListening(() {
          ScreenshotNotificationService().sendGroupScreenshotNotification(
            groupId: widget.groupModel.groupId,
            screenContext: ScreenContext.groupChatProfile,
            ref: ref,
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _groupNameController.dispose();
    _groupDescriptionController.dispose();

    // Stop listening for screenshot events
    ScreenshotDetector.stopListening();

    // Disable screenshot protection when leaving group profile
    // Note: This is a Future but we can't await in dispose, so we fire-and-forget
    try {
      _screenshotProtectionNotifier
          .exitProtectedScreen(
        ScreenContext.groupChatProfile,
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

  Future<void> _pickGroupImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _newGroupImage = File(image.path);
        });
      }
    } catch (e) {
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.failedToPickGroupImage,
        isError: true,
      );
    }
  }

  Future<void> _pickCoverImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 720,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _newCoverImage = File(image.path);
        });
      }
    } catch (e) {
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.failedToPickCoverImage,
        isError: true,
      );
    }
  }

  Future<void> _saveGroupProfile() async {
    if (!_formKey.currentState!.validate()) return;

    // Check admin permissions
    final myId = AuthService().getCurrentUser()?.phoneNumber;
    if (myId == null || !widget.groupModel.groupAdmins.contains(myId)) {
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.onlyAdminsCanEditGroupProfile,
        isError: true,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    LoadingIndicatorDialog(context).show();

    try {
      // Upload new images if selected
      Map<String, String>? groupImageResult;
      Map<String, String>? coverImageResult;

      if (_newGroupImage != null) {
        groupImageResult = await GroupChatService().uploadGroupImage(
          groupId: widget.groupModel.groupId,
          imageFile: _newGroupImage!,
        );
      }

      if (_newCoverImage != null) {
        coverImageResult = await GroupChatService().uploadGroupCoverImage(
          groupId: widget.groupModel.groupId,
          imageFile: _newCoverImage!,
        );
      }

      // Update group settings
      await GroupChatService().updateGroupProfile(
        groupId: widget.groupModel.groupId,
        groupName: _groupNameController.text.trim(),
        groupDescription: _groupDescriptionController.text.trim(),
        groupImage: groupImageResult,
        groupCover: coverImageResult,
        onSuccess: () {
          LoadingIndicatorDialog(context).hide();
          CustomSnackBar(context).show(
            message:
                AppLocalizations.of(context)!.groupProfileUpdatedSuccessfully,
            isError: false,
          );
          Navigator.pop(context, true); // Return true to indicate success
        },
        onFailed: (error) {
          LoadingIndicatorDialog(context).hide();
          CustomSnackBar(context).show(
            message: error,
            isError: true,
          );
        },
      );
    } catch (e) {
      LoadingIndicatorDialog(context).hide();
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.failedToUpdateGroupProfile,
        isError: true,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showImagePickerOptions({required bool isCover}) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text(isCover
                    ? AppLocalizations.of(context)!.chooseCoverPhoto
                    : AppLocalizations.of(context)!.chooseGroupPhoto),
                onTap: () {
                  Navigator.pop(context);
                  if (isCover) {
                    _pickCoverImage();
                  } else {
                    _pickGroupImage();
                  }
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text(isCover
                    ? AppLocalizations.of(context)!.takeCoverPhoto
                    : AppLocalizations.of(context)!.takeGroupPhoto),
                onTap: () async {
                  Navigator.pop(context);
                  try {
                    final XFile? image = await _imagePicker.pickImage(
                      source: ImageSource.camera,
                      maxWidth: isCover ? 1080 : 512,
                      maxHeight: isCover ? 720 : 512,
                      imageQuality: 80,
                    );

                    if (image != null) {
                      setState(() {
                        if (isCover) {
                          _newCoverImage = File(image.path);
                        } else {
                          _newGroupImage = File(image.path);
                        }
                      });
                    }
                  } catch (e) {
                    CustomSnackBar(context).show(
                      message: AppLocalizations.of(context)!.failedToTakePhoto,
                      isError: true,
                    );
                  }
                },
              ),
              if ((isCover &&
                      (_newCoverImage != null ||
                          widget.groupModel.groupCover != null)) ||
                  (!isCover &&
                      (_newGroupImage != null ||
                          widget.groupModel.groupImage != null)))
                ListTile(
                  leading: Icon(Icons.delete, color: Colors.red),
                  title: Text(
                    isCover
                        ? AppLocalizations.of(context)!.removeCoverPhoto
                        : AppLocalizations.of(context)!.removeGroupPhoto,
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      if (isCover) {
                        _newCoverImage = null;
                      } else {
                        _newGroupImage = null;
                      }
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
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: CustomBackButton(),
        title: Text(
          AppLocalizations.of(context)!.editGroupProfile,
          style: textTheme.bodyLarge?.copyWith(fontSize: 20.sp),
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveGroupProfile,
            child: Text(
              AppLocalizations.of(context)!.save,
              style: TextStyle(
                color: _isLoading ? colorScheme.outline : colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Group Avatar Section
              GestureDetector(
                onTap: () => _showImagePickerOptions(isCover: true),
                child: Stack(
                  children: [
                    CustomGroupAvatar(
                      height: 200.0,
                      coverImage: _newCoverImage != null
                          ? Future.value(_newCoverImage)
                          : widget.groupModel.groupCover?.image,
                      groupImage: _newGroupImage != null
                          ? Future.value(_newGroupImage)
                          : widget.groupModel.groupImage?.image,
                      groupName: _groupNameController.text.isEmpty
                          ? widget.groupModel.groupName
                          : _groupNameController.text,
                      memberCount: widget.groupModel.members.length.toString(),
                    ),
                    // Edit overlay for cover
                    Positioned(
                      top: 10.h,
                      right: 10.w,
                      child: Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 20.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Edit Group Image Button
              Positioned(
                bottom: 50.h,
                left: 50.w,
                child: GestureDetector(
                  onTap: () => _showImagePickerOptions(isCover: false),
                  child: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: colorScheme.surface, width: 3),
                    ),
                    child: Icon(
                      Icons.camera_alt,
                      color: colorScheme.onPrimary,
                      size: 18.sp,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 140.h),

              // Group Name Field
              Text(
                AppLocalizations.of(context)!.groupName,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8.h),
              CustomFormField(
                controller: _groupNameController,
                hintText: AppLocalizations.of(context)!.enterGroupName,
                validator: Validator().emptyValidator,
                //   maxLength: 50,
              ),

              SizedBox(height: 20.h),

              // Group Description Field
              Text(
                AppLocalizations.of(context)!.groupDescription,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8.h),
              CustomFormField(
                controller: _groupDescriptionController,
                hintText:
                    AppLocalizations.of(context)!.enterGroupDescriptionOptional,
                keyboardType: TextInputType.multiline,
                maxLine: 3,
                //  maxLength: 200,
              ),

              SizedBox(height: 30.h),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: CustomMainButton(
                  buttonText: _isLoading
                      ? AppLocalizations.of(context)!.saving
                      : AppLocalizations.of(context)!.saveChanges,
                  onPressed: _isLoading ? null : _saveGroupProfile,
                ),
              ),

              SizedBox(height: 20.h),

              // Info text
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12.r),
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
                            .onlyGroupAdminsCanEditTheGroupProfile,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 14.sp,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
