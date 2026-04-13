import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/global_widgets/dialog_box/custom_dialog_box.dart';
import 'package:chattik/global_widgets/form_field/custom_form_field.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/app_data/validator/validator.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/chats/conversations/service/conversation_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/drawer/manage_contacts/provider/contact_request_status_stream.dart';
import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';

import '../../../../global_widgets/profile_avatar/custom_profile_avatar.dart';
import '../../../../app_data/resources/resource.dart';
import '../../../dashboard/chats/chat/chat_screen.dart';

class SearchContactInfoTile extends ConsumerWidget {
  final ContactUserModel contact;

  const SearchContactInfoTile({super.key, required this.contact});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final requestedStatusAsync =
        ref.watch(contactRequestStatusProvider(contact.phone.completePhoneNo));
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(5.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding:
            EdgeInsets.only(left: 15.w, top: 5.h, right: 10.w, bottom: 5.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Stack(
                    children: [
                      CustomProfileAvatar(
                          iconPadding: 10,
                          size: 40,
                          image: contact.profileImage?.image,
                          privacy: contact.profileImage?.privacy,
                          name: contact.name.name,
                          username: contact.username,
                          namePrivacy: contact.name.privacy),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 10.w,
                          height: 10.h,
                          decoration: BoxDecoration(
                              color: Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Color(0xff12A90A),
                                width: 3.5.w,
                              )),
                        ),
                      )
                    ],
                  ),
                  SizedBox(width: 15.w),
                  Expanded(
                    child: Text(
                      contact.name.privacy != PrivacyLevel.private
                          ? contact.name.name
                          : '@${contact.username}',
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 16.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            //----------------
            requestedStatusAsync.when(
              data: (status) {
                return _buildRequestStatus(
                  ref: ref,
                  contact: contact,
                  status: status,
                  context: context,
                );
              },
              loading: () => Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Row(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Container(
                        width: 24.sp,
                        height: 24.sp,
                        decoration: BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 10.w),
                      padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                      decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Container(
                        width: 60.w,
                        height: 16.h,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ),
              error: (e, _) => SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestStatus(
      {required WidgetRef ref,
      required ContactUserModel contact,
      required Map<String, dynamic> status,
      required BuildContext context}) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isBlocked = status['isBlocked'] ?? false;
    final isRequested = status['isRequested'] ?? false;
    final theyRequestedMe = status['theyRequestedMe'] ?? false;
    final isContact = status['isContact'] ?? false;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isBlocked) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w),
            child: ImageIcon(
              AssetImage(R.images.blockIcon),
              color: colorScheme.error,
              size: 25.sp,
            ),
          ),
        ],
        if (theyRequestedMe) ...[
          InkWell(
            onTap: () {
              ContactsService().rejectContactRequest(
                  ref: ref,
                  chatRoomId: ConversationService()
                      .getChatRoomId(contactId: contact.phone.completePhoneNo),
                  contactId: contact.phone.completePhoneNo,
                  onSuccess: () {
                    CustomSnackBar(context).show(
                      message:
                          AppLocalizations.of(context)!.requestHasBeenRejected,
                      isError: false,
                    );
                  },
                  onFailed: (error) {
                    CustomSnackBar(context).show(
                      message:
                          AppLocalizations.of(context)!.failedToRejectRequest,
                    );
                  });
            },
            borderRadius: BorderRadius.circular(4.r),
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 5.w),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(4.r),
                  border: Border.all(
                    color: colorScheme.error,
                  )),
              child: Text(
                AppLocalizations.of(context)!.reject,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  color: colorScheme.error,
                ),
              ),
            ),
          ),
          InkWell(
            onTap: () {
              ContactsService().acceptContactRequest(
                  ref: ref,
                  chatRoomId: ConversationService()
                      .getChatRoomId(contactId: contact.phone.completePhoneNo),
                  contactId: contact.phone.completePhoneNo,
                  onSuccess: () {
                    CustomSnackBar(context).show(
                      message:
                          AppLocalizations.of(context)!.requestHasBeenAccepted,
                      isError: false,
                    );
                  },
                  onFailed: (error) {
                    CustomSnackBar(context).show(
                      message:
                          AppLocalizations.of(context)!.failedToAcceptRequest,
                    );
                  });
            },
            borderRadius: BorderRadius.circular(4.r),
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 5.w),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(4.r),
                  border: Border.all(
                    color: Colors.transparent,
                  )),
              child: Text(
                AppLocalizations.of(context)!.accept,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ] else ...[
          InkWell(
            onTap: () {
              if (!isRequested && !isContact) {
                _sentRequestDialog(
                    ref: ref,
                    context: context,
                    contactId: contact.phone.completePhoneNo);
              } else if (isContact) {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ChatScreen(
                              contactDetail: contact,
                            )));
              }
            },
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 5.w),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                  color: isBlocked
                      ? colorScheme.error
                      : isContact
                          ? colorScheme.primary
                          : isRequested
                              ? colorScheme.surface
                              : colorScheme.primary,
                  borderRadius: BorderRadius.circular(4.r),
                  border: Border.all(
                    color: isBlocked
                        ? Colors.transparent
                        : isContact
                            ? Colors.transparent
                            : isRequested
                                ? colorScheme.outline
                                : Colors.transparent,
                  )),
              child: Text(
                isBlocked
                    ? AppLocalizations.of(context)!.blocked
                    : isContact
                        ? AppLocalizations.of(context)!.message
                        : isRequested
                            ? AppLocalizations.of(context)!.requested
                            : AppLocalizations.of(context)!
                                .request, // Use status map here
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  color: isContact
                      ? colorScheme.onSurface
                      : isRequested
                          ? colorScheme.primary
                          : colorScheme.onSurface,
                ),
              ),
            ),
          )
        ]
      ],
    );
  }

  void _sentRequestDialog(
      {required BuildContext context,
      required String contactId,
      required WidgetRef ref}) {
    final messageController = TextEditingController();
    CustomDialogBox(context).show(
        giveBar: true,
        title: AppLocalizations.of(context)!.sendRequest,
        height: 250,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            children: [
              SizedBox(
                height: 30.h,
              ),
              CustomFormField(
                  controller: messageController,
                  keyboardType: TextInputType.text,
                  validator: Validator().emptyValidator,
                  hintText: AppLocalizations.of(context)!.addAMessageOptional),
              Spacer(),
              CustomMainButton(
                buttonText: AppLocalizations.of(context)!.send,
                onPressed: () async {
                  LoadingIndicatorDialog(context).show();
                  await ContactsService().sendContactRequest(
                      contactId: contactId,
                      message: messageController.text.trim(),
                      ref: ref,
                      onFailed: (error) {
                        LoadingIndicatorDialog(context).hide();
                        Navigator.pop(context);
                        CustomSnackBar(context).show(
                          message:
                              AppLocalizations.of(context)!.failedToSendRequest,
                        );
                      },
                      onSuccess: () {
                        LoadingIndicatorDialog(context).hide();
                        Navigator.pop(context);
                        CustomSnackBar(context).show(
                            message: AppLocalizations.of(context)!
                                .requestSentSuccessfully,
                            isError: false);
                      });
                },
              ),
              SizedBox(
                height: 20.h,
              )
            ],
          ),
        ));
  }
}
