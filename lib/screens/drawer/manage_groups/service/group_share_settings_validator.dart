import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:flutter/material.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';

class GroupShareSettingsValidator {
  static const GroupShareSettingsValidator _instance =
      GroupShareSettingsValidator._internal();
  factory GroupShareSettingsValidator() => _instance;
  const GroupShareSettingsValidator._internal();

  /// Validates if a specific share setting action is allowed for group chat
  bool canPerformAction({
    required GroupSharedSettings sharedSettings,
    required String
        action, // 'copy', 'forward', 'share', 'export', 'screenshot', 'saveMedia'
    required BuildContext context,
  }) {
    final isAllowed = _isSettingEnabled(sharedSettings, action);

    if (!isAllowed) {
      _showSettingDisabledError(context, action);
    }

    return isAllowed;
  }

  /// Validates specific setting based on group shared settings
  bool _isSettingEnabled(GroupSharedSettings settings, String action) {
    switch (action) {
      case 'copy':
        return settings.messageCopy;
      case 'forward':
        return settings.messageForwarding;
      case 'share':
        return settings.messageSharing;
      case 'export':
        return settings.messageExport;
      case 'screenshot':
        return settings.screenShots;
      case 'saveMedia':
        return settings.saveMediaToGallery;
      case 'deliveryStatus':
        return settings.messageDeliveryStatus;
      default:
        return false;
    }
  }

  /// Shows error message for disabled setting
  void _showSettingDisabledError(BuildContext context, String action) {
    final actionName = _formatActionName(action);
    CustomSnackBar(context).show(
      message: "$actionName is disabled for this group",
      isError: true,
    );
  }

  /// Formats action name for display
  String _formatActionName(String action) {
    switch (action) {
      case 'copy':
        return 'Message copying';
      case 'forward':
        return 'Message forwarding';
      case 'share':
        return 'Message sharing';
      case 'export':
        return 'Message export';
      case 'screenshot':
        return 'Screenshots';
      case 'saveMedia':
        return 'Save media to gallery';
      case 'deliveryStatus':
        return 'Message delivery status';
      default:
        return 'This action';
    }
  }

  /// Validates and performs action with proper error handling
  bool validateAndPerform({
    required GroupSharedSettings sharedSettings,
    required String action,
    required BuildContext context,
    required Function() onAllowed,
  }) {
    final isAllowed = canPerformAction(
      sharedSettings: sharedSettings,
      action: action,
      context: context,
    );

    if (isAllowed) {
      onAllowed();
      return true;
    }
    return false;
  }

  /// Check if screenshots are enabled
  bool canTakeScreenshots(GroupSharedSettings settings) {
    return settings.screenShots;
  }

  /// Check if media can be saved to gallery
  bool canSaveMediaToGallery(GroupSharedSettings settings) {
    return settings.saveMediaToGallery;
  }
}
