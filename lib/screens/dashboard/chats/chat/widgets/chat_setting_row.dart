import 'package:chattik/global_widgets/popup_menu/custom_popup_menu.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/global_widgets/switch/custom_switch.dart';
import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_settings_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../app_data/resources/resource.dart';

class ChatSettingRow extends StatelessWidget {
  final SharedChatSettingsModel sharedChatSettingsModel;
  final String chatRoomId;
  final String contactId;

  const ChatSettingRow(
      {super.key,
      required this.sharedChatSettingsModel,
      required this.chatRoomId,
      required this.contactId});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final chatSettingsService = ChatSettingsService();
    final List<String> wipeMessagesList = ["24hr", "7days", "90days", "never"];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 0),
        decoration: BoxDecoration(
          color: colorScheme.surface.withValues(alpha: 0.6),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: 0.1),
              blurRadius: 5,
              offset: Offset(0, 0),
            ),
          ],
        ),
        child: Row(
          children: [
            _toggleItem(
                context: context,
                title: AppLocalizations.of(context)!.screenshots,
                icon: R.images.camerBox,
                value: sharedChatSettingsModel.screenshots,
                onTap: () {
                  // final status = !sharedChatSettingsModel.screenshots == true
                  //     ? "enabled"
                  //     : "disabled";
                  // chatSettingsService.updateContactNotificationInChatRoom(
                  //   chatRoomId: chatRoomId,
                  //   contactId: contactId,
                  //   screenshots: status,
                  // );
                  // CustomSnackBar(context).show(
                  //     message: "Screenshots $status request sent",
                  //     isError: false);
                }),
            _toggleItem(
                context: context,
                title: AppLocalizations.of(context)!.clearMessagesOffScreen,
                icon: R.images.messag2,
                value: sharedChatSettingsModel.clearMessageOffscreen,
                onTap: () {
                  // final status =
                  //     !sharedChatSettingsModel.clearMessageOffscreen == true
                  //         ? "enabled"
                  //         : "disabled";
                  // chatSettingsService.updateContactNotificationInChatRoom(
                  //   chatRoomId: chatRoomId,
                  //   contactId: contactId,
                  //   clearMessageOffscreen: status,
                  // );
                  // CustomSnackBar(context).show(
                  //     message:
                  //         "Clear Messages (Off Screen) $status request sent",
                  //     isError: false);
                }),
            // _toggleItem(
            //     context: context,
            //     title: AppLocalizations.of(context)!.wipeMessagesAfter,
            //     icon: R.images.clean,
            //     trailing: CustomPopupMenu(
            //         icon: Container(
            //           width: 90.w,
            //           padding: EdgeInsets.only(left: 5.w),
            //           decoration: BoxDecoration(
            //             color: colorScheme.secondaryContainer,
            //             border: Border.all(color: colorScheme.primary),
            //             borderRadius: BorderRadius.circular(8.r),
            //           ),
            //           child: Row(
            //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //             children: [
            //               Text(sharedChatSettingsModel.wipeMessagesAfter,
            //                   style: textTheme.bodyMedium?.copyWith(
            //                     fontSize: 12.sp,
            //                     color: colorScheme.primary,
            //                   )),

            //               Icon(Icons.expand_more),
            //             ],
            //           ),
            //         ),
            //         choices: wipeMessagesList,
            //         onSelected: (value) {
            //           if (value != sharedChatSettingsModel.wipeMessagesAfter) {
            //             chatSettingsService.updateContactNotificationInChatRoom(
            //                 chatRoomId: chatRoomId,
            //                 contactId: contactId,
            //                 wipeMessagesAfter: value);
            //             CustomSnackBar(context).show(
            //                 message: AppLocalizations.of(context)!
            //                     .wipeMessagesRequestSent,
            //                 isError: false);
            //           }
            //         })),
            _toggleItem(
                context: context,
                title: 'Delete for Everyone',
                icon: R.images.clean,
                value: sharedChatSettingsModel.allowDeleteForEveryone,
                onTap: () async {
                  final newSettings = sharedChatSettingsModel.copyWith(
                      allowDeleteForEveryone:
                          !sharedChatSettingsModel.allowDeleteForEveryone);
                  await chatSettingsService.updateSharedChatSettings(
                      chatRoomId: chatRoomId, settings: newSettings);
                  CustomSnackBar(context).show(
                      message:
                          'Request to update Delete for Everyone setting sent',
                      isError: false);
                }),
          ],
        ),
      ),
    );
  }

  Widget _toggleItem(
      {required BuildContext context,
      Widget? trailing,
      required String title,
      required String icon,
      bool? value,
      Function()? onTap}) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        ImageIcon(AssetImage(icon), size: 20.sp, color: colorScheme.tertiary),
        SizedBox(width: 6.w),
        Text(title,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14.sp,
            )),
        SizedBox(width: 6.w),
        trailing ??
            Transform.scale(
              scale: 0.8,
              child: CustomSwitch(
                value: value!,
                onTap: onTap,
              ),
            ),
        SizedBox(
            height: 26.h,
            child: VerticalDivider(
              color: colorScheme.outline,
              thickness: 1,
              width: 30.w,
            ))
      ],
    );
  }
}
