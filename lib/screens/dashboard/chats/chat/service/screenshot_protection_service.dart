import 'package:flutter/material.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/share_settings_validator.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:screen_protector/screen_protector.dart';

/// Enum to track screenshot protection context
enum ProtectionContext {
  chatRoom,
  conversationLogs,
  callLogs,
  other,
}

class ScreenshotProtectionService {
  static const ScreenshotProtectionService _instance =
      ScreenshotProtectionService._internal();
  factory ScreenshotProtectionService() => _instance;
  const ScreenshotProtectionService._internal();

  // State tracking to prevent redundant protection enable/disable calls
  static ProtectionContext _currentContext = ProtectionContext.other;
  static bool _isCurrentlyProtected = false;
  static String? _lastProtectedChatRoomId;

  /// Enable or disable screenshot protection for individual chat
  Future<void> updateScreenshotProtection({
    required String chatRoomId,
    required String contactId,
    required BuildContext context,
  }) async {
    try {
      final canTakeScreenshots =
          await ShareSettingsValidator().canTakeScreenshots(
        chatRoomId: chatRoomId,
        contactId: contactId,
      );

      if (canTakeScreenshots) {
        await ScreenProtector.protectDataLeakageOff();
        _isCurrentlyProtected = false;
      } else {
        await ScreenProtector.protectDataLeakageOn();
        _isCurrentlyProtected = true;
        _lastProtectedChatRoomId = chatRoomId;
      }
    } catch (e) {
      print('Error updating screenshot protection: $e');
      // On error, disable protection to avoid blocking user
      await ScreenProtector.protectDataLeakageOff();
      _isCurrentlyProtected = false;
    }
  }

  /// Enable or disable screenshot protection for group chat
  Future<void> updateGroupScreenshotProtection({
    required GroupSharedSettings sharedSettings,
  }) async {
    try {
      if (sharedSettings.screenShots) {
        await ScreenProtector.protectDataLeakageOff();
        _isCurrentlyProtected = false;
      } else {
        await ScreenProtector.protectDataLeakageOn();
        _isCurrentlyProtected = true;
      }
    } catch (e) {
      print('Error updating group screenshot protection: $e');
      // On error, disable protection to avoid blocking user
      await ScreenProtector.protectDataLeakageOff();
      _isCurrentlyProtected = false;
    }
  }

  /// Disable screenshot protection (call when leaving chat screens)
  Future<void> disableScreenshotProtection() async {
    try {
      await ScreenProtector.protectDataLeakageOff();
      _isCurrentlyProtected = false;
      _currentContext = ProtectionContext.other;
      _lastProtectedChatRoomId = null;
    } catch (e) {
      print('Error disabling screenshot protection: $e');
    }
  }

  /// Check if screenshots are currently blocked
  bool isScreenshotProtectionEnabled() {
    return _isCurrentlyProtected;
  }

  /// Get current protection context
  ProtectionContext getCurrentContext() {
    return _currentContext;
  }

  /// Set the current protection context
  void setCurrentContext(ProtectionContext context) {
    _currentContext = context;
  }

  /// Update protection context (used for tracking which screen is protected)
  Future<void> updateProtectionContext(
    ProtectionContext context, {
    required String chatRoomId,
    required bool shouldProtect,
  }) async {
    // Avoid redundant updates
    if (_currentContext == context && _isCurrentlyProtected == shouldProtect) {
      return;
    }

    _currentContext = context;

    if (shouldProtect) {
      await ScreenProtector.protectDataLeakageOn();
      _isCurrentlyProtected = true;
      _lastProtectedChatRoomId = chatRoomId;
    } else {
      await ScreenProtector.protectDataLeakageOff();
      _isCurrentlyProtected = false;
    }
  }

  /// Get the last protected chat room ID
  String? getLastProtectedChatRoomId() {
    return _lastProtectedChatRoomId;
  }

  /// Clear all protection state (e.g., on logout)
  Future<void> clearProtectionState() async {
    try {
      await ScreenProtector.protectDataLeakageOff();
    } catch (e) {
      print('Error clearing protection state: $e');
    }
    _currentContext = ProtectionContext.other;
    _isCurrentlyProtected = false;
    _lastProtectedChatRoomId = null;
  }
}
