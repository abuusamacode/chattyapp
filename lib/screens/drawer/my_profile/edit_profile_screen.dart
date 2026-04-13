import 'dart:io';

import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../global_widgets/buttons/custom_back_button.dart';
import '../../../global_widgets/buttons/custom_main_button.dart';
import '../../../global_widgets/dialog_box/custom_date_picker.dart';
import '../../../global_widgets/form_field/custom_form_field.dart';
import '../../../global_widgets/loading_indicator/loading_indicator_dialog.dart';
import '../../../global_widgets/popup_menu/profile_privacy_popup.dart';
import '../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../../app_data/resources/resource.dart';
import '../../../app_data/validator/validator.dart';
import '../../auth/provider/user_provider.dart';
import '../../../app_data/provider/profile_setup_notifier.dart';
import '../../auth/signUp/service/profile_setup_service.dart';
import '../../../app_data/service/sync/contact_sync_service.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedGender = "Male";
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  File? _pickedImage;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _pickedImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveData() async {
    if (!mounted) return;
    LoadingIndicatorDialog(context).show();

    // Get current user
    final user = AuthService().getCurrentUser();
    final currentEmail = user?.email;
    final newEmail = _emailController.text.trim();

    // Check if email has changed
    bool emailChanged = currentEmail != newEmail;

    try {
      // Update email in Firebase Auth if changed
      if (emailChanged && user != null) {
        await AuthService().updateEmail(
          newEmail: newEmail,
          ref: ref,
          onSuccess: () => _saveProfileData(emailChanged, newEmail),
          onError: (error) {
            if (!mounted) return;
            LoadingIndicatorDialog(context).hide();
            CustomSnackBar(context).show(message: error);
          },
          onReauthRequired: (user, newEmail) {
            if (!mounted) return;
            LoadingIndicatorDialog(context).hide();
            _showReauthenticationDialog(user, newEmail);
          },
        );
      } else {
        await _saveProfileData(emailChanged, newEmail);
      }
    } catch (e) {
      if (mounted) {
        LoadingIndicatorDialog(context).hide();
        _handleEmailUpdateError(e);
      }
    }
  }

  Future<void> _saveProfileData(bool emailChanged, String newEmail) async {
    try {
      await ProfileSetupService().saveUserProfile(
          emailPrivacy: ref.read(selectedEmailPrivacyNotifier),
          phonePrivacy: ref.read(selectedPhonePrivacyNotifier),
          address: {
            "address": _addressController.text.trim(),
            "privacy": ref.read(selectedAddressPrivacyNotifier)
          },
          dob: {
            "dob": _dobController.text.trim(),
            "privacy": ref.read(selectedDobPrivacyNotifier)
          },
          gender: {
            "gender": _selectedGender,
            "privacy": ref.read(selectedGenderPrivacyNotifier)
          },
          bio: {
            "bio": _bioController.text.trim(),
            "privacy": ref.read(selectedBioPrivacyNotifier)
          },
          name: {
            "name": _nameController.text.trim(),
            "privacy": ref.read(selectedNamePrivacyNotifier)
          },
          email: emailChanged
              ? {
                  "email": newEmail,
                  "privacy": ref.read(selectedEmailPrivacyNotifier),
                  "isVerified": false,
                  "canFind": true
                }
              : null,
          profileImage: _pickedImage,
          profilePrivacy: ref.read(selectedProfilePrivacyNotifier),
          onSuccess: () async {
            await AuthService()
                .fetchAndSetUserDetails(ref: ref, onUserNotFound: () {});

            // Note: verifyBeforeUpdateEmail already sends a verification
            // email to the NEW address. We do not trigger another verification
            // here to avoid sending to the old email address.

            // Apply privacy updates to local Isar cache immediately
            final myId = AuthService().getCurrentUser()?.phoneNumber;
            if (myId != null) {
              await ContactSyncService.applySelectivePrivacyUpdate(
                contactId: myId,
                namePrivacy: privacyLevelFromString(
                    ref.read(selectedNamePrivacyNotifier)),
                bioPrivacy: privacyLevelFromString(
                    ref.read(selectedBioPrivacyNotifier)),
                profileImagePrivacy: privacyLevelFromString(
                    ref.read(selectedProfilePrivacyNotifier)),
                emailPrivacy: privacyLevelFromString(
                    ref.read(selectedEmailPrivacyNotifier)),
                addressPrivacy: privacyLevelFromString(
                    ref.read(selectedAddressPrivacyNotifier)),
                dobPrivacy: privacyLevelFromString(
                    ref.read(selectedDobPrivacyNotifier)),
              );
            }

            if (!mounted) return;
            LoadingIndicatorDialog(context).hide();
            Navigator.pop(context);
            CustomSnackBar(context).show(
                message:
                    AppLocalizations.of(context)!.profileUpdatedSuccessfully,
                isError: false);
          },
          onFailed: (error) {
            if (!mounted) return;
            LoadingIndicatorDialog(context).hide();
            CustomSnackBar(context).show(
                message: AppLocalizations.of(context)!.failedToSaveProfile);
          });
    } catch (e) {
      if (!mounted) return;
      LoadingIndicatorDialog(context).hide();
      CustomSnackBar(context)
          .show(message: AppLocalizations.of(context)!.errorUpdatingProfile);
    }
  }

  Future<void> _showReauthenticationDialog(User user, String newEmail) async {
    // Capture the outer page context for UI work and use dialogContext only for closing the dialog
    final pageContext = context;
    final textTheme = Theme.of(pageContext).textTheme;
    final colorScheme = Theme.of(pageContext).colorScheme;
    final passwordController = TextEditingController();

    return showDialog<void>(
      context: pageContext,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: colorScheme.surface,
          title: Text(
            AppLocalizations.of(context)!.reauthenticationRequired,
            style: textTheme.titleLarge?.copyWith(fontSize: 20.sp),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocalizations.of(context)!
                    .forSecurityReasonsPleaseEnterYourPasswordToUpdateYourEmailAddress,
                style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
              ),
              SizedBox(height: 20.h),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.password,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                if (mounted) {
                  CustomSnackBar(pageContext).show(
                      message:
                          AppLocalizations.of(context)!.emailUpdateCancelled);
                }
              },
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                if (!mounted) return;
                LoadingIndicatorDialog(pageContext).show();

                await AuthService().reauthenticateAndUpdateEmail(
                  user: user,
                  password: passwordController.text.trim(),
                  newEmail: newEmail,
                  ref: ref,
                  onSuccess: () => _saveProfileData(true, newEmail),
                  onError: (error) {
                    if (!mounted) return;
                    LoadingIndicatorDialog(pageContext).hide();
                    CustomSnackBar(pageContext).show(message: error);
                  },
                );
              },
              child: Text(AppLocalizations.of(context)!.confirm),
            ),
          ],
        );
      },
    );
  }

  void _handleEmailUpdateError(dynamic error) {
    String errorMessage = AppLocalizations.of(context)!.errorUpdatingProfile;

    if (error is Exception) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
    } else if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          errorMessage =
              AppLocalizations.of(context)!.emailAlreadyInUseByAnotherAccount;
          break;
        case 'invalid-email':
          errorMessage = AppLocalizations.of(context)!.invalidEmailAddress;
          break;
        case 'requires-recent-login':
          errorMessage = AppLocalizations.of(context)!
              .pleaseTryAgainRecentLoginRequiredForSecurity;
          break;
        case 'user-not-found':
          errorMessage = AppLocalizations.of(context)!.userAccountNotFound;
          break;
        case 'too-many-requests':
          errorMessage =
              AppLocalizations.of(context)!.tooManyRequestsPleaseTryAgainLater;
          break;
        default:
          errorMessage = "Failed to update email: ${error.message}";
      }
    } else {
      errorMessage = error.toString();
    }

    CustomSnackBar(context).show(message: errorMessage);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final user = ref.read(userProvider);

      final profileImage = user?.profileImage;
      if (profileImage != null) {
        ref.read(selectedProfilePrivacyNotifier.notifier).state =
            privacyLevelToString(profileImage.privacy);
      }
      if (user?.address != null) {
        _addressController.text = user!.address!.address;
        ref.read(selectedAddressPrivacyNotifier.notifier).state =
            privacyLevelToString(user.address!.privacy);
      }
      if (user?.dob != null) {
        _dobController.text = user!.dob!.dob;
        ref.read(selectedDobPrivacyNotifier.notifier).state =
            privacyLevelToString(user.dob!.privacy);
      }
      if (user?.gender != null) {
        _selectedGender = user!.gender!.gender;
        ref.read(selectedGenderPrivacyNotifier.notifier).state =
            privacyLevelToString(user.gender!.privacy);
      }
      if (user?.bio != null) {
        _bioController.text = user!.bio!.bio;
        ref.read(selectedBioPrivacyNotifier.notifier).state =
            privacyLevelToString(user.bio!.privacy);
      }

      _nameController.text = user!.name.name;
      ref.read(selectedNamePrivacyNotifier.notifier).state =
          privacyLevelToString(user.name.privacy);

      _emailController.text = user.email.email;
      ref.read(selectedEmailPrivacyNotifier.notifier).state =
          privacyLevelToString(user.email.privacy);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final selectedAddressPrivacy = ref.watch(selectedAddressPrivacyNotifier);
    final selectedDobPrivacy = ref.watch(selectedDobPrivacyNotifier);
    final selectedGenderPrivacy = ref.watch(selectedGenderPrivacyNotifier);
    final selectedBioPrivacy = ref.watch(selectedBioPrivacyNotifier);
    final selectedNamePrivacy = ref.watch(selectedNamePrivacyNotifier);
    final selectedProfilePrivacy = ref.watch(selectedProfilePrivacyNotifier);
    final user = ref.read(userProvider);
    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(),
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context)!.editProfile,
          style: textTheme.bodyLarge?.copyWith(fontSize: 20.sp),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                SizedBox(height: 20.h),
                Stack(
                  children: [
                    InkWell(
                        onTap: () {
                          _pickImage();
                        },
                        child: _pickedImage != null
                            ? ClipOval(
                                child: Image.file(
                                  alignment: Alignment.center,
                                  _pickedImage!,
                                  fit: BoxFit.cover,
                                  height: 140.h,
                                  width: 140.h,
                                ),
                              )
                            : CustomProfileAvatar(
                                size: 140,
                                image: user?.profileImage?.image,
                                privacy: user?.profileImage?.privacy,
                                forceShow: true,
                                name: user?.name.name,
                                username: user?.username,
                                namePrivacy: user?.name.privacy)),
                    Positioned(
                        bottom: 10.h,
                        right: 10.w,
                        child: InkWell(
                          onTap: () {
                            _pickImage();
                          },
                          child: Container(
                            padding: EdgeInsets.all(6.h),
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      colorScheme.shadow.withValues(alpha: 0.1),
                                  blurRadius: 6,
                                  spreadRadius: -2,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ImageIcon(
                              AssetImage(R.images.uploadIcon),
                              color: colorScheme.tertiary,
                              size: 17.sp,
                            ),
                          ),
                        )),
                  ],
                ),
                ProfilePrivacyPopup(
                  privacy: selectedProfilePrivacy,
                  onSelected: (value) {
                    ref.read(selectedProfilePrivacyNotifier.notifier).state =
                        value;
                  },
                ),
                SizedBox(height: 30),
                CustomFormField(
                  showSuffixIcon: true,
                  validator: Validator().nameValidator,
                  controller: _nameController,
                  keyboardType: TextInputType.name,
                  suffixIcon: ProfilePrivacyPopup(
                    privacy: selectedNamePrivacy,
                    onSelected: (value) {
                      ref.read(selectedNamePrivacyNotifier.notifier).state =
                          value;
                    },
                  ),
                  hintText: AppLocalizations.of(context)!.fullName,
                ),
                SizedBox(height: 20.h),
                CustomFormField(
                  showSuffixIcon: true,
                  validator: Validator().emailValidator,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  suffixIcon: ProfilePrivacyPopup(
                    privacy: ref.watch(selectedEmailPrivacyNotifier),
                    onSelected: (value) {
                      ref.read(selectedEmailPrivacyNotifier.notifier).state =
                          value;
                    },
                  ),
                  hintText: AppLocalizations.of(context)!.emailAddress,
                ),
                SizedBox(height: 20.h),
                CustomFormField(
                  showSuffixIcon: true,
                  controller: _addressController,
                  keyboardType: TextInputType.streetAddress,
                  suffixIcon: ProfilePrivacyPopup(
                    privacy: selectedAddressPrivacy,
                    onSelected: (value) {
                      ref.read(selectedAddressPrivacyNotifier.notifier).state =
                          value;
                    },
                  ),
                  hintText: AppLocalizations.of(context)!.address,
                ),
                SizedBox(height: 20.h),
                CustomFormField(
                  showSuffixIcon: true,
                  readOnly: true,
                  onTap: () {
                    CustomDatePicker(context)
                        .pickDate(initialDate: _dobController.text)
                        .then((value) {
                      if (value != null) {
                        _dobController.text =
                            "${value.day}/${value.month}/${value.year}";
                      }
                    });
                  },
                  validator: Validator().dobValidator,
                  controller: _dobController,
                  suffixIcon: ProfilePrivacyPopup(
                    privacy: selectedDobPrivacy,
                    onSelected: (value) {
                      ref.read(selectedDobPrivacyNotifier.notifier).state =
                          value;
                    },
                  ),
                  hintText: AppLocalizations.of(context)!.dob,
                ),
                SizedBox(height: 20.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppLocalizations.of(context)!.gender,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 16.sp,
                        )),
                    ProfilePrivacyPopup(
                      privacy: selectedGenderPrivacy,
                      onSelected: (value) {
                        ref.read(selectedGenderPrivacyNotifier.notifier).state =
                            value;
                      },
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _genderSelector(
                        onTap: () {
                          setState(() {
                            _selectedGender = "Male";
                          });
                        },
                        selected: _selectedGender == "Male",
                        text: AppLocalizations.of(context)!.male),
                    _genderSelector(
                        onTap: () {
                          setState(() {
                            _selectedGender = "Female";
                          });
                        },
                        selected: _selectedGender == "Female",
                        text: AppLocalizations.of(context)!.female),
                    _genderSelector(
                        onTap: () {
                          setState(() {
                            _selectedGender = "Prefer no to say";
                          });
                        },
                        selected: _selectedGender == "Prefer no to say",
                        text: AppLocalizations.of(context)!.preferNoToSay),
                  ],
                ),
                SizedBox(height: 20.sp),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppLocalizations.of(context)!.bio,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 16.sp,
                        )),
                    ProfilePrivacyPopup(
                      privacy: selectedBioPrivacy,
                      onSelected: (value) {
                        ref.read(selectedBioPrivacyNotifier.notifier).state =
                            value;
                      },
                    ),
                  ],
                ),
                CustomFormField(
                  controller: _bioController,
                  keyboardType: TextInputType.multiline,
                  maxLine: 3,
                  hintText: AppLocalizations.of(context)!.bio,
                ),
                SizedBox(height: 20.h),
                CustomMainButton(
                    buttonText: AppLocalizations.of(context)!.save,
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        await _saveData();
                      }
                    }),
                SizedBox(height: 60.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _genderSelector(
      {Function()? onTap, required bool selected, required String text}) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        InkWell(
          onTap: onTap,
          child: Container(
              padding: EdgeInsets.all(5.h),
              decoration: R.decorations.getContainerBoxDecoration(
                  buildContext: context,
                  radius: 8.r,
                  color: selected
                      ? Color(0xffDAFAFF)
                      : colorScheme.secondaryContainer,
                  borderColor:
                      selected ? colorScheme.primary : colorScheme.outline),
              child: Container(
                width: 20.h,
                height: 20.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5.r),
                  color: selected
                      ? colorScheme.primary
                      : colorScheme.secondaryContainer,
                ),
              )),
        ),
        SizedBox(width: 8.w),
        Text(text,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 14.sp,
              color: colorScheme.tertiaryFixed,
            )),
      ],
    );
  }
}
