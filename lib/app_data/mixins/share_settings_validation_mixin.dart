import 'package:flutter/material.dart';
import 'package:chattik/app_data/service/validation/share_settings_validation_service.dart';
import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';

mixin IndividualChatValidationMixin<T extends StatefulWidget> on State<T> {
  final _validationService = ShareSettingsValidationService();

  /// Validate and execute action for individual chat
  Future<bool> validateAndExecuteIndividualAction({
    required String chatRoomId,
    required String contactId,
    required ShareSettingAction action,
    required VoidCallback onExecute,
    SharedChatSettingsModel? sharedSettings,
    bool showErrorSnackBar = true,
  }) async {
    final result = await _validationService.validateIndividualChatAction(
      chatRoomId: chatRoomId,
      contactId: contactId,
      action: action,
      sharedSettings: sharedSettings,
    );

    if (result.isValid) {
      onExecute();
      return true;
    } else {
      if (showErrorSnackBar && result.errorMessage != null) {
        CustomSnackBar(context).show(
          message: result.errorMessage!,
          isError: true,
        );
      }
      return false;
    }
  }

  /// Check if action is allowed without executing
  Future<bool> isIndividualActionAllowed({
    required String chatRoomId,
    required String contactId,
    required ShareSettingAction action,
    SharedChatSettingsModel? sharedSettings,
  }) async {
    final result = await _validationService.validateIndividualChatAction(
      chatRoomId: chatRoomId,
      contactId: contactId,
      action: action,
      sharedSettings: sharedSettings,
    );
    return result.isValid;
  }
}

mixin GroupChatValidationMixin<T extends StatefulWidget> on State<T> {
  final _validationService = ShareSettingsValidationService();

  /// Validate and execute action for group chat
  bool validateAndExecuteGroupAction({
    required String groupId,
    required String userId,
    required ShareSettingAction action,
    required VoidCallback onExecute,
    required GroupChatModel groupModel,
    bool showErrorSnackBar = true,
  }) {
    final result = _validationService.validateGroupChatAction(
      groupId: groupId,
      userId: userId,
      action: action,
      groupModel: groupModel,
    );

    if (result.isValid) {
      onExecute();
      return true;
    } else {
      if (showErrorSnackBar && result.errorMessage != null) {
        CustomSnackBar(context).show(
          message: result.errorMessage!,
          isError: true,
        );
      }
      return false;
    }
  }

  /// Check if action is allowed without executing
  bool isGroupActionAllowed({
    required String groupId,
    required String userId,
    required ShareSettingAction action,
    required GroupChatModel groupModel,
  }) {
    final result = _validationService.validateGroupChatAction(
      groupId: groupId,
      userId: userId,
      action: action,
      groupModel: groupModel,
    );
    return result.isValid;
  }

  /// Helper to check if user is admin
  bool isUserAdmin(String userId, GroupChatModel groupModel) {
    return groupModel.groupAdmins.contains(userId);
  }
}
