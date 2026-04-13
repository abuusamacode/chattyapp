import 'dart:io';
import 'package:flutter/services.dart';
import '../../../core/logging/app_logger.dart';

/// Service to retrieve the Google Play Install Referrer for attribution tracking.
///
/// This service connects to the native Android Install Referrer API to capture
/// referral information from Play Store installs. Must be called within 90 seconds
/// of app installation for best results.
///
/// Only works on Android devices with Google Play Services.
class InstallReferrerService {
  static const MethodChannel _channel =
      MethodChannel('chattick/install_referrer');

  /// Gets the install referrer from Google Play Store (Android only).
  ///
  /// This method retrieves the referral code that was passed when the user
  /// installed the app from the Play Store. The referral information is only
  /// available for a limited time after installation (typically 90 seconds).
  ///
  /// Returns:
  /// - The referral code string if available
  /// - null if not available, not on Android, or an error occurred
  ///
  /// Example:
  /// ```dart
  /// final code = await InstallReferrerService.getInstallReferrer();
  /// if (code != null) {
  ///   print('Captured referral code: $code');
  ///   await claimReferral(code);
  /// }
  /// ```
  static Future<String?> getInstallReferrer() async {
    // Only works on Android
    if (!Platform.isAndroid) {
      AppLogger.instance.d(
          'Install Referrer API not available on ${Platform.operatingSystem}');
      return null;
    }

    try {
      AppLogger.instance
          .i('Attempting to retrieve install referrer from Play Store...');

      final String? referralCode =
          await _channel.invokeMethod('getInstallReferrer');

      if (referralCode != null && referralCode.isNotEmpty) {
        AppLogger.instance
            .i('Successfully captured install referrer: $referralCode');
        return referralCode;
      } else {
        AppLogger.instance.d('Install referrer returned null or empty');
        return null;
      }
    } on PlatformException catch (e) {
      AppLogger.instance
          .e('Platform exception getting install referrer: ${e.message}', e);
      return null;
    } catch (e) {
      AppLogger.instance.e('Unexpected error getting install referrer', e);
      return null;
    }
  }

  /// Checks if the Install Referrer API is available on this device.
  ///
  /// Returns true only on Android devices. This is a quick check before
  /// attempting to call getInstallReferrer().
  static bool isAvailable() {
    return Platform.isAndroid;
  }
}
