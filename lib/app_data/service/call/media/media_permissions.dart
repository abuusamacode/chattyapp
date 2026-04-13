import 'dart:async';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import '../core/call_types.dart';
import '../monitoring/call_logger.dart';

/// Centralized media permissions handler for call system
/// Manages camera, microphone, and notification permissions
/// Reference: https://pub.dev/packages/permission_handler
class MediaPermissions {
  static MediaPermissions? _instance;
  static MediaPermissions get instance => _instance ??= MediaPermissions._();
  MediaPermissions._();

  final CallLogger _logger = CallLogger.instance;

  /// Check if all required permissions are granted for call type
  Future<bool> hasRequiredPermissions(CallType callType) async {
    try {
      final microphoneGranted = await Permission.microphone.isGranted;

      if (callType == CallType.video) {
        final cameraGranted = await Permission.camera.isGranted;
        return microphoneGranted && cameraGranted;
      }

      return microphoneGranted;
    } catch (e, stackTrace) {
      _logger.error('Failed to check permissions', e, stackTrace);
      return false;
    }
  }

  /// Request permissions for specific call type
  Future<PermissionResult> requestCallPermissions(CallType callType) async {
    try {
      _logger.info('Requesting permissions for ${callType.name} call');

      final List<Permission> requiredPermissions = [
        Permission.microphone,
      ];

      if (callType == CallType.video) {
        requiredPermissions.add(Permission.camera);
      }

      // Add platform-specific permissions
      if (Platform.isIOS) {
        // iOS requires notification permissions for CallKit
        requiredPermissions.add(Permission.notification);
      } else if (Platform.isAndroid) {
        // Android may need phone permission for call management
        requiredPermissions.add(Permission.phone);

        // Android 13+ requires notification permission
        if (await _isAndroid13OrHigher()) {
          requiredPermissions.add(Permission.notification);
        }
      }

      final Map<Permission, PermissionStatus> statuses =
          await requiredPermissions.request();

      return _evaluatePermissionResults(statuses, callType);
    } catch (e, stackTrace) {
      _logger.error('Failed to request call permissions', e, stackTrace);
      return PermissionResult(
        isGranted: false,
        deniedPermissions: [],
        permanentlyDeniedPermissions: [],
        error: 'Failed to request permissions: $e',
      );
    }
  }

  /// Check individual permission status
  Future<PermissionStatus> checkPermission(Permission permission) async {
    try {
      return await permission.status;
    } catch (e, stackTrace) {
      _logger.error(
          'Failed to check permission ${permission.toString()}', e, stackTrace);
      return PermissionStatus.denied;
    }
  }

  /// Request specific permission
  Future<PermissionStatus> requestPermission(Permission permission) async {
    try {
      _logger.info('Requesting permission: ${permission.toString()}');
      return await permission.request();
    } catch (e, stackTrace) {
      _logger.error('Failed to request permission ${permission.toString()}', e,
          stackTrace);
      return PermissionStatus.denied;
    }
  }

  /// Check if microphone permission is granted
  Future<bool> hasMicrophonePermission() async {
    return await Permission.microphone.isGranted;
  }

  /// Check if camera permission is granted
  Future<bool> hasCameraPermission() async {
    return await Permission.camera.isGranted;
  }

  /// Check if notification permission is granted
  Future<bool> hasNotificationPermission() async {
    return await Permission.notification.isGranted;
  }

  /// Request microphone permission
  Future<PermissionStatus> requestMicrophonePermission() async {
    return await requestPermission(Permission.microphone);
  }

  /// Request camera permission
  Future<PermissionStatus> requestCameraPermission() async {
    return await requestPermission(Permission.camera);
  }

  /// Request notification permission
  Future<PermissionStatus> requestNotificationPermission() async {
    return await requestPermission(Permission.notification);
  }

  /// Open app settings for permission management
  Future<bool> openAppSettings() async {
    try {
      _logger.info('Opening app settings for permissions');
      return await openAppSettings();
    } catch (e, stackTrace) {
      _logger.error('Failed to open app settings', e, stackTrace);
      return false;
    }
  }

  /// Get permission rationale message
  String getPermissionRationale(Permission permission) {
    switch (permission) {
      case Permission.microphone:
        return 'Microphone access is required to make voice and video calls. '
            'This allows you to communicate with other users during calls.';
      case Permission.camera:
        return 'Camera access is required to make video calls. '
            'This allows other users to see you during video calls.';
      case Permission.notification:
        return 'Notification permission is required to receive incoming calls '
            'and call-related alerts when the app is in the background.';
      case Permission.phone:
        return 'Phone permission is required to integrate with the system dialer '
            'and provide a seamless calling experience.';
      default:
        return 'This permission is required for the app to function properly.';
    }
  }

