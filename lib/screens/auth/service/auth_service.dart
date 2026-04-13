import 'package:chattik/app_data/service/encryption/strings_encryption_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chattik/app_data/resources/app_strings.dart';

import '../models/user_model.dart';
import '../provider/user_provider.dart';
import 'package:chattik/local_database/local_database_helper.dart';
import 'package:chattik/app_data/local/isar_models/local_user_profile.dart';
import 'package:chattik/app_data/service/subscription/revenuecat_provider.dart';
import 'package:chattik/app_data/service/subscription/plan_policy.dart';
import 'package:chattik/screens/payments/subscription/model/subscription_model.dart';
import 'package:chattik/app_data/service/session/session_service.dart';
import 'package:chattik/app_data/service/analytics/analytics_integration_helper.dart';
import 'package:chattik/core/logging/app_logger.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// Link phone number to existing email-authenticated user using Firebase Auth
  /// This uses Firebase's native linkWithCredential() to properly link phone auth
  ///
  /// Process:
  /// 1. Verify phone number with OTP (Firebase Phone Auth)
  /// 2. Create PhoneAuthCredential from verification
  /// 3. Link credential to current Firebase Auth user
  /// 4. Update Firestore to mirror phone number document
  ///
  /// Usage:
  ///   // First: Send OTP to phone
  ///   await AuthService().sendOTPToLinkPhone(
  ///     phoneNumber: '+92xxxxxxxxxx',
  ///     onCodeSent: (verificationId) => print('OTP sent'),
  ///     onError: (error) => print('Error: $error'),
  ///   );
  ///
  ///   // Second: Verify OTP and link
  ///   await AuthService().linkPhoneWithOTP(
  ///     verificationId: verificationId,
  ///     smsCode: userEnteredOTP,
  ///     onSuccess: () => print('Phone linked'),
  ///     onError: (error) => print('Error: $error'),
  ///   );
  ///
  /// Step 1: Send OTP to phone number for linking
  Future<void> sendOTPToLinkPhone({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
  }) async {
    try {
      final user = getCurrentUser();
      if (user == null) {
        onError('No user is currently signed in');
        return;
      }

      // // Check if phone is already linked to another account
      // final existingPhone =
      //     await _firestore.collection('Users').doc(phoneNumber).get();
      // if (existingPhone.exists) {
      //   final originalUserId = existingPhone.data()?['originalUserId'] ?? '';
      //   if (originalUserId != user.uid && existingPhone.id != user.uid) {
      //     onError('Phone number is already registered to another account');
      //     return;
      //   }
      // }

      // Verify phone number through Firebase
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification on some platforms (rare)
          try {
            await user.linkWithCredential(credential);
            print('✅ Phone auto-verified and linked');
          } catch (e) {
            onError('Auto-verification failed: $e');
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          onError('Phone verification failed: ${e.message}');
          print('❌ Phone verification error: ${e.code}');
        },
        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId);
          print('✅ OTP sent to $phoneNumber');
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          print('⏱ Auto-retrieval timeout');
        },
      );
    } catch (e) {
      onError('Failed to send OTP: ${e.toString()}');
      print('Error sending OTP: $e');
    }
  }

  /// Step 2: Link phone credential using OTP verification
  Future<void> linkPhoneWithOTP({
    required String verificationId,
    required String smsCode,
    required Function() onSuccess,
    required Function(String error) onError,
  }) async {
    try {
      final user = getCurrentUser();
      if (user == null) {
        onError('No user is currently signed in');
        return;
      }

      if (smsCode.isEmpty) {
        onError('Please enter the verification code');
        return;
      }

      // Create phone credential from OTP
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      // Link the credential to the current Firebase Auth user
      final userCredential = await user.linkWithCredential(credential);

      print('✅ Phone credential linked to user: ${userCredential.user?.uid}');

      // Update uid-keyed document to record the link
      final userDoc = await _firestore.collection('Users').doc(user.uid).get();
      if (userDoc.exists) {
        await _firestore.collection('Users').doc(user.uid).update({
          'phoneLinkedAt': Timestamp.now(),
          'linkingMethod': 'phone_auth_native',
        });
      }

      onSuccess();
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Failed to link phone';

      if (e.code == 'invalid-verification-code') {
        errorMessage = 'Invalid or expired verification code';
      } else if (e.code == 'credential-already-in-use') {
        errorMessage = 'This phone number is already linked to another account';
      } else if (e.code == 'provider-already-linked') {
        errorMessage = 'Phone is already linked to this account';
      } else if (e.code == 'operation-not-allowed') {
        errorMessage = 'Phone authentication is not enabled';
      }

      onError(errorMessage);
      print('❌ Firebase error linking phone: ${e.code} - ${e.message}');
    } catch (e) {
      onError('Failed to link phone: ${e.toString()}');
      print('Error linking phone: $e');
    }
  }

  /// Ensure Realtime Database client is online. Call this after sign-in or
  /// at app startup when a user is present to re-establish RTDB connections
  /// if a prior logout called goOffline(). This is a no-op if the client is
  /// already online. Errors are caught and logged.
  Future<void> ensureRealtimeDbOnline() async {
    try {
      FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: AppStrings().rtdbUrl,
      ).goOnline();

      // Retry any failed session endings from previous runs
      // This is a best-effort cleanup and should not block startup
      try {
        await SessionService.instance.retryFailedSessionEndings();
      } catch (e) {
        print('⚠️ Failed to retry session endings on startup: $e');
      }
    } catch (e) {
      print('Error bringing RTDB online in AuthService: $e');
    }
  }

  Future<void> signOut() async {
    // Ensure RTDB client is offline before signing out so that any active
    // listeners won't attempt to access protected data after credentials are
    // revoked. This prevents permission-denied callbacks from causing crashes.
    try {
      FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: AppStrings().rtdbUrl,
      ).goOffline();
    } catch (e) {
      print('Error taking RTDB offline in AuthService.signOut: $e');
    }

    // Small delay to let RTDB listeners settle after going offline
    await Future.delayed(const Duration(milliseconds: 100));

    // Track logout analytics before actually signing out
    try {
      await AnalyticsIntegrationHelper.trackLogout();
    } catch (e) {
      // Don't fail logout if analytics fails
      print('Analytics tracking failed for logout: $e');
    }

    // Attempt to end server session with proper error handling.
    // This is now a blocking operation to ensure cleanup, but won't prevent logout.
    String? currentSessionId;
    try {
      // Get current session ID before clearing it
      final prefs = await SharedPreferences.getInstance();
      currentSessionId = prefs.getString('sessionId');

      final success = await SessionService.instance.endSessionIfNeeded();
      if (success) {
        print('✓ Session ended successfully');
        // Clear the persisted session ID on successful ending
        await SessionService.instance.clearSessionId();
      } else {
        print('⚠️ Session ending failed - will retry on next app start');
        // Queue the current session for retry if we have it
        if (currentSessionId != null && currentSessionId.isNotEmpty) {
          await SessionService.instance
              .persistFailedSessionEnd(currentSessionId);
        }
        // Still clear the local session ID to generate a new one on next login
        await SessionService.instance.clearSessionId();
      }
    } catch (e) {
      print('⚠️ Error during session ending: $e');
      // Queue for retry if we have the session ID
      if (currentSessionId != null && currentSessionId.isNotEmpty) {
        try {
          await SessionService.instance
              .persistFailedSessionEnd(currentSessionId);
        } catch (queueError) {
          print('⚠️ Failed to queue session for retry: $queueError');
        }
      }
      // Always clear local session ID even if ending fails
      try {
        await SessionService.instance.clearSessionId();
      } catch (clearError) {
        print('⚠️ Failed to clear session ID: $clearError');
      }
    }

    // Sign out from Firebase Auth
    try {
      // Ensure sign out does not block when offline
      await _auth.signOut().timeout(const Duration(seconds: 5));
    } catch (e) {
      print('Error signing out: $e');
    }

    // Note: RevenueCat logout is now handled by LogoutManager to avoid
    // errors when called multiple times or when user is already anonymous.
    // This duplication has been removed to prevent error logging confusion.

    // Always clear local credentials regardless of remote result
    try {
      await clearStoredCredentials();
    } catch (_) {}
  }

  Future<void> fetchAndSetUserDetails({
    required WidgetRef ref,
    required Function() onUserNotFound,
  }) async {
    final currentUser = getCurrentUser();
    if (currentUser == null) return;
    try {
      final snapshot = await _firestore
          .collection('Users')
          .doc(currentUser.uid)
          .get();
      if (snapshot.exists) {
        final data = snapshot.data()!;
        final userModel = UserModel.fromJson(data);
        // Write-through to Drift mirror for offline identity
        final db = LocalDatabaseHelper.database;
        final lup = LocalUserProfile.fromUserModel(
          userId: currentUser.uid,
          user: userModel,
          identifier: currentUser.uid,
        );
        await db.localUserProfileDao.upsertProfile(lup.toDriftCompanion());
        ref.read(userProvider.notifier).setUser(userModel);

        // Load complete subscription details after setting user
        await loadCompleteSubscriptionDetails(ref: ref);
      } else {
        onUserNotFound();
        print('User document does not exist');
      }
    } catch (e) {
      print('Error fetching user details: $e');
    }
  }

  /// Load complete subscription details including RevenueCat data and refresh subscription enforcer
  /// Enhanced with tier priority synchronization from RevenueCat
  Future<void> loadCompleteSubscriptionDetails({
    required WidgetRef ref,
  }) async {
    try {
      final currentUser = getCurrentUser();
      if (currentUser == null) return;

      // 1. Refresh RevenueCat state to get latest entitlements and offerings
      try {
        await ref.read(revenueCatProvider.notifier).refresh();
        print('RevenueCat data refreshed successfully');
      } catch (e) {
        print('Error refreshing RevenueCat data: $e');
      }

      // 2. Get current subscription from RevenueCat with tier priority
      try {
        final rcState = ref.read(revenueCatProvider).valueOrNull;
        if (rcState?.customerInfo?.entitlements.active.isNotEmpty == true) {
          // Build current plan model from RevenueCat with enhanced tier priority
          final revenueCatPlan = await ref
              .read(revenueCatProvider.notifier)
              .buildCurrentPlanModel();

          if (revenueCatPlan != null) {
            // Get current user data from Firestore
            final user = ref.read(userProvider);
            final currentFirestorePlan = user?.subscriptionPlan;

            // Determine if we need to update Firestore based on tier priority
            bool shouldUpdateFirestore = false;
            String updateReason = '';

            if (currentFirestorePlan == null) {
              shouldUpdateFirestore = true;
              updateReason = 'No subscription in Firestore';
            } else if (user?.subscriptionStatus != true) {
              shouldUpdateFirestore = true;
              updateReason = 'Subscription status is false';
            } else {
              // Compare tier priorities to ensure highest tier is in Firestore
              final revenueCatTier =
                  (revenueCatPlan.tier ?? 'standard').toLowerCase();
              final firestoreTier =
                  (currentFirestorePlan.tier ?? 'standard').toLowerCase();

              const tierPriorities = {
                'premium': 3,
                'standard': 2,
                'freemium': 1,
              };

              final revenueCatPriority = tierPriorities[revenueCatTier] ?? 2;
              final firestorePriority = tierPriorities[firestoreTier] ?? 2;

              if (revenueCatPriority > firestorePriority) {
                shouldUpdateFirestore = true;
                updateReason =
                    'RevenueCat has higher tier ($revenueCatTier vs $firestoreTier)';
              } else if (revenueCatPriority == firestorePriority &&
                  (currentFirestorePlan.planName != revenueCatPlan.planName ||
                      currentFirestorePlan.price != revenueCatPlan.price)) {
                shouldUpdateFirestore = true;
                updateReason = 'Same tier but different plan details';
              }
            }

            if (shouldUpdateFirestore) {
              final status = revenueCatPlan.isActive ?? true;
              // Update Firestore with latest subscription data from RevenueCat
              await _firestore
                  .collection('Users')
                  .doc(currentUser.uid)
                  .update({
                'subscriptionStatus': status,
                'subscriptionPlan': {
                  'planName': revenueCatPlan.planName,
                  'type': revenueCatPlan.type,
                  'tier': revenueCatPlan.tier,
                  'price': revenueCatPlan.price,
                  'formattedPriceLabel': revenueCatPlan.formattedPriceLabel,
                  'revenueCatProductId': revenueCatPlan.revenueCatProductId,
                  'revenueCatEntitlementId':
                      revenueCatPlan.revenueCatEntitlementId,
                  'entitlementIds': revenueCatPlan.entitlementIds,
                  'expirationAt': revenueCatPlan.expirationAt != null
                      ? Timestamp.fromDate(revenueCatPlan.expirationAt!)
                      : null,
                  'renewedAt': revenueCatPlan.renewedAt != null
                      ? Timestamp.fromDate(revenueCatPlan.renewedAt!)
                      : null,
                  'isCanceled': revenueCatPlan.isCanceled,
                  'cancelReason': revenueCatPlan.cancelReason,
                  'canceledAt': revenueCatPlan.canceledAt != null
                      ? Timestamp.fromDate(revenueCatPlan.canceledAt!)
                      : null,
                  'hasBillingIssue': revenueCatPlan.hasBillingIssue,
                  'billingIssueDetectedAt':
                      revenueCatPlan.billingIssueDetectedAt != null
                          ? Timestamp.fromDate(
                              revenueCatPlan.billingIssueDetectedAt!,
                            )
                          : null,
                  'store': revenueCatPlan.store,
                  'environment': revenueCatPlan.environment,
                  'monthlyMessageLimit': revenueCatPlan.monthlyMessageLimit,
                  'monthlyCallMinutesLimit':
                      revenueCatPlan.monthlyCallMinutesLimit,
                  'videoCallMinutesLimit': revenueCatPlan.videoCallMinutesLimit,
                  'maxFileSizeMB': revenueCatPlan.maxFileSizeMB,
                  'storageQuotaMB': revenueCatPlan.storageQuotaMB,
                  'monthlyDownloadQuotaMB':
                      revenueCatPlan.monthlyDownloadQuotaMB,
                  'devicesAllowed': revenueCatPlan.devicesAllowed,
                  'monthlyReferralLimit': revenueCatPlan.monthlyReferralLimit,
                  'monthlyEarningsCapUSD': revenueCatPlan.monthlyEarningsCapUSD,
                  'withdrawalMaxAmountUSD':
                      revenueCatPlan.withdrawalMaxAmountUSD,
                  'withdrawalMaxFrequencyPerMonth':
                      revenueCatPlan.withdrawalMaxFrequencyPerMonth,
                  'withdrawalMinPoints': revenueCatPlan.withdrawalMinPoints,
                  'giftsCanSend': revenueCatPlan.giftsCanSend,
                  'giftsCanReceive': revenueCatPlan.giftsCanReceive,
                  'giftLevel': revenueCatPlan.giftLevel,
                  'customizationLevel': revenueCatPlan.customizationLevel,
                  'supportLevel': revenueCatPlan.supportLevel,
                  'earlyAccess': revenueCatPlan.earlyAccess,
                  'contestAccessLevel': revenueCatPlan.contestAccessLevel,
                  'noAds': revenueCatPlan.noAds,
                  'noDataSelling': revenueCatPlan.noDataSelling,
                  'minimalDataCollection': revenueCatPlan.minimalDataCollection,
                  'dataOwnershipCompliance':
                      revenueCatPlan.dataOwnershipCompliance,
                  'encryptedMessaging': revenueCatPlan.encryptedMessaging,
                  'groupMessaging': revenueCatPlan.groupMessaging,
                  'customContactLists': revenueCatPlan.customContactLists,
                  'features': revenueCatPlan.features,
                  'isActive': status,
                  'createdAt': revenueCatPlan.createdAt != null
                      ? Timestamp.fromDate(revenueCatPlan.createdAt!)
                      : FieldValue.serverTimestamp(),
                },
              });

              // Update local user state
              ref.read(userProvider.notifier).updateSubscription(
                    subscriptionStatus: status,
                    subscriptionPlan: revenueCatPlan,
                  );

              print(
                  'Subscription data synchronized from RevenueCat to Firestore');
              print('Update reason: $updateReason');
              print(
                  'Selected plan: ${revenueCatPlan.planName} (${revenueCatPlan.tier})');
            } else {
              print('Firestore subscription data is already up to date');
              print(
                  'Current plan: ${currentFirestorePlan?.planName} (${currentFirestorePlan?.tier})');
            }
          }
        } else {
          // No active subscription in RevenueCat
          final user = ref.read(userProvider);
          if (user?.subscriptionStatus == true) {
            // User has subscription in Firestore but not in RevenueCat
            // This indicates an expired or cancelled subscription
            AppLogger.instance.w(
              'Subscription expired/cancelled: Firestore shows active but RevenueCat has no entitlements',
              {
                'firebasePlan': user?.subscriptionPlan?.planName,
                'firebaseTier': user?.subscriptionPlan?.tier,
              },
            );

            // Downgrade user to freemium
            try {
              // Create a freemium plan model
              final freemiumPlan = SubscriptionPlanModel(
                type: 'freemium',
                planName: 'Freemium',
                price: 0,
                formattedPriceLabel: '0',
                createdAt: DateTime.now(),
                tier: PlanPolicy.tierFreemium,
              );
              final normalized = PlanPolicy.applyDefaults(freemiumPlan);

              // Update Firestore to reflect downgrade
              await _firestore
                  .collection('Users')
                  .doc(currentUser.uid)
                  .update({
                // Set status true since freemium is a valid subscription tier
                'subscriptionStatus': true,
                'subscriptionPlan': {
                  'planName': normalized.planName,
                  'type': normalized.type,
                  'tier': normalized.tier,
                  'price': normalized.price,
                  'formattedPriceLabel': normalized.formattedPriceLabel,
                  'createdAt': Timestamp.now(),
                  'isActive': true,
                  'revenueCatProductId': normalized.revenueCatProductId,
                  'revenueCatEntitlementId': normalized.revenueCatEntitlementId,
                  'expirationAt': null,
                  'isCanceled': false,
                  'cancelReason': null,
                  'store': normalized.store,
                  'environment': normalized.environment,
                },
              });

              // Update local user state
              ref.read(userProvider.notifier).updateSubscription(
                    subscriptionStatus: true,
                    subscriptionPlan: normalized,
                  );

              // Log expiry event for analytics
              try {
                await AnalyticsIntegrationHelper.trackSubscriptionCanceled(
                  planId: user?.subscriptionPlan?.planName ?? 'unknown',
                  reason: 'subscription_expired',
                  cancellationMethod: 'automatic_downgrade',
                );
              } catch (e) {
                AppLogger.instance.e('Failed to track subscription expiry: $e');
              }

              AppLogger.instance.i(
                'User downgraded to freemium due to expired subscription',
              );

              // Store a flag indicating subscription just expired for UI notification
              try {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('subscription_just_expired', true);
              } catch (e) {
                AppLogger.instance
                    .w('Failed to set subscription expiry flag: $e');
              }
            } catch (e) {
              AppLogger.instance.e(
                'Failed to downgrade user to freemium on expiry',
                e,
              );
            }
          }
        }
      } catch (e) {
        print('Error synchronizing subscription data: $e');
      }

      // 3. Refresh subscription enforcer to get latest usage data
      try {
        // The subscription enforcer will automatically pick up the updated user subscription
        // and refresh usage data when the user provider state changes
        print('Subscription enforcer will refresh with updated user data');
      } catch (e) {
        print('Error with subscription enforcer: $e');
      }
    } catch (e) {
      print('Error loading complete subscription details: $e');
    }
  }

  /// Check if subscription just expired and clear the flag
  Future<bool> checkAndClearSubscriptionExpiredFlag() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final expired = prefs.getBool('subscription_just_expired') ?? false;
      if (expired) {
        await prefs.setBool('subscription_just_expired', false);
      }
      return expired;
    } catch (e) {
      AppLogger.instance.w('Failed to check subscription expiry flag: $e');
      return false;
    }
  }

  Future<bool> checkSubscriptionStatus() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return false;
    try {
      final snapshot = await _firestore
          .collection('Users')
          .doc(currentUser.uid)
          .get();
      if (snapshot.exists) {
        final userModel = UserModel.fromJson(snapshot.data()!);
        return userModel.subscriptionStatus;
      } else {
        print('User document does not exist');
        return false;
      }
    } catch (e) {
      print('Error fetching payments status: $e');
      return false;
    }
  }

  Future<void> clearStoredCredentials() async {
    await _secureStorage.delete(key: 'biometric_email');
    await _secureStorage.delete(key: 'biometric_password');
  }

  Future<void> sendEmailVerification({
    required Function(String msg) onSuccess,
    required Function(String error) onError,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser != null && !currentUser.emailVerified) {
      try {
        await currentUser.sendEmailVerification();
        print('Verification email sent to ${currentUser.email}');
        onSuccess('Verification email sent to ${currentUser.email}');
      } catch (e) {
        print('Error sending email verification');
        onError(e.toString());
      }
    } else if (currentUser == null) {
      final errorMsg = 'No user is currently signed in.';
      print(errorMsg);
      onError(errorMsg);
    } else {
      final infoMsg = 'Email already verified.';
      print(infoMsg);
      onError(infoMsg);
    }
  }

  Future<void> checkAndSendEmailVerification({
    required WidgetRef ref,
    required Function(String message) onSuccess,
    required Function(String error) onError,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        onError("No user is signed in.");
        return;
      }

      await user.reload();
      final refreshedUser = FirebaseAuth.instance.currentUser;

      if (refreshedUser != null && refreshedUser.emailVerified) {
        final docRef = FirebaseFirestore.instance
            .collection('Users')
            .doc(refreshedUser.uid);

        await docRef.update({"email.isVerified": true});

        final snapshot = await docRef.get();
        if (snapshot.exists) {
          final updatedUser = UserModel.fromJson(snapshot.data()!);
          ref.read(userProvider.notifier).setUser(updatedUser);
        }

        onSuccess("Email verified successfully!");
      } else {
        await sendEmailVerification(
          onSuccess: onSuccess,
          onError: onError,
        );
      }
    } catch (e) {
      onError("An error occurred: ${e.toString()}");
    }
  }

  Future<void> updateEmail({
    required String newEmail,
    required WidgetRef ref,
    required Function() onSuccess,
    required Function(String error) onError,
    required Function(User user, String newEmail) onReauthRequired,
  }) async {
    try {
      final user = getCurrentUser();
      if (user == null) {
        onError("No user is currently signed in");
        return;
      }

      // First check if email is already taken
      final isEmailTaken =
          await _checkEmailAvailability(newEmail, user.uid);
      if (isEmailTaken) {
        onError("Email already in use by another account");
        return;
      }

      // Attempt to update email
      await user.verifyBeforeUpdateEmail(newEmail);
      onSuccess();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        // Trigger reauthentication flow
        onReauthRequired(getCurrentUser()!, newEmail);
      } else if (e.code == 'email-already-in-use') {
        onError("Email already in use by another account");
      } else if (e.code == 'invalid-email') {
        onError("Invalid email address");
      } else if (e.code == 'too-many-requests') {
        onError("Too many requests. Please try again later");
      } else {
        onError("Failed to update email: ${e.message}");
      }
    } catch (e) {
      onError("An unexpected error occurred: ${e.toString()}");
    }
  }

  Future<void> reauthenticateAndUpdateEmail({
    required User user,
    required String password,
    required String newEmail,
    required WidgetRef ref,
    required Function() onSuccess,
    required Function(String error) onError,
  }) async {
    try {
      // Prefer FirebaseAuth user's current email; fall back to Firestore decrypted email
      String? currentEmail = user.email;
      if (currentEmail == null || currentEmail.isEmpty) {
        final userDoc =
            await _firestore.collection('Users').doc(user.uid).get();
        if (!userDoc.exists) {
          onError("User data not found");
          return;
        }
        final userData = userDoc.data()!;
        if (!userData.containsKey('email') ||
            (userData['email'] as Map)['email'] == null) {
          onError("No email is set on your account");
          return;
        }
        final emailData = userData['email'] as Map<String, dynamic>;
        final encryptedEmail = emailData['email'] as String;
        // identifier must match what was used during original encryption
        currentEmail = StringEncryptionService.decryptData(
          encryptedData: encryptedEmail,
          identifier: user.phoneNumber!,
        );
      }

      // Verify that password sign-in is linked for this user before attempting reauth
      final hasPasswordProvider = user.providerData
          .any((p) => (p.providerId).toLowerCase() == 'password');
      if (!hasPasswordProvider) {
        onError(
            "Password sign-in is not enabled for this account. Please set a password in Security settings first.");
        return;
      }

      final credential = EmailAuthProvider.credential(
        email: currentEmail,
        password: password,
      );

      // Reauthenticate user
      await user.reauthenticateWithCredential(credential);

      // Check email availability again before updating
      final isEmailTaken =
          await _checkEmailAvailability(newEmail, user.uid);
      if (isEmailTaken) {
        onError("Email already in use by another account");
        return;
      }

      // Now update the email
      await user.verifyBeforeUpdateEmail(newEmail);
      onSuccess();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        onError("Incorrect password. Please try again");
      } else if (e.code == 'email-already-in-use') {
        onError("Email already in use by another account");
      } else if (e.code == 'user-mismatch') {
        onError("Authentication failed. Please try again");
      } else if (e.code == 'captcha-check-failed') {
        onError(
            "reCAPTCHA verification failed. Please ensure Google Play Services is up to date and try again.");
      } else {
        onError("Failed to update email: ${e.message}");
      }
    } catch (e) {
      onError("An unexpected error occurred: ${e.toString()}");
    }
  }

  /// Reauthenticate the given Firebase [user] using their password.
  /// Calls [onSuccess] when reauthentication succeeds, or [onError]
  /// with a user-friendly message when it fails.
  Future<void> reauthenticate({
    required User user,
    required String password,
    required Function() onSuccess,
    required Function(String error) onError,
  }) async {
    try {
      // Prefer FirebaseAuth user's current email; fall back to Firestore decrypted email
      String? currentEmail = user.email;
      if (currentEmail == null || currentEmail.isEmpty) {
        final userDoc =
            await _firestore.collection('Users').doc(user.uid).get();
        if (!userDoc.exists) {
          onError("User data not found");
          return;
        }
        final userData = userDoc.data()!;
        if (!userData.containsKey('email') ||
            (userData['email'] as Map)['email'] == null) {
          onError("No email is set on your account");
          return;
        }
        final emailData = userData['email'] as Map<String, dynamic>;
        final encryptedEmail = emailData['email'] as String;
        // identifier must match what was used during original encryption
        currentEmail = StringEncryptionService.decryptData(
          encryptedData: encryptedEmail,
          identifier: user.phoneNumber!,
        );
      }

      // Verify that password sign-in is linked for this user before attempting reauth
      final hasPasswordProvider = user.providerData
          .any((p) => (p.providerId).toLowerCase() == 'password');
      if (!hasPasswordProvider) {
        onError(
            "Password sign-in is not enabled for this account. Please set a password in Security settings first.");
        return;
      }

      final credential = EmailAuthProvider.credential(
        email: currentEmail,
        password: password,
      );

      // Reauthenticate user
      await user.reauthenticateWithCredential(credential);

      onSuccess();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        onError("Incorrect password. Please try again");
      } else {
        onError(e.message ?? "Failed to reauthenticate");
      }
    } catch (e) {
      onError("An unexpected error occurred: ${e.toString()}");
    }
  }

  Future<bool> _checkEmailAvailability(
      String email, String currentUserUid) async {
    try {
      final users = await _firestore.collection('Users').get();
      for (final doc in users.docs) {
        if (doc.id == currentUserUid) continue;
        final data = doc.data();
        if (data.containsKey('email')) {
          final emailData = data['email'];
          if (emailData is Map && emailData['email'] != null) {
            final decrypted = StringEncryptionService.decryptData(
              encryptedData: emailData['email'],
              identifier: doc.id,
            );
            if (decrypted.toLowerCase() == email.toLowerCase()) {
              return true;
            }
          }
        }
      }
      return false;
    } catch (e) {
      print('Error checking email availability: $e');
      return false;
    }
  }

  // Helper to check current user need to set up profile (dob, bio , etc)
  Future<bool> checkUserSetup(String uid) async {
    final docRef = _firestore.collection('Users').doc(uid);
    final snapshot = await docRef.get();
    if (!snapshot.exists) {
      return true; // No document means setup needed
    }
    final data = snapshot.data()!;
    final userModel = UserModel.fromJson(data);
    return userModel.dob == null ||
        userModel.bio == null ||
        userModel.profileImage == null;
  }

  Future<ContactUserModel> getContactDetails(String contactId) async {
    final doc = await _firestore.collection('Users').doc(contactId).get();
    if (doc.exists) {
      final data = doc.data()!;
      return ContactUserModel.fromJson(json: data, identifier: contactId);
    } else {
      throw Exception('Contact not found');
    }
  }
}
