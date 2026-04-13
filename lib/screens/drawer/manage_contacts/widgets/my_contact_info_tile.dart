import 'package:chattik/app_data/model/user_visibility_status.dart';
import 'package:chattik/app_data/provider/user_visibility_provider.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/global_widgets/dialog_box/custom_dialog_box.dart';
import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../app_data/resources/resource.dart';
import '../../../../global_widgets/dialog_box/confirmation_dialog.dart';
import '../../../../global_widgets/loading_indicator/loading_indicator_dialog.dart';
import '../../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../../dashboard/chats/chat/chat_screen.dart';
import '../../../dashboard/chats/conversations/service/conversation_service.dart';
import '../model/contact_user_model.dart';
import '../service/contacts_service.dart';

class MyContactInfoTile extends StatelessWidget {
  final ContactUserModel contact;
  final bool selected;
  final Function()? onTap;
  final Function()? onLongPress;

  const MyContactInfoTile(
      {super.key,
      required this.contact,
      this.selected = false,
      this.onTap,
      this.onLongPress});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bool isMe = contact.phone.completePhoneNo ==
        AuthService().getCurrentUser()!.phoneNumber;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(5.r),
      onLongPress: onLongPress,
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        decoration: selected
            ? R.decorations.getContainerBoxDecoration(
                buildContext: context,
                color: colorScheme.primary.withValues(alpha: 0.05),
                radius: 5.r,
                borderColor: colorScheme.primary.withValues(alpha: 0.5),
              )
            : null,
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
                          name: contact.name.name,
                          username: contact.username,
                          namePrivacy: contact.name.privacy),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Consumer(
                          builder: (context, ref, child) {
                            final statusStream = ref.watch(
                              userRealtimeStatusProvider(
                                  contact.phone.completePhoneNo),
                            );

                            return statusStream.when(
                              data: (statusData) {
                                if (statusData.isEmpty) {
                                  return Container(
                                    width: 10.h,
                                    height: 10.h,
                                    decoration: BoxDecoration(
                                      color: colorScheme.surface,
                                      border: Border.all(
                                        color: const Color(
                                            0xFF757575), // Grey for offline
                                        width: 3,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                  );
                                }

                                final status = VisibilityStatus.fromString(
                                  statusData['status'] ?? 'offline',
                                );
                                // final lastSeen = statusData['lastSeen'] != null
                                //     ? DateTime.fromMillisecondsSinceEpoch(
                                //         statusData['lastSeen'])
                                //     : null;

                                // // Determine the actual display status
                                // final displayStatus =
                                //     _getDisplayStatus(status, lastSeen);

                                return Container(
                                  width: 10.h,
                                  height: 10.h,
                                  decoration: BoxDecoration(
                                    color: colorScheme.surface,
                                    border: Border.all(
                                      color: status.statusColor,
                                      width: 3,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                );
                              },
                              loading: () => Container(
                                width: 10.h,
                                height: 10.h,
                                decoration: BoxDecoration(
                                  color: colorScheme.surface,
                                  border: Border.all(
                                    color: const Color(0xFF757575),
                                    width: 3,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              error: (error, stack) => Container(
                                width: 10.h,
                                height: 10.h,
                                decoration: BoxDecoration(
                                  color: colorScheme.surface,
                                  border: Border.all(
                                    color: const Color(0xFF757575),
                                    width: 3,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 15.w),
                  Expanded(
                    child: Text(
                      isMe
                          ? "${contact.name.name} ${AppLocalizations.of(context)!.you}"
                          : (contact.name.privacy != PrivacyLevel.private
                              ? contact.name.name
                              : '@${contact.username}'),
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
            Row(
              children: [
                if (!isMe) ...[
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    child: InkWell(
                      onTap: () {
                        ConfirmationDialog().show(
                            context: context,
                            title: AppLocalizations.of(context)!.blockContact,
                            confirmButtonText:
                                AppLocalizations.of(context)!.block,
                            description: AppLocalizations.of(context)!
                                .areYouSureYouWantToBlockThisContact,
                            onConfirm: () async {
                              Navigator.pop(context);
                              LoadingIndicatorDialog(context).show();
                              await ContactsService().blockContact(
                                  contactId: contact.phone.completePhoneNo,
                                  onSuccess: () {
                                    LoadingIndicatorDialog(context).hide();
                                    CustomSnackBar(context).show(
                                      message: AppLocalizations.of(context)!
                                          .contactHasBeenBlocked,
                                      isError: false,
                                    );
                                    final chatRoomId =
                                        ConversationService().getChatRoomId(
                                      contactId: contact.phone.completePhoneNo,
                                    );
                                    ConversationService().deleteMyConversation(
                                        chatRoomId: chatRoomId);
                                  },
                                  onError: (error) {
                                    LoadingIndicatorDialog(context).hide();
                                    CustomSnackBar(context).show(
                                      message: AppLocalizations.of(context)!
                                          .failedToBlockContact,
                                      isError: true,
                                    );
                                  });
                            });
                      },
                      child: ImageIcon(
                        AssetImage(R.images.blockIcon),
                        color: colorScheme.error,
                        size: 25.sp,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      ConfirmationDialog().show(
                          context: context,
                          title: AppLocalizations.of(context)!.deleteContact,
                          description: AppLocalizations.of(context)!
                              .areYouSureYouWantToDeleteThisContact,
                          onConfirm: () {
                            ContactsService().deleteContact(
                                contactId: contact.phone.completePhoneNo);
                            final chatRoomId =
                                ConversationService().getChatRoomId(
                              contactId: contact.phone.completePhoneNo,
                            );
                            ConversationService()
                                .deleteMyConversation(chatRoomId: chatRoomId);
                            Navigator.pop(context);
                          });
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      child: ImageIcon(
                        AssetImage(R.images.deleteIcon),
                        color: colorScheme.error,
                        size: 25.sp,
                      ),
                    ),
                  ),
                ],
                InkWell(
                  onTap: () {
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                ChatScreen(contactDetail: contact)));
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    child: ImageIcon(
                      AssetImage(R.images.chatIcon),
                      color: colorScheme.primary,
                      size: 25.sp,
                    ),
                  ),
                ),
                if (!isMe) ...[
                  InkWell(
                    onTap: () {
                      _showCallDialog(context: context);
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      child: ImageIcon(
                        AssetImage(R.images.callIcon),
                        color: colorScheme.primary,
                        size: 25.sp,
                      ),
                    ),
                  ),
                ]
              ],
            )
          ],
        ),
      ),
    );
  }

  void _showCallDialog({required BuildContext context}) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    CustomDialogBox(context).show(
        hideData: true,
        height: 170,
        title: "",
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(10)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.call,
                      size: 34.sp,
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      AppLocalizations.of(context)!.voiceChat,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 16.sp,
                      ),
                    )
                  ],
                ),
              ),
            ),
            SizedBox(width: 20.w),
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(10)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.video_call,
                      size: 34.sp,
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      AppLocalizations.of(context)!.videoCall,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 16.sp,
                      ),
                    )
                  ],
                ),
              ),
            )
          ],
        ));
  }
}
