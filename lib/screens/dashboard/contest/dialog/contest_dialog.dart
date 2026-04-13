import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:chattik/app_data/validator/validator.dart';
import 'package:chattik/core/cache/custom_cache_manager.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/contest/model/contest_profile_model.dart';
import 'package:chattik/screens/dashboard/contest/service/contest_service.dart';
import 'package:chattik/screens/payments/points/dialog/points_dialog.dart';
import 'package:chattik/screens/payments/points/service/points_service.dart';
import 'package:chattik/app_data/service/points/points_ledger_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app_data/resources/resource.dart';
import '../../../../global_widgets/buttons/custom_main_button.dart';
import '../../../../global_widgets/buttons/custom_outline_button.dart';
import '../../../../global_widgets/dialog_box/custom_dialog_box.dart';
import '../../../../global_widgets/form_field/custom_form_field.dart';
import '../../../../global_widgets/loading_indicator/loading_indicator_dialog.dart';
import '../../../../global_widgets/popup_menu/custom_popup_menu.dart';
import '../../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../../auth/provider/user_provider.dart';
import '../../../auth/service/auth_service.dart';
import '../model/contest_model.dart';
import '../model/contest_instance_model.dart';
import '../provider/contest_profile_provider.dart';
import '../provider/contest_stream_provider.dart';
import '../widgets/winner_detail_card.dart';
import 'package:chattik/app_data/service/points/admin_config_service.dart';
import 'package:chattik/app_data/service/subscription/subscription_enforcer.dart';

class ContestDialog {
  final BuildContext context;

  ContestDialog(this.context);

  /// Get the display prize for a contest, preferring actualWinningPrize from instance if available
  int getDisplayWinningPrize(
      ContestModel contest, ContestInstanceModel? instance) {
    // If instance has calculated actual prize, use it
    if (instance?.actualWinningPrize != null) {
      return instance!.actualWinningPrize!;
    }
    // Otherwise, calculate from contest and instance participants
    if (instance != null) {
      return contest.calculateActualWinningPrize(instance.participants.length);
    }
    // Fallback to base prize
    return contest.winningPrize;
  }

  /// Get the display prize pool for a contest
  int getDisplayPrizePool(
      ContestModel contest, ContestInstanceModel? instance) {
    // If instance has calculated actual prize pool, use it
    if (instance?.actualPrizePool != null) {
      return instance!.actualPrizePool!;
    }
    // Otherwise, calculate from base winning prize
    return contest.calculateActualPrizePool(instance?.participants.length ?? 0);
  }

