import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_shared_settings_service.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GetGroupShareSettingsDialog extends StatelessWidget {
  final List<Map<String, dynamic>> requests;
  final GroupSharedSettings sharedSettings;
  final String groupId;
  final List<ContactUserModel> groupMembers; // Add group members to get names
  final WidgetRef ref;

  const GetGroupShareSettingsDialog({
    super.key,
    required this.requests,
    required this.sharedSettings,
    required this.groupId,
    required this.groupMembers,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    // Validate requests
    if (requests.isEmpty) {
      return const SizedBox.shrink();
    }

    // Group requests by requester to show a summary
    final Map<String, List<Map<String, dynamic>>> requestsByRequester = {};
    for (final request in requests) {
      final requesterId = request['requesterId']?.toString();
      if (requesterId != null) {
        requestsByRequester.putIfAbsent(requesterId, () => []).add(request);
      }
    }

    // Create setting changes list similar to regular chat dialog
    final settingChanges = requests.map((request) {
      final settingKey = request['settingKey']?.toString() ?? 'unknown';
      final requestedValue = request['requestedValue'] as bool? ?? false;
      return MapEntry(settingKey, requestedValue ? 'enabled' : 'disabled');
    }).toList();

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      padding: EdgeInsets.symmetric(vertical: 40.h, horizontal: 23.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _getDisplayTitle(requestsByRequester),
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(
              fontSize: 22.sp,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            requests.length > 1
                ? AppLocalizations.of(context)!
                    .wantToChangeFollowingGroupSettings
                : AppLocalizations.of(context)!.wantsToChangeGroupSetting,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 22.sp,
              color: colorScheme.tertiaryFixed,
            ),
          ),
          SizedBox(height: 10.h),

          // Display all requested setting changes
          ...settingChanges.map((entry) {
            final settingKey = entry.key;
            final settingLabel =
                _formatSettingName(settingKey, context: context);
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
                    _handleAllSettings(context, true);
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
                    _handleAllSettings(context, false);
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

  String _getDisplayTitle(
      Map<String, List<Map<String, dynamic>>> requestsByRequester) {
    if (requestsByRequester.length == 1) {
      // Single requester - find their name
      final requesterId = requestsByRequester.keys.first;
      final requester = groupMembers.firstWhere(
        (member) => member.phone.completePhoneNo == requesterId,
        orElse: () => groupMembers.first,
      );
      return requester.name.name;
    } else {
      // Multiple requesters
      return "${requestsByRequester.length} members";
    }
  }

  String _formatSettingName(String settingKey,
      {required BuildContext context}) {
    switch (settingKey) {
      case 'screenShots':
        return AppLocalizations.of(context)!.screenshots;
      case 'messageCopy':
        return AppLocalizations.of(context)!.messageCopy;
      case 'messageForwarding':
        return AppLocalizations.of(context)!.messageForwarding;
      case 'messageSharing':
        return AppLocalizations.of(context)!.messageSharing;
      case 'messageExport':
        return AppLocalizations.of(context)!.messageExport;
      case 'messageDeliveryStatus':
        return AppLocalizations.of(context)!.messageDeliveryStatus;
      case 'saveMediaToGallery':
        return AppLocalizations.of(context)!.saveMediaToGallery;
      default:
        // Convert camelCase to Title Case
        return settingKey.replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (match) {
          return '${match.group(1)} ${match.group(2)}';
        }).replaceFirstMapped(
            RegExp(r'^[a-z]'), (match) => match.group(0)!.toUpperCase());
    }
  }

  void _handleAllSettings(BuildContext context, bool accepted) {
    // Close dialog first
    Navigator.of(context).pop();

    // Debug: Print the request data to see what we're working with
    print("DEBUG: Number of requests: ${requests.length}");
    for (int i = 0; i < requests.length; i++) {
      print("DEBUG: Request $i: ${requests[i]}");
    }

    final groupSharedSettingsService = GroupSharedSettingsService();

    if (!accepted) {
      // Reject all requests
      for (final request in requests) {
        final requestId = request['requestId']?.toString();
        print("DEBUG: Rejecting requestId: $requestId");
        if (requestId != null) {
          groupSharedSettingsService.rejectSharedSettingRequest(
            groupId: groupId,
            requestId: requestId,
            context: context,
          );
        } else {
          print("DEBUG: requestId is null for request: $request");
        }
      }

      // Send group notification message
      GroupChatService().sendGroupMessage(
        groupId: groupId,
        message: AppLocalizations.of(context)!.rejectedGroupSettings,
        type: MessageType.chatNotification.toShortString(),
        ref: ref,
        onFailed: (String error) {
          print("Failed to send rejection notification: $error");
        },
      );
      return;
    }

    // Approve all requests
    for (final request in requests) {
      final requestId = request['requestId']?.toString();
      print("DEBUG: Approving requestId: $requestId");
      if (requestId != null) {
        groupSharedSettingsService.approveSharedSettingRequest(
          groupId: groupId,
          requestId: requestId,
          context: context,
        );
      } else {
        print("DEBUG: requestId is null for request: $request");
      }
    }

    // Send group notification message
    GroupChatService().sendGroupMessage(
      groupId: groupId,
      message: AppLocalizations.of(context)!.acceptedGroupSettings,
      type: MessageType.chatNotification.toShortString(),
      ref: ref,
      onFailed: (String error) {
        print("Failed to send acceptance notification: $error");
      },
    );
  }
}

extension StringCasingExtension on String {
  String capitalize() =>
      isNotEmpty ? '${this[0].toUpperCase()}${substring(1)}' : this;
}
