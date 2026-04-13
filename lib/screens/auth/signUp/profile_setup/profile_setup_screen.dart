import 'dart:io';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/global_widgets/dialog_box/custom_date_picker.dart';
import 'package:chattik/global_widgets/dialog_box/custom_dialog_box.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/app_data/validator/validator.dart';
import 'package:chattik/app_data/provider/profile_setup_notifier.dart';
import 'package:chattik/screens/auth/signUp/service/profile_setup_service.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/app_data/resources/resource.dart';
import 'package:chattik/global_widgets/form_field/custom_form_field.dart';
import 'package:chattik/global_widgets/popup_menu/profile_privacy_popup.dart';
import 'package:chattik/app_data/routes/app_routes.dart';

import '../verification/widget/custom_step_indicator.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedGender = "Male";
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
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
    LoadingIndicatorDialog(context).show();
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
        profileImage: _pickedImage,
        onSuccess: () {
          AuthService().fetchAndSetUserDetails(ref: ref, onUserNotFound: () {});
          LoadingIndicatorDialog(context).hide();

          _showProfileSuccessDialog();
        },
        onFailed: (error) {
          LoadingIndicatorDialog(context).hide();
          CustomSnackBar(context).show(message: AppLocalizations.of(context)!.failedToSaveProfile);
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
    // Add privacy notifiers for username, email, phone
    final selectedEmailPrivacy = ref.watch(selectedEmailPrivacyNotifier);
    final selectedPhonePrivacy = ref.watch(selectedPhonePrivacyNotifier);
    // Get username, email, phone values
    final user = AuthService().getCurrentUser();
    // get username from Current User

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context)!.profileSetup,
          style: textTheme.titleLarge?.copyWith(fontSize: 35.sp),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(
                  context, AppRoutes.authGate, (routes) => false);
            },
            child: Text(
              AppLocalizations.of(context)!.skip,
              style: textTheme.bodySmall?.copyWith(fontSize: 16.sp),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                SizedBox(height: 20.h),
                CustomStepIndicator(currentStep: 3),
                SizedBox(height: 40.h),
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
                            height: 130.h,
                            width: 130.h,
                          ),
                        )
                      : DottedBorder(
                          options: CircularDottedBorderOptions(
                            padding: EdgeInsets.all(55.h),
                            color: colorScheme.primaryFixed,
                            dashPattern: [6.w, 6.w],
                            strokeWidth: 2,
                          ),
                          child: ImageIcon(
                            AssetImage(R.images.uploadImageIcon),
                            size: 40.sp,
                            color: colorScheme.primaryFixed,
                          ),
                        ),
                ),
                SizedBox(height: 20.h),
                Text(AppLocalizations.of(context)!.uploadPhoto,
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(fontSize: 16.sp)),
                SizedBox(height: 30),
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
                CustomFormField(
                  hintText: AppLocalizations.of(context)!.username,
                  readOnly: true,
                  controller:
                      TextEditingController(text: user?.displayName ?? ""),
                ),
                SizedBox(height: 10.h),
                CustomFormField(
                  showSuffixIcon: true,
                  hintText: AppLocalizations.of(context)!.email,
                  readOnly: true,
                  controller: TextEditingController(text: user?.email ?? ""),
                  suffixIcon: ProfilePrivacyPopup(
                    privacy: selectedEmailPrivacy,
                    onSelected: (value) {
                      ref.read(selectedEmailPrivacyNotifier.notifier).state =
                          value;
                    },
                  ),
                ),
                SizedBox(height: 10.h),
                CustomFormField(
                  showSuffixIcon: true,
                  hintText: AppLocalizations.of(context)!.phone,
                  readOnly: true,
                  controller:
                      TextEditingController(text: user?.phoneNumber ?? ""),
                  suffixIcon: ProfilePrivacyPopup(
                    privacy: selectedPhonePrivacy,
                    onSelected: (value) {
                      ref.read(selectedPhonePrivacyNotifier.notifier).state =
                          value;
                    },
                  ),
                ),
                SizedBox(height: 30.h),
                CustomMainButton(
                    buttonText: AppLocalizations.of(context)!.save,
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        await _saveData();
                      }
                    }),
                SizedBox(height: 40.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showProfileSuccessDialog() {
    final textTheme = Theme.of(context).textTheme;
    CustomDialogBox(context).show(
        barrierDismissible: false,
        // height: 410,
        hideData: true,
        title: "",
        child: Column(
          children: [
            SizedBox(height: 20.h),
            Image.asset(
              R.images.success,
              height: 178.h,
              width: 178.h,
            ),
            SizedBox(height: 39.h),
            Text(
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(fontSize: 22.sp),
                AppLocalizations.of(context)!.profileCreatedSuccessfully),
            SizedBox(height: 30.h),
            CustomMainButton(
              buttonText: AppLocalizations.of(context)!.confirm,
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                    context, AppRoutes.authGate, (routes) => false);
              },
            )
          ],
        ));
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

  // Helper widget for static field with privac
}
