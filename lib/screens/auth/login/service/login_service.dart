import 'package:chattik/app_data/service/encryption/strings_encryption_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/app_data/service/session/session_service.dart';
import 'package:chattik/app_data/service/analytics/analytics_integration_helper.dart';
import 'package:chattik/app_data/service/subscription/plan_policy.dart';
import 'package:uuid/uuid.dart';

class LoginService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  // Removed unused MfaService field; MFA handling remains via exceptions

  // Analytics session tracking (different from SessionService session management)
  String? _analyticsSessionId;
  int _currentAttemptNumber = 1;

  String _getOrCreateAnalyticsSessionId() {
    if (_analyticsSessionId == null) {
      _analyticsSessionId = const Uuid().v4();
      _currentAttemptNumber = 1;
    }
    return _analyticsSessionId!;
  }

  void _resetAnalyticsSession() {
    _analyticsSessionId = null;
    _currentAttemptNumber = 1;
  }

  void _incrementAttempt() {
    _currentAttemptNumber++;
  }

  Future<void> loginUser({
    required String identifier,
    required String password,
    required bool rememberMe,
    required bool saveBiometric,
    required Function(bool subscriptionStatus) onSuccess,
    required Function(String error) onFailed,
    required Function(FirebaseAuthMultiFactorException exception)
        onMfaRequired, // Pass the exception
    bool suppressOfflineError = true,
    WidgetRef? ref, // Add ref parameter to enable subscription loading
  }) async {
    try {
      // Connectivity guard: silently prevent sign-in when offline to avoid noisy prompts
      try {
        final results = await Connectivity().checkConnectivity();
        final bool isOffline = results.isEmpty ||
            results.every((r) => r == ConnectivityResult.none);

        if (isOffline) {
          if (!suppressOfflineError) {
            onFailed('Authentication requires internet');
          }
          return;
        }
      } catch (_) {
        // If connectivity check fails, proceed normally
      }

      String email = identifier;
      bool subscriptionStatus = false;

      if (identifier.contains('@')) {
        email = identifier;
      } else if (identifier.startsWith('+')) {
        final phoneDoc =
            await _firestore.collection("Users").doc(identifier).get();
        if (phoneDoc.exists) {
          email = StringEncryptionService.decryptData(
              encryptedData: phoneDoc.data()?["email"]["email"],
              identifier: identifier);
        } else {
          onFailed("Phone number not found");
          return;
        }
      } else {
        final usernameQuery = await _firestore
            .collection("Users")
            .where("username", isEqualTo: identifier)
            .limit(1)
            .get();

        if (usernameQuery.docs.isNotEmpty) {
          final firstDoc = usernameQuery.docs.first;
          final encryptedEmail = firstDoc.data()["email"]["email"];
          final docId = firstDoc.id;

          email = StringEncryptionService.decryptData(
            encryptedData: encryptedEmail,
            identifier: docId,
          );
        } else {
          onFailed("Username not found");
          return;
        }
      }

      // Sign in with the resolved email
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Link RevenueCat to this app user (docs: https://docs.revenuecat.com/docs/user-ids)
      try {
        final uid = _auth.currentUser!.uid;
        await Purchases.logIn(uid);
      } catch (_) {}

      // Ensure RTDB is online after successful sign-in
      // This is critical because logout takes RTDB offline, and we need to bring it back
      try {
        await AuthService().ensureRealtimeDbOnline();
        print('✓ RTDB brought online after login');
      } catch (e) {
        print('⚠️ Error bringing RTDB online: $e');
        // Don't fail login if RTDB online fails - listeners might still work
      }

      // Register session EARLY, before loading subscription data
      // This ensures if session limit is hit, we fail fast before setting up providers
      try {
        await SessionService.instance.registerSessionIfNeeded();
        print('✓ Session registered successfully');
      } on SessionLimitExceededException catch (e) {
        // Session limit reached - clean up and fail immediately
        print('❌ Session limit reached during login');
        await _auth.signOut();
        onFailed(e.toString());
        return;
      } catch (e) {
        // Other session errors are non-fatal but should be logged
        print('⚠️ Session registration failed (non-fatal): $e');
      }

      // Get user data using phone number as document ID
      final userDoc = await _firestore
          .collection("Users")
          .doc(_auth.currentUser?.uid)
          .get();

      if (userDoc.exists) {
        final data = userDoc.data();
        subscriptionStatus = data?["subscriptionStatus"] ?? false;

        // CRITICAL FIX: Check if user is on freemium plan - they should always be allowed to login
        final subscriptionPlan = data?["subscriptionPlan"];
        if (subscriptionPlan != null) {
          final tier =
              (subscriptionPlan["tier"] as String? ?? "").toLowerCase();
          final isFreemium = tier == PlanPolicy.tierFreemium.toLowerCase();

          // Freemium users should always be allowed access (subscriptionStatus should be true for freemium)
          if (isFreemium) {
            subscriptionStatus = true;
            // Ensure Firestore reflects this if it's incorrect
            if (data?["subscriptionStatus"] != true) {
              try {
                await _firestore
                    .collection("Users")
                    .doc(_auth.currentUser?.uid)
                    .update({"subscriptionStatus": true});
              } catch (e) {
                print('Failed to update freemium subscriptionStatus: $e');
              }
            }
          }
        }
      }

      if (rememberMe) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('remember_me', true);
      }

      // Store credentials securely for biometric login
      if (saveBiometric) {
        await _secureStorage.write(key: 'biometric_email', value: email);
        await _secureStorage.write(key: 'biometric_password', value: password);
      }

      // Load complete subscription details if ref is provided
      if (ref != null) {
        try {
          await AuthService().loadCompleteSubscriptionDetails(ref: ref);
        } catch (e) {
          print('Error loading subscription details after login: $e');
          // Don't fail login if subscription loading fails
        }
      }

      // Track successful login analytics with attempt information
      try {
        final analyticsSessionId = _getOrCreateAnalyticsSessionId();
        await AnalyticsIntegrationHelper.trackLoginSuccess(
          method: identifier.contains('@') ? 'email' : 'phone',
          userType: subscriptionStatus ? 'premium' : 'free',
          attemptNumber: _currentAttemptNumber,
          sessionId: analyticsSessionId,
        );
        // Reset analytics session after successful login
        _resetAnalyticsSession();
      } catch (e) {
        // Don't fail login if analytics fails
        print('Analytics tracking failed for login: $e');
      }

      onSuccess(subscriptionStatus);
    } on FirebaseAuthMultiFactorException catch (e) {
      // MFA required, pass the exception to the UI
      onMfaRequired(e);
    } on FirebaseAuthException catch (e) {
      String message = "Login failed";
      String errorCode = e.code;

      if (e.code == 'user-not-found') {
        message = "No user found for that email";
      } else if (e.code == 'wrong-password') {
        message = "Incorrect password";
      } else if (e.code == 'invalid-credential') {
        message = "Invalid credentials";
      } else {
        message = e.message ?? "Authentication failed";
      }

      // Track failed login analytics with attempt information
      try {
        final analyticsSessionId = _getOrCreateAnalyticsSessionId();
        await AnalyticsIntegrationHelper.trackLoginFailed(
          method: identifier.contains('@') ? 'email' : 'phone',
          errorCode: errorCode,
          errorMessage: message,
          attemptNumber: _currentAttemptNumber,
          sessionId: analyticsSessionId,
        );
        // Increment attempt counter after failure
        _incrementAttempt();
      } catch (analyticsError) {
        // Don't fail login if analytics fails
        print('Analytics tracking failed for login error: $analyticsError');
      }

      onFailed(message);
    } catch (e) {
      // Track unexpected error with attempt information
      try {
        final analyticsSessionId = _getOrCreateAnalyticsSessionId();
        await AnalyticsIntegrationHelper.trackLoginFailed(
          method: identifier.contains('@') ? 'email' : 'phone',
          errorCode: 'unexpected_error',
          errorMessage: e.toString(),
          attemptNumber: _currentAttemptNumber,
          sessionId: analyticsSessionId,
        );
        // Increment attempt counter after failure
        _incrementAttempt();
      } catch (analyticsError) {
        print(
            'Analytics tracking failed for unexpected error: $analyticsError');
      }

onFailed(e.toString());
      // onFailed("An unexpected error occurred");
    }
  }

  Future<void> resetPassword({
    required String identifier,
    required Function(String message) onSuccess,
    required Function() onNotVerifiedEmail,
    required Function(String error) onFailed,
  }) async {
    try {
      String email = identifier;
      bool isVerified = false;

      if (identifier.contains('@')) {
        // Identifier is an email
        final allUsers = await _firestore.collection("Users").get();

        DocumentSnapshot? matchedDoc;
        for (var doc in allUsers.docs) {
          final encryptedEmail = doc.data()["email"]?["email"];
          if (encryptedEmail == null) continue;

          final decryptedEmail = StringEncryptionService.decryptData(
            encryptedData: encryptedEmail,
            identifier: doc.id,
          );

          if (decryptedEmail == identifier) {
            matchedDoc = doc;
            break;
          }
        }

        if (matchedDoc == null) {
          onFailed("Email not found");
          return;
        }

        final data = matchedDoc.data() as Map<String, dynamic>;
        isVerified = data["email"]?["isVerified"] ?? false;
        email = identifier; // Already the given identifier
      } else if (identifier.startsWith('+')) {
        // Identifier is a phone number
        final phoneDoc =
            await _firestore.collection("Users").doc(identifier).get();

        if (!phoneDoc.exists) {
          onFailed("Phone number not found");
          return;
        }

        final data = phoneDoc.data();
        final encryptedEmail = data?["email"]?["email"];

        if (encryptedEmail == null) {
          onFailed("Email not found for this phone number");
          return;
        }

        email = StringEncryptionService.decryptData(
          encryptedData: encryptedEmail,
          identifier: identifier,
        );
        isVerified = data?["email"]?["isVerified"] ?? false;
      } else {
        // Identifier is a username
        final usernameQuery = await _firestore
            .collection("Users")
            .where("username", isEqualTo: identifier)
            .limit(1)
            .get();

        if (usernameQuery.docs.isEmpty) {
          onFailed("Username not found");
          return;
        }

        final firstDoc = usernameQuery.docs.first;
        final data = firstDoc.data();
        final encryptedEmail = data["email"]?["email"];

        if (encryptedEmail == null) {
          onFailed("Email not found for this username");
          return;
        }

        email = StringEncryptionService.decryptData(
          encryptedData: encryptedEmail,
          identifier: firstDoc.id,
        );
        isVerified = data["email"]?["isVerified"] ?? false;
      }

      // Now final check if email is verified
      if (!isVerified) {
        onNotVerifiedEmail();
        return;
      }

      // Send password reset email
      await _auth.sendPasswordResetEmail(email: email);
      onSuccess("Password reset email sent successfully");
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        onFailed("No user found with that email");
      } else {
        onFailed("Failed to send password reset email");
      }
    } catch (e) {
      onFailed("Something went wrong. Please try again.");
    }
  }

  Future<void> updatePasswordWithoutReAuth({
    required String newPassword,
    required Function(String message) onSuccess,
    required Function(String error) onFailed,
  }) async {
    try {
      final user = _auth.currentUser;

      if (user == null) {
        onFailed("No user is currently logged in.");
        return;
      }

      await user.updatePassword(newPassword);
      onSuccess("Password updated successfully.");
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        onFailed("The new password is too weak.");
      } else if (e.code == 'requires-recent-login') {
        onFailed("Please log in again before updating your password.");
      } else {
        onFailed("Password update failed: ${e.message}");
      }
    } catch (e) {
      onFailed("An unexpected error occurred. Please try again.");
    }
  }

  /// Verify if the provided phone number belongs to the user identified by the identifier
  Future<bool> verifyPhoneNumberBelongsToUser({
    required String identifier,
    required String phoneNumber,
  }) async {
    try {
      String? userPhoneId;

      if (identifier.contains('@')) {
        // Identifier is an email - find user by email
        final allUsers = await _firestore.collection("Users").get();

        for (var doc in allUsers.docs) {
          final encryptedEmail = doc.data()["email"]?["email"];
          if (encryptedEmail == null) continue;

          final decryptedEmail = StringEncryptionService.decryptData(
            encryptedData: encryptedEmail,
            identifier: doc.id,
          );

          if (decryptedEmail == identifier) {
            userPhoneId = doc.id;
            break;
          }
        }
      } else if (identifier.startsWith('+')) {
        // Identifier is already a phone number
        userPhoneId = identifier;
      } else {
        // Identifier is a username
        final usernameQuery = await _firestore
            .collection("Users")
            .where("username", isEqualTo: identifier)
            .limit(1)
            .get();

        if (usernameQuery.docs.isNotEmpty) {
          userPhoneId = usernameQuery.docs.first.id;
        }
      }

      if (userPhoneId == null) {
        return false;
      }

      // Check if the provided phone number matches the user's stored phone number
      final userDoc =
          await _firestore.collection("Users").doc(userPhoneId).get();

      if (!userDoc.exists) {
        return false;
      }

      final userData = userDoc.data();
      final phoneData = userData?["phone"];

      if (phoneData == null) {
        return false;
      }

      // Decrypt the stored phone number
      final decryptedStoredNumber = StringEncryptionService.decryptData(
        encryptedData: phoneData["number"],
        identifier: userPhoneId,
      );

      final decryptedStoredDialCode = StringEncryptionService.decryptData(
        encryptedData: phoneData["dialCode"],
        identifier: userPhoneId,
      );

      final storedFullPhoneNumber =
          decryptedStoredDialCode + decryptedStoredNumber;

      // Compare with the provided phone number
      return storedFullPhoneNumber == phoneNumber;
    } catch (e) {
      print('Error verifying phone number: $e');
      return false;
    }
  }

  /// Get the last 4 digits of the user's phone number for display
  Future<String?> getUserPhoneLastFourDigits({
    required String identifier,
  }) async {
    try {
      String? userPhoneId;

      if (identifier.contains('@')) {
        // Identifier is an email - find user by email
        final allUsers = await _firestore.collection("Users").get();

        for (var doc in allUsers.docs) {
          final encryptedEmail = doc.data()["email"]?["email"];
          if (encryptedEmail == null) continue;

          final decryptedEmail = StringEncryptionService.decryptData(
            encryptedData: encryptedEmail,
            identifier: doc.id,
          );

          if (decryptedEmail == identifier) {
            userPhoneId = doc.id;
            break;
          }
        }
      } else if (identifier.startsWith('+')) {
        // Identifier is already a phone number
        userPhoneId = identifier;
      } else {
        // Identifier is a username
        final usernameQuery = await _firestore
            .collection("Users")
            .where("username", isEqualTo: identifier)
            .limit(1)
            .get();

        if (usernameQuery.docs.isNotEmpty) {
          userPhoneId = usernameQuery.docs.first.id;
        }
      }

      if (userPhoneId == null) {
        return null;
      }

      // Get the user's stored phone number
      final userDoc =
          await _firestore.collection("Users").doc(userPhoneId).get();

      if (!userDoc.exists) {
        return null;
      }

      final userData = userDoc.data();
      final phoneData = userData?["phone"];

      if (phoneData == null) {
        return null;
      }

      // Decrypt the stored phone number
      final decryptedStoredNumber = StringEncryptionService.decryptData(
        encryptedData: phoneData["number"],
        identifier: userPhoneId,
      );

      final decryptedStoredDialCode = StringEncryptionService.decryptData(
        encryptedData: phoneData["dialCode"],
        identifier: userPhoneId,
      );

      final storedFullPhoneNumber =
          decryptedStoredDialCode + decryptedStoredNumber;

      // Return last 4 digits
      if (storedFullPhoneNumber.length >= 4) {
        return storedFullPhoneNumber
            .substring(storedFullPhoneNumber.length - 4);
      }

      return storedFullPhoneNumber;
    } catch (e) {
      print('Error getting phone last four digits: $e');
      return null;
    }
  }
}