  void showContestProfile({
    required ContestWithInstance contestModel,
    required ContestProfileModel? contestProfile,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isUpdate = contestProfile != null;
    File? selectedImage;
    final formKey = GlobalKey<FormState>();
    final TextEditingController nameController =
        TextEditingController(text: contestProfile?.name);
    final TextEditingController addressController =
        TextEditingController(text: contestProfile?.address);
    CustomDialogBox(context).show(
        height: 640,
        title: AppLocalizations.of(context)!.contestProfile,
        child: SingleChildScrollView(
          child: Consumer(
              builder: (BuildContext context, WidgetRef ref, Widget? child) {
            final user = ref.watch(userProvider);
            // We no longer allow editing the email in this dialog. Use stored email as-is.
            // final TextEditingController emailController =
            //     TextEditingController(text: user!.email.email);
            return StatefulBuilder(builder: (context, setDialogState) {
              Future<void> pickImage() async {
                final picker = ImagePicker();
                final pickedFile =
                    await picker.pickImage(source: ImageSource.gallery);
                if (pickedFile != null) {
                  setDialogState(() {
                    selectedImage = File(pickedFile.path);
                  });
                }
              }

              return Form(
                key: formKey,
                child: Column(
                  children: [
                    selectedImage != null
                        ? GestureDetector(
                            onTap: () {
                              pickImage();
                            },
                            child: ClipOval(
                              child: SizedBox(
                                width: 120.h,
                                height: 120.h,
                                child: Image.file(
                                  selectedImage!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          )
                        : isUpdate
                            ? GestureDetector(
                                onTap: () {
                                  pickImage();
                                },
                                child: ClipOval(
                                  child: SizedBox(
                                    width: 120.h,
                                    height: 120.h,
                                    child: CachedNetworkImage(
                                      imageUrl: contestProfile.profileImage,
                                      cacheManager: CustomCacheManager.instance,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => SizedBox(
                                        width: 50.h,
                                        height: 50.h,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : GestureDetector(
                                onTap: () {
                                  pickImage();
                                },
                                child: DottedBorder(
                                  options: CircularDottedBorderOptions(
                                    padding: EdgeInsets.all(40.h),
                                    color: colorScheme.primaryFixed,
                                    dashPattern: [6.w, 6.w],
                                    strokeWidth: 2,
                                  ),
                                  child: ImageIcon(
                                    AssetImage(R.images.uploadImageIcon),
                                    size: 30.sp,
                                    color: colorScheme.primaryFixed,
                                  ),
                                ),
                              ),
                    SizedBox(height: 20.h),
                    Text(
                        isUpdate
                            ? AppLocalizations.of(context)!.updatePhoto
                            : AppLocalizations.of(context)!.uploadPhoto,
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(fontSize: 16.sp)),
                    SizedBox(height: 20.h),
                    CustomFormField(
                      controller: nameController,
                      hintText: AppLocalizations.of(context)!.fullName,
                      validator: Validator().nameValidator,
                      keyboardType: TextInputType.name,
                    ),
                    SizedBox(height: 10.h),
                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.end,
                    //   children: [
                    //     InkWell(
                    //       onTap: () async {
                    //         if (!user.email.isVerified) {
                    //           LoadingIndicatorDialog(context).show();
                    //           await AuthService().checkAndSendEmailVerification(
                    //               ref: ref,
                    //               onSuccess: (msg) {
                    //                 LoadingIndicatorDialog(context).hide();
                    //                 CustomSnackBar(context)
                    //                     .show(message: msg, isError: false);
                    //               },
                    //               onError: (error) {
                    //                 LoadingIndicatorDialog(context).hide();
                    //                 CustomSnackBar(context)
                    //                     .show(message: error);
                    //               });
                    //         }
                    //       },
                    //       child: Text(
                    //         user!.email.isVerified
                    //             ? AppLocalizations.of(context)!.verified
                    //             : AppLocalizations.of(context)!
                    //                 .verifyNowRefresh,
                    //         style: textTheme.bodyMedium?.copyWith(
                    //             fontSize: 14.sp, color: colorScheme.primary),
                    //       ),
                    //     ),
                    //   ],
                    // ),
                    SizedBox(
                      height: 5.h,
                    ),
                    // Email input removed - use the user's stored email directly.
                    // CustomFormField(
                    //   hintText: AppLocalizations.of(context)!.email,
                    //   controller: emailController,
                    //   readOnly: true,
                    // ),
                    SizedBox(height: 20.h),
                    CustomFormField(
                        controller: addressController,
                        validator: Validator().emptyValidator,
                        keyboardType: TextInputType.multiline,
                        hintText: AppLocalizations.of(context)!.address),
                    SizedBox(height: 20.h),
                    CustomMainButton(
                      buttonText: AppLocalizations.of(context)!.saveProfile,
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          if (!isUpdate) {
                            if (selectedImage == null) {
                              CustomSnackBar(context).show(
                                  message: AppLocalizations.of(context)!
                                      .pleaseSelectProfileImage);
                              return;
                            }
                            // else if (!user.email.isVerified) {
                            //   CustomSnackBar(context).show(
                            //       message: AppLocalizations.of(context)!
                            //           .pleaseVerifyYourEmail);
                            //   return;
                            // }
                          }
                          LoadingIndicatorDialog(context).show();
                          await ContestService().saveContestProfile(
                            ref: ref,
                            imageUrl:
                                isUpdate ? contestProfile.profileImage : null,
                            name: nameController.text.trim(),
                            address: addressController.text.trim(),
                            // Use stored (decrypted) email from the user provider instead of input
                            email: user!.email.email.trim(),
                            filePath: selectedImage?.path,
                            HDID: user.HDID,
                            onSuccess: (String msg) {
                              LoadingIndicatorDialog(context).hide();
                              CustomSnackBar(context)
                                  .show(message: msg, isError: false);
                              // pop until first route (to close both dialogs)
                              Navigator.of(context)
                                  .popUntil((route) => route.isFirst);
                            },
                            onFailed: (String error) {
                              LoadingIndicatorDialog(context).hide();
                              CustomSnackBar(context).show(message: error);
                            },
                          );
                        }
                      },
                    ),
                  ],
                ),
              );
            });
          }),
        ));
  }

  void enterContest({
    required ContestWithInstance contest,
    required int availablePoints,
    required WidgetRef ref,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final contestProfile = ref.read(contestProfileProvider);
    String selectedEntries = "01";
    CustomDialogBox(context).show(
        title: '',
        height: 510,
        hideTitle: true,
        child: StatefulBuilder(builder: (context, setDialogState) {
          final int entryCount = int.tryParse(selectedEntries) ?? 1;
          final int totalAmount = entryCount * contest.contest.entryPrice;
          return Column(
            children: [
              SizedBox(height: 20.h),
              CustomOutlineButton(
                  onTap: () {
                    showContestProfile(
                      contestProfile: contestProfile,
                      contestModel: contest,
                    );
                  },
                  buttonText:
                      AppLocalizations.of(context)!.updateContestProfile),
              SizedBox(height: 10.h),
              Text(
                contest.contest.contestName,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 22.sp,
                ),
              ),
              SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.winingPrize,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 16.sp,
                    ),
                  ),
                  Row(
                    children: [
                      Image.asset(
                        R.images.points,
                        width: 16.w,
                        height: 16.h,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        "${getDisplayWinningPrize(contest.contest, contest.instance)} ${AppLocalizations.of(context)!.points}",
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 16.sp,
                        ),
                      ),
                    ],
                  )
                ],
              ),
              SizedBox(height: 10.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.entryPrice,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 16.sp,
                    ),
                  ),
                  Row(
                    children: [
                      Image.asset(
                        R.images.points,
                        width: 16.w,
                        height: 16.h,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        "${contest.contest.entryPrice} ${AppLocalizations.of(context)!.points}",
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 16.sp,
                        ),
                      ),
                    ],
                  )
                ],
              ),
              SizedBox(height: 10.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.availablePoints,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 16.sp,
                    ),
                  ),
                  Row(
                    children: [
                      Image.asset(
                        R.images.points,
                        width: 16.w,
                        height: 16.h,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        "$availablePoints ${AppLocalizations.of(context)!.points}",
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 16.sp,
                        ),
                      ),
                    ],
                  )
                ],
              ),
              SizedBox(height: 10.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () {
                      PointsDialog(context).buyPointsDialog(onSuccess: () {
                        Navigator.pop(context);
                      });
                    },
                    child: Text(
                      AppLocalizations.of(context)!.buyPoints,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 16.sp,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 5.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.numberOfEntries,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 16.sp,
                    ),
                  ),
                  CustomPopupMenu(
                      icon: Container(
                        width: 60.h,
                        padding: EdgeInsets.symmetric(
                            vertical: 7.h, horizontal: 7.w),
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(5.r),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              selectedEntries,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 16.sp,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            Icon(
                              Icons.expand_more,
                              color: colorScheme.onSurface,
                              size: 18.sp,
                            ),
                          ],
                        ),
                      ),
                      onSelected: (value) {
                        setDialogState(() {
                          selectedEntries = value;
                        });
                      },
                      choices: [
                        "01",
                        "02",
                        "03",
                        "04",
                      ])
                ],
              ),
              Spacer(),
              Column(
                children: [
                  CustomMainButton(
                    buttonText:
                        "${AppLocalizations.of(context)!.enterNow} ($totalAmount ${AppLocalizations.of(context)!.points})",
                    onPressed: () async {
                      LoadingIndicatorDialog(context).show();
                      await ContestService().joinContestInstance(
                        instanceId: contest.instanceId,
                        contestId: contest.contest.contestId,
                        participant: ParticipantModel(
                          HDID: contestProfile!.HDID,
                          userId: contestProfile.userId,
                          entries: entryCount,
                          joinedAt: Timestamp.now(),
                        ),
                        onSuccess: (msg) {
                          LoadingIndicatorDialog(context).hide();
                          CustomSnackBar(context)
                              .show(message: msg, isError: false);

                          // Refresh contest providers to show updated state
                          ref.invalidate(currentInstancesStreamProvider);
                          ref.invalidate(completedInstancesStreamProvider);

                          Navigator.pop(context);
                        },
                        onError: (error) {
                          LoadingIndicatorDialog(context).hide();
                          CustomSnackBar(context).show(message: error);
                        },
                      );
                    },
                  ),
                  SizedBox(
                    height: 15.h,
                  ),
                  Text(
                    AppLocalizations.of(context)!
                        .disclaimerByParticipatingInContestYouAgreeToTermsOfServiceUseAndPrivacyPolicy,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              )
            ],
          );
        }));
  }

  void showResult({
    required ContestModel contest,
    required ContestInstanceModel instance,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    CustomDialogBox(context).show(
      height: instance.winners.length > 3
          ? 750
          : instance.winners.length == 2
              ? 650
              : 510,
      hideTitle: true,
      title: '',
      child: Column(
        children: [
          Image.asset(
            R.images.toffee,
            width: 89.w,
            height: 89.h,
          ),
          SizedBox(height: 15.h),
          Text(
            contest.contestName,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 16.sp,
            ),
          ),
          SizedBox(height: 30.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.winingPrize,
                style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
              ),
              Row(
                children: [
                  Image.asset(R.images.points, width: 16.w, height: 16.h),
                  SizedBox(width: 4.w),
                  Text(
                    "${getDisplayWinningPrize(contest, instance)} ${AppLocalizations.of(context)!.points}",
                    style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
                  ),
                ],
              )
            ],
          ),
          SizedBox(height: 7.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.entryPrice,
                style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
              ),
              Row(
                children: [
                  Image.asset(R.images.points, width: 16.w, height: 16.h),
                  SizedBox(width: 4.w),
                  Text(
                    "${contest.entryPrice} ${AppLocalizations.of(context)!.points}",
                    style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
                  ),
                ],
              )
            ],
          ),
          Divider(
            height: 40.h,
            color: colorScheme.outline,
            thickness: 1,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.totalParticipants,
                style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
              ),
              Text(
                instance.participants.length.toString(),
                style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.totalWinner,
                style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
              ),
              Text(
                instance.winners.length.toString(),
                style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Expanded(
            child: ListView.builder(
              itemCount: instance.winners.length,
              itemBuilder: (context, index) {
                final winner = instance.winners[index];
                return WinnerDetailCard(
                  number: index + 1,
                  winningPrize: getDisplayWinningPrize(contest, instance),
                  userId: winner.userId,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
