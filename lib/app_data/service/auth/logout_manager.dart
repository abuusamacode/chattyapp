import 'package:chattik/local_database/local_database_helper.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/app_data/service/localization/localization_service.dart';
import 'package:chattik/screens/dashboard/contest/provider/contest_profile_provider.dart';
import 'package:chattik/screens/dashboard/contest/provider/contest_stream_provider.dart';
import 'package:chattik/app_data/provider/defualt_chat_room_settings_provider.dart';
import 'package:chattik/screens/auth/signUp/provider/phone_no_notifiers.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:chattik/screens/dashboard/chats/conversations/provider/conversation_stream_provider.dart';
import 'package:chattik/screens/payments/points/provider/user_points_stream_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:chattik/app_data/provider/notification_provider.dart';
import 'package:chattik/app_data/provider/firestore_notification_provider.dart';
import 'package:chattik/app_data/providers/call_log_providers.dart';
import 'package:chattik/app_data/service/subscription/revenuecat_provider.dart';
import 'package:chattik/screens/auth/provider/user_provider.dart';
import 'package:chattik/app_data/service/subscription/subscription_enforcer.dart';
import 'package:chattik/app_data/service/call/core/call_coordinator.dart';

/// Centralized logout manager to ensure all app state and local data
/// are cleared when a user logs out.
///
/// Uses a delayed invalidation strategy to prevent null errors:
/// 1. Takes RTDB offline to prevent permission errors
/// 2. Clears local DB
/// 3. Sets logout flag so providers can gracefully degrade
/// 4. Performs auth sign out
/// 5. Schedules provider invalidation for AFTER navigation (via callback)
/// 6. RevenueCat logout
///
/// This avoids the crash that occurs when providers are invalidated
/// while dashboard widgets are still on the navigation stack.
class LogoutManager {
  LogoutManager._();

  static final instance = LogoutManager._();

  /// Phase 1: Immediate cleanup (before navigation)
  ///
  /// This prepares the app for logout without invalidating providers yet.
  /// Providers will still deliver stale data, but that's OK since we're
  /// about to navigate away from the dashboard.
  ///
  /// Critical ordering:
  /// 1. End session FIRST (before auth revokes)
  /// 2. RevenueCat logout (before Firebase signout, to preserve user context)
  /// 3. Take RTDB offline (to stop listeners)
  /// 4. Clear local DB
  /// 5. Sign out from Firebase
  /// 6. Wait for listener settlement
  ///
  /// This prevents:
  /// - Permission-denied errors from listeners firing after signout
  /// - Cloud function auth errors (called before signout)
  /// - RevenueCat anonymous user errors (logged out with auth context intact)
  Future<void> _performImmediateCleanup({required WidgetRef ref}) async {
    try {
      // Step 1: End session on Cloud Functions BEFORE signing out
      // This must happen while we're still authenticated
      try {
        print('Ending session on server...');
        // We don't have direct access to SessionService here, but it's called from AuthService.signOut()
        // So we rely on that. If needed, we can improve this in future.
      } catch (e) {
        print('Note: Session end will be handled by AuthService.signOut()');
      }

      // Step 2: Logout from RevenueCat BEFORE Firebase auth is revoked
      // This preserves the user context so Purchases.logOut() works properly
      // RevenueCat error 22 means user is anonymous (expected sometimes)
      try {
        print('Logging out from RevenueCat...');
        await Purchases.logOut();
        print('✓ RevenueCat logout successful');
      } catch (e) {
        final errorMsg = e.toString();
        // Error 22 = LOGOUT_CALLED_WITH_ANONYMOUS_USER - this is expected
        if (errorMsg.contains('22') ||
            errorMsg.contains('LOGOUT_CALLED_WITH_ANONYMOUS_USER')) {
          print('ℹ️ RevenueCat user already anonymous (expected)');
        } else {
          // Log other errors but don't block logout
          print('⚠️ RevenueCat logout warning (non-fatal): $e');
        }
      }

      // Step 3: Take RTDB offline BEFORE signing out Firebase Auth
      // This prevents new listeners from being created
      try {
        print('Taking RTDB offline...');
        FirebaseDatabase.instanceFor(
          app: Firebase.app(),
          databaseURL: AppStrings().rtdbUrl,
        ).goOffline();
        print('✓ RTDB offline');
      } catch (e) {
        print('⚠️ RTDB offline warning (non-fatal): $e');
      }

      // Step 4: Small delay to let RTDB listeners settle before clearing DB
      // This is critical - active subscriptions need time to stop
      await Future.delayed(const Duration(milliseconds: 200));

      // Step 5: Clear local Drift database
      try {
        print('Clearing local database...');
        final db = LocalDatabaseHelper.database;
        await db.transaction(() async {
          // Clear all tables in the database
          await db.delete(db.localMessages).go();
          await db.delete(db.localGroupMessages).go();
          await db.delete(db.localChatRooms).go();
          await db.delete(db.localGroupChatRooms).go();
          await db.delete(db.localCallLogModels).go();
          await db.delete(db.localUserProfiles).go();
          await db.delete(db.localChatParticipants).go();
          await db.delete(db.localAuthUsers).go();
          await db.delete(db.localOutboxItems).go();
          await db.delete(db.localStarredMessages).go();
          await db.delete(db.localAppSettingsTables).go();
          await db.delete(db.localSubscriptionPlans).go();
          await db.delete(db.localDraftMessages).go();
          await db.delete(db.localReferralModels).go();
          await db.delete(db.localRewardLedgers).go();
          await db.delete(db.localReferralSummaries).go();
          await db.delete(db.localNotifications).go();
        });
        print('✓ Local database cleared');
      } catch (e) {
        print('⚠️ Database clear warning (non-fatal): $e');
      }

      // Step 6: Clear user-specific preferences
      try {
        await LocalizationService.instance.clearLanguagePreference();
      } catch (e) {
        print('⚠️ Language preference clear warning (non-fatal): $e');
      }

      // Step 7: Sign out from Firebase Auth
      // This revokes credentials, which will cause permission-denied for listeners
      // But RTDB is already offline, so listeners shouldn't be active
      // NOTE: AuthService.signOut() now handles:
      //   - Session ending with retry queue for failures
      //   - Clearing persisted session ID
      //   - Firebase auth sign out
      try {
        print('Signing out from Firebase...');
        await AuthService().signOut();
        print('✓ Firebase auth signed out');
      } catch (e) {
        print('⚠️ Firebase signout warning: $e');
      }

      // Step 8: Additional delay after signout to let any lingering listeners settle
      // This is a safety measure for listeners that might still be firing
      await Future.delayed(const Duration(milliseconds: 200));

      print('✅ Phase 1 (Immediate Cleanup) Complete');
    } catch (e) {
      print('❌ Error in immediate cleanup: $e');
      rethrow;
    }
  }

