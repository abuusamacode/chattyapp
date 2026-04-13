import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_settings_service.dart';
import 'package:flutter/material.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/app_data/service/database_service.dart';

class ShareSettingsValidator {
  static ShareSettingsValidator? _instance;
  ShareSettingsValidator._internal();

  static ShareSettingsValidator get instance {
    _instance ??= ShareSettingsValidator._internal();
    return _instance!;
  }

  factory ShareSettingsValidator() => instance;

  /// Validates if a specific share setting action is allowed for individual chat
  Future<bool> canPerformAction({
    required String chatRoomId,
    required String contactId,
    required String
        action, // 'copy', 'forward', 'share', 'export', 'screenshot'
    required BuildContext context,
  }) async {
    try {
      // Check if contact request is accepted first
      final isContactRequestAccepted =
          await ChatSettingsService().isContactRequestAccepted(
        chatRoomId: chatRoomId,
        contactId: contactId,
      );

      if (!isContactRequestAccepted) {
        _showContactRequestError(context);
        return false;
      }

      // Get shared chat settings from Firebase
      final sharedSettings = await _getSharedChatSettings(chatRoomId);
      if (sharedSettings == null) {
        // If no settings found, allow by default
        return true;
      }

      // Validate the specific action
      final isAllowed = _isSettingEnabled(sharedSettings, action);
      if (!isAllowed) {
        _showSettingDisabledError(context, action);
      }

      return isAllowed;
    } catch (e) {
      print('Error validating share settings: $e');
      // On error, allow the action but log it
      return true;
    }
  }

  /// Get shared chat settings from Firebase
  Future<SharedChatSettingsModel?> _getSharedChatSettings(
      String chatRoomId) async {
    try {
      final snapshot = await DatabaseService.instance.database
          .ref('chatRooms/$chatRoomId/sharedChatSettings')
          .get();

      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        return SharedChatSettingsModel.fromJson(data);
      }
    } catch (e) {
      print('Error fetching shared chat settings: $e');
    }
    return null;
  }

  /// Validates specific setting based on shared settings
  bool _isSettingEnabled(SharedChatSettingsModel settings, String action) {
    switch (action) {
      case 'copy':
        return settings.messageCopy;
      case 'forward':
        return settings.messageForward;
      case 'share':
        return settings.messageSharing;
      case 'export':
        return settings.messageExport;
      case 'screenshot':
        return settings.screenshots;
      case 'saveMedia':
        return settings.savedMediaToGallery;
      default:
        return false;
    }
  }

  /// Shows error message for disabled setting
  void _showSettingDisabledError(BuildContext context, String action) {
    final actionName = _formatActionName(action);
    CustomSnackBar(context).show(
      message: "$actionName is disabled for this chat",
      isError: true,
    );
  }

  /// Shows error message for contact request not accepted
  void _showContactRequestError(BuildContext context) {
    CustomSnackBar(context).show(
      message: "Contact request must be accepted before performing this action",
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
      default:
        return 'This action';
    }
  }

  /// Validates and performs action with proper error handling
  Future<bool> validateAndPerform({
    required String chatRoomId,
    required String contactId,
    required String action,
    required BuildContext context,
    required Function() onAllowed,
  }) async {
    final isAllowed = await canPerformAction(
      chatRoomId: chatRoomId,
      contactId: contactId,
      action: action,
      context: context,
    );

    if (isAllowed) {
      onAllowed();
      return true;
    }
    return false;
  }

  /// Check if screenshots are enabled for a chat
  Future<bool> canTakeScreenshots({
    required String chatRoomId,
    required String contactId,
  }) async {
    try {
      final isContactRequestAccepted =
          await ChatSettingsService().isContactRequestAccepted(
        chatRoomId: chatRoomId,
        contactId: contactId,
      );

      if (!isContactRequestAccepted) return false;

      final sharedSettings = await _getSharedChatSettings(chatRoomId);
      return sharedSettings?.screenshots ?? true;
    } catch (e) {
      print('Error checking screenshot permission: $e');
      return true; // Default to allowing on error
    }
  }

  /// Validates if an action is allowed based on a message snapshot (synchronous)
  /// This is used when message has per-message shared settings attached
  bool isActionAllowedBySnapshot({
    required SharedChatSettingsModel? snapshot,
    required String action,
  }) {
    // If no snapshot provided, use defaults (all false, allowing no actions)
    if (snapshot == null) {
      return false;
    }

    return _isSettingEnabled(snapshot, action);
  }

  /// Validates and performs action using message snapshot (synchronous)
  /// Preferred method when message has per-message snapshot available
  bool validateSnapshotAndPerform({
    required SharedChatSettingsModel? snapshot,
    required String action,
    required BuildContext context,
    required Function() onAllowed,
  }) {
    if (isActionAllowedBySnapshot(snapshot: snapshot, action: action)) {
      onAllowed();
      return true;
    } else {
      _showSettingDisabledError(context, action);
      return false;
    }
  }

  /// Check if screenshots should be protected based on ANY participant's settings
  /// For individual chats: protect if EITHER user has disabled screenshots
  /// For group chats: protect if ANY member has disabled screenshots
  Future<bool?> shouldProtectScreenshots({
    required String chatRoomId,
    String? contactId,
    bool isGroup = false,
  }) async {
    try {
      if (isGroup) {
        // For group chats, check if any member has disabled screenshots
        // This would require checking group shared settings
        // TODO: Implement when group shared settings API is available
        return false;
      } else if (contactId != null) {
        // For individual chats, protect if EITHER participant has disabled screenshots
        // The canTakeScreenshots method already checks the combined restrictions
        // If either the current user or the contact has disabled screenshots, it returns false
        final canTake = await canTakeScreenshots(
          chatRoomId: chatRoomId,
          contactId: contactId,
        );
        return !canTake; // Protect if either participant has restrictions
      }
      return false;
    } catch (e) {
      print('Error checking multi-participant screenshot protection: $e');
      return null; // Return null on error to signal the caller
    }
  }
}
