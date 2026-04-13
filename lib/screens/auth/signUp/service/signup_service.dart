import 'dart:math';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/app_data/service/encryption/strings_encryption_service.dart';
import 'package:chattik/app_data/service/unique_id_generator/unique_id_generator_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:chattik/app_data/service/referral/referral_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:flutter/foundation.dart';
import '../../../payments/subscription/model/subscription_model.dart';
import 'package:chattik/app_data/service/subscription/plan_policy.dart';
import 'ios_phone_auth_service.dart';
import 'package:chattik/app_data/service/analytics/analytics_integration_helper.dart';
import 'package:chattik/core/logging/app_logger.dart';

class SignupService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String? verificationId;

  Future<bool> isPhoneNumberRegistered(String phoneNumber) async {
    try {
      final callable =
          FirebaseFunctions.instance.httpsCallable('checkPhoneRegistered');
      final result = await callable.call({'phoneNumber': phoneNumber});
      return (result.data as Map)['registered'] as bool? ?? false;
    } catch (e) {
      if (kDebugMode) {
        print(
            "------------------------------------------------------------------");
        print("❌ [SIGNUP_SERVICE] ERROR: Registration check failed!");
        print("🔍 [SIGNUP_SERVICE] Details: $e");
        if (e.toString().contains("unauthenticated")) {
          print(
              "⚠️  [ACTION REQUIRED]: Go to Google Cloud Console and add 'allUsers' as 'Cloud Functions Invoker' for 'checkPhoneRegistered'.");
        }
        print(
            "------------------------------------------------------------------");
      }
      AppLogger.instance.e('Error checking phone registration', e);
      return false;
    }
  }

  Future<void> sendOTP({
    required String phoneNumber,
    required Function() onCodeSent,
    required Function(String error) onFailed,
  }) async {
    try {
      // Configure iOS-specific settings
      IOSPhoneAuthService.configureForIOS();

      // Validate phone number format for iOS
      if (defaultTargetPlatform == TargetPlatform.iOS &&
          !IOSPhoneAuthService.isValidPhoneNumberForIOS(phoneNumber)) {
        onFailed(
            "Invalid phone number format. Please use international format (+country code)");
        return;
      }

      // Configure Firebase Auth for iOS
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        // Set language code for localization
        _auth.setLanguageCode('en');

        // For iOS, we need to handle reCAPTCHA verification
        await _auth.verifyPhoneNumber(
          phoneNumber: phoneNumber,
          timeout: const Duration(seconds: 60),
          verificationCompleted: (PhoneAuthCredential credential) async {
            // Auto-verification completed (rare on iOS)
            try {
              await _auth.signInWithCredential(credential);
              // Ensure RTDB is online after sign-in
              try {
                await AuthService().ensureRealtimeDbOnline();
              } catch (e) {}
              onCodeSent(); // Treat as code sent since verification is complete
            } catch (e) {
              onFailed("Auto-verification failed: ${e.toString()}");
            }
          },
          verificationFailed: (FirebaseAuthException e) {
            String errorMessage =
                IOSPhoneAuthService.getIOSSpecificErrorMessage(e.code);

            if (kDebugMode) {
              print("iOS Phone Auth Error Code: ${e.code}");
              print("iOS Phone Auth Error Message: ${e.message}");
            }

            onFailed(errorMessage);
          },
          codeSent: (String verId, int? resendToken) {
            verificationId = verId;
            onCodeSent();
          },
          codeAutoRetrievalTimeout: (String verId) {
            verificationId = verId;
            // On iOS, this doesn't necessarily mean failure
            if (kDebugMode) {
              print("Code auto-retrieval timeout for verification ID: $verId");
            }
          },
        );
      } else {
        // Android implementation (existing code)
        if (kDebugMode) {
          print("🚀 [SIGNUP_SERVICE] Starting Phone Auth for: $phoneNumber");
        }
        await _auth.verifyPhoneNumber(
          phoneNumber: phoneNumber,
          timeout: const Duration(seconds: 60),
          verificationCompleted: (PhoneAuthCredential credential) async {
            if (kDebugMode) {
              print("✅ [SIGNUP_SERVICE] Verification Auto-Completed (Instant)");
            }
            await _auth.signInWithCredential(credential);
          },
          verificationFailed: (FirebaseAuthException e) {
            if (kDebugMode) {
              print(
                  "------------------------------------------------------------------");
              print("❌ [SIGNUP_SERVICE] Phone Auth Failed!");
              print("📂 Error Code: ${e.code}");
              print("📝 Message: ${e.message}");
              if (e.code == 'too-many-requests') {
                print(
                    "⏳ [ADVICE]: Device/Number temporarily blocked. Wait 1 hour or use a test number.");
              } else if (e.code == 'invalid-app-credential') {
                print(
                    "🔑 [ADVICE]: Ensure SHA-1/SHA-256 keys are added correctly in Firebase Console.");
              }
              print(
                  "------------------------------------------------------------------");
            }
            onFailed(e.message ?? "Verification failed");
          },
          codeSent: (String verId, int? resendToken) {
            if (kDebugMode) {
              print("📩 [SIGNUP_SERVICE] SMS Sent Successfully!");
              print("🔖 Verification ID: $verId");
            }
            verificationId = verId;
            onCodeSent();
          },
          codeAutoRetrievalTimeout: (String verId) {
            if (kDebugMode) {
              print("⏰ [SIGNUP_SERVICE] Auto-Retrieval Timeout");
            }
            verificationId = verId;
          },
        );
      }
    } catch (e) {
      String errorMessage = "Failed to send verification code";

      if (defaultTargetPlatform == TargetPlatform.iOS) {
        errorMessage =
            "Failed to send verification code. Please ensure you have a stable internet connection and try again.";
      }

      onFailed("$errorMessage: ${e.toString()}");
    }
  }

  Future<void> verifyOTP({
    required String smsCode,
    required Function(UserCredential user) onSuccess,
    required Function(String error) onFailed,
  }) async {
    try {
      if (verificationId == null) {
        onFailed("Verification ID is missing.");
        return;
      }

      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId!,
        smsCode: smsCode,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      // Ensure RTDB is online after successful sign-in
      try {
        await AuthService().ensureRealtimeDbOnline();
      } catch (e) {}

      onSuccess(userCredential);
    } on FirebaseAuthException catch (e) {
      String errorMessage = "OTP verification failed";

      if (defaultTargetPlatform == TargetPlatform.iOS) {
        errorMessage = IOSPhoneAuthService.getIOSSpecificErrorMessage(e.code);
      } else {
        errorMessage = e.message ?? "OTP verification failed";
      }

      onFailed(errorMessage);
    }
  }

  Future<void> linkEmailAndCredentials({
    required String name,
    required String username,
    required String email,
    required String password,
    required SubscriptionPlanModel? subscriptionPlan,
    required PhoneNoModel phoneNo,
    required Function() onSuccess,
    required Function(String error) onFailed,
  }) async {
    try {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );

      await _auth.currentUser?.linkWithCredential(credential);

      await _saveUserData(
        name: name,
        subscriptionPlan: subscriptionPlan,
        username: username.toLowerCase(),
        email: email,
        phoneNo: phoneNo,
      );

      await setDisplayName(username);

      // Track successful registration analytics
      try {
        await AnalyticsIntegrationHelper.trackSignup(
          method: 'phone_email',
          userType: subscriptionPlan != null ? 'premium' : 'free',
        );
      } catch (e) {
        // Don't fail registration if analytics fails
        print('Analytics tracking failed for registration: $e');
      }

      onSuccess();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'credential-already-in-use') {
        onFailed('This email is already linked with another account.');
      } else if (e.code == 'provider-already-linked') {
        onFailed('This email is already linked with another account.');
      } else if (e.code == 'invalid-credential') {
        onFailed('The email or password is invalid.');
      } else {
        onFailed('An unexpected error occurred.');
      }
    } catch (e) {
      onFailed(e.toString());
    }
  }

  Future<bool> isUsernameTaken(String username) async {
    final result = await _firestore
        .collection('Users')
        .where('username', isEqualTo: username)
        .limit(1)
        .get();

    return result.docs.isNotEmpty;
  }

  Future<String> generateChatAppUsername(String name) async {
    // Clean and split the full name
    final cleanedName =
        name.trim().toLowerCase().replaceAll(RegExp(r'[^a-zA-Z ]'), '');
    final parts =
        cleanedName.split(' ').where((part) => part.isNotEmpty).toList();

    // Extract name parts
    String firstName = parts.isNotEmpty ? parts[0] : 'user';
    String lastName = parts.length > 1 ? parts[1] : '';

    // Build username options
    List<String> baseOptions = [
      firstName,
      '$firstName${_randomDigits(2)}',
      '${firstName}_$lastName',
      '$firstName$lastName',
      '${firstName.substring(0, min(3, firstName.length))}${lastName.substring(0, min(3, lastName.length))}',
      '$firstName${_randomDigits(2)}',
      '${firstName}_${_randomDigits(2)}',
    ];

    String username = baseOptions[Random().nextInt(baseOptions.length)];

    // Ensure uniqueness
    int attempt = 0;
    while (await isUsernameTaken(username)) {
      attempt++;
      username = '$firstName${_randomDigits(2)}';
      if (attempt > 20) {
        username = 'user${DateTime.now().millisecondsSinceEpoch}';
        break;
      }
    }

    return username;
  }

  // set display name
  Future<void> setDisplayName(String displayName) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception("No user is currently logged in.");
    }
    try {
      await user.updateDisplayName(displayName);
    } catch (e) {
      throw Exception("Failed to update display name: ${e.toString()}");
    }
  }

