import 'dart:async';

import 'package:chattik/app_data/service/subscription/plan_policy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/core/logging/app_logger.dart';

import 'package:chattik/screens/auth/provider/user_provider.dart';
import 'package:chattik/screens/payments/subscription/model/subscription_model.dart';
import 'package:chattik/app_data/model/subscription_usage.dart';
import 'package:chattik/app_data/service/subscription/usage_repository.dart';

/// Result for an enforcement check
class EnforceResult {
  final bool allowed;
  final String? reason; // present when not allowed or as a warning hint
  const EnforceResult(this.allowed, [this.reason]);

  static const allowedOk = EnforceResult(true);
}

/// Quotas resolved for the current subscription
class PlanQuotas {
  final int? monthlyMessageLimit;
  final int? monthlyCallMinutesLimit;
  final int? videoCallMinutesLimit;
  final int? maxFileSizeMB;
  final int? storageQuotaMB;
  final int? monthlyDownloadQuotaMB;
  final int? devicesAllowed;
  final int? monthlyReferralLimit;
  final double? monthlyEarningsCapUSD;
  final double? withdrawalMaxAmountUSD;
  final int? withdrawalMaxFrequencyPerMonth;
  final int? withdrawalMinPoints;

  const PlanQuotas({
    required this.monthlyMessageLimit,
    required this.monthlyCallMinutesLimit,
    required this.videoCallMinutesLimit,
    required this.maxFileSizeMB,
    required this.storageQuotaMB,
    required this.monthlyDownloadQuotaMB,
    required this.devicesAllowed,
    required this.monthlyReferralLimit,
    required this.monthlyEarningsCapUSD,
    required this.withdrawalMaxAmountUSD,
    required this.withdrawalMaxFrequencyPerMonth,
    required this.withdrawalMinPoints,
  });

  // Helper computed properties
  int? get audioCallMinutesLimit {
    if (monthlyCallMinutesLimit == null || videoCallMinutesLimit == null) {
      return monthlyCallMinutesLimit;
    }
    final audioMinutes = monthlyCallMinutesLimit! - videoCallMinutesLimit!;
    return audioMinutes > 0 ? audioMinutes : 0;
  }

  bool get hasUnlimitedMessages => monthlyMessageLimit == null;
  bool get hasUnlimitedCalls => monthlyCallMinutesLimit == null;
  bool get hasUnlimitedStorage => storageQuotaMB == null;
  bool get hasUnlimitedDownloads => monthlyDownloadQuotaMB == null;
  bool get hasUnlimitedReferrals => monthlyReferralLimit == null;
  bool get hasUnlimitedEarnings => monthlyEarningsCapUSD == null;
}

/// Registry of default quotas per tier
class _PlanQuotaRegistry {
  static PlanQuotas forTier(String tier) {
    final limits = PlanPolicy.limitsForTier(tier);
    return PlanQuotas(
      monthlyMessageLimit: limits.monthlyMessageLimit,
      monthlyCallMinutesLimit: limits.totalCallMinutesPerMonth,
      videoCallMinutesLimit: limits.videoCallMinutesPerMonth,
      maxFileSizeMB: limits.maxFileSizeMB,
      storageQuotaMB: limits.storageQuotaMB,
      monthlyDownloadQuotaMB: limits.monthlyDownloadQuotaMB,
      devicesAllowed: limits.devicesAllowed,
      monthlyReferralLimit: limits.monthlyReferralLimit,
      monthlyEarningsCapUSD: limits.monthlyEarningsCapUSD,
      withdrawalMaxAmountUSD: limits.withdrawalPolicy.maxAmountUSD,
      withdrawalMaxFrequencyPerMonth:
          limits.withdrawalPolicy.maxFrequencyPerMonth,
      withdrawalMinPoints: limits.withdrawalPolicy.minPoints,
    );
  }
}

/// State exposed by the enforcer for UI consumption
class EnforcerState {
  final PlanQuotas quotas;
  final SubscriptionUsage? usage; // null until first load
  final String? latestWarning; // set when crossing a threshold
  final DateTime? latestWarningAt;

