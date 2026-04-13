import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:developer';

class AgoraConfig {
  // Get Agora App ID from environment variables
  static String get appId {
    try {
      // Check if dotenv is loaded
      if (!dotenv.isInitialized) {
        throw Exception(
            'Environment variables not loaded. Call dotenv.load() first.');
      }

      final appId = dotenv.env['AGORA_APP_ID'];

      if (appId == null || appId.isEmpty) {
        throw Exception(
            'AGORA_APP_ID not found in environment variables. Please check your .env file. Available keys: ${dotenv.env.keys.toList()}');
      }

      return appId;
    } catch (e) {
      log('Error loading AGORA_APP_ID: $e');
      rethrow;
    }
  }

  // Get Agora App Certificate from environment variables (optional for development)
  static String? get appCertificate {
    try {
      if (!dotenv.isInitialized) {
        log('Environment variables not loaded for App Certificate');
        return null;
      }

      final appCertificate = dotenv.env['AGORA_APP_CERTIFICATE'];
      //   log('App Certificate ${appCertificate != null ? 'found' : 'not found'} in environment variables');

      return appCertificate;
    } catch (e) {
      log('Error loading AGORA_APP_CERTIFICATE: $e');
      return null;
    }
  }

  // Check if app certificate is enabled
  static bool get isAppCertificateEnabled {
    final certificate = appCertificate;
    final enabled = certificate != null && certificate.isNotEmpty;
    log('App Certificate enabled: $enabled');
    return enabled;
  }

  // Default channel settings
  static const String defaultChannelName = "chattick_call";

  // Video configuration
  static const int videoWidth = 640;
  static const int videoHeight = 480;
  static const int videoFrameRate = 15;
  static const int videoBitrate = 400;

  // Audio configuration
  static const int audioSampleRate = 32000;
  static const int audioBitrate = 18;

  // Token configuration
  static const int tokenExpirationTimeInSeconds = 3600; // 1 hour

  // Development mode settings
  static bool get isDevelopmentMode {
    // In development, we typically don't use app certificates
    return !isAppCertificateEnabled;
  }
}
