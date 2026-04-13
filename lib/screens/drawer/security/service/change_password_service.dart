import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app_data/service/encryption/strings_encryption_service.dart';

class ChangePasswordService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Change password with MFA support
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required WidgetRef ref,
    required Function() onSuccess,
    required Function(String error) onError,
    required Function(FirebaseAuthMultiFactorException exception) onMfaRequired,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        onError('No authenticated user found');
        return;
      }

      // Get user's email for reauthentication
      final userDoc =
          await _firestore.collection('Users').doc(user.uid).get();
      if (!userDoc.exists) {
        onError('User data not found');
        return;
      }

      final userData = userDoc.data()!;
      final encryptedEmail = userData['email']?['email'];
      if (encryptedEmail == null) {
        onError('User email not found');
        return;
      }

      // Decrypt email for reauthentication
      final email = _getDecryptedEmail(user.phoneNumber!, encryptedEmail);

      // Create credential for reauthentication
      final credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );

      // Attempt reauthentication
      await user.reauthenticateWithCredential(credential);

      // After successful reauthentication, update password
      await user.updatePassword(newPassword);

      onSuccess();
    } on FirebaseAuthMultiFactorException catch (e) {
      // MFA required for reauthentication
      onMfaRequired(e);
    } on FirebaseAuthException catch (e) {
      String message = _getFirebaseAuthErrorMessage(e.code);
      onError(message);
    } catch (e) {
      onError('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Change password after MFA verification
  Future<void> changePasswordWithMfaVerified({
    required String newPassword,
    required Function() onSuccess,
    required Function(String error) onError,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        onError('No authenticated user found');
        return;
      }

      // User is already reauthenticated through MFA, just update password
      await user.updatePassword(newPassword);
      onSuccess();
    } on FirebaseAuthException catch (e) {
      String message = _getFirebaseAuthErrorMessage(e.code);
      onError(message);
    } catch (e) {
      onError('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Verify current password without changing it
  Future<void> verifyCurrentPassword({
    required String currentPassword,
    required Function() onSuccess,
    required Function(String error) onError,
    required Function(FirebaseAuthMultiFactorException exception) onMfaRequired,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        onError('No authenticated user found');
        return;
      }

      // Get user's email for reauthentication
      final userDoc =
          await _firestore.collection('Users').doc(user.uid).get();
      if (!userDoc.exists) {
        onError('User data not found');
        return;
      }

      final userData = userDoc.data()!;
      final encryptedEmail = userData['email']?['email'];
      if (encryptedEmail == null) {
        onError('User email not found');
        return;
      }

      // Decrypt email for reauthentication
      final email = _getDecryptedEmail(user.phoneNumber!, encryptedEmail);

      // Create credential for reauthentication
      final credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );

      // Attempt reauthentication (just for verification)
      await user.reauthenticateWithCredential(credential);
      onSuccess();
    } on FirebaseAuthMultiFactorException catch (e) {
      // MFA required for reauthentication
      onMfaRequired(e);
    } on FirebaseAuthException catch (e) {
      String message = _getFirebaseAuthErrorMessage(e.code);
      onError(message);
    } catch (e) {
      onError('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Check if user has MFA enabled
  Future<bool> isMfaEnabled() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final userDoc =
          await _firestore.collection('Users').doc(user.uid).get();
      if (!userDoc.exists) return false;

      final userData = userDoc.data()!;
      return userData['mfaEnabled'] as bool? ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Get user's encrypted email and decrypt it
  String _getDecryptedEmail(String phoneNumber, String encryptedEmail) {
    return StringEncryptionService.decryptData(
      encryptedData: encryptedEmail,
      identifier: phoneNumber,
    );
  }

  /// Get user-friendly error messages for Firebase Auth errors
  String _getFirebaseAuthErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'wrong-password':
        return 'Current password is incorrect';
      case 'weak-password':
        return 'New password is too weak. Please choose a stronger password';
      case 'requires-recent-login':
        return 'Please log in again before changing your password';
      case 'user-not-found':
        return 'User account not found';
      case 'invalid-credential':
        return 'Invalid credentials provided';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later';
      default:
        return 'Password change failed. Please try again';
    }
  }
}