  int get messagesUsed => usage?.messagesSent ?? 0;
  int get minutesUsed => usage?.callMinutesUsed ?? 0;
  int get videoMinutesUsed => usage?.videoMinutesUsed ?? 0;
  int get audioMinutesUsed => minutesUsed - videoMinutesUsed;
  int get storageUsedMB => usage?.storageUsedMB ?? 0;
  int get downloadsUsedMB => usage?.downloadsUsedMB ?? 0;
  int get referralsUsed => usage?.referralsUsed ?? 0;
  double get earningsThisMonth => usage?.earningsThisMonth ?? 0.0;
  int get withdrawalsThisMonth => usage?.withdrawalsThisMonth ?? 0;

  // Combined call minutes helpers
  int get totalCallMinutesUsed => minutesUsed;
  int? get totalCallMinutesAvailable => quotas.monthlyCallMinutesLimit;
  int? get totalCallMinutesRemaining {
    final limit = quotas.monthlyCallMinutesLimit;
    if (limit == null) return null;
    final remaining = limit - totalCallMinutesUsed;
    return remaining < 0 ? 0 : remaining;
  }

  int? get remainingMessages {
    final limit = quotas.monthlyMessageLimit;
    if (limit == null) return null;
    final remaining = limit - messagesUsed;
    return remaining < 0 ? 0 : remaining;
  }

  int? get remainingMinutes {
    final limit = quotas.monthlyCallMinutesLimit;
    if (limit == null) return null;
    final remaining = limit - minutesUsed;
    return remaining < 0 ? 0 : remaining;
  }

  int? get remainingVideoMinutes {
    final limit = quotas.videoCallMinutesLimit;
    if (limit == null) return null;
    final remaining = limit - videoMinutesUsed;
    return remaining < 0 ? 0 : remaining;
  }

  int? get remainingStorageMB {
    final limit = quotas.storageQuotaMB;
    if (limit == null) return null;
    final remaining = limit - storageUsedMB;
    return remaining < 0 ? 0 : remaining;
  }

  int? get remainingDownloadsMB {
    final limit = quotas.monthlyDownloadQuotaMB;
    if (limit == null) return null;
    final remaining = limit - downloadsUsedMB;
    return remaining < 0 ? 0 : remaining;
  }

  int? get remainingReferrals {
    final limit = quotas.monthlyReferralLimit;
    if (limit == null) return null;
    final remaining = limit - referralsUsed;
    return remaining < 0 ? 0 : remaining;
  }

  double get messageUsageRatio {
    final limit = quotas.monthlyMessageLimit;
    if (limit == null || limit == 0) return 0;
    return messagesUsed / limit;
  }

  double get minutesUsageRatio {
    final limit = quotas.monthlyCallMinutesLimit;
    if (limit == null || limit == 0) return 0;
    return minutesUsed / limit;
  }

  double get videoMinutesUsageRatio {
    final limit = quotas.videoCallMinutesLimit;
    if (limit == null || limit == 0) return 0;
    return videoMinutesUsed / limit;
  }

  double get storageUsageRatio {
    final limit = quotas.storageQuotaMB;
    if (limit == null || limit == 0) return 0;
    return storageUsedMB / limit;
  }

  double get downloadsUsageRatio {
    final limit = quotas.monthlyDownloadQuotaMB;
    if (limit == null || limit == 0) return 0;
    return downloadsUsedMB / limit;
  }

  const EnforcerState({
    required this.quotas,
    this.usage,
    this.latestWarning,
    this.latestWarningAt,
  });

  EnforcerState copyWith({
    PlanQuotas? quotas,
    SubscriptionUsage? usage,
    String? latestWarning,
    DateTime? latestWarningAt,
    bool clearWarning = false,
  }) {
    return EnforcerState(
      quotas: quotas ?? this.quotas,
      usage: usage ?? this.usage,
      latestWarning:
          clearWarning ? null : (latestWarning ?? this.latestWarning),
      latestWarningAt:
          clearWarning ? null : (latestWarningAt ?? this.latestWarningAt),
    );
  }
}

