import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:chattik/core/logging/app_logger.dart';

class NotificationPermissionHelper {
  static const NotificationPermissionHelper _instance =
      NotificationPermissionHelper._();
  const NotificationPermissionHelper._();

  static const NotificationPermissionHelper instance = _instance;

  /// Check and request all necessary notification permissions
  Future<bool> checkAndRequestNotificationPermissions() async {
    try {
      AppLogger.instance.d('Checking notification permissions...');

      // Step 1: Check Firebase Messaging permission
      final fcmSettings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
        announcement: false,
        carPlay: false,
        criticalAlert: false,
      );

      AppLogger.instance
          .d('FCM permission status: ${fcmSettings.authorizationStatus}');

      // Step 2: Check system notification permission (Android 13+)
      final systemPermissionStatus = await Permission.notification.status;
      AppLogger.instance
          .d('System notification permission: $systemPermissionStatus');

      if (systemPermissionStatus.isDenied) {
        AppLogger.instance.d('Requesting system notification permission...');
        final result = await Permission.notification.request();
        AppLogger.instance.d('Permission request result: $result');

        if (result.isPermanentlyDenied) {
          AppLogger.instance.w('Notification permission permanently denied');
          AppLogger.instance
              .i('User needs to enable notifications in device settings');
          return false;
        }

        if (result.isDenied) {
          AppLogger.instance.w('Notification permission denied by user');
          return false;
        }
      }

      // Step 3: Verify FCM token can be obtained
      try {
        final token = await FirebaseMessaging.instance.getToken();
        if (token != null) {
          AppLogger.instance.i(
              'FCM token obtained successfully: ${token.substring(0, 20)}...');
        } else {
          AppLogger.instance.e('Failed to obtain FCM token');
          return false;
        }
      } catch (e) {
        AppLogger.instance.e('Error getting FCM token', e);
        return false;
      }

      final allGranted =
          fcmSettings.authorizationStatus == AuthorizationStatus.authorized &&
              !systemPermissionStatus.isDenied;

      AppLogger.instance.i(allGranted
          ? 'All notification permissions granted'
          : 'Some permissions missing');
      return allGranted;
    } catch (e) {
      AppLogger.instance.e('Error checking notification permissions', e);
      return false;
    }
  }

  /// Check current notification permission status
  Future<Map<String, dynamic>> checkNotificationStatus() async {
    final result = <String, dynamic>{};

    try {
      // FCM Authorization Status
      final fcmSettings =
          await FirebaseMessaging.instance.getNotificationSettings();
      result['fcm_auth_status'] = fcmSettings.authorizationStatus.toString();
      result['fcm_alert'] = fcmSettings.alert.toString();
      result['fcm_badge'] = fcmSettings.badge.toString();
      result['fcm_sound'] = fcmSettings.sound.toString();

      // System Permission Status
      final systemStatus = await Permission.notification.status;
      result['system_permission'] = systemStatus.toString();

      // FCM Token
      try {
        final token = await FirebaseMessaging.instance.getToken();
        result['has_fcm_token'] = token != null;
        result['fcm_token_length'] = token?.length ?? 0;
      } catch (e) {
        result['fcm_token_error'] = e.toString();
      }

      // Platform info
      result['platform'] = defaultTargetPlatform.name;
      result['is_debug'] = kDebugMode;
    } catch (e) {
      result['error'] = e.toString();
    }

    return result;
  }

  /// Print detailed notification debug info
  Future<void> printNotificationDebugInfo() async {
    AppLogger.instance.i('📱 NOTIFICATION DEBUG INFO 📱');
    AppLogger.instance.i('=' * 50);

    final status = await checkNotificationStatus();
    status.forEach((key, value) {
      AppLogger.instance.i('$key: $value');
    });

    AppLogger.instance.i('=' * 50);
  }

  /// Show user-friendly permission guidance
  String getPermissionGuidanceMessage(Map<String, dynamic> status) {
    if (status['system_permission']?.contains('denied') == true) {
      return 'Please enable notifications in your device settings:\n'
          '1. Go to Settings > Apps > Chattick\n'
          '2. Tap Notifications\n'
          '3. Enable "Allow notifications"';
    }

    if (status['fcm_auth_status']?.contains('denied') == true) {
      return 'Notification permissions are disabled. Please restart the app and allow notifications when prompted.';
    }

    if (status['has_fcm_token'] != true) {
      return 'There\'s an issue with notification setup. Please check your internet connection and try again.';
    }

    return 'Notifications are properly configured!';
  }
}
