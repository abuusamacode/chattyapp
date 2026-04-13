import 'dart:io';
import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/auth/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../global_widgets/buttons/custom_back_button.dart';
import '../../../app_data/resources/resource.dart';
import '../../../app_data/model/user_custom_variables.dart';
import '../../auth/provider/user_provider.dart';

class MyProfileScreen extends ConsumerWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final user = ref.watch(userProvider);
    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(),
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context)!.myProfile,
          style: textTheme.bodyLarge?.copyWith(fontSize: 20.sp),
        ),
        actions: [
          IconButton(
            icon: ImageIcon(
              AssetImage(R.images.editIcon),
              size: 20.sp,
            ),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.editProfileScreen);
            },
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 30.h),
              //  ProfileContestRankOverview(),
              SizedBox(height: 20.h),
              _profileInfoBuilder(
                context: context,
                image: user?.profileImage?.image,
                privacy: user?.profileImage?.privacy,
                name: user!.name.name,
                phoneNo: user.phone.completePhoneNo,
              ),
              SizedBox(height: 20.h),
              _infoTile(
                  title: AppLocalizations.of(context)!.username,
                  value: "@${user.username}",
                  context: context),
              SizedBox(height: 20.h),
              _hdidInfoTile(ref: ref, userModel: user, context: context),
              SizedBox(height: 20.h),
              _emailInfoTile(
                  ref: ref, emailModel: user.email, context: context),
              SizedBox(height: 20.h),
              _infoTile(
                  title: AppLocalizations.of(context)!.dob,
                  value:
                      user.dob?.dob ?? AppLocalizations.of(context)!.ddMmYyyy,
                  context: context),
              SizedBox(height: 20.h),
              _infoTile(
                  title: AppLocalizations.of(context)!.gender,
                  value: user.gender?.gender ??
                      AppLocalizations.of(context)!.noGenderSelected,
                  context: context),
              SizedBox(height: 20.h),
              _infoTile(
                  title: AppLocalizations.of(context)!.address,
                  value: user.address?.address ??
                      AppLocalizations.of(context)!.addAddress,
                  context: context),
              SizedBox(height: 20.h),
              _infoTile(
                  title: AppLocalizations.of(context)!.bio,
                  value: user.bio?.bio ?? AppLocalizations.of(context)!.addBio,
                  context: context),
              SizedBox(height: 20.h),
              CustomMainButton(
                buttonText: AppLocalizations.of(context)!.editProfile,
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.editProfileScreen);
                },
              ),
              SizedBox(height: 60.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileInfoBuilder({
    required BuildContext context,
    Future<File?>? image,
    PrivacyLevel? privacy,
    required String name,
    required String phoneNo,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        CustomProfileAvatar(
            size: 110,
            image: image,
            privacy: privacy,
            forceShow: true,
            name: name,
            username: name),
        SizedBox(width: 15.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: textTheme.bodyLarge?.copyWith(fontSize: 22.sp, height: 1),
            ),
            SizedBox(height: 5.h),
            Row(
              children: [
                Text(
                  phoneNo,
                  style:
                      textTheme.bodySmall?.copyWith(fontSize: 14.sp, height: 1),
                ),
              ],
            ),
          ],
        )
      ],
    );
  }

  Widget _emailInfoTile(
      {required WidgetRef ref,
      required EmailModel emailModel,
      required BuildContext context}) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context)!.email,
              style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
            ),
            InkWell(
              onTap: () async {
                if (!emailModel.isVerified) {
                  LoadingIndicatorDialog(context).show();
                  await AuthService().checkAndSendEmailVerification(
                      ref: ref,
                      onSuccess: (msg) {
                        LoadingIndicatorDialog(context).hide();
                        CustomSnackBar(context)
                            .show(message: msg, isError: false);
                      },
                      onError: (error) {
                        LoadingIndicatorDialog(context).hide();
                        CustomSnackBar(context).show(message: error);
                      });
                }
              },
              child: Text(
                emailModel.isVerified
                    ? AppLocalizations.of(context)!.verified
                    : AppLocalizations.of(context)!.verifyNowRefresh,
                style: textTheme.bodyMedium
                    ?.copyWith(fontSize: 14.sp, color: colorScheme.primary),
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          decoration: BoxDecoration(
            color: colorScheme.secondaryContainer,
            border: Border.all(color: colorScheme.outline),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  emailModel.email,
                  style: textTheme.bodySmall?.copyWith(fontSize: 16.sp),
                ),
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget _hdidInfoTile({
    required WidgetRef ref,
    required UserModel userModel,
    required BuildContext context,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    // Masked HDID (show only last 4 chars)
    String maskedHdid = '';
    try {
      final hdid = userModel.HDID;
      if (hdid.length > 4) {
        maskedHdid =
            '${'*' * (hdid.length - 4)}${hdid.substring(hdid.length - 4)}';
      } else {
        maskedHdid = hdid;
      }
    } catch (_) {
      maskedHdid = '';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context)!.hdidLabel,
              style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
            ),
            InkWell(
              onTap: () async {
                // Prompt for password and reauthenticate before revealing HDID
                final firebaseUser = AuthService().getCurrentUser();
                if (firebaseUser == null) {
                  CustomSnackBar(context).show(message: 'No signed-in user');
                  return;
                }

                final passwordController = TextEditingController();
                await showDialog<void>(
                  context: context,
                  barrierDismissible: false,
                  builder: (dialogContext) {
                    return AlertDialog(
                      title: Text(AppLocalizations.of(dialogContext)!
                          .hdidVerifyDialogTitle),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            AppLocalizations.of(dialogContext)!
                                .hdidVerifyDialogBody,
                            style: textTheme.bodySmall,
                          ),
                          SizedBox(height: 12.h),
                          TextField(
                            controller: passwordController,
                            obscureText: true,
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(dialogContext)!
                                  .hdidPasswordHint,
                            ),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                          },
                          child:
                              Text(AppLocalizations.of(dialogContext)!.cancel),
                        ),
                        TextButton(
                          onPressed: () async {
                            final pwd = passwordController.text.trim();
                            if (pwd.isEmpty) {
                              CustomSnackBar(context).show(
                                  message: AppLocalizations.of(context)!
                                      .hdidEnterPasswordValidation);
                              return;
                            }

                            LoadingIndicatorDialog(context).show();
                            await AuthService().reauthenticate(
                              user: firebaseUser,
                              password: pwd,
                              onSuccess: () {
                                LoadingIndicatorDialog(context).hide();
                                Navigator.of(dialogContext).pop();
                                // Show the HDID in a secure dialog
                                showDialog<void>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: Text(
                                        AppLocalizations.of(ctx)!.hdidLabel),
                                    content: SelectableText(userModel.HDID),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(),
                                        child:
                                            Text(AppLocalizations.of(ctx)!.ok),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              onError: (error) {
                                LoadingIndicatorDialog(context).hide();
                                CustomSnackBar(context).show(message: error);
                              },
                            );
                          },
                          child: Text('Verify'),
                        ),
                      ],
                    );
                  },
                );
              },
              child: Text(
                AppLocalizations.of(context)!.hdidView,
                style: textTheme.bodyMedium
                    ?.copyWith(fontSize: 14.sp, color: colorScheme.primary),
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          decoration: BoxDecoration(
            color: colorScheme.secondaryContainer,
            border: Border.all(color: colorScheme.outline),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  maskedHdid.isEmpty
                      ? AppLocalizations.of(context)!.hdidNotSet
                      : maskedHdid,
                  style: textTheme.bodySmall?.copyWith(fontSize: 16.sp),
                ),
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget _infoTile({
    required String title,
    required String value,
    required BuildContext context,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
        ),
        SizedBox(height: 6.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          decoration: BoxDecoration(
            color: colorScheme.secondaryContainer,
            border: Border.all(color: colorScheme.outline),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: textTheme.bodySmall?.copyWith(fontSize: 16.sp),
                ),
              ),
            ],
          ),
        )
      ],
    );
  }
}
