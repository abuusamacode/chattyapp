import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/app_data/provider/defualt_chat_room_settings_provider.dart';
import 'package:chattik/screens/auth/auth_screen.dart';
import 'package:chattik/screens/auth/provider/user_provider.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/app_data/service/auth/logout_manager.dart';
import 'package:chattik/app_data/service/subscription/plan_policy.dart';
import 'package:chattik/screens/dashboard/contest/provider/contest_profile_provider.dart';
import 'package:chattik/screens/dashboard/main_screens_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../payments/points/provider/user_points_stream_provider.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:chattik/screens/auth/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/app_data/local/isar_models/local_user_profile.dart';
import 'package:chattik/app_data/service/startup/deferred_init_queue.dart';
import 'package:chattik/app_data/service/network/network_status_provider.dart';
import 'package:chattik/local_database/local_database_helper.dart';
import 'package:chattik/app_data/local/mappers/user_profile_mapper.dart';
import 'package:chattik/screens/auth/provider/signup_provider.dart';
import 'dart:async';
import 'package:chattik/app_data/service/subscription/subscription_enforcer.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/screens/payments/subscription/model/subscription_model.dart';
import 'package:chattik/app_data/service/notification_permission_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthGate extends ConsumerStatefulWidget {
  const AuthGate({super.key});

  @override
  ConsumerState<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends ConsumerState<AuthGate> {
  final AuthService _authService = AuthService();
  bool _initialized = false;
  bool _fetchInProgress = false;
  bool _notificationPromptScheduled = false;
  String? _lastUserId; // track Firebase user identity
  StreamSubscription<DocumentSnapshot>?
      _subscriptionListener; // Firestore subscription listener

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void didUpdateWidget(covariant AuthGate oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Detect user logout/login transitions
    final fbUser = fb_auth.FirebaseAuth.instance.currentUser;
    final newId = fbUser?.uid;
    if (newId != _lastUserId) {
      _resetState();
      _initialize();
    }
  }

  void _resetState() {
    _initialized = false;
    _fetchInProgress = false;
    _lastUserId = fb_auth.FirebaseAuth.instance.currentUser?.uid;
  }

  Future<void> _initialize() async {
    if (_initialized) return;
    _initialized = true;

    await _authService.ensureRealtimeDbOnline();

    final fbUser = fb_auth.FirebaseAuth.instance.currentUser;
    _lastUserId = fbUser?.uid;

    ref
        .read(defaultChatRoomSettingsProvider.notifier)
        .fetchDefaultChatSettings();

    if (fbUser == null) return;

    await _hydrateUserFromLocal();
    ref.read(contestProfileProvider.notifier).fetchMyContestProfile();

    final user = ref.read(userProvider);
    if (user == null) {
      _scheduleUserFetch();
    } else {
      final uid = fb_auth.FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        _listenToPoints(uid);
        _listenToSubscriptionChanges(uid);
      }
    }
  }

  void _scheduleUserFetch() {
    if (_fetchInProgress) return;
    _fetchInProgress = true;

    final queue = ref.read(deferredInitQueueProvider);
    final net = ref.read(NetworkStatusProvider);

    queue.addOrUpdateTask(
      id: 'fetch_user_details',
      description: 'Fetch and set user details from network',
      run: () async {
        await _authService.fetchAndSetUserDetails(
          ref: ref,
          onUserNotFound: () => _handleUserNotFound(),
        );
      },
      timeout: const Duration(seconds: 8),
      runIfOnline: true,
    );

    if (net.hasInternet) {
      _authService
          .fetchAndSetUserDetails(
            ref: ref,
            onUserNotFound: () => _handleUserNotFound(),
          )
          .timeout(const Duration(seconds: 6))
          .catchError((e) {
        debugPrint('Immediate fetch failed: $e');
      }).whenComplete(() => _fetchInProgress = false);
    } else {
      _fetchInProgress = false;
    }
  }

  Future<void> _hydrateUserFromLocal() async {
    final fbUser = fb_auth.FirebaseAuth.instance.currentUser;
    if (fbUser?.phoneNumber == null) return;

    final db = LocalDatabaseHelper.database;
    final cached =
        await db.localUserProfileDao.getProfileById(fbUser!.phoneNumber!);

    if (cached != null) {
      final lup = LocalUserProfile.fromDriftRow(cached);
      final fromLocal =
          toUserModelFromLocal(lup, identifier: fbUser.phoneNumber!);
      ref.read(userProvider.notifier).setUser(fromLocal);

      final net = ref.read(NetworkStatusProvider);
      if (fromLocal.subscriptionPlan == null && net.hasInternet) {
        try {
          await _authService
              .fetchAndSetUserDetails(
                ref: ref,
                onUserNotFound: () => _handleUserNotFound(),
              )
              .timeout(const Duration(seconds: 6));
        } catch (e) {
          debugPrint('Local refresh failed: $e');
        }
      }
    } else {
      await _tryHydrateFallback();
    }
  }

  Future<void> _tryHydrateFallback() async {
    final fbUser = fb_auth.FirebaseAuth.instance.currentUser;
    if (fbUser?.phoneNumber == null) return;

    final userModel = UserModel(
      HDID: fbUser!.uid,
      status: 'active',
      username: fbUser.phoneNumber!,
      subscriptionPlan: null,
      email: EmailModel(
        email: '',
        privacy: PrivacyLevel.private,
        isVerified: false,
        canFind: false,
      ),
      phone: PhoneNoModel(
          number: fbUser.phoneNumber!, dialCode: '', canFind: false),
      name: NameModel(
          name: fbUser.displayName ?? fbUser.phoneNumber!,
          privacy: PrivacyLevel.public),
      subscriptionStatus: true,
      address: null,
      bio: null,
      dob: null,
      profileImage: null,
      gender: null,
      createdAt: Timestamp.fromDate(DateTime.now()),
      points: 0,
      messageCount: null,
      callMinutes: null,
      contactRequestPermission: ContactRequestPermission.all,
      mfaEnabled: false,
      mfaFactors: const [],
    );

    ref.read(userProvider.notifier).setUser(userModel);

    final net = ref.read(NetworkStatusProvider);
    if (userModel.subscriptionPlan == null && net.hasInternet) {
      try {
        await _authService
            .fetchAndSetUserDetails(
              ref: ref,
              onUserNotFound: () => _handleUserNotFound(),
            )
            .timeout(const Duration(seconds: 6));
      } catch (e) {
        debugPrint('Minimal hydrate fetch failed: $e');
      }
    }
  }

  void _handleUserNotFound() {
    // If we are in the middle of signup, don't logout!
    // The user is authenticated but profile is not created yet.
    if (ref.read(isSigningUpProvider)) {
      debugPrint(
          'AuthGate: User not found but in signup flow - skipping logout');
      return;
    }

    LogoutManager.instance.completeLogout(ref: ref);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.authScreen);
  }

  void _listenToPoints(String uid) {
    ref.listenManual<AsyncValue<int>>(
      userPointsStreamProvider(uid),
      (previous, next) {
        next.whenData((points) {
          ref.read(userProvider.notifier).updatePoints(points: points);
        });
      },
    );
  }

  /// CRITICAL FIX: Listen to Firestore subscription changes for real-time server-side updates
  /// This ensures the app detects subscription changes made via webhooks or admin actions
  void _listenToSubscriptionChanges(String uid) {
    _subscriptionListener?.cancel();

    AppLogger.instance.d(
        '💰 [SUBSCRIPTION_LISTENER] Setting up Firestore listener for user: $uid');

    _subscriptionListener = FirebaseFirestore.instance
        .collection('Users')
        .doc(uid)
        .snapshots()
        .listen(
      (snapshot) {
        if (!snapshot.exists) {
          AppLogger.instance
              .w('💰 [SUBSCRIPTION_LISTENER] User document does not exist');
          return;
        }

        final data = snapshot.data();
        if (data == null) return;

        final currentUser = ref.read(userProvider);
        if (currentUser == null) return;

        // Extract subscription data from Firestore
        final subscriptionStatus = data['subscriptionStatus'] as bool? ?? false;
        final subscriptionPlanData =
            data['subscriptionPlan'] as Map<String, dynamic>?;

        // Check if subscription changed
        final statusChanged =
            currentUser.subscriptionStatus != subscriptionStatus;
        final planChanged = _hasPlanChanged(
          currentUser.subscriptionPlan,
          subscriptionPlanData,
        );

        if (statusChanged || planChanged) {
          AppLogger.instance.i(
            '💰 [SUBSCRIPTION_LISTENER] Subscription change detected from Firestore',
            {
              'statusChanged': statusChanged,
              'planChanged': planChanged,
              'newStatus': subscriptionStatus,
              'newPlan': subscriptionPlanData?['planName'],
            },
          );

          // Parse subscription plan if present
          SubscriptionPlanModel? newPlan;
          if (subscriptionPlanData != null) {
            try {
              newPlan = SubscriptionPlanModel.fromJson(subscriptionPlanData);
              newPlan = PlanPolicy.applyDefaults(newPlan);
            } catch (e) {
              AppLogger.instance.e(
                '💰 [SUBSCRIPTION_LISTENER] Failed to parse subscription plan: $e',
              );
            }
          }

          // Update userProvider with new subscription data
          ref.read(userProvider.notifier).updateSubscription(
                subscriptionStatus: subscriptionStatus,
                subscriptionPlan: newPlan,
              );

          // Invalidate subscriptionEnforcerProvider to ensure quotas update
          ref.invalidate(subscriptionEnforcerProvider);

          AppLogger.instance.d(
            '💰 [SUBSCRIPTION_LISTENER] Updated userProvider and invalidated enforcer',
          );
        }
      },
      onError: (error) {
        AppLogger.instance.e(
          '💰 [SUBSCRIPTION_LISTENER] Error listening to subscription changes: $error',
        );
        final msg = error.toString().toLowerCase();
        if (msg.contains('permission-denied') ||
            msg.contains('unauthenticated')) {
          LogoutManager.instance.completeLogout(ref: ref);
          if (!mounted) return;
          Navigator.pushReplacementNamed(context, AppRoutes.authScreen);
        }
      },
    );
  }

  /// Check if subscription plan has changed by comparing key fields
  bool _hasPlanChanged(
    SubscriptionPlanModel? currentPlan,
    Map<String, dynamic>? newPlanData,
  ) {
    if (currentPlan == null && newPlanData == null) return false;
    if (currentPlan == null || newPlanData == null) return true;

    // Compare key fields that indicate a plan change
    return currentPlan.planName != newPlanData['planName'] ||
        currentPlan.tier != newPlanData['tier'] ||
        currentPlan.isActive != (newPlanData['isActive'] ?? true);
  }

  @override
  void dispose() {
    _subscriptionListener?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final current = _authService.getCurrentUser();

    if (current == null) return const AuthScreen();
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // CRITICAL FIX: Properly handle freemium users - they should always have access
    final isFreemium = user.subscriptionPlan?.tier?.toLowerCase() ==
        PlanPolicy.tierFreemium.toLowerCase();

    // Freemium users should always be allowed (subscriptionStatus should be true for freemium)
    // Also allow users with no plan (new users default to freemium)
    final isActiveUser = user.status == "active" &&
        (user.subscriptionStatus ||
            isFreemium ||
            user.subscriptionPlan == null);

    if (isActiveUser) {
      if (!_notificationPromptScheduled) {
        _notificationPromptScheduled = true;
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          try {
            final prefs = await SharedPreferences.getInstance();
            final alreadyPrompted =
                prefs.getBool('notif_permission_prompted') ?? false;
            if (alreadyPrompted) return;
            await prefs.setBool('notif_permission_prompted', true);
            await NotificationPermissionHelper.instance
                .checkAndRequestNotificationPermissions();
          } catch (_) {}
        });
      }
      // If user is freemium but subscriptionStatus is false, fix it
      if (isFreemium && !user.subscriptionStatus) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          try {
            final currentUser = _authService.getCurrentUser();
            if (currentUser != null) {
              await FirebaseFirestore.instance
                  .collection('Users')
                  .doc(currentUser!.uid)
                  .update({'subscriptionStatus': true});
              // Update local state
              ref.read(userProvider.notifier).updateSubscription(
                    subscriptionStatus: true,
                    subscriptionPlan: user.subscriptionPlan,
                  );
            }
          } catch (e) {
            debugPrint('Failed to fix freemium subscriptionStatus: $e');
          }
        });
      }
      return const MainScreensHandler();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      CustomSnackBar(context).show(
        message: user.status != "active"
            ? "Your account has been disabled. Please contact support."
            : "Your payment has expired. Please renew your subscription.",
      );
    });
    LogoutManager.instance.completeLogout(ref: ref);
    return const AuthScreen();
  }
}
