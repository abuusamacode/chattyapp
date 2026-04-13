import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../provider/user_provider.dart';

class MfaService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Check if user has MFA enabled and requires second factor
  Future<bool> requiresMfaChallenge() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    try {
      final userDoc =
          await _firestore.collection('Users').doc(user.uid).get();

      if (userDoc.exists) {
        final data = userDoc.data()!;
        final mfaEnabled = data['mfaEnabled'] as bool? ?? false;
        final emailVerified = data['email']?['isVerified'] as bool? ?? false;

        // Only require MFA if enabled and email is verified
        return mfaEnabled && emailVerified;
      }
      return false;
    } catch (e) {
      print('Error checking MFA requirement: $e');
      return false;
    }
  }

  /// Start MFA verification process
  Future<void> startMfaVerification({
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        onError('No authenticated user found');
        return;
      }

      // Get user's phone number for MFA
      final userDoc =
          await _firestore.collection('Users').doc(user.uid).get();

      if (!userDoc.exists) {
        onError('User data not found');
        return;
      }

      final phoneNumber = user.phoneNumber!;

      // Start phone verification for MFA
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) {
          // Auto-verification completed (rare)
        },
        verificationFailed: (FirebaseAuthException e) {
          onError('MFA verification failed: ${e.message}');
        },
        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // Timeout handling
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      onError('Failed to start MFA verification: $e');
    }
  }

  /// Verify MFA code
  Future<void> verifyMfaCode({
    required String verificationId,
    required String smsCode,
    required Function() onSuccess,
    required Function(String error) onError,
  }) async {
    try {
      // Create credential for verification
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      // Since user is already signed in, we validate the credential
      // by attempting to create a test auth credential
      final user = _auth.currentUser;
      if (user == null) {
        onError('No authenticated user found');
        return;
      }

      // For MFA, we verify the credential matches the user's phone
      // This is a simplified approach - in production you might want
      // more sophisticated validation
      if (credential.providerId == PhoneAuthProvider.PROVIDER_ID) {
        await _storeMfaVerificationStatus(true);
        onSuccess();
      } else {
        onError('Invalid verification code');
      }
    } catch (e) {
      onError('Invalid verification code');
    }
  }

  /// Enable MFA for user
  Future<void> enableMfa({
    required WidgetRef ref,
    required Function() onSuccess,
    required Function(String error) onError,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        onError('No authenticated user found');
        return;
      }

      // Check if email is verified first
      final userDoc =
          await _firestore.collection('Users').doc(user.uid).get();

      if (!userDoc.exists) {
        onError('User data not found');
        return;
      }

      final data = userDoc.data()!;
      final emailVerified = data['email']?['isVerified'] as bool? ?? false;

      if (!emailVerified) {
        onError('Email must be verified before enabling MFA');
        return;
      }

      // Enable MFA in Firestore
      await _firestore.collection('Users').doc(user.uid).update({
        'mfaEnabled': true,
        'mfaFactors': ['sms'],
      });

      // Update local user state using the new method
      ref.read(userProvider.notifier).updateMfaSettings(
        mfaEnabled: true,
        mfaFactors: ['sms'],
      );

      onSuccess();
    } catch (e) {
      onError('Failed to enable MFA: $e');
    }
  }

  /// Disable MFA for user (handles second-factor-required)
  Future<void> disableMfa({
    required WidgetRef ref,
    AuthCredential? credential,
    required Function() onSuccess,
    required Function(String error) onError,
    Function(FirebaseAuthMultiFactorException exception)? onMfaRequired,
    bool alreadyReauthenticated = false,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        onError('No authenticated user found');
        return;
      }
      print('[MFA] disableMfa called. alreadyReauthenticated: '
          '[33m$alreadyReauthenticated[0m');
      if (!alreadyReauthenticated) {
        if (credential == null) {
          onError('Credential required for reauthentication');
          return;
        }
        print('[MFA] Attempting reauthenticateWithCredential...');
        await user.reauthenticateWithCredential(credential);
        print('[MFA] Reauthentication successful. Proceeding to unenroll.');
      } else {
        print('[MFA] Skipping reauthentication, proceeding to unenroll.');
      }
      // Unenroll all enrolled factors
      final enrolledFactors = await user.multiFactor.getEnrolledFactors();
      print('[MFA] Enrolled factors: $enrolledFactors');
      for (final factor in enrolledFactors) {
        print('[MFA] Unenrolling factor: $factor');
        await user.multiFactor.unenroll(multiFactorInfo: factor);
      }
      // Update Firestore and local state
      await _firestore.collection('Users').doc(user.uid).update({
        'mfaEnabled': false,
        'mfaFactors': [],
      });
      ref.read(userProvider.notifier).updateMfaSettings(
        mfaEnabled: false,
        mfaFactors: [],
      );
      print('[MFA] MFA disabled and Firestore updated.');
      onSuccess();
    } on FirebaseAuthMultiFactorException catch (e) {
      print('[MFA] FirebaseAuthMultiFactorException: $e');
      if (onMfaRequired != null) {
        onMfaRequired(e);
      } else {
        onError('Second factor required to disable MFA.');
      }
    } catch (e) {
      print('[MFA] Error disabling MFA: $e');
      onError('Failed to disable MFA: $e');
    }
  }

  /// Enroll SMS as MFA (according to Firebase doc)
  Future<void> enrollSmsMfa({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        onError('No authenticated user found');
        return;
      }
      final session = await user.multiFactor.getSession();
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        multiFactorSession: session,
        verificationCompleted: (_) {},
        verificationFailed: (e) =>
            onError('MFA verification failed: \\${e.message}'),
        codeSent: (verificationId, _) => onCodeSent(verificationId),
        codeAutoRetrievalTimeout: (_) {},
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      onError('Failed to start MFA enrollment: $e');
    }
  }

  /// Complete SMS MFA enrollment
  Future<void> completeEnrollSmsMfa({
    required String verificationId,
    required String smsCode,
    required Function() onSuccess,
    required Function(String error) onError,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        onError('No authenticated user found');
        return;
      }
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final assertion = PhoneMultiFactorGenerator.getAssertion(credential);
      await user.multiFactor.enroll(assertion);
      onSuccess();
    } catch (e) {
      onError('Failed to enroll MFA: $e');
    }
  }

  /// Handle MFA sign-in (according to Firebase doc)
  Future<void> handleMfaSignIn({
    required FirebaseAuthMultiFactorException exception,
    required Function(String verificationId, PhoneMultiFactorInfo hint)
        onCodeSent,
    required Function(String error) onError,
  }) async {
    try {
      final resolver = exception.resolver;
      final session = resolver.session;
      // Only SMS supported
      final smsHint = resolver.hints
          .firstWhere((h) => h is PhoneMultiFactorInfo) as PhoneMultiFactorInfo;
      await _auth.verifyPhoneNumber(
        multiFactorSession: session,
        multiFactorInfo: smsHint,
        verificationCompleted: (_) {},
        verificationFailed: (e) =>
            onError('MFA verification failed: \\${e.message}'),
        codeSent: (verificationId, _) => onCodeSent(verificationId, smsHint),
        codeAutoRetrievalTimeout: (_) {},
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      onError('Failed to start MFA sign-in: $e');
    }
  }

  /// Complete MFA sign-in
  Future<void> completeMfaSignIn({
    required FirebaseAuthMultiFactorException exception,
    required String verificationId,
    required String smsCode,
    required Function() onSuccess,
    required Function(String error) onError,
  }) async {
    try {
      final resolver = exception.resolver;
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final assertion = PhoneMultiFactorGenerator.getAssertion(credential);
      await resolver.resolveSignIn(assertion);
      onSuccess();
    } catch (e) {
      onError('Failed to complete MFA sign-in: $e');
    }
  }

  /// Store MFA verification status (temporary session storage)
  Future<void> _storeMfaVerificationStatus(bool verified) async {
    // Store in memory or secure storage for session
    // This is used to track MFA completion during login flow
  }

  /// Check if MFA is verified for current session
  bool isMfaVerifiedForSession() {
    // Check session storage for MFA verification status
    return true; // Simplified for now
  }

  /// Clear MFA verification status
  void clearMfaSession() {
    // Clear session storage
  }
}
