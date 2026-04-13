import 'package:chattik/app_data/service/subscription/catalog/plan_definition.dart';
import 'package:chattik/screens/payments/subscription/model/subscription_model.dart';

class _PlanDefaults {
  final PlanLimits limits;
  final PlanCapabilities capabilities;

  const _PlanDefaults({
    required this.limits,
    required this.capabilities,
  });
}

class PlanPolicy {
  static const String tierFreemium = 'freemium';
  static const String tierStandard = 'standard';
  static const String tierPremium = 'premium';

  static PlanLimits get freemiumLimits => _freemiumDefaults.limits;
  static PlanLimits get standardLimits => _standardDefaults.limits;
  static PlanLimits get premiumLimits => _premiumDefaults.limits;

  static const _PlanDefaults _freemiumDefaults = _PlanDefaults(
    limits: PlanLimits(
      monthlyMessageLimit: null,
      totalCallMinutesPerMonth: 150,
      videoCallMinutesPerMonth: 50,
      storageQuotaMB: 5120,
      monthlyDownloadQuotaMB: 5120,
      maxFileSizeMB: 50,
      devicesAllowed: 1,
      monthlyReferralLimit: 50,
      monthlyEarningsCapUSD: 100.0,
      withdrawalPolicy: WithdrawalPolicy(
        maxAmountUSD: 50.0,
        maxFrequencyPerMonth: 3,
        minPoints: 100,
      ),
    ),
    capabilities: PlanCapabilities(
      noAds: true,
      noDataSelling: true,
      minimalDataCollection: true,
      dataOwnershipCompliance: true,
      encryptedMessaging: true,
      groupMessaging: true,
      customContactLists: true,
      contestAccessLevel: ContestAccessLevel.dailyLow,
      gifts: GiftPolicy(
        canSend: false,
        canReceive: true,
        level: GiftCapabilityLevel.receiveOnly,
      ),
      customizationLevel: CustomizationLevel.none,
      supportLevel: SupportLevel.standard,
      earlyAccess: false,
    ),
  );

  static const _PlanDefaults _standardDefaults = _PlanDefaults(
    limits: PlanLimits(
      monthlyMessageLimit: null,
      totalCallMinutesPerMonth: 2500,
      videoCallMinutesPerMonth: 500,
      storageQuotaMB: 51200,
      monthlyDownloadQuotaMB: 51200,
      maxFileSizeMB: 200,
      devicesAllowed: 2,
      monthlyReferralLimit: 100,
      monthlyEarningsCapUSD: 2000.0,
      withdrawalPolicy: WithdrawalPolicy(
        maxAmountUSD: 500.0,
        maxFrequencyPerMonth: 10,
        minPoints: 100,
      ),
    ),
    capabilities: PlanCapabilities(
      noAds: true,
      noDataSelling: true,
      minimalDataCollection: true,
      dataOwnershipCompliance: true,
      encryptedMessaging: true,
      groupMessaging: true,
      customContactLists: true,
      contestAccessLevel: ContestAccessLevel.dailyAndWeekly,
      gifts: GiftPolicy(
        canSend: true,
        canReceive: true,
        level: GiftCapabilityLevel.sendReceiveMedium,
      ),
      customizationLevel: CustomizationLevel.limited,
      supportLevel: SupportLevel.limitedPriority,
      earlyAccess: false,
    ),
  );

  static const _PlanDefaults _premiumDefaults = _PlanDefaults(
    limits: PlanLimits(
      monthlyMessageLimit: null,
      totalCallMinutesPerMonth: 8000,
      videoCallMinutesPerMonth: 2000,
      storageQuotaMB: 102400,
      monthlyDownloadQuotaMB: 102400,
      maxFileSizeMB: 500,
      devicesAllowed: 5,
      monthlyReferralLimit: null,
      monthlyEarningsCapUSD: null,
      withdrawalPolicy: WithdrawalPolicy(
        maxAmountUSD: 2000.0,
        maxFrequencyPerMonth: 10,
        minPoints: 100,
      ),
    ),
    capabilities: PlanCapabilities(
      noAds: true,
      noDataSelling: true,
      minimalDataCollection: true,
      dataOwnershipCompliance: true,
      encryptedMessaging: true,
      groupMessaging: true,
      customContactLists: true,
      contestAccessLevel: ContestAccessLevel.all,
      gifts: GiftPolicy(
        canSend: true,
        canReceive: true,
        level: GiftCapabilityLevel.sendReceiveHigh,
      ),
      customizationLevel: CustomizationLevel.full,
      supportLevel: SupportLevel.priority,
      earlyAccess: true,
    ),
  );

