import 'dart:convert';

import 'package:drift/drift.dart' show Value, Selectable;
import '../../../local_database/local_database_helper.dart';
import '../../../local_database/drift/app_drift_database.dart';
import 'plan_policy.dart';
import '../../../screens/payments/subscription/model/subscription_model.dart';

class LocalSubscriptionPlanService {
  final AppDriftDatabase _db = LocalDatabaseHelper.database;

  Future<void> upsertPlans(List<SubscriptionPlanModel> plans) async {
    if (plans.isEmpty) return;
    for (final p in plans) {
      final defaultPlan = PlanPolicy.applyDefaults(p);
      final companion = _toCompanion(defaultPlan);

      // Upsert: update if exists, else insert
      final existing = await _db.localSubscriptionPlansDao
          .getPlanById(defaultPlan.id ?? defaultPlan.planName);

      if (existing == null) {
        await _db.localSubscriptionPlansDao.insertPlan(companion);
      } else {
        await _db.localSubscriptionPlansDao.updatePlan(companion.copyWith(
          isarId: Value(existing.isarId),
        ));
      }
    }
  }

  Future<void> deactivateMissing(Set<String> activeIds) async {
    final all = await _db.localSubscriptionPlansDao.getAllPlans();
    for (final plan in all) {
      if (!activeIds.contains(plan.planId) && plan.isActive) {
        await _db.localSubscriptionPlansDao.updatePlan(
          LocalSubscriptionPlansCompanion(
            isarId: Value(plan.isarId),
            isActive: const Value(false),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }
    }
  }

  Stream<List<SubscriptionPlanModel>> watchActivePlans() {
    return _selectActivePlans().watch().map(
          (list) => list.map((e) => _driftToModel(e)).toList(),
        );
  }

  Selectable<LocalSubscriptionPlan> _selectActivePlans() =>
      (_db.select(_db.localSubscriptionPlans)
        ..where((tbl) => tbl.isActive.equals(true)));

  Future<List<SubscriptionPlanModel>> getActivePlansOnce() async {
    final list = await (_db.select(_db.localSubscriptionPlans)
          ..where((tbl) => tbl.isActive.equals(true)))
        .get();
    return list.map((e) => _driftToModel(e)).toList();
  }

  // Helper: Convert Drift model to SubscriptionPlanModel
  SubscriptionPlanModel _driftToModel(LocalSubscriptionPlan plan) {
    return SubscriptionPlanModel(
      id: plan.planId,
      type: plan.type,
      planName: plan.planName,
      price: plan.price,
      formattedPriceLabel: plan.formattedPriceLabel,
      createdAt: plan.createdAt,
      tier: plan.tier,
      monthlyMessageLimit: plan.monthlyMessageLimit,
      monthlyCallMinutesLimit: plan.monthlyCallMinutesLimit,
      videoCallMinutesLimit: plan.videoCallMinutesLimit,
      maxFileSizeMB: plan.maxFileSizeMB,
      storageQuotaMB: plan.storageQuotaMB,
      monthlyDownloadQuotaMB: plan.monthlyDownloadQuotaMB,
      devicesAllowed: plan.devicesAllowed,
      monthlyReferralLimit: plan.monthlyReferralLimit,
      monthlyEarningsCapUSD: plan.monthlyEarningsCapUSD,
      withdrawalMaxAmountUSD: plan.withdrawalMaxAmountUSD,
      withdrawalMaxFrequencyPerMonth: plan.withdrawalMaxFrequencyPerMonth,
      withdrawalMinPoints: plan.withdrawalMinPoints,
      giftsCanSend: plan.giftsCanSend,
      giftsCanReceive: plan.giftsCanReceive,
      giftLevel: plan.giftLevel,
      customizationLevel: plan.customizationLevel,
      supportLevel: plan.supportLevel,
      earlyAccess: plan.earlyAccess,
      contestAccessLevel: plan.contestAccessLevel,
      noAds: plan.noAds,
      noDataSelling: plan.noDataSelling,
      minimalDataCollection: plan.minimalDataCollection,
      dataOwnershipCompliance: plan.dataOwnershipCompliance,
      encryptedMessaging: plan.encryptedMessaging,
      groupMessaging: plan.groupMessaging,
      customContactLists: plan.customContactLists,
      isActive: plan.isActive,
      revenueCatProductId: plan.revenueCatProductId,
      revenueCatEntitlementId: plan.revenueCatEntitlementId,
      features: _decodeFeatures(plan.featuresJson),
    );
  }

  // Helper: Encode features list to JSON string for Drift storage
  String _encodeFeatures(List<String>? features) => jsonEncode(features ?? []);

  // Helper: Decode features JSON string from Drift
  List<String> _decodeFeatures(String? featuresJson) {
    if (featuresJson == null || featuresJson.isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(featuresJson);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  LocalSubscriptionPlansCompanion _toCompanion(SubscriptionPlanModel m) {
    final planId = m.id ?? m.planName;
    final now = DateTime.now();
    return LocalSubscriptionPlansCompanion(
      planId: Value(planId),
      planName: Value(m.planName),
      type: Value(m.type),
      price: Value(m.price),
      formattedPriceLabel: Value(m.formattedPriceLabel),
      tier: Value(m.tier),
      monthlyMessageLimit: Value(m.monthlyMessageLimit),
      monthlyCallMinutesLimit: Value(m.monthlyCallMinutesLimit),
      videoCallMinutesLimit: Value(m.videoCallMinutesLimit),
      maxFileSizeMB: Value(m.maxFileSizeMB),
      storageQuotaMB: Value(m.storageQuotaMB),
      monthlyDownloadQuotaMB: Value(m.monthlyDownloadQuotaMB),
      devicesAllowed: Value(m.devicesAllowed),
      monthlyReferralLimit: Value(m.monthlyReferralLimit),
      monthlyEarningsCapUSD: Value(m.monthlyEarningsCapUSD),
      withdrawalMaxAmountUSD: Value(m.withdrawalMaxAmountUSD),
      withdrawalMaxFrequencyPerMonth: Value(m.withdrawalMaxFrequencyPerMonth),
      withdrawalMinPoints: Value(m.withdrawalMinPoints),
      giftsCanSend: Value(m.giftsCanSend),
      giftsCanReceive: Value(m.giftsCanReceive),
      giftLevel: Value(m.giftLevel),
      customizationLevel: Value(m.customizationLevel),
      supportLevel: Value(m.supportLevel),
      earlyAccess: Value(m.earlyAccess),
      contestAccessLevel: Value(m.contestAccessLevel),
      noAds: Value(m.noAds),
      noDataSelling: Value(m.noDataSelling),
      minimalDataCollection: Value(m.minimalDataCollection),
      dataOwnershipCompliance: Value(m.dataOwnershipCompliance),
      encryptedMessaging: Value(m.encryptedMessaging),
      groupMessaging: Value(m.groupMessaging),
      customContactLists: Value(m.customContactLists),
      isActive: Value(m.isActive ?? true),
      revenueCatProductId: Value(m.revenueCatProductId),
      revenueCatEntitlementId: Value(m.revenueCatEntitlementId),
      featuresJson: Value(_encodeFeatures(m.features)),
      createdAt: Value(m.createdAt),
      updatedAt: Value(m.createdAt ?? now),
    );
  }
}
