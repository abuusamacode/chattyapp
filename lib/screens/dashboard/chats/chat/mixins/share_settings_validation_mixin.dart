import 'package:flutter/material.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/share_settings_validator.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_share_settings_validator.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/screenshot_protection_service.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';

/// Mixin to provide share settings validation functionality to chat screens
mixin ShareSettingsValidationMixin<T extends StatefulWidget> on State<T> {
  final _screenshotProtectionService = ScreenshotProtectionService();

  /// Apply screenshot protection for individual chat
  Future<void> applyIndividualChatProtection({
    required String chatRoomId,
    required String contactId,
  }) async {
    await _screenshotProtectionService.updateScreenshotProtection(
      chatRoomId: chatRoomId,
      contactId: contactId,
      context: context,
    );
  }

  /// Apply screenshot protection for group chat
  Future<void> applyGroupChatProtection({
    required GroupSharedSettings sharedSettings,
  }) async {
    await _screenshotProtectionService.updateGroupScreenshotProtection(
      sharedSettings: sharedSettings,
    );
  }

  /// Remove screenshot protection when leaving chat
  Future<void> removeScreenshotProtection() async {
    await _screenshotProtectionService.disableScreenshotProtection();
  }

  /// Validate individual chat action
  Future<bool> validateIndividualChatAction({
    required String chatRoomId,
    required String contactId,
    required String action,
  }) async {
    return await ShareSettingsValidator().canPerformAction(
      chatRoomId: chatRoomId,
      contactId: contactId,
      action: action,
      context: context,
    );
  }

  /// Validate group chat action
  bool validateGroupChatAction({
    required GroupSharedSettings sharedSettings,
    required String action,
  }) {
    return GroupShareSettingsValidator().canPerformAction(
      sharedSettings: sharedSettings,
      action: action,
      context: context,
    );
  }

  /// Execute action with validation for individual chat
  Future<void> executeWithIndividualValidation({
    required String chatRoomId,
    required String contactId,
    required String action,
    required VoidCallback onAllowed,
  }) async {
    await ShareSettingsValidator().validateAndPerform(
      chatRoomId: chatRoomId,
      contactId: contactId,
      action: action,
      context: context,
      onAllowed: onAllowed,
    );
  }

  /// Execute action with validation for group chat
  void executeWithGroupValidation({
    required GroupSharedSettings sharedSettings,
    required String action,
    required VoidCallback onAllowed,
  }) {
    GroupShareSettingsValidator().validateAndPerform(
      sharedSettings: sharedSettings,
      action: action,
      context: context,
      onAllowed: onAllowed,
    );
  }
}
