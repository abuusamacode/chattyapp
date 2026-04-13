import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:chattik/l10n/app_localizations.dart' show AppLocalizations;
import 'package:chattik/screens/dashboard/chats/chat/service/chat_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_settings_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../model/message_model.dart';

class GetShareSettingsDialog extends StatelessWidget {
  final SharedNotificationModel notification;
  final SharedChatSettingsModel sharedChatSettings;
  final String contactId;
  final String name;
  final String chatRoomId;
  final WidgetRef ref;

  const GetShareSettingsDialog({
    super.key,
    required this.notification,
    required this.contactId,
    required this.name,
    required this.chatRoomId,
    required this.sharedChatSettings,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final changedSettings = _getChangedSettings(notification);

    if (changedSettings.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      padding: EdgeInsets.symmetric(vertical: 40.h, horizontal: 23.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Column(
        children: [
          Text(
            name,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(
              fontSize: 22.sp,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            AppLocalizations.of(context)!.changedFollowingSettings,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 22.sp,
              color: colorScheme.tertiaryFixed,
            ),
          ),
          SizedBox(height: 10.h),

          // Display changed settings
          ...changedSettings.map((entry) {
            final settingKey = entry.key;
            final settingLabel = _formatSettingName(settingKey);
            final settingValue = entry.value;
            final isDisabled = settingValue.toLowerCase() == 'disabled';
            final statusColor =
                isDisabled ? colorScheme.error : colorScheme.primary;

            return Padding(
              padding: EdgeInsets.only(bottom: 4.h),
              child: RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 18.sp,
                    color: colorScheme.tertiaryFixed,
                  ),
                  children: [
                    TextSpan(text: '$settingLabel '),
                    TextSpan(
                      text: settingValue.capitalize(),
                      style: textTheme.bodyLarge?.copyWith(
                        fontSize: 18.sp,
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          SizedBox(height: 15.h),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    _handleSettings(true, context);
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(5.r),
                      border:
                          Border.all(color: colorScheme.secondary, width: 2),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.check,
                        color: colorScheme.secondary,
                        size: 30.sp,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 25.w),
              Expanded(
                child: InkWell(
                  onTap: () {
                    _handleSettings(false, context);
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(5.r),
                      border: Border.all(color: colorScheme.error, width: 2),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.close,
                        color: colorScheme.error,
                        size: 30.sp,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<MapEntry<String, String>> _getChangedSettings(
      SharedNotificationModel notification) {
    final settingsMap = notification.toJson();
    final List<MapEntry<String, String>> changed = [];

    for (final entry in settingsMap.entries) {
      if (entry.value != "none" && entry.key != "newConversation") {
        changed.add(MapEntry(entry.key, entry.value)); // Keep raw key for logic
      }
    }

    return changed;
  }

  String _formatSettingName(String key) {
    // Convert camelCase to Title Case
    return key.replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (match) {
      return '${match.group(1)} ${match.group(2)}';
    }).replaceFirstMapped(
        RegExp(r'^[a-z]'), (match) => match.group(0)!.toUpperCase());
  }

  void _handleSettings(bool accepted, BuildContext context) async {
    final chatSettings = ChatSettingsService();

    // Check if contact request is accepted before processing settings
    final isContactRequestAccepted =
        await chatSettings.isContactRequestAccepted(
      chatRoomId: chatRoomId,
      contactId: contactId,
    );

    if (!isContactRequestAccepted) {
      // Contact request not accepted, reject the settings change
      chatSettings.updateMyNotificationInChatRoom(
        chatRoomId: chatRoomId,
        resetAllToNone: true,
      );
      ChatService().sendMessage(
          contactId: contactId,
          message:
              "Contact request must be accepted before changing shared settings",
          type: MessageType.chatNotification.toShortString(),
          ref: ref,
          onFailed: (String error) {
            CustomSnackBar(context).show(message: error, isError: true);
          });
      return;
    }

    if (!accepted) {
      chatSettings.updateMyNotificationInChatRoom(
        chatRoomId: chatRoomId,
        resetAllToNone: true,
      );
      ChatService().sendMessage(
          contactId: contactId,
          message: "rejected chat settings",
          type: MessageType.chatNotification.toShortString(),
          ref: ref,
          onFailed: (String error) {
            CustomSnackBar(context).show(message: error, isError: true);
          });
      return;
    }

    var updatedSettings = sharedChatSettings;

    for (final setting in _getChangedSettings(notification)) {
      final key = setting.key;
      final rawValue = setting.value;

      final isEnabled = rawValue == 'enabled';
      final bool value = isEnabled;
      switch (key) {
        case 'wipeMessagesAfter':
          updatedSettings =
              updatedSettings.copyWith(wipeMessagesAfter: rawValue);
          break;
        case 'screenshots':
          updatedSettings = updatedSettings.copyWith(screenshots: value);
          break;
        case 'messageCopy':
          updatedSettings = updatedSettings.copyWith(messageCopy: value);
          break;
        case 'messageForward':
          updatedSettings = updatedSettings.copyWith(messageForward: value);
          break;
        case 'messageSharing':
          updatedSettings = updatedSettings.copyWith(messageSharing: value);
          break;
        case 'messageExport':
          updatedSettings = updatedSettings.copyWith(messageExport: value);
          break;
        case 'messageDeliveryStatus':
          updatedSettings =
              updatedSettings.copyWith(messageDeliveryStatus: value);
          break;
        case 'savedMediaToGallery':
          updatedSettings =
              updatedSettings.copyWith(savedMediaToGallery: value);
          break;
        case 'coverMessages':
          updatedSettings = updatedSettings.copyWith(coverMessages: value);
          break;
        case 'clearMessageOffscreen':
          updatedSettings =
              updatedSettings.copyWith(clearMessageOffscreen: value);
          break;
        default:
          break;
      }
    }

    chatSettings.updateSharedChatSettings(
      chatRoomId: chatRoomId,
      settings: updatedSettings,
    );
    chatSettings.updateMyNotificationInChatRoom(
      chatRoomId: chatRoomId,
      resetAllToNone: true,
    );
    ChatService().sendMessage(
        contactId: contactId,
        message: "accepted chat settings",
        type: MessageType.chatNotification.toShortString(),
        ref: ref,
        onFailed: (String error) {
          CustomSnackBar(context).show(message: error, isError: true);
        });
  }
}

extension StringCasingExtension on String {
  String capitalize() =>
      isNotEmpty ? '${this[0].toUpperCase()}${substring(1)}' : this;
}