  /// Get user-friendly permission name
  String getPermissionName(Permission permission) {
    switch (permission) {
      case Permission.microphone:
        return 'Microphone';
      case Permission.camera:
        return 'Camera';
      case Permission.notification:
        return 'Notifications';
      case Permission.phone:
        return 'Phone';
      default:
        return permission.toString().split('.').last;
    }
  }

  /// Check if permission is permanently denied
  Future<bool> isPermanentlyDenied(Permission permission) async {
    final status = await permission.status;
    return status == PermissionStatus.permanentlyDenied;
  }

  /// Get all permanently denied permissions
  Future<List<Permission>> getPermanentlyDeniedPermissions() async {
    final permissions = [
      Permission.microphone,
      Permission.camera,
      Permission.notification,
      if (Platform.isAndroid) Permission.phone,
    ];

    final List<Permission> permanentlyDenied = [];

    for (final permission in permissions) {
      if (await isPermanentlyDenied(permission)) {
        permanentlyDenied.add(permission);
      }
    }

    return permanentlyDenied;
  }

  /// Validate permissions before starting call
  Future<PermissionValidationResult> validatePermissionsForCall(
    CallType callType,
  ) async {
    try {
      final requiredPermissions = <Permission>[Permission.microphone];

      if (callType == CallType.video) {
        requiredPermissions.add(Permission.camera);
      }

      final List<Permission> missingPermissions = [];
      final List<Permission> deniedPermissions = [];

      for (final permission in requiredPermissions) {
        final status = await permission.status;

        if (!status.isGranted) {
          missingPermissions.add(permission);

          if (status == PermissionStatus.permanentlyDenied) {
            deniedPermissions.add(permission);
          }
        }
      }

      final bool isValid = missingPermissions.isEmpty;

      return PermissionValidationResult(
        isValid: isValid,
        missingPermissions: missingPermissions,
        permanentlyDeniedPermissions: deniedPermissions,
        canRequestPermissions: deniedPermissions.isEmpty,
      );
    } catch (e, stackTrace) {
      _logger.error('Failed to validate permissions for call', e, stackTrace);
      return PermissionValidationResult(
        isValid: false,
        missingPermissions: [],
        permanentlyDeniedPermissions: [],
        canRequestPermissions: false,
        error: 'Permission validation failed: $e',
      );
    }
  }

  // Helper methods

  Future<bool> _isAndroid13OrHigher() async {
    if (!Platform.isAndroid) return false;

    try {
      // This is a simplified check - in production you might want to use
      // device_info_plus package for more accurate version detection
      return true; // Assume modern Android for safety
    } catch (e) {
      return true; // Default to requiring notification permission
    }
  }

  PermissionResult _evaluatePermissionResults(
    Map<Permission, PermissionStatus> statuses,
    CallType callType,
  ) {
    final List<Permission> deniedPermissions = [];
    final List<Permission> permanentlyDeniedPermissions = [];

    bool allGranted = true;

    statuses.forEach((permission, status) {
      if (!status.isGranted) {
        allGranted = false;
        deniedPermissions.add(permission);

        if (status == PermissionStatus.permanentlyDenied) {
          permanentlyDeniedPermissions.add(permission);
        }
      }
    });

    _logger.info(
      'Permission results for ${callType.name}: '
      'granted=$allGranted, denied=${deniedPermissions.length}, '
      'permanently denied=${permanentlyDeniedPermissions.length}',
    );

    return PermissionResult(
      isGranted: allGranted,
      deniedPermissions: deniedPermissions,
      permanentlyDeniedPermissions: permanentlyDeniedPermissions,
    );
  }
}

/// Result of permission request operation
class PermissionResult {
  final bool isGranted;
  final List<Permission> deniedPermissions;
  final List<Permission> permanentlyDeniedPermissions;
  final String? error;

  const PermissionResult({
    required this.isGranted,
    required this.deniedPermissions,
    required this.permanentlyDeniedPermissions,
    this.error,
  });

  bool get hasPermanentlyDeniedPermissions =>
      permanentlyDeniedPermissions.isNotEmpty;
  bool get hasDeniedPermissions => deniedPermissions.isNotEmpty;
  bool get hasError => error != null;
}

/// Result of permission validation for calls
class PermissionValidationResult {
  final bool isValid;
  final List<Permission> missingPermissions;
  final List<Permission> permanentlyDeniedPermissions;
  final bool canRequestPermissions;
  final String? error;

  const PermissionValidationResult({
    required this.isValid,
    required this.missingPermissions,
    required this.permanentlyDeniedPermissions,
    required this.canRequestPermissions,
    this.error,
  });

  bool get hasError => error != null;
  bool get needsPermissionRequest => !isValid && canRequestPermissions;
  bool get needsSettingsRedirect => !isValid && !canRequestPermissions;
}
