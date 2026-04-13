import 'package:chattik/screens/dashboard/chats/chat/service/chat_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/share_settings_validator.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/provider/screenshot_protection_provider.dart';

/// Service to handle screenshot notifications across different screens
/// Ensures notifications are sent with proper screen context information
class ScreenshotNotificationService {
  static final ScreenshotNotificationService _instance =
      ScreenshotNotificationService._internal();

  factory ScreenshotNotificationService() => _instance;
  const ScreenshotNotificationService._internal();

  /// Get human-readable screen context name
  String _getScreenContextName(ScreenContext context) {
    return switch (context) {
      ScreenContext.chatRoom => 'chat',
      ScreenContext.chatProfile => 'chat profile',
      ScreenContext.groupChat => 'group chat',
      ScreenContext.groupChatProfile => 'group chat profile',
      ScreenContext.conversationLogs => 'conversation logs',
      ScreenContext.callLogs => 'call logs',
      ScreenContext.other => 'unknown screen',
    };
  }

  /// Send screenshot notification for individual chat
  ///
  /// The notification is sent with the format: "User took screenshot on [screen]"
  /// This is sent to the contact regardless of protection settings.
  Future<void> sendIndividualChatScreenshotNotification({
    required String chatRoomId,
    required String contactId,
    required ScreenContext screenContext,
    required WidgetRef ref,
  }) async {
    try {
      // Validate that we have a valid chat context
      if (chatRoomId.isEmpty || contactId.isEmpty) {
        print(
            'Warning: Invalid chat room ID or contact ID for screenshot notification');
        return;
      }

      // Get the screen context name
      final screenName = _getScreenContextName(screenContext);

      // Create the notification message with screen context
      // The messaging system will automatically prepend the sender's name
      final notificationMessage = 'took screenshot on $screenName';

      // Send the message
      ChatService().sendMessage(
        contactId: contactId,
        message: notificationMessage,
        type: MessageType.chatNotification.toShortString(),
        ref: ref,
        onFailed: (error) {
          print('Error sending screenshot notification for chat: $error');
        },
      );
    } catch (e) {
      print('Error in sendIndividualChatScreenshotNotification: $e');
    }
  }

  /// Send screenshot notification for group chat
  ///
  /// The notification is sent with the format: "User took screenshot on [screen]"
  /// This is sent to the group regardless of protection settings.
  Future<void> sendGroupScreenshotNotification({
    required String groupId,
    required ScreenContext screenContext,
    required WidgetRef ref,
  }) async {
    try {
      // Validate that we have a valid group ID
      if (groupId.isEmpty) {
        print('Warning: Invalid group ID for screenshot notification');
        return;
      }

      // Get the screen context name
      final screenName = _getScreenContextName(screenContext);

      // Create the notification message with screen context
      final notificationMessage = 'took screenshot of $screenName';

      // Send the message to the group
      GroupChatService().sendGroupMessage(
        groupId: groupId,
        message: notificationMessage,
        type: MessageType.chatNotification.toShortString(),
        ref: ref,
        onFailed: (error) {
          print('Error sending screenshot notification for group: $error');
        },
      );
    } catch (e) {
      print('Error in sendGroupScreenshotNotification: $e');
    }
  }

  /// Check if screenshots are disabled for an individual chat
  ///
  /// Returns true if screenshots are disabled (protection is enabled),
  /// false if screenshots are allowed.
  Future<bool> areScreenshotsDisabled({
    required String chatRoomId,
    required String contactId,
  }) async {
    try {
      // Use validator to check if screenshots are allowed
      final canTakeScreenshots =
          await ShareSettingsValidator().canTakeScreenshots(
        chatRoomId: chatRoomId,
        contactId: contactId,
      );

      // Return inverted: if can take -> not disabled, if cannot take -> disabled
      return !canTakeScreenshots;
    } catch (e) {
      print('Error checking if screenshots are disabled: $e');
      // Default to allowing screenshots on error
      return false;
    }
  }

  /// Check if screenshots are disabled for a group chat
  ///
  /// Returns true if any member has disabled screenshots,
  /// false if all members allow screenshots.
  Future<bool> areGroupScreenshotsDisabled({
    required dynamic groupSharedSettings,
  }) async {
    try {
      // Check the group's screenshot setting
      if (groupSharedSettings != null &&
          groupSharedSettings.screenShots != null) {
        // screenShots = true means allow screenshots
        // screenShots = false means disable screenshots
        return !groupSharedSettings.screenShots;
      }
      // Default to allowing screenshots on error
      return false;
    } catch (e) {
      print('Error checking if group screenshots are disabled: $e');
      return false;
    }
  }

  /// Send screenshot notification to multiple contacts
  /// Used by Phase 2 screens (home, conversation, call logs)
  Future<void> sendBroadcastScreenshotNotification({
    required List<String> contactIds,
    required ScreenContext screenContext,
    required WidgetRef ref,
  }) async {
    try {
      if (contactIds.isEmpty) {
        print('Warning: No contacts to notify for screenshot');
        return;
      }

      // Get the screen context name
      final screenName = _getScreenContextName(screenContext);

      // Create the notification message with screen context
      final notificationMessage = 'took screenshot on $screenName';

      // Send to each contact
      for (final contactId in contactIds) {
        try {
          ChatService().sendMessage(
            contactId: contactId,
            message: notificationMessage,
            type: MessageType.chatNotification.toShortString(),
            ref: ref,
            onFailed: (error) {
              print(
                  'Error sending screenshot notification to $contactId: $error');
            },
          );
        } catch (e) {
          print('Error sending notification to contact $contactId: $e');
        }
      }
    } catch (e) {
      print('Error in sendBroadcastScreenshotNotification: $e');
    }
  }

  /// Send screenshot notification to multiple groups
  /// Used by Phase 2 screens
  Future<void> sendGroupBroadcastScreenshotNotification({
    required List<String> groupIds,
    required ScreenContext screenContext,
    required WidgetRef ref,
  }) async {
    try {
      if (groupIds.isEmpty) {
        print('Warning: No groups to notify for screenshot');
        return;
      }

      // Get the screen context name
      final screenName = _getScreenContextName(screenContext);

      // Create the notification message with screen context
      final notificationMessage = 'took screenshot on $screenName';

      // Send to each group
      for (final groupId in groupIds) {
        try {
          GroupChatService().sendGroupMessage(
            groupId: groupId,
            message: notificationMessage,
            type: MessageType.chatNotification.toShortString(),
            ref: ref,
            onFailed: (error) {
              print(
                  'Error sending screenshot notification to group $groupId: $error');
            },
          );
        } catch (e) {
          print('Error sending notification to group $groupId: $e');
        }
      }
    } catch (e) {
      print('Error in sendGroupBroadcastScreenshotNotification: $e');
    }
  }
}
