import 'dart:convert';
import 'dart:developer' as developer;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:http/http.dart' as http;
import '../../agora_config.dart';

/// Token cache entry
class TokenCacheEntry {
  final String token;
  final DateTime expiresAt;

  TokenCacheEntry({required this.token, required this.expiresAt});
}

/// Secure token service for production Agora token generation
class SecureTokenService {
  static SecureTokenService? _instance;
  static SecureTokenService get instance =>
      _instance ??= SecureTokenService._();
  SecureTokenService._();

  // Token cache to avoid frequent API calls
  final Map<String, TokenCacheEntry> _tokenCache = {};

  /// Generate secure Agora token from cloud function
  Future<String> generateSecureToken({
    required String channelName,
    required int uid,
    required String userPhoneNumber,
    int expirationTimeInSeconds = 3600,
  }) async {
    final cacheKey = '${channelName}_$uid';

    // Check cache first
    if (_tokenCache.containsKey(cacheKey)) {
      final cached = _tokenCache[cacheKey]!;
      if (cached.expiresAt.isAfter(DateTime.now())) {
        developer.log('Using cached token for channel: $channelName');
        return cached.token;
      } else {
        _tokenCache.remove(cacheKey);
      }
    }

    try {
      // Ensure user is authenticated before calling cloud function
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Get fresh ID token to ensure authentication
      final idToken = await currentUser.getIdToken(true);
      developer.log(
          'User authenticated with token: ${idToken?.substring(0, 20) ?? 'null'}...');

      // Use Firebase callable function for secure token generation
      final callable =
          FirebaseFunctions.instance.httpsCallable('generateAgoraToken');

      final result = await callable.call({
        'channelName': channelName,
        'uid': uid,
        'userPhoneNumber': userPhoneNumber,
        'expirationTimeInSeconds': expirationTimeInSeconds,
        'role': 'publisher',
      }).timeout(const Duration(seconds: 15));

      final data = result.data as Map<String, dynamic>;
      final token = data['token'] as String;

      // Validate token format (skip validation in development mode)
      if (!AgoraConfig.isDevelopmentMode && !isTokenValid(token)) {
        throw Exception('Invalid token format received from server');
      }

      // Cache the token with expiration
      _tokenCache[cacheKey] = TokenCacheEntry(
        token: token,
        expiresAt: DateTime.now().add(
            Duration(seconds: expirationTimeInSeconds - 300)), // 5 min buffer
      );

      developer.log('Token generated successfully for channel: $channelName');
      return token;
    } catch (e) {
      developer.log('Error generating secure token: $e');

      // Enhanced fallback for development - generate client-side token
      if (AgoraConfig.isDevelopmentMode) {
        developer
            .log('Using development fallback - generating client-side token');
        return await _generateDevelopmentToken(
          channelName: channelName,
          uid: uid,
          expirationTimeInSeconds: expirationTimeInSeconds,
        );
      }

      throw Exception('Failed to generate secure token: $e');
    }
  }

  /// Generate development token for testing (client-side)
  Future<String> _generateDevelopmentToken({
    required String channelName,
    required int uid,
    int expirationTimeInSeconds = 3600,
  }) async {
    try {
      // For development without app certificate, generate temporary token
      if (!AgoraConfig.isAppCertificateEnabled) {
        developer
            .log('Development mode: Generating temporary token for testing');
        // Generate a temporary token using Agora's temporary token service
        return await _generateTemporaryToken(
          channelName: channelName,
          uid: uid,
          expirationTimeInSeconds: expirationTimeInSeconds,
        );
      }

      // If app certificate is available, we could generate token client-side
      // But this is not recommended for production
      developer.log(
          'Development mode: App certificate enabled but no client-side token generation');
      return await _generateTemporaryToken(
        channelName: channelName,
        uid: uid,
        expirationTimeInSeconds: expirationTimeInSeconds,
      );
    } catch (e) {
      developer.log('Error generating development token: $e');
      // Return a basic token for development
      return await _generateTemporaryToken(
        channelName: channelName,
        uid: uid,
        expirationTimeInSeconds: expirationTimeInSeconds,
      );
    }
  }

  /// Generate temporary token using Agora's REST API for development
  Future<String> _generateTemporaryToken({
    required String channelName,
    required int uid,
    int expirationTimeInSeconds = 3600,
  }) async {
    try {
      // Use Agora's temporary token generation API
      final url = Uri.parse(
          'https://agora-token-service-production-92ff.up.railway.app/rtc/$channelName/publisher/uid/$uid/');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final token = data['rtcToken'] as String?;

        if (token != null && token.isNotEmpty) {
          developer.log(
              'Temporary token generated successfully for channel: $channelName');
          return token;
        }
      }

      developer.log('Failed to generate temporary token, using fallback');
      // Fallback: return null token for development (Agora allows this without app certificate)
      return '';
    } catch (e) {
      developer.log('Error calling temporary token service: $e');
      // For development, return empty token if no app certificate is configured
      return '';
    }
  }

  // /// Get user authentication token for backend API
  // Future<String> _getUserAuthToken() async {
  //   // TODO: Implement your authentication token retrieval
  //   // This should get the current user's JWT or similar auth token
  //   throw UnimplementedError(
  //       'User authentication token retrieval not implemented');
  // }

  /// Validate token before use
  bool isTokenValid(String token) {
    if (token.isEmpty) {
      return AgoraConfig.isDevelopmentMode; // Empty tokens only valid in dev
    }

    // In development mode, accept any non-empty token
    if (AgoraConfig.isDevelopmentMode) {
      return true;
    }

    // Basic token format validation for production
    return token.length > 50 && token.startsWith('007');
  }

  /// Refresh token if needed
  Future<String> refreshTokenIfNeeded({
    required String currentToken,
    required String channelName,
    required int uid,
    required String userPhoneNumber,
  }) async {
    if (!isTokenValid(currentToken)) {
      return await generateSecureToken(
        channelName: channelName,
        uid: uid,
        userPhoneNumber: userPhoneNumber,
      );
    }
    return currentToken;
  }
}
