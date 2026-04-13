import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';

class IOSPhoneAuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Configure iOS-specific settings for phone authentication
  static void configureForIOS() {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // Set language code for localization
      _auth.setLanguageCode('en');

      // For testing in iOS Simulator, you can disable app verification
      // Note: This should NEVER be enabled in production
      if (kDebugMode && Platform.isIOS) {
        // You can uncomment this for testing in iOS Simulator
        // _auth.settings.appVerificationDisabledForTesting = true;
      }
    }
  }

  /// Handle reCAPTCHA verification for iOS
  static String getIOSSpecificErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'invalid-verification-code':
        return 'The verification code is invalid. Please check and try again.';
      case 'session-expired':
        return 'The verification session has expired. Please request a new code.';
      case 'too-many-requests':
        return 'Too many verification attempts. Please wait before trying again.';
      case 'captcha-check-failed':
        return 'reCAPTCHA verification failed. Please try again.';
      case 'quota-exceeded':
        return 'SMS quota exceeded. Please try again later.';
      case 'missing-verification-id':
        return 'Verification ID is missing. Please request a new code.';
      case 'invalid-phone-number':
        return 'The phone number format is invalid.';
      case 'network-request-failed':
        return 'Network error occurred. Please check your connection.';
      default:
        return 'An error occurred during verification. Please try again.';
    }
  }

  /// Check if the device supports silent push notifications
  static bool canUseSilentPushNotifications() {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // In a real app, you might want to check for specific iOS version
      // and whether the app has notification permissions
      return true;
    }
    return false;
  }

  /// Setup test phone numbers for development (iOS specific)
  static void setupTestPhoneNumbers() {
    if (kDebugMode && defaultTargetPlatform == TargetPlatform.iOS) {
      // Enable test phone numbers for development
      final testNumbers = getTestPhoneNumbers();
      // You can configure test phone numbers in Firebase Console
      print('Available test phone numbers: $testNumbers');
    }
  }

  /// Get test phone numbers for development
  static Map<String, String> getTestPhoneNumbers() {
    if (kDebugMode && defaultTargetPlatform == TargetPlatform.iOS) {
      return {
        '+1 650-555-3434': '654321',
        '+1 555-555-5555': '123456',
        // Add more test numbers as needed
      };
    }
    return {};
  }

  /// Validate phone number format using phone_numbers_parser
  static bool isValidPhoneNumberForIOS(String phoneNumber) {
    try {
      final parsedNumber = PhoneNumber.parse(phoneNumber);
      return parsedNumber.isValid();
    } catch (e) {
      return false;
    }
  }
}
