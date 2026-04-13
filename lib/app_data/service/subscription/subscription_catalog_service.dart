// filepath: lib/app_data/service/subscription/subscription_catalog_service.dart
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catalog/plan_definition.dart';

class SubscriptionCatalogVariant {
  final String id;
  final String tier;
  final String variantType;
  final String name;
  final double price;
  final String currency;
  final List<String> features;
  final int? allowedMessageCount;
  final int? allowedCallMinutes;
  final int validityDays;
  final bool isActive;
  final DateTime? updatedAt;
  final int? maxFileSizeMB;
  final int? storageQuotaMB;
  final int? monthlyDownloadQuotaMB;
  final PlanVariant variant;
  final SubscriptionPlanDefinition definition;

  const SubscriptionCatalogVariant({
    required this.id,
    required this.tier,
    required this.variantType,
    required this.name,
    required this.price,
    required this.currency,
    required this.features,
    required this.allowedMessageCount,
    required this.allowedCallMinutes,
    required this.validityDays,
    required this.isActive,
    required this.updatedAt,
    required this.maxFileSizeMB,
    required this.storageQuotaMB,
    required this.monthlyDownloadQuotaMB,
    required this.variant,
    required this.definition,
  });

  factory SubscriptionCatalogVariant.fromDefinition(
      SubscriptionPlanDefinition definition, PlanVariant variant) {
    final id = variant.id.isNotEmpty
        ? variant.id
        : '${definition.id}_${variant.billingCycle}';
    return SubscriptionCatalogVariant(
      id: id,
      tier: definition.tier,
      variantType: variant.billingCycle,
      name: definition.displayName,
      price: variant.price,
      currency: variant.currency,
      features: definition.featureHighlights,
      allowedMessageCount: definition.limits.monthlyMessageLimit,
      allowedCallMinutes: definition.limits.totalCallMinutesPerMonth,
      validityDays: variant.validityDays,
      isActive: definition.isActive && variant.isActive,
      updatedAt: definition.updatedAt,
      maxFileSizeMB: definition.limits.maxFileSizeMB,
      storageQuotaMB: definition.limits.storageQuotaMB,
      monthlyDownloadQuotaMB: definition.limits.monthlyDownloadQuotaMB,
      variant: variant,
      definition: definition,
    );
  }
}

/// Firestore driven subscription plan catalog (admin managed).
/// Collection: plans/{tier}
/// Each document contains tier metadata, limits, perks, and pricing variants.
class SubscriptionCatalogService {
  SubscriptionCatalogService._();
  static final SubscriptionCatalogService instance =
      SubscriptionCatalogService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const _cacheKey = 'cached_plan_definitions_v1';

  Future<List<SubscriptionPlanDefinition>> _decodeCache(String raw) async {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .map((map) => SubscriptionPlanDefinition.fromMap(
                map['id']?.toString() ?? 'unknown', map))
            .toList();
      }
    } catch (_) {
      // ignore malformed cache
    }
    return const <SubscriptionPlanDefinition>[];
  }

  Future<List<SubscriptionPlanDefinition>> loadCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);
    if (raw == null) return const <SubscriptionPlanDefinition>[];
    return _decodeCache(raw);
  }

  Future<void> _saveCache(List<SubscriptionPlanDefinition> plans) async {
    final prefs = await SharedPreferences.getInstance();
    final list = plans.map((p) => p.toMap()).toList();
    await prefs.setString(_cacheKey, jsonEncode(list));
  }

  Future<List<SubscriptionPlanDefinition>> fetchPlanDefinitions() async {
    final snap = await _firestore
        .collection('plans')
        .where('isActive', isEqualTo: true)
        .get();

    final plans = snap.docs
        .map(SubscriptionPlanDefinition.fromSnapshot)
        .where((plan) => plan.variants.isNotEmpty || plan.tier.isNotEmpty)
        .toList()
      ..sort((a, b) {
        final orderCompare = a.order.compareTo(b.order);
        if (orderCompare != 0) return orderCompare;
        return a.tier.compareTo(b.tier);
      });

    Future.microtask(() => _saveCache(plans));
    return plans;
  }

  Stream<List<SubscriptionPlanDefinition>> watchPlanDefinitionsOnce() async* {
    final cached = await loadCache();
    if (cached.isNotEmpty) yield cached;
    try {
      final fresh = await fetchPlanDefinitions();
      yield fresh;
    } catch (_) {
      // Ignore fetch errors; cached data already yielded.
    }
  }

  List<SubscriptionCatalogVariant> _flattenToVariants(
      List<SubscriptionPlanDefinition> definitions) {
    final variants = <SubscriptionCatalogVariant>[];
    for (final def in definitions) {
      for (final variant in def.variants.where((v) => v.isActive)) {
        variants.add(SubscriptionCatalogVariant.fromDefinition(def, variant));
      }
    }
    variants.sort((a, b) {
      const tierOrder = {
        SubscriptionTier.freemium: 0,
        SubscriptionTier.standard: 1,
        SubscriptionTier.premium: 2,
      };
      final aOrder = tierOrder[a.tier] ?? 99;
      final bOrder = tierOrder[b.tier] ?? 99;
      if (aOrder != bOrder) return aOrder.compareTo(bOrder);
      const cycleOrder = {'monthly': 0, 'annual': 1, 'weekly': 2};
      final av = cycleOrder[a.variantType] ?? 99;
      final bv = cycleOrder[b.variantType] ?? 99;
      if (av != bv) return av.compareTo(bv);
      return a.price.compareTo(b.price);
    });
    return variants;
  }

  Future<List<SubscriptionCatalogVariant>> fetchSubscriptions() async {
    final defs = await fetchPlanDefinitions();
    return _flattenToVariants(defs);
  }

  Stream<List<SubscriptionCatalogVariant>> watchCatalogOnce() async* {
    final cachedDefs = await loadCache();
    final cachedVariants = _flattenToVariants(cachedDefs);
    if (cachedVariants.isNotEmpty) yield cachedVariants;
    try {
      final freshDefs = await fetchPlanDefinitions();
      yield _flattenToVariants(freshDefs);
    } catch (_) {
      // ignore; fallback already emitted
    }
  }
}