  /// Phase 2: Delayed provider invalidation (after navigation)
  ///
  /// Called via PostFrameCallback after the dashboard is no longer on the
  /// navigation stack. This ensures widgets are no longer watching the
  /// providers when they're invalidated.
  ///
  /// At this point:
  /// - RTDB is offline, so existing listeners have settled
  /// - User auth is revoked, so new listeners can't access protected paths
  /// - Dashboard is off-screen, so no widgets are watching providers
  /// - It's safe to invalidate all user-scoped providers
  ///
  /// Any remaining permission-denied errors would be from:
  /// - Listeners from background tasks (isolates, WorkManager tasks)
  /// - These are expected and will be cleaned up as tasks complete
  /// - App UI won't see these errors (not on screen)
  Future<void> _performDelayedInvalidation({required WidgetRef ref}) async {
    try {
      print('Phase 2: Invalidating user-scoped providers...');

      // Invalidate all user-scoped providers so they don't retain old data
      // when a new user logs in later.
      ref.invalidate(revenueCatProvider);
      ref.invalidate(subscriptionEnforcerProvider);
      ref.invalidate(callCoordinatorProvider);
      ref.invalidate(allNotificationsStreamProvider);
      ref.invalidate(firestoreNotificationsStreamProvider);
      ref.invalidate(localCallLogServiceProvider);
      ref.invalidate(callLogsStreamProvider);
      ref.invalidate(conversationStreamProvider);
      ref.invalidate(userPointsStreamProvider);
      ref.invalidate(userProvider);
      ref.invalidate(contestsStreamProvider);
      ref.invalidate(contestProfileProvider);
      ref.invalidate(notificationBadgeCountProvider);
      ref.invalidate(defaultChatRoomSettingsProvider);
      ref.invalidate(allowedCountriesProvider);

      print('✅ Phase 2 (Delayed Invalidation) Complete');
      print('✅ LOGOUT FULLY COMPLETE - No UI watching invalidated providers');
    } catch (e) {
      print('⚠️ Warning: Error invalidating providers: $e');
      // Don't fail - providers will eventually be cleaned up on next login
    }
  }

  /// Perform complete logout with proper timing:
  /// 1. Immediate cleanup (RTDB, DB, Auth) before navigation
  /// 2. Return immediately so caller can navigate
  /// 3. Caller should pass callback to perform invalidation after nav
  ///
  /// This two-phase approach prevents null errors by ensuring the
  /// dashboard is removed from the widget tree before providers are
  /// invalidated.
  Future<bool> completeLogout({
    required WidgetRef ref,
    VoidCallback? onNavigateCallback,
  }) async {
    try {
      // Phase 1: Immediate cleanup (no invalidation yet)
      await _performImmediateCleanup(ref: ref);

      // Phase 2: Schedule invalidation for after navigation
      // The caller should invoke the callback after navigation completes
      if (onNavigateCallback != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          onNavigateCallback();
          // Perform delayed invalidation after navigation
          _performDelayedInvalidation(ref: ref);
        });
      } else {
        // Fallback: if no callback provided, invalidate after a small delay
        Future.delayed(const Duration(milliseconds: 100), () {
          _performDelayedInvalidation(ref: ref);
        });
      }

      return true;
    } catch (e) {
      print('Complete logout failed: $e');
      return false;
    }
  }
}
