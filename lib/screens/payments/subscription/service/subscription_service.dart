import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/app_data/service/analytics/analytics_integration_helper.dart';
import 'package:chattik/screens/payments/subscription/model/subscription_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:chattik/app_data/service/subscription/plan_policy.dart';

class SubscriptionService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> saveSubscriptionData({
    required SubscriptionPlanModel subscriptionPlan,
    required VoidCallback onSuccess,
    required Function(String error) onFailed,
  }) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        onFailed("User not logged in");
        return;
      }

      // Ensure tier/quotas are filled using policy
      final normalized = PlanPolicy.applyDefaults(subscriptionPlan);

      final status = normalized.isActive ?? true;
      await _firestore.collection('Users').doc(currentUser.uid).set({
        'subscriptionPlan': {
          'planName': normalized.planName,
          'type': normalized.type,
          'price': normalized.price,
          'createdAt': Timestamp.now(),
          'formattedPriceLabel': normalized.formattedPriceLabel,
          'tier': normalized.tier,
          'revenueCatProductId': normalized.revenueCatProductId,
          'revenueCatEntitlementId': normalized.revenueCatEntitlementId,
          'entitlementIds': normalized.entitlementIds,
          'expirationAt': normalized.expirationAt != null
              ? Timestamp.fromDate(normalized.expirationAt!)
              : null,
          'renewedAt': normalized.renewedAt != null
              ? Timestamp.fromDate(normalized.renewedAt!)
              : null,
          'isCanceled': normalized.isCanceled,
          'cancelReason': normalized.cancelReason,
          'canceledAt': normalized.canceledAt != null
              ? Timestamp.fromDate(normalized.canceledAt!)
              : null,
          'hasBillingIssue': normalized.hasBillingIssue,
          'billingIssueDetectedAt': normalized.billingIssueDetectedAt != null
              ? Timestamp.fromDate(normalized.billingIssueDetectedAt!)
              : null,
          'store': normalized.store,
          'environment': normalized.environment,
          // quotas/capabilities
          'monthlyMessageLimit': normalized.monthlyMessageLimit,
          'monthlyCallMinutesLimit': normalized.monthlyCallMinutesLimit,
          'maxFileSizeMB': normalized.maxFileSizeMB,
          'videoCallMinutesLimit': normalized.videoCallMinutesLimit,
          'storageQuotaMB': normalized.storageQuotaMB,
          'monthlyDownloadQuotaMB': normalized.monthlyDownloadQuotaMB,
          'devicesAllowed': normalized.devicesAllowed,
          'monthlyReferralLimit': normalized.monthlyReferralLimit,
          'monthlyEarningsCapUSD': normalized.monthlyEarningsCapUSD,
          'withdrawalMaxAmountUSD': normalized.withdrawalMaxAmountUSD,
          'withdrawalMaxFrequencyPerMonth':
              normalized.withdrawalMaxFrequencyPerMonth,
          'withdrawalMinPoints': normalized.withdrawalMinPoints,
          'giftsCanSend': normalized.giftsCanSend,
          'giftsCanReceive': normalized.giftsCanReceive,
          'giftLevel': normalized.giftLevel,
          'customizationLevel': normalized.customizationLevel,
          'supportLevel': normalized.supportLevel,
          'earlyAccess': normalized.earlyAccess,
          'contestAccessLevel': normalized.contestAccessLevel,
          'noAds': normalized.noAds,
          'noDataSelling': normalized.noDataSelling,
          'minimalDataCollection': normalized.minimalDataCollection,
          'dataOwnershipCompliance': normalized.dataOwnershipCompliance,
          'encryptedMessaging': normalized.encryptedMessaging,
          'groupMessaging': normalized.groupMessaging,
          'customContactLists': normalized.customContactLists,
          'features': normalized.features,
          'isActive': status,
        },
        'subscriptionStatus': status,
      }, SetOptions(merge: true));

      if (kDebugMode) {
        AppLogger.instance
            .i("Subscription data saved for user ${currentUser.uid}");
      }

      // Track subscription analytics
      try {
        await AnalyticsIntegrationHelper.trackSubscriptionStarted(
          planId: normalized.planName,
          durationMonths: _extractDurationFromPlan(normalized),
          amount: normalized.price,
          currency: 'USD', // Assuming USD, adjust if needed
        );
      } catch (e) {
        AppLogger.instance.e('Failed to track subscription started: $e');
      }

      onSuccess();
    } catch (e) {
      if (kDebugMode) {
        AppLogger.instance.e("Error saving payments data", e);
      }
      onFailed("Failed to save payments. Please try again.");
    }
  }

  Future<SubscriptionPlanModel> getSubscriptionData() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception("User not logged in");
    }
    final doc =
        await _firestore.collection('Users').doc(currentUser.uid).get();
    final data = doc.data();
    if (data == null || data['subscriptionPlan'] == null) {
      throw Exception("No subscription data found");
    }
    final sub = Map<String, dynamic>.from(data['subscriptionPlan']);
    final model = SubscriptionPlanModel.fromJson(sub);
    // Return with defaults applied in case old records miss new fields
    return PlanPolicy.applyDefaults(model);
  }

  /// Persist a manual downgrade to freemium and clear cancellation/expiry flags.
  Future<void> downgradeToFreemium(
    SubscriptionPlanModel plan,
  ) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception("User not logged in");
    }

    final normalized = PlanPolicy.applyDefaults(plan.copyWith(
      tier: PlanPolicy.tierFreemium,
      price: 0,
      formattedPriceLabel: plan.formattedPriceLabel?.isNotEmpty == true
          ? plan.formattedPriceLabel
          : '0',
      isActive: true,
      isCanceled: false,
      cancelReason: null,
      expirationAt: null,
      revenueCatProductId: plan.revenueCatProductId?.isNotEmpty == true
          ? plan.revenueCatProductId
          : 'freemium',
      revenueCatEntitlementId: plan.revenueCatEntitlementId?.isNotEmpty == true
          ? plan.revenueCatEntitlementId
          : 'freemium',
      store: plan.store?.isNotEmpty == true ? plan.store : 'none',
      environment: plan.environment?.isNotEmpty == true
          ? plan.environment
          : 'production',
    ));

    await _firestore.collection('Users').doc(currentUser.uid).set({
      'subscriptionPlan': {
        'planName': normalized.planName,
        'type': normalized.type,
        'price': normalized.price,
        'createdAt': Timestamp.now(),
        'formattedPriceLabel': normalized.formattedPriceLabel,
        'tier': normalized.tier,
        'revenueCatProductId': normalized.revenueCatProductId,
        'revenueCatEntitlementId': normalized.revenueCatEntitlementId,
        'entitlementIds': normalized.entitlementIds,
        'expirationAt': null,
        'renewedAt': null,
        'isCanceled': false,
        'cancelReason': null,
        'canceledAt': null,
        'hasBillingIssue': false,
        'billingIssueDetectedAt': null,
        'store': normalized.store,
        'environment': normalized.environment,
        // quotas/capabilities
        'monthlyMessageLimit': normalized.monthlyMessageLimit,
        'monthlyCallMinutesLimit': normalized.monthlyCallMinutesLimit,
        'maxFileSizeMB': normalized.maxFileSizeMB,
        'videoCallMinutesLimit': normalized.videoCallMinutesLimit,
        'storageQuotaMB': normalized.storageQuotaMB,
        'monthlyDownloadQuotaMB': normalized.monthlyDownloadQuotaMB,
        'devicesAllowed': normalized.devicesAllowed,
        'monthlyReferralLimit': normalized.monthlyReferralLimit,
        'monthlyEarningsCapUSD': normalized.monthlyEarningsCapUSD,
        'withdrawalMaxAmountUSD': normalized.withdrawalMaxAmountUSD,
        'withdrawalMaxFrequencyPerMonth':
            normalized.withdrawalMaxFrequencyPerMonth,
        'withdrawalMinPoints': normalized.withdrawalMinPoints,
        'giftsCanSend': normalized.giftsCanSend,
        'giftsCanReceive': normalized.giftsCanReceive,
        'giftLevel': normalized.giftLevel,
        'customizationLevel': normalized.customizationLevel,
        'supportLevel': normalized.supportLevel,
        'earlyAccess': normalized.earlyAccess,
        'contestAccessLevel': normalized.contestAccessLevel,
        'noAds': normalized.noAds,
        'noDataSelling': normalized.noDataSelling,
        'minimalDataCollection': normalized.minimalDataCollection,
        'dataOwnershipCompliance': normalized.dataOwnershipCompliance,
        'encryptedMessaging': normalized.encryptedMessaging,
        'groupMessaging': normalized.groupMessaging,
        'customContactLists': normalized.customContactLists,
        'features': normalized.features,
        'isActive': true,
      },
      'subscriptionStatus': true,
      'subscriptionLastSyncedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Helper method to extract duration from plan name
  int _extractDurationFromPlan(SubscriptionPlanModel plan) {
    final planName = plan.planName.toLowerCase();
    final type = plan.type.toLowerCase();

    // Check common duration patterns
    if (planName.contains('annual') ||
        planName.contains('year') ||
        type.contains('annual')) {
      return 12;
    } else if (planName.contains('quarterly') ||
        planName.contains('quarter') ||
        type.contains('quarterly')) {
      return 3;
    } else if (planName.contains('monthly') ||
        planName.contains('month') ||
        type.contains('monthly')) {
      return 1;
    } else if (planName.contains('weekly') ||
        planName.contains('week') ||
        type.contains('weekly')) {
      return 0; // Less than a month
    }

    // Default to monthly if we can't determine
    return 1;
  }
}
