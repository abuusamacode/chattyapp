import 'package:chattik/global_widgets/buttons/custom_outline_button.dart';
import 'package:chattik/global_widgets/dialog_box/custom_dialog_box.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../../../../app_data/resources/resource.dart';
import '../../../../../app_data/model/chat_room_custom_variable.dart';
import '../../../../../app_data/model/user_custom_variables.dart';
import '../../../../drawer/manage_contacts/model/contact_user_model.dart';
import '../../../../drawer/manage_contacts/service/contacts_service.dart';
import '../chat_profile/chat_profile_screen.dart';
import '../service/chat_settings_service.dart';

class ChatCustomDialog {
  final BuildContext context;

  const ChatCustomDialog({required this.context});

  void _rejectAccept(
      {required Function()? onTapAccept,
      Function()? onTapReject,
      bool isRejected = false,
      bool group = false,
      required String name,
      required String contactId,
      required ContactUserModel contactDetail,
      required String description}) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    CustomDialogBox(context).show(
        height: 400,
        hideTitle: true,
        barrierDismissible: false,
        onTapClose: () {
          Navigator.pop(context);
          Navigator.pop(context);
        },
        title: "",
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              Navigator.pop(context);
              Navigator.pop(context);
            }
          },
          child: Column(
            children: [
              Text(
                textAlign: TextAlign.center,
                name,
                style: textTheme.bodyMedium?.copyWith(fontSize: 22.sp),
              ),
              SizedBox(
                height: 2.h,
              ),
              Text(
                textAlign: TextAlign.center,
                contactId,
                style: textTheme.bodyMedium?.copyWith(fontSize: 22.sp),
              ),
              SizedBox(
                height: 10.h,
              ),
              Text(
                textAlign: TextAlign.center,
                description,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 22.sp,
                  color: colorScheme.tertiaryFixed,
                ),
              ),
              SizedBox(
                height: 10.h,
              ),
              group
                  ? SizedBox.shrink()
                  : CustomOutlineButton(
                      buttonText: AppLocalizations.of(context)!.viewProfile,
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ChatProfileScreen(
                                      contactDetail: contactDetail,
                                    )));
                      },
                    ),
              Spacer(),
              Row(
                children: [
                  if (!isRejected) ...[
                    Expanded(
                      child: InkWell(
                        onTap: onTapReject,
                        borderRadius: BorderRadius.circular(10.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 15.h),
                          decoration: BoxDecoration(
                            color: colorScheme.error,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Center(
                            child: Text(
                              AppLocalizations.of(context)!.reject,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 16.sp,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 10.w,
                    ),
                  ],
                  Expanded(
                    child: InkWell(
                      onTap: onTapAccept,
                      borderRadius: BorderRadius.circular(10.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 15.h),
                        decoration: BoxDecoration(
                          color: colorScheme.secondary,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Center(
                          child: Text(
                            isRejected
                                ? AppLocalizations.of(context)!.sendRequestAgain
                                : AppLocalizations.of(context)!.accept,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 16.sp,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
        ));
  }

  void _showWaitingDialog({required String name}) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    CustomDialogBox(context).show(
      height: 240,
      hideData: true,
      title: "",
      barrierDismissible: false,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            Navigator.pop(context);
            Navigator.pop(context);
          }
        },
        child: Column(
          children: [
            ImageIcon(
              AssetImage(R.images.watchHourglassIcon),
              size: 66.sp,
              color: colorScheme.primary,
            ),
            Spacer(),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 22.sp,
                ),
                children: [
                  TextSpan(text: AppLocalizations.of(context)!.waitUntil),
                  TextSpan(
                    text: name,
                    style: textTheme.bodyLarge?.copyWith(
                      color: colorScheme.tertiaryFixed,
                      fontSize: 22.sp,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 3.h,
            ),
            Text(
              textAlign: TextAlign.center,
              AppLocalizations.of(context)!.acceptsYourRequest,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 22.sp,
                color: colorScheme.tertiaryFixed,
              ),
            ),
            SizedBox(
              height: 10.h,
            ),
            OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: Text(AppLocalizations.of(context)!.ok))
          ],
        ),
      ),
    );
  }

  void showUnAvailableDialog() {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    CustomDialogBox(context).show(
      height: 150,
      hideData: true,
      title: "",
      barrierDismissible: false,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            Navigator.pop(context);
            Navigator.pop(context);
          }
        },
        child: Column(
          children: [
            Icon(
              Icons.block,
              size: 66.sp,
              color: colorScheme.error,
            ),
            Spacer(),
            Text(
              textAlign: TextAlign.center,
              AppLocalizations.of(context)!.userIsNotAvailable,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 22.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showRequestNotification(
      {required String chatRoomId,
      required SharedNotificationModel notification,
      required ContactUserModel contact,
      required WidgetRef ref,
      required String contactId}) {
    if (notification.newConversation == "requested") {
      _rejectAccept(
          contactDetail: contact,
          onTapReject: () {
            ContactsService().rejectContactRequest(
                ref: ref,
                chatRoomId: chatRoomId,
                contactId: contactId,
                onSuccess: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                  CustomSnackBar(context).show(
                      message: AppLocalizations.of(context)!.requestHasBeenRejected, isError: false);
                },
                onFailed: (error) {
                  CustomSnackBar(context).show(
                    message: AppLocalizations.of(context)!.failedToRejectRequest,
                  );
                });
          },
          onTapAccept: () {
            LoadingIndicatorDialog(context).show();
            ContactsService().acceptContactRequest(
                ref: ref,
                chatRoomId: chatRoomId,
                contactId: contactId,
                onSuccess: () {
                  LoadingIndicatorDialog(context).hide();
                  Navigator.pop(context);
                  Navigator.pop(context);
                  CustomSnackBar(context).show(
                      message: AppLocalizations.of(context)!.requestHasBeenAccepted, isError: false);
                },
                onFailed: (error) {
                  LoadingIndicatorDialog(context).hide();
                  CustomSnackBar(context).show(
                    message: AppLocalizations.of(context)!.failedToAcceptRequest,
                  );
                });
          },
          name: contact.name.name,
          contactId: contactId,
          description: AppLocalizations.of(context)!.wantsToSendYouAMessageWouldYouLikeTo);
    } else if (notification.newConversation == "rejected") {
      _rejectAccept(
          contactDetail: contact,
          isRejected: true,
          onTapAccept: () {
            ContactsService().sendContactRequest(
                contactId: contactId,
                onSuccess: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                  CustomSnackBar(context).show(
                      message: AppLocalizations.of(context)!.requestHasBeenSentAgain, isError: false);
                },
                onFailed: (error) {
                  CustomSnackBar(context).show(
                    message: AppLocalizations.of(context)!.failedToSendRequestAgain,
                  );
                },
                ref: ref,
                message: null);
          },
          name: contact.name.name,
          contactId: contactId,
          description: AppLocalizations.of(context)!.hasRejectedYourRequestToSendAMessage);
    } else if (notification.newConversation == "waiting") {
      _showWaitingDialog(name: contact.name.name);
    } else if (notification.newConversation == "accepted") {
      ChatSettingsService().updateMyNotificationInChatRoom(
          chatRoomId: chatRoomId, newConversation: "none");
      CustomSnackBar(context)
          .show(message: AppLocalizations.of(context)!.requestHasBeenAccepted, isError: false);
    }
  }

  void showGroupNotification({
    required String groupName,
    required String notification,
    required WidgetRef ref,
    required String groupId,
    required Function(String status) onStatusUpdate,
  }) {
    switch (notification) {
      case "invited":
        _rejectAccept(
          group: true,
          onTapAccept: () {
            onStatusUpdate("joined");
          },
          onTapReject: () {
            onStatusUpdate("declined");
          },
          name: groupName,
          contactId: "Group Invitation",
          contactDetail: ContactUserModel(
            username: "group_user",
            email: EmailModel(
              email: "group@example.com",
              privacy: PrivacyLevel.private,
              isVerified: false,
              canFind: false,
            ),
            phone: PhoneNoModel(
              number: "",
              dialCode: "",
              canFind: false,
            ),
            name: NameModel(
              name: groupName,
              privacy: PrivacyLevel.public,
            ),
            address: null,
            bio: null,
            dob: null,
            profileImage: null,
            gender: null,
            points: 0,
          ),
          description:
              AppLocalizations.of(context)!.youVeBeenInvitedToJoinThisGroupWouldYouLikeToJoin,
        );
        break;
      case "muted":
        _showWaitingDialog(name: AppLocalizations.of(context)!.groupIsMuted);
        break;
      case "removed":
        showUnAvailableDialog();
        break;
      case "left":
        _showWaitingDialog(name: AppLocalizations.of(context)!.youLeftThisGroup);
        break;
      default:
        _showWaitingDialog(name: notification);
    }
  }
}