  static _PlanDefaults _defaultsFor(String tier) {
    switch (tier.toLowerCase()) {
      case tierPremium:
        return _premiumDefaults;
      case tierStandard:
        return _standardDefaults;
      case tierFreemium:
      default:
        return _freemiumDefaults;
    }
  }

  static PlanLimits limitsForTier(String tier) => _defaultsFor(tier).limits;

  static PlanCapabilities capabilitiesForTier(String tier) =>
      _defaultsFor(tier).capabilities;

  // Detect tier from plan data
  static String detectTier(SubscriptionPlanModel plan) {
    final name = plan.planName.toLowerCase();
    final type = plan.type.toLowerCase();

    if (type == tierFreemium || plan.price == 0) return tierFreemium;

    if (name.contains(tierPremium)) return tierPremium;
    if (name.contains(tierStandard)) return tierStandard;
    if (name.contains('free')) return tierFreemium;

    // Fallback: price-based heuristic
    if (plan.price >= 50 || name.contains('pro') || name.contains('plus')) {
      return tierPremium;
    }
    return tierStandard;
  }

  // Ensure a plan has a tier; do NOT overwrite Firestore-provided quotas.
  // Firestore stores nested limits/capabilities (see plan_definition.dart);
  // subscription_model.dart normalizes those into typed fields if present.
  static SubscriptionPlanModel applyDefaults(SubscriptionPlanModel plan) {
    final resolvedTier = (plan.tier ?? detectTier(plan)).toLowerCase();
    final defaults = _defaultsFor(resolvedTier);
    final limits = defaults.limits;
    final caps = defaults.capabilities;

    return plan.copyWith(
      tier: resolvedTier,
      monthlyMessageLimit:
          plan.monthlyMessageLimit ?? limits.monthlyMessageLimit,
      monthlyCallMinutesLimit:
          plan.monthlyCallMinutesLimit ?? limits.totalCallMinutesPerMonth,
      videoCallMinutesLimit:
          plan.videoCallMinutesLimit ?? limits.videoCallMinutesPerMonth,
      maxFileSizeMB: plan.maxFileSizeMB ?? limits.maxFileSizeMB,
      storageQuotaMB: plan.storageQuotaMB ?? limits.storageQuotaMB,
      monthlyDownloadQuotaMB:
          plan.monthlyDownloadQuotaMB ?? limits.monthlyDownloadQuotaMB,
      devicesAllowed: plan.devicesAllowed ?? limits.devicesAllowed,
      monthlyReferralLimit:
          plan.monthlyReferralLimit ?? limits.monthlyReferralLimit,
      monthlyEarningsCapUSD:
          plan.monthlyEarningsCapUSD ?? limits.monthlyEarningsCapUSD,
      withdrawalMaxAmountUSD:
          plan.withdrawalMaxAmountUSD ?? limits.withdrawalPolicy.maxAmountUSD,
      withdrawalMaxFrequencyPerMonth: plan.withdrawalMaxFrequencyPerMonth ??
          limits.withdrawalPolicy.maxFrequencyPerMonth,
      withdrawalMinPoints:
          plan.withdrawalMinPoints ?? limits.withdrawalPolicy.minPoints,
      giftsCanSend: plan.giftsCanSend ?? caps.gifts.canSend,
      giftsCanReceive: plan.giftsCanReceive ?? caps.gifts.canReceive,
      giftLevel: plan.giftLevel ?? caps.gifts.level,
      customizationLevel: plan.customizationLevel ?? caps.customizationLevel,
      supportLevel: plan.supportLevel ?? caps.supportLevel,
      earlyAccess: plan.earlyAccess ?? caps.earlyAccess,
      contestAccessLevel: plan.contestAccessLevel ?? caps.contestAccessLevel,
      noAds: plan.noAds ?? caps.noAds,
      noDataSelling: plan.noDataSelling ?? caps.noDataSelling,
      minimalDataCollection:
          plan.minimalDataCollection ?? caps.minimalDataCollection,
      dataOwnershipCompliance:
          plan.dataOwnershipCompliance ?? caps.dataOwnershipCompliance,
      encryptedMessaging: plan.encryptedMessaging ?? caps.encryptedMessaging,
      groupMessaging: plan.groupMessaging ?? caps.groupMessaging,
      customContactLists: plan.customContactLists ?? caps.customContactLists,
      isActive: plan.isActive ?? true,
    );
  }
}