class SubscriptionEnforcer extends StateNotifier<EnforcerState> {
  final Ref _ref;
  StreamSubscription? _usageSub;

  SubscriptionEnforcer(this._ref)
      : super(EnforcerState(quotas: _initialQuotasForUser(_ref))) {
    _listenUsage();
    _listenPlanChanges();
  }

  static PlanQuotas _initialQuotasForUser(Ref ref) {
    final user = ref.read(userProvider);
    final plan = user?.subscriptionPlan;
    return _resolveQuotas(plan);
  }

  static PlanQuotas _resolveQuotas(SubscriptionPlanModel? plan) {
    // Determine tier: explicit field preferred; fall back to planName keywords or type
    String tier = (plan?.tier ?? '').trim().toLowerCase();
    if (tier.isEmpty) {
      final name = (plan?.planName ?? '').toLowerCase();
      if (name.contains('premium')) {
        tier = 'premium';
      } else if (name.contains('standard')) {
        tier = 'standard';
      } else if (name.contains('freemium') || name.contains('free')) {
        tier = 'freemium';
      }
    }
    if (tier.isEmpty) {
      // For users with no plan, default to freemium to enforce free-tier limits
      tier = 'freemium';
    }

    final defaults = _PlanQuotaRegistry.forTier(tier);
    return PlanQuotas(
      monthlyMessageLimit:
          plan?.monthlyMessageLimit ?? defaults.monthlyMessageLimit,
      monthlyCallMinutesLimit:
          plan?.monthlyCallMinutesLimit ?? defaults.monthlyCallMinutesLimit,
      videoCallMinutesLimit:
          plan?.videoCallMinutesLimit ?? defaults.videoCallMinutesLimit,
      maxFileSizeMB: plan?.maxFileSizeMB ?? defaults.maxFileSizeMB,
      storageQuotaMB: plan?.storageQuotaMB ?? defaults.storageQuotaMB,
      monthlyDownloadQuotaMB:
          plan?.monthlyDownloadQuotaMB ?? defaults.monthlyDownloadQuotaMB,
      devicesAllowed: plan?.devicesAllowed ?? defaults.devicesAllowed,
      monthlyReferralLimit:
          plan?.monthlyReferralLimit ?? defaults.monthlyReferralLimit,
      monthlyEarningsCapUSD:
          plan?.monthlyEarningsCapUSD ?? defaults.monthlyEarningsCapUSD,
      withdrawalMaxAmountUSD:
          plan?.withdrawalMaxAmountUSD ?? defaults.withdrawalMaxAmountUSD,
      withdrawalMaxFrequencyPerMonth: plan?.withdrawalMaxFrequencyPerMonth ??
          defaults.withdrawalMaxFrequencyPerMonth,
      withdrawalMinPoints:
          plan?.withdrawalMinPoints ?? defaults.withdrawalMinPoints,
    );
  }

  void _listenPlanChanges() {
    // CRITICAL FIX: Watch both subscriptionPlan and subscriptionStatus changes
    // When subscription status changes (e.g., downgrade to freemium), quotas may change
    _ref.listen(userProvider, (prev, next) {
      final planChanged = prev?.subscriptionPlan != next?.subscriptionPlan;
      final statusChanged =
          prev?.subscriptionStatus != next?.subscriptionStatus;

      // Update quotas if plan changed OR if status changed (may indicate plan downgrade/upgrade)
      if (planChanged || statusChanged) {
        AppLogger.instance.d(
          'SubscriptionEnforcer: Plan or status changed. Plan: ${prev?.subscriptionPlan?.planName} -> ${next?.subscriptionPlan?.planName}, Status: ${prev?.subscriptionStatus} -> ${next?.subscriptionStatus}',
        );
        final quotas = _resolveQuotas(next?.subscriptionPlan);
        state = state.copyWith(quotas: quotas);
        _restartUsageListener();
      }
    });
  }