// Random 2-digit number
  String _randomDigits(int length) {
    return List.generate(length, (_) => Random().nextInt(10)).join();
  }

  Future<void> _saveUserData({
    required String username,
    required String email,
    required String name,
    required PhoneNoModel phoneNo,
    required SubscriptionPlanModel? subscriptionPlan,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception("No user is currently logged in.");
    }
    final uid = currentUser.uid;
    final phoneNumber = currentUser.phoneNumber!;
    final hdid = UniqueIdGeneratorService().generateId();

    // Import PlanPolicy at the top of the file
    // Create proper subscription plan (paid or freemium with all defaults applied)
    final planToSave = subscriptionPlan ??
        PlanPolicy.applyDefaults(
          SubscriptionPlanModel(
            type: 'freemium',
            planName: 'Freemium',
            price: 0,
            formattedPriceLabel: '0',
            createdAt: DateTime.now(),
            tier: 'freemium',
            isActive: true,
            revenueCatProductId: 'freemium',
            revenueCatEntitlementId: 'freemium',
            expirationAt: null,
            isCanceled: false,
            cancelReason: null,
            store: 'none',
            environment: 'production',
          ),
        );
    final normalizedPlan = subscriptionPlan != null
        ? PlanPolicy.applyDefaults(subscriptionPlan)
        : planToSave;

    await _firestore.collection('Users').doc(uid).set({
      'HDID': hdid,
      'uid': uid,
      "status": "active",
      'name': {
        "name": StringEncryptionService.encryptData(
            data: name, identifier: phoneNumber),
        "privacy": "Public",
      },
      'username': username,
      'email': {
        "email": StringEncryptionService.encryptData(
            data: email, identifier: phoneNumber),
        "privacy": "Public",
        "isVerified": false,
        "canFind": true, // Fixed: Added canFind field for email
      },
      'points': 0,
      'subscriptionPlan': {
        'type': normalizedPlan.type,
        'planName': normalizedPlan.planName,
        'price': normalizedPlan.price,
        'createdAt': Timestamp.now(),
        'formattedPriceLabel': normalizedPlan.formattedPriceLabel,
        'tier': normalizedPlan.tier,
        'revenueCatProductId': normalizedPlan.revenueCatProductId,
        'revenueCatEntitlementId': normalizedPlan.revenueCatEntitlementId,
        'entitlementIds': normalizedPlan.entitlementIds,
        'expirationAt': null,
        'renewedAt': null,
        'isCanceled': false,
        'cancelReason': null,
        'canceledAt': null,
        'hasBillingIssue': false,
        'billingIssueDetectedAt': null,
        'store': normalizedPlan.store,
        'environment': normalizedPlan.environment,
        // quotas/capabilities
        'monthlyMessageLimit': normalizedPlan.monthlyMessageLimit,
        'monthlyCallMinutesLimit': normalizedPlan.monthlyCallMinutesLimit,
        'maxFileSizeMB': normalizedPlan.maxFileSizeMB,
        'videoCallMinutesLimit': normalizedPlan.videoCallMinutesLimit,
        'storageQuotaMB': normalizedPlan.storageQuotaMB,
        'monthlyDownloadQuotaMB': normalizedPlan.monthlyDownloadQuotaMB,
        'devicesAllowed': normalizedPlan.devicesAllowed,
        'monthlyReferralLimit': normalizedPlan.monthlyReferralLimit,
        'monthlyEarningsCapUSD': normalizedPlan.monthlyEarningsCapUSD,
        'withdrawalMaxAmountUSD': normalizedPlan.withdrawalMaxAmountUSD,
        'withdrawalMaxFrequencyPerMonth':
            normalizedPlan.withdrawalMaxFrequencyPerMonth,
        'withdrawalMinPoints': normalizedPlan.withdrawalMinPoints,
        'giftsCanSend': normalizedPlan.giftsCanSend,
        'giftsCanReceive': normalizedPlan.giftsCanReceive,
        'giftLevel': normalizedPlan.giftLevel,
        'customizationLevel': normalizedPlan.customizationLevel,
        'supportLevel': normalizedPlan.supportLevel,
        'earlyAccess': normalizedPlan.earlyAccess,
        'contestAccessLevel': normalizedPlan.contestAccessLevel,
        'noAds': normalizedPlan.noAds,
        'noDataSelling': normalizedPlan.noDataSelling,
        'minimalDataCollection': normalizedPlan.minimalDataCollection,
        'dataOwnershipCompliance': normalizedPlan.dataOwnershipCompliance,
        'encryptedMessaging': normalizedPlan.encryptedMessaging,
        'groupMessaging': normalizedPlan.groupMessaging,
        'customContactLists': normalizedPlan.customContactLists,
        'features': normalizedPlan.features,
        'isActive': true,
      },
      "subscriptionStatus": true,
      'subscriptionLastSyncedAt': FieldValue.serverTimestamp(),
      'phone': {
        'number': StringEncryptionService.encryptData(
            data: phoneNo.number, identifier: phoneNumber),
        'dialCode': StringEncryptionService.encryptData(
            data: phoneNo.dialCode, identifier: phoneNumber),
        'canFind': phoneNo.canFind,
      },
      'createdAt': Timestamp.now(),
    });

    // Claim pending referral if exists (after user document is created)
    try {
      final referralService = ReferralService();
      await referralService.claimReferral();
    } catch (e) {
      // Log but don't fail signup if referral claim fails
      AppLogger.instance.e('Failed to claim referral during signup', e);
    }

    ContactsService().addToMyContacts(uid);
  }

  // fetch allowed countries for phone auth
  Future<List<String>?> fetchAllowedCountries() async {
    try {
      final querySnapshot = await _firestore
          .collection('allowedCountries')
          .where('status', isEqualTo: 'active')
          .get();

      final countries = querySnapshot.docs
          .map((doc) => doc['countryCode'] as String)
          .toList();
      AppLogger.instance
          .i('Fetched allowed countries for phone authentication: $countries');

      return countries;
    } catch (e) {
      AppLogger.instance
          .e('Failed to fetch allowed countries for phone authentication', e);
      return null;
    }
  }
}
