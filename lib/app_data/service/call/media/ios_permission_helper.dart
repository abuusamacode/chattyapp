import 'dart:io';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:chattik/app_data/service/call/media/media_permissions.dart';

class IOSPermissionHelper {
  static const IOSPermissionHelper _instance = IOSPermissionHelper._internal();
  factory IOSPermissionHelper() => _instance;
  const IOSPermissionHelper._internal();

  /// Show permission explanation dialog and guide to settings
  static Future<bool> showPermissionDialog({
    required BuildContext context,
    required Permission permission,
    required String title,
    required String message,
  }) async {
    if (!Platform.isIOS) return true;

    final status = await permission.status;

    if (status == PermissionStatus.granted) {
      return true;
    }

    if (status == PermissionStatus.permanentlyDenied) {
      return await _showSettingsDialog(
        context: context,
        title: title,
        message: '$message\n\nPlease enable this permission in Settings.',
      );
    }

    // Show explanation dialog before requesting permission
    final shouldRequest = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(AppLocalizations.of(context)!.allow),
            ),
          ],
        );
      },
    );

    if (shouldRequest != true) return false;

    // Request permission
    final result = await permission.request();

    if (result == PermissionStatus.permanentlyDenied) {
      return await _showSettingsDialog(
        context: context,
        title: title,
        message:
            '$message\n\nPermission was denied. Please enable it in Settings.',
      );
    }

    return result == PermissionStatus.granted;
  }

  /// Show dialog to guide user to settings
  static Future<bool> _showSettingsDialog({
    required BuildContext context,
    required String title,
    required String message,
  }) async {
    final shouldOpenSettings = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(AppLocalizations.of(context)!.settings),
            ),
          ],
        );
      },
    );

    if (shouldOpenSettings == true) {
      await openAppSettings();
    }

    return false;
  }

  /// Request camera permission with iOS-specific handling
  static Future<bool> requestCameraPermission(BuildContext context) async {
    if (!Platform.isIOS) {
      final result = await MediaPermissions.instance.requestCameraPermission();
      return result == PermissionStatus.granted;
    }

    return await showPermissionDialog(
      context: context,
      permission: Permission.camera,
      title: AppLocalizations.of(context)!.cameraAccess,
      message:
          AppLocalizations.of(context)!.chattickNeedsCameraAccessToTakePhotosAndVideosForSharingWithYourContactsAndMakingVideoCalls,
    );
  }

  /// Request microphone permission with iOS-specific handling
  static Future<bool> requestMicrophonePermission(BuildContext context) async {
    if (!Platform.isIOS) {
      final result =
          await MediaPermissions.instance.requestMicrophonePermission();
      return result == PermissionStatus.granted;
    }

    return await showPermissionDialog(
      context: context,
      permission: Permission.microphone,
      title: AppLocalizations.of(context)!.microphoneAccess,
      message:
          AppLocalizations.of(context)!.chattickNeedsMicrophoneAccessToRecordVoiceMessagesAndMakeVoiceVideoCallsWithYourContacts,
    );
  }

  /// Request notification permission with iOS-specific handling
  static Future<bool> requestNotificationPermission(
      BuildContext context) async {
    if (!Platform.isIOS) {
      final result =
          await MediaPermissions.instance.requestNotificationPermission();
      return result == PermissionStatus.granted;
    }

    return await showPermissionDialog(
      context: context,
      permission: Permission.notification,
      title: AppLocalizations.of(context)!.notificationAccess,
      message:
          AppLocalizations.of(context)!.chattickNeedsNotificationAccessToAlertYouAboutIncomingCallsAndMessagesWhenTheAppIsNotActive,
    );
  }

  /// Check if permission needs to be requested and show appropriate dialog
  static Future<bool> checkAndRequestPermission({
    required BuildContext context,
    required Permission permission,
  }) async {
    final status = await permission.status;

    if (status == PermissionStatus.granted) {
      return true;
    }

    String title, message;
    switch (permission) {
      case Permission.camera:
        title = AppLocalizations.of(context)!.cameraAccess;
        message =
            AppLocalizations.of(context)!.thisFeatureRequiresCameraAccessToTakePhotosAndVideos;
        break;
      case Permission.microphone:
        title = AppLocalizations.of(context)!.microphoneAccess;
        message = AppLocalizations.of(context)!.thisFeatureRequiresMicrophoneAccessToRecordAudio;
        break;
      case Permission.notification:
        title = AppLocalizations.of(context)!.notificationAccess;
        message = AppLocalizations.of(context)!.thisFeatureRequiresNotificationAccessToAlertYou;
        break;
      default:
        title = AppLocalizations.of(context)!.permissionRequired;
        message =
            AppLocalizations.of(context)!.thisFeatureRequiresAdditionalPermissionsToWorkProperly;
    }

    return await showPermissionDialog(
      context: context,
      permission: permission,
      title: title,
      message: message,
    );
  }
}