  void _listenUsage() {
    _usageSub?.cancel();
    final user = _ref.read(userProvider);
    final uid = user?.phone.completePhoneNo;
    if (uid == null) return;
    final monthKey = _ref.read(currentMonthKeyProvider);
    final stream = _ref
        .read(usageRepositoryProvider)
        .getUsage(uid: uid, monthKey: monthKey);

    _usageSub = stream.listen((usage) {
      final prevRatioMsg = state.messageUsageRatio;
      final prevRatioMin = state.minutesUsageRatio;

      state = state.copyWith(usage: usage);

      // Emit threshold warnings on 80% crossing (one-shot until next month)
      final now = DateTime.now();
      final newRatioMsg = state.messageUsageRatio;
      final newRatioMin = state.minutesUsageRatio;

      if (prevRatioMsg < 0.8 && newRatioMsg >= 0.8) {
        state = state.copyWith(
          latestWarning: 'You have used 80% of your monthly message quota.',
          latestWarningAt: now,
        );
      } else if (prevRatioMin < 0.8 && newRatioMin >= 0.8) {
        state = state.copyWith(
          latestWarning: 'You have used 80% of your monthly call minutes.',
          latestWarningAt: now,
        );
      }
    });
  }

  void _restartUsageListener() {
    _usageSub?.cancel();
    _listenUsage();
  }

  // Public API
  EnforceResult canSendMessage({int count = 1}) {
    final limit = state.quotas.monthlyMessageLimit;
    if (limit == null) return EnforceResult.allowedOk;
    final remaining = limit - state.messagesUsed;
    if (remaining >= count) return EnforceResult.allowedOk;
    return EnforceResult(false,
        'Message quota exceeded. Upgrade your plan or wait until next month.');
  }

  Future<void> recordMessageSent({int count = 1}) async {
    final uid = _ref.read(userProvider)?.phone.completePhoneNo;
    if (uid == null) return;
    await _ref
        .read(usageRepositoryProvider)
        .incrementMessages(uid: uid, count: count);
  }

  EnforceResult canStartCall() {
    final limit = state.quotas.monthlyCallMinutesLimit;
    if (limit == null) return EnforceResult.allowedOk;
    final remaining = limit - state.minutesUsed;
    if (remaining > 0) return EnforceResult.allowedOk;
    return EnforceResult(false,
        'Call minutes exhausted. Upgrade your plan or wait until next month.');
  }

  EnforceResult canStartVideoCall() {
    // Check total call minutes first
    final totalLimit = state.quotas.monthlyCallMinutesLimit;
    if (totalLimit != null) {
      final totalRemaining = totalLimit - state.minutesUsed;
      if (totalRemaining <= 0) {
        return EnforceResult(false,
            'Total call minutes exhausted. Upgrade your plan or wait until next month.');
      }
    }

    // Check video call minutes specifically
    final videoLimit = state.quotas.videoCallMinutesLimit;
    if (videoLimit == null) return EnforceResult.allowedOk;
    final videoRemaining = videoLimit - state.videoMinutesUsed;
    if (videoRemaining > 0) return EnforceResult.allowedOk;
    return EnforceResult(false,
        'Video call minutes exhausted. Upgrade your plan or wait until next month.');
  }

  Future<void> recordCallEnd(
      {required int durationMinutes, bool isVideo = false}) async {
    if (durationMinutes <= 0) return;
    final uid = _ref.read(userProvider)?.phone.completePhoneNo;
    if (uid == null) return;

    // Record total call minutes
    await _ref
        .read(usageRepositoryProvider)
        .addCallMinutes(uid: uid, minutes: durationMinutes);

    // Record video minutes separately if it's a video call
    if (isVideo) {
      await _ref
          .read(usageRepositoryProvider)
          .addVideoMinutes(uid: uid, minutes: durationMinutes);
    }
  }

