import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:collection/collection.dart';
import 'subscription_catalog_service.dart';
import 'local_subscription_plan_service.dart';
import 'plan_policy.dart';
import '../../../screens/payments/subscription/model/subscription_model.dart';
import 'revenuecat_provider.dart';

// Service provider
final localSubscriptionPlanServiceProvider =
    Provider<LocalSubscriptionPlanService>((ref) {
  return LocalSubscriptionPlanService();
});

// Stream of active plans from local cache (Isar)
final activeSubscriptionPlansStreamProvider =
    StreamProvider.autoDispose<List<SubscriptionPlanModel>>((ref) {
  return ref.watch(localSubscriptionPlanServiceProvider).watchActivePlans();
});

// One-shot sync: fetch remote catalog variants, map to SubscriptionPlanModel, upsert locally
final subscriptionCatalogSyncProvider =
    FutureProvider.autoDispose<void>((ref) async {
  final service = ref.watch(localSubscriptionPlanServiceProvider);
  final definitions =
      await SubscriptionCatalogService.instance.fetchPlanDefinitions();

  final plans = <SubscriptionPlanModel>[];

  for (final def in definitions.where((d) => d.isActive)) {
    for (final variant in def.variants.where((v) => v.isActive)) {
      final variantId = variant.id.isNotEmpty
          ? variant.id
          : '${def.id}_${variant.billingCycle}';
      final priceLabel = variant.price == 0
          ? 'FREE'
          : '${variant.currency} ${variant.price.toStringAsFixed(2)}';

      plans.add(SubscriptionPlanModel(
        id: variantId,
        type: variant.billingCycle,
        planName: def.displayName,
        price: variant.price,
        formattedPriceLabel: priceLabel,
        createdAt: def.updatedAt,
        tier: def.tier,
        monthlyMessageLimit: def.limits.monthlyMessageLimit,
        monthlyCallMinutesLimit: def.limits.totalCallMinutesPerMonth,
        videoCallMinutesLimit: def.limits.videoCallMinutesPerMonth,
        maxFileSizeMB: def.limits.maxFileSizeMB,
        storageQuotaMB: def.limits.storageQuotaMB,
        monthlyDownloadQuotaMB: def.limits.monthlyDownloadQuotaMB,
        devicesAllowed: def.limits.devicesAllowed,
        monthlyReferralLimit: def.limits.monthlyReferralLimit,
        monthlyEarningsCapUSD: def.limits.monthlyEarningsCapUSD,
        withdrawalMaxAmountUSD: def.limits.withdrawalPolicy.maxAmountUSD,
        withdrawalMaxFrequencyPerMonth:
            def.limits.withdrawalPolicy.maxFrequencyPerMonth,
        withdrawalMinPoints: def.limits.withdrawalPolicy.minPoints,
        giftsCanSend: def.capabilities.gifts.canSend,
        giftsCanReceive: def.capabilities.gifts.canReceive,
        giftLevel: def.capabilities.gifts.level,
        customizationLevel: def.capabilities.customizationLevel,
        supportLevel: def.capabilities.supportLevel,
        earlyAccess: def.capabilities.earlyAccess,
        contestAccessLevel: def.capabilities.contestAccessLevel,
        noAds: def.capabilities.noAds,
        noDataSelling: def.capabilities.noDataSelling,
        minimalDataCollection: def.capabilities.minimalDataCollection,
        dataOwnershipCompliance: def.capabilities.dataOwnershipCompliance,
        encryptedMessaging: def.capabilities.encryptedMessaging,
        groupMessaging: def.capabilities.groupMessaging,
        customContactLists: def.capabilities.customContactLists,
        isActive: def.isActive && variant.isActive,
        revenueCatProductId: variant.revenueCatProductId,
        revenueCatEntitlementId: variant.revenueCatEntitlementId,
        features: def.featureHighlights,
      ));
    }
  }

  await service.upsertPlans(plans);
  await service.deactivateMissing(plans.map((p) => p.id ?? p.planName).toSet());
});

// Helper to trigger catalog sync on first listen of active plans
final ensuredActivePlansProvider =
    FutureProvider.autoDispose<List<SubscriptionPlanModel>>((ref) async {
  // Kick sync (do not await errors) then return current active plans
  ref.keepAlive();
  // Fire and forget
  ref.read(subscriptionCatalogSyncProvider.future).catchError((_) {});
  return await ref.watch(activeSubscriptionPlansStreamProvider.future);
});

// Current active subscription plan (RevenueCat first, fallback to highest tier local plan)
final currentActiveSubscriptionPlanProvider =
    FutureProvider.autoDispose<SubscriptionPlanModel?>((ref) async {
  // Try RevenueCat runtime plan
  final rcNotifier = ref.read(revenueCatProvider.notifier);
  final rcPlan = await rcNotifier.buildCurrentPlanModel();
  if (rcPlan != null) return rcPlan;

  // Fallback: pick best local plan (premium > standard > freemium) or cheapest active
  final plans = await ref.watch(ensuredActivePlansProvider.future);
  if (plans.isEmpty) return null;
  const priority = {'premium': 3, 'standard': 2, 'freemium': 1};
  SubscriptionPlanModel? best =
      plans.where((p) => (p.isActive ?? true)).sorted((a, b) {
    final ap = priority[a.tier ?? ''] ?? 0;
    final bp = priority[b.tier ?? ''] ?? 0;
    if (ap != bp) return bp - ap; // higher first
    return a.price.compareTo(b.price); // cheaper preferred if same tier
  }).firstOrNull;
  return best != null ? PlanPolicy.applyDefaults(best) : null;
});
