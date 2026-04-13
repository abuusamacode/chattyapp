import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_settings_service.dart';

class ShareSettingsValidationService {
  static final ShareSettingsValidationService _instance =
      ShareSettingsValidationService._internal();
  factory ShareSettingsValidationService() => _instance;
  ShareSettingsValidationService._internal();

  /// Validate if user can perform action based on individual chat shared settings
  Future<ValidationResult> validateIndividualChatAction({
    required String chatRoomId,
    required String contactId,
    required ShareSettingAction action,
    SharedChatSettingsModel? sharedSettings,
  }) async {
    try {
      // First check if contact request is accepted
      final isContactAccepted =
          await ChatSettingsService().isContactRequestAccepted(
        chatRoomId: chatRoomId,
        contactId: contactId,
      );

      if (!isContactAccepted) {
        return ValidationResult.failed(
            "Contact request must be accepted before performing this action");
      }

      // If no shared settings provided, assume allowed
      if (sharedSettings == null) {
        return ValidationResult.success();
      }

      // Check specific action permissions
      switch (action) {
        case ShareSettingAction.takeScreenshot:
          return sharedSettings.screenshots
              ? ValidationResult.success()
              : ValidationResult.failed(
                  "Screenshots are disabled for this chat");

        case ShareSettingAction.copyMessage:
          return sharedSettings.messageCopy
              ? ValidationResult.success()
              : ValidationResult.failed(
                  "Message copying is disabled for this chat");

        case ShareSettingAction.forwardMessage:
          return sharedSettings.messageForward
              ? ValidationResult.success()
              : ValidationResult.failed(
                  "Message forwarding is disabled for this chat");

        case ShareSettingAction.shareMessage:
          return sharedSettings.messageSharing
              ? ValidationResult.success()
              : ValidationResult.failed(
                  "Message sharing is disabled for this chat");

        case ShareSettingAction.exportMessage:
          return sharedSettings.messageExport
              ? ValidationResult.success()
              : ValidationResult.failed(
                  "Message export is disabled for this chat");

        case ShareSettingAction.showDeliveryStatus:
          return sharedSettings.messageDeliveryStatus
              ? ValidationResult.success()
              : ValidationResult.failed(
                  "Message delivery status is disabled for this chat");

        case ShareSettingAction.saveMediaToGallery:
          return sharedSettings.savedMediaToGallery
              ? ValidationResult.success()
              : ValidationResult.failed(
                  "Saving media to gallery is disabled for this chat");

        default:
          return ValidationResult.success();
      }
    } catch (e) {
      return ValidationResult.failed("Error validating chat permissions: $e");
    }
  }

  /// Validate if user can perform action based on group chat shared settings
  ValidationResult validateGroupChatAction({
    required String groupId,
    required String userId,
    required ShareSettingAction action,
    required GroupChatModel groupModel,
  }) {
    try {
      final sharedSettings = groupModel.sharedSettings;
      final isAdmin = groupModel.groupAdmins.contains(userId);

      // Check specific action permissions
      switch (action) {
        case ShareSettingAction.takeScreenshot:
          return sharedSettings.screenShots
              ? ValidationResult.success()
              : ValidationResult.failed(
                  "Screenshots are disabled for this group");

        case ShareSettingAction.copyMessage:
          return sharedSettings.messageCopy
              ? ValidationResult.success()
              : ValidationResult.failed(
                  "Message copying is disabled for this group");

        case ShareSettingAction.forwardMessage:
          return sharedSettings.messageForwarding
              ? ValidationResult.success()
              : ValidationResult.failed(
                  "Message forwarding is disabled for this group");

        case ShareSettingAction.shareMessage:
          return sharedSettings.messageSharing
              ? ValidationResult.success()
              : ValidationResult.failed(
                  "Message sharing is disabled for this group");

        case ShareSettingAction.exportMessage:
          return sharedSettings.messageExport
              ? ValidationResult.success()
              : ValidationResult.failed(
                  "Message export is disabled for this group");

        case ShareSettingAction.showDeliveryStatus:
          return sharedSettings.messageDeliveryStatus
              ? ValidationResult.success()
              : ValidationResult.failed(
                  "Message delivery status is disabled for this group");

        case ShareSettingAction.saveMediaToGallery:
          return sharedSettings.saveMediaToGallery
              ? ValidationResult.success()
              : ValidationResult.failed(
                  "Saving media to gallery is disabled for this group");

        // Group-specific permission checks
        case ShareSettingAction.sendMessage:
          if (groupModel.permissions.allowMessages == 'Admin' && !isAdmin) {
            return ValidationResult.failed(
                "Only admins can send messages in this group");
          }
          return ValidationResult.success();

        case ShareSettingAction.sendMedia:
          if (groupModel.permissions.fileSharing == 'Admin' && !isAdmin) {
            return ValidationResult.failed(
                "Only admins can send media in this group");
          }
          return ValidationResult.success();

        case ShareSettingAction.makeAudioCall:
          if (groupModel.permissions.allowAudioCalls == 'Admin' && !isAdmin) {
            return ValidationResult.failed(
                "Only admins can make audio calls in this group");
          }
          return ValidationResult.success();

        case ShareSettingAction.makeVideoCall:
          if (groupModel.permissions.allowVideoCalls == 'Admin' && !isAdmin) {
            return ValidationResult.failed(
                "Only admins can make video calls in this group");
          }
          return ValidationResult.success();

        case ShareSettingAction.shareLinks:
          if (groupModel.permissions.allowLinks == 'Admin' && !isAdmin) {
            return ValidationResult.failed(
                "Only admins can share links in this group");
          }
          return ValidationResult.success();

        case ShareSettingAction.sendGroupInvitation:
          if (groupModel.permissions.sendGroupInvitation == 'Admin' &&
              !isAdmin) {
            return ValidationResult.failed(
                "Only admins can send group invitations");
          }
          return ValidationResult.success();

        default:
          return ValidationResult.success();
      }
    } catch (e) {
      return ValidationResult.failed("Error validating group permissions: $e");
    }
  }
}

enum ShareSettingAction {
  takeScreenshot,
  copyMessage,
  forwardMessage,
  shareMessage,
  exportMessage,
  showDeliveryStatus,
  saveMediaToGallery,
  sendMessage,
  sendMedia,
  makeAudioCall,
  makeVideoCall,
  shareLinks,
  sendGroupInvitation,
}

class ValidationResult {
  final bool isValid;
  final String? errorMessage;

  ValidationResult._(this.isValid, this.errorMessage);

  factory ValidationResult.success() => ValidationResult._(true, null);
  factory ValidationResult.failed(String message) =>
      ValidationResult._(false, message);
}