  EnforceResult canUploadFile({required int bytes}) {
    final sizeMB = (bytes / (1024 * 1024));
    final maxSize = state.quotas.maxFileSizeMB;
    if (maxSize == null || sizeMB <= maxSize) {
      return EnforceResult.allowedOk;
    }
    return EnforceResult(false,
        'File exceeds ${state.quotas.maxFileSizeMB} MB limit for your plan.');
  }

  EnforceResult canStoreFile({required int bytes}) {
    final sizeMB = (bytes / (1024 * 1024));
    final storageLimit = state.quotas.storageQuotaMB;
    if (storageLimit == null) return EnforceResult.allowedOk;

    final currentUsedMB = state.storageUsedMB;
    final remainingMB = storageLimit - currentUsedMB;

    if (sizeMB <= remainingMB) {
      return EnforceResult.allowedOk;
    }
    return EnforceResult(false,
        'Storage quota exceeded. You have ${remainingMB}MB remaining out of ${storageLimit}MB.');
  }

  Future<void> recordFileStored({required int bytes}) async {
    final sizeMB = (bytes / (1024 * 1024)).round();
    final uid = _ref.read(userProvider)?.phone.completePhoneNo;
    if (uid == null) return;
    await _ref
        .read(usageRepositoryProvider)
        .addStorageUsed(uid: uid, sizeMB: sizeMB);
  }

  EnforceResult canDownloadFile({required int bytes}) {
    final sizeMB = (bytes / (1024 * 1024));
    final downloadLimit = state.quotas.monthlyDownloadQuotaMB;
    if (downloadLimit == null) return EnforceResult.allowedOk;

    final currentUsedMB = state.downloadsUsedMB;
    final remainingMB = downloadLimit - currentUsedMB;

    if (sizeMB <= remainingMB) {
      return EnforceResult.allowedOk;
    }
    return EnforceResult(false,
        'Monthly download quota exceeded. You have ${remainingMB}MB remaining out of ${downloadLimit}MB.');
  }

  Future<void> recordFileDownloaded({required int bytes}) async {
    final sizeMB = (bytes / (1024 * 1024)).round();
    final uid = _ref.read(userProvider)?.phone.completePhoneNo;
    if (uid == null) return;
    await _ref
        .read(usageRepositoryProvider)
        .addDownloadUsed(uid: uid, sizeMB: sizeMB);
  }

  // Referral helper methods (for future implementation)
  EnforceResult canSendReferral({int count = 1}) {
    final limit = state.quotas.monthlyReferralLimit;
    if (limit == null) return EnforceResult.allowedOk;
    final remaining = limit - state.referralsUsed;
    if (remaining >= count) return EnforceResult.allowedOk;
    return EnforceResult(false,
        'Monthly referral limit exceeded. Upgrade your plan or wait until next month.');
  }

  Future<void> recordReferralSent({int count = 1}) async {
    final uid = _ref.read(userProvider)?.phone.completePhoneNo;
    if (uid == null) return;
    await _ref
        .read(usageRepositoryProvider)
        .addReferralUsed(uid: uid, count: count);
  }

  // Earnings and withdrawal helper methods
  EnforceResult canEarn({required double amount}) {
    final limit = state.quotas.monthlyEarningsCapUSD;
    if (limit == null) return EnforceResult.allowedOk;
    final currentEarnings = state.earningsThisMonth;
    if (currentEarnings + amount <= limit) {
      return EnforceResult.allowedOk;
    }
    return EnforceResult(false,
        'Monthly earnings cap exceeded. You have earned \$${currentEarnings.toStringAsFixed(2)} out of \$${limit.toStringAsFixed(2)}.');
  }

  EnforceResult canWithdraw({required double amount, required int userPoints}) {
    final maxAmount = state.quotas.withdrawalMaxAmountUSD;
    final maxFrequency = state.quotas.withdrawalMaxFrequencyPerMonth;
    final minPoints = state.quotas.withdrawalMinPoints;

    // Check amount limit
    if (maxAmount != null && amount > maxAmount) {
      return EnforceResult(false,
          'Withdrawal amount exceeds limit of \$${maxAmount.toStringAsFixed(2)} for your plan.');
    }

    // Check frequency limit
    if (maxFrequency != null && state.withdrawalsThisMonth >= maxFrequency) {
      return EnforceResult(false,
          'Monthly withdrawal frequency limit exceeded. You can withdraw $maxFrequency times per month.');
    }

    // Check minimum points
    if (minPoints != null && userPoints < minPoints) {
      return EnforceResult(false,
          'Insufficient points. You need at least $minPoints points to withdraw.');
    }

    return EnforceResult.allowedOk;
  }

