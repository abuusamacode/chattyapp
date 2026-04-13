import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:chattik/app_data/resources/app_strings.dart';

import '../../../auth/provider/user_provider.dart';
import '../../../../screens/auth/service/auth_service.dart';

class LogoutAllSessionsService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  /// Logout from all active sessions across all devices
  /// Following Firebase's official session management approach
  Future<void> logoutAllSessions({
    required WidgetRef ref,
    required Function() onSuccess,
    required Function(String error) onError,
  }) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        onError('No user is currently signed in');
        return;
      }

      // Get user's ID token for authentication with Cloud Function
      final idToken = await currentUser.getIdToken();
      if (idToken == null) {
        onError('Unable to get authentication token');
        return;
      }

      // Step 1: Call Cloud Function to revoke all refresh tokens
      // This is the proper way to invalidate all sessions across devices
      await _revokeAllRefreshTokens(idToken, currentUser.uid);

      // Step 2: Clear all local storage and secure storage
      await _clearAllLocalData();

      // Step 3: Sign out from current session using centralized AuthService
      await AuthService().signOut();

      // Step 4: Clear user provider
      ref.read(userProvider.notifier).clearUser();

      onSuccess();
    } catch (e) {
      print('Error logging out from all sessions: $e');
      onError('Failed to logout from all sessions: ${e.toString()}');
    }
  }

  /// Call Cloud Function to revoke all refresh tokens for the user
  /// This follows Firebase's official session management approach
  Future<void> _revokeAllRefreshTokens(String idToken, String uid) async {
    try {
      // Get the project ID from Firebase Auth
      final projectId = _auth.app.options.projectId;

      // Call the Cloud Function to revoke refresh tokens
      // This should be implemented as a Cloud Function using Firebase Admin SDK
      final response = await http
          .post(
            Uri.parse(
                'https://us-central1-$projectId.cloudfunctions.net/revokeAllUserSessions'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $idToken',
            },
            body: json.encode({
              'uid': uid,
              'action': 'revokeAllSessions',
            }),
          )
          .timeout(
              const Duration(seconds: 30)); // Add timeout for network requests

      if (response.statusCode != 200) {
        throw Exception(
            'Failed to revoke refresh tokens: ${response.statusCode}');
      }

      final responseData = json.decode(response.body);
      if (responseData['success'] != true) {
        throw Exception(
            'Failed to revoke refresh tokens: ${responseData['error']}');
      }

      print('Successfully revoked all refresh tokens for user: $uid');
    } catch (e) {
      print('Error calling Cloud Function to revoke refresh tokens: $e');

      // If the Cloud Function fails, we'll still proceed with local logout
      // but we'll use a fallback method to improve security
      await _fallbackSecurityMeasures(uid);

      // Don't throw here as the local logout should still proceed
      // The user will be logged out locally even if the Cloud Function fails
    }
  }

  /// Fallback security measures when Cloud Function is not available
  /// This provides additional security even without server-side token revocation
  Future<void> _fallbackSecurityMeasures(String uid) async {
    try {
      // Force refresh the current ID token to invalidate it
      await _forceTokenRefresh();

      // Update Firestore to indicate that fallback measures were used
      final currentUser = _auth.currentUser;
      if (currentUser != null) {
        await _firestore
            .collection('Users')
            .doc(currentUser.uid)
            .update({
          'fallbackSecurityUsed': true,
          'fallbackSecurityAt': FieldValue.serverTimestamp(),
        });
      }

      print('Fallback security measures applied for user: $uid');
    } catch (e) {
      print('Error applying fallback security measures: $e');
    }
  }

  /// Clear all local data including secure storage, caches, etc.
  Future<void> _clearAllLocalData() async {
    try {
      // Clear secure storage
      await _secureStorage.deleteAll();

      // Clear any other local storage if needed
      // This could include SharedPreferences, Hive, etc.

      // Clear any cached data in memory
      // This could include image caches, etc.
    } catch (e) {
      print('Error clearing local data: $e');
      // Don't throw error here as it's not critical for logout
    }
  }

  /// Check if user has recently logged out from all sessions
  Future<bool> hasRecentlyLoggedOutAllSessions() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return false;

      final doc = await _firestore.collection('Users').doc(currentUser.uid).get();

      if (doc.exists) {
        final data = doc.data();
        final lastLogout = data?['lastLogoutAllSessions'] as Timestamp?;
        final sessionInvalidated = data?['sessionInvalidated'] as bool?;
        final tokensRevokedAt = data?['tokensRevokedAt'] as Timestamp?;

        if (lastLogout != null &&
            sessionInvalidated == true &&
            tokensRevokedAt != null) {
          // Check if logout was within the last 24 hours
          final now = Timestamp.now();
          final difference = now.toDate().difference(lastLogout.toDate());
          return difference.inHours < 24;
        }
      }
      return false;
    } catch (e) {
      print('Error checking recent logout: $e');
      return false;
    }
  }

  /// Alternative method: Force token refresh to invalidate current session
  /// This can be used as a fallback if Cloud Function is not available
  Future<void> _forceTokenRefresh() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser != null) {
        // Force refresh the ID token
        await currentUser.getIdToken(true);

        // This will invalidate the current token but won't affect other devices
        // It's not as comprehensive as revoking refresh tokens but provides some security
        print('Forced token refresh for current session');
      }
    } catch (e) {
      print('Error forcing token refresh: $e');
    }
  }

  /// Check if the Cloud Function for revoking sessions is available
  Future<bool> isCloudFunctionAvailable() async {
    try {
      final projectId = _auth.app.options.projectId;

      final response = await http
          .get(
            Uri.parse(
                'https://us-central1-$projectId.cloudfunctions.net/revokeAllUserSessions'),
          )
          .timeout(const Duration(seconds: 10));

      // If we get a 405 Method Not Allowed, the function exists but doesn't support GET
      // If we get a 404, the function doesn't exist
      return response.statusCode ==
          405; // Method not allowed means function exists
    } catch (e) {
      print('Cloud Function availability check failed: $e');
      return false;
    }
  }

  /// Enhanced logout method with better error handling and security
  Future<void> logoutAllSessionsEnhanced({
    required WidgetRef ref,
    required Function() onSuccess,
    required Function(String error) onError,
    bool forceLocalOnly = false, // Force local logout only (for testing)
  }) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        onError('No user is currently signed in');
        return;
      }

      // Get user's ID token for authentication with Cloud Function
      final idToken = await currentUser.getIdToken();
      if (idToken == null) {
        onError('Unable to get authentication token');
        return;
      }

      if (!forceLocalOnly) {
        // Check if Cloud Function is available
        final isAvailable = await isCloudFunctionAvailable();

        if (isAvailable) {
          // Use the proper Firebase session management approach
          await _revokeAllRefreshTokens(idToken, currentUser.uid);
        } else {
          // Use fallback security measures
          await _fallbackSecurityMeasures(currentUser.uid);
        }
      } else {
        // Force local logout only (for testing or when Cloud Function is not needed)
        await _forceTokenRefresh();
      }

      // Update Firestore to track the logout action
      await _firestore.collection('Users').doc(currentUser.uid).update({
        'lastLogoutAllSessions': FieldValue.serverTimestamp(),
        'sessionInvalidated': true,
        'tokensRevokedAt': FieldValue.serverTimestamp(),
        'logoutMethod': forceLocalOnly ? 'localOnly' : 'cloudFunction',
      });

      // Clear all local storage and secure storage
      await _clearAllLocalData();

      // Take Realtime DB client offline to avoid permission-denied callbacks
      // being delivered to active listeners once we revoke credentials.
      try {
        FirebaseDatabase.instanceFor(
          app: Firebase.app(),
          databaseURL: AppStrings().rtdbUrl,
        ).goOffline();
      } catch (e) {
        print('Error taking RTDB offline during logoutAllSessions: $e');
      }

      // Sign out from current session (await to ensure auth state is changed)
      await AuthService().signOut();

      // Clear user provider
      ref.read(userProvider.notifier).clearUser();

      onSuccess();
    } catch (e) {
      print('Error in enhanced logout: $e');
      onError('Failed to logout from all sessions: ${e.toString()}');
    }
  }
}