  Future<void> recordWithdrawal({required double amount}) async {
    final uid = _ref.read(userProvider)?.phone.completePhoneNo;
    if (uid == null) return;
    await _ref
        .read(usageRepositoryProvider)
        .addWithdrawal(uid: uid, amount: amount);
  }

  Future<void> recordEarnings({required double amount}) async {
    final uid = _ref.read(userProvider)?.phone.completePhoneNo;
    if (uid == null) return;
    await _ref
        .read(usageRepositoryProvider)
        .addEarnings(uid: uid, amount: amount);
  }

  // Contest access enforcement
  EnforceResult canAccessContest({required String contestType}) {
    final plan = _ref.read(userProvider)?.subscriptionPlan;
    final accessLevel = (plan?.contestAccessLevel ?? 'daily_low').toLowerCase();

    switch (contestType.toLowerCase()) {
      case 'daily':
        return EnforceResult.allowedOk; // All tiers can access daily contests
      case 'weekly':
        if (accessLevel == 'daily_low') {
          return EnforceResult(
              false, 'Weekly contests require Standard or Premium plan.');
        }
        return EnforceResult.allowedOk;
      case 'monthly':
      case 'special':
        if (accessLevel != 'all') {
          return EnforceResult(false, 'Special contests require Premium plan.');
        }
        return EnforceResult.allowedOk;
      default:
        return EnforceResult(false, 'Unknown contest type.');
    }
  }

  // Gift enforcement methods
  EnforceResult canSendGift({required double giftValue}) {
    final plan = _ref.read(userProvider)?.subscriptionPlan;
    final canSend = plan?.giftsCanSend ?? false;
    final giftLevel = (plan?.giftLevel ?? 'receive_only').toLowerCase();

    if (!canSend) {
      return EnforceResult(
          false, 'Gift sending requires Standard or Premium plan.');
    }

    switch (giftLevel) {
      case 'send_receive_medium':
        if (giftValue > 50.0) {
          return EnforceResult(
              false, 'Gift value exceeds Standard plan limit of \$50.');
        }
        break;
      case 'send_receive_high':
        if (giftValue > 200.0) {
          return EnforceResult(
              false, 'Gift value exceeds Premium plan limit of \$200.');
        }
        break;
      default:
        return EnforceResult(
            false, 'Gift sending not available on current plan.');
    }

    return EnforceResult.allowedOk;
  }

  EnforceResult canReceiveGift() {
    final plan = _ref.read(userProvider)?.subscriptionPlan;
    final canReceive = plan?.giftsCanReceive ?? true; // Default to true

    if (!canReceive) {
      return EnforceResult(false, 'Gift receiving is disabled on your plan.');
    }

    return EnforceResult.allowedOk;
  }

  // Device limit enforcement
  EnforceResult canUseDevice({required int currentDeviceCount}) {
    final limit = state.quotas.devicesAllowed;
    if (limit == null) return EnforceResult.allowedOk;

    if (currentDeviceCount >= limit) {
      return EnforceResult(false,
          'Device limit exceeded. Your plan allows $limit device${limit == 1 ? '' : 's'}.');
    }

    return EnforceResult.allowedOk;
  }

  void clearWarning() {
    state = state.copyWith(clearWarning: true);
  }

  @override
  void dispose() {
    _usageSub?.cancel();
    super.dispose();
  }
}

// Riverpod provider to access the enforcer state and API
final subscriptionEnforcerProvider =
    StateNotifierProvider<SubscriptionEnforcer, EnforcerState>(
  (ref) => SubscriptionEnforcer(ref),
);
