import 'package:cloud_firestore/cloud_firestore.dart';

/// Canonical tier identifiers across the app.
/// Aligns with older strings freemium/standard/premium to avoid breaking references.
class SubscriptionTier {
  static const freemium = 'freemium';
  static const standard = 'standard';
  static const premium = 'premium';

  static const values = [freemium, standard, premium];

  static bool isValid(String value) => values.contains(value.toLowerCase());
}

/// Contest access levels for plan perks.
class ContestAccessLevel {
  static const dailyLow = 'daily_low';
  static const dailyAndWeekly = 'daily_weekly';
  static const all = 'all';
}

/// Gift sending capability levels.
class GiftCapabilityLevel {
  static const receiveOnly = 'receive_only';
  static const sendReceiveMedium = 'send_receive_medium';
  static const sendReceiveHigh = 'send_receive_high';
}

/// Customization capability levels.
class CustomizationLevel {
  static const none = 'none';
  static const limited = 'limited';
  static const full = 'full';
}

/// Support responsiveness level.
class SupportLevel {
  static const standard = 'standard';
  static const limitedPriority = 'limited_priority';
  static const priority = 'priority';
}

class WithdrawalPolicy {
  final double? maxAmountUSD;
  final int? maxFrequencyPerMonth;
  final int? minPoints;

  const WithdrawalPolicy({
    required this.maxAmountUSD,
    required this.maxFrequencyPerMonth,
    required this.minPoints,
  });

  factory WithdrawalPolicy.fromMap(Map<String, dynamic>? map) {
    if (map == null) {
      return const WithdrawalPolicy(
        maxAmountUSD: null,
        maxFrequencyPerMonth: null,
        minPoints: null,
      );
    }
    double? toDouble(dynamic v) =>
        v == null ? null : (v is num ? v.toDouble() : double.tryParse('$v'));
    int? toInt(dynamic v) =>
        v == null ? null : (v is num ? v.toInt() : int.tryParse('$v'));
    return WithdrawalPolicy(
      maxAmountUSD: toDouble(map['maxAmountUSD']),
      maxFrequencyPerMonth: toInt(map['maxFrequencyPerMonth']),
      minPoints: toInt(map['minPoints']),
    );
  }

  Map<String, dynamic> toMap() => {
        'maxAmountUSD': maxAmountUSD,
        'maxFrequencyPerMonth': maxFrequencyPerMonth,
        'minPoints': minPoints,
      };
}

class GiftPolicy {
  final bool canSend;
  final bool canReceive;
  final String level;

  const GiftPolicy({
    required this.canSend,
    required this.canReceive,
    required this.level,
  });

  factory GiftPolicy.fromMap(Map<String, dynamic>? map) {
    if (map == null) {
      return const GiftPolicy(
        canSend: false,
        canReceive: true,
        level: GiftCapabilityLevel.receiveOnly,
      );
    }
    bool toBool(dynamic v) => v == true;
    String level = (map['level'] ?? GiftCapabilityLevel.receiveOnly)
        .toString()
        .toLowerCase();
    if (level.isEmpty) level = GiftCapabilityLevel.receiveOnly;
    return GiftPolicy(
      canSend: toBool(map['canSend']),
      canReceive: toBool(map['canReceive']) || !toBool(map['canSend']),
      level: level,
    );
  }

  Map<String, dynamic> toMap() => {
        'canSend': canSend,
        'canReceive': canReceive,
        'level': level,
      };
}

class PlanLimits {
  final int? monthlyMessageLimit;
  final int? totalCallMinutesPerMonth;
  final int? videoCallMinutesPerMonth;
  final int? storageQuotaMB;
  final int? monthlyDownloadQuotaMB;
  final int? maxFileSizeMB;
  final int? devicesAllowed;
  final int? monthlyReferralLimit;
  final double? monthlyEarningsCapUSD;
  final WithdrawalPolicy withdrawalPolicy;

  const PlanLimits({
    required this.monthlyMessageLimit,
    required this.totalCallMinutesPerMonth,
    required this.videoCallMinutesPerMonth,
    required this.storageQuotaMB,
    required this.monthlyDownloadQuotaMB,
    required this.maxFileSizeMB,
    required this.devicesAllowed,
    required this.monthlyReferralLimit,
    required this.monthlyEarningsCapUSD,
    required this.withdrawalPolicy,
  });

  factory PlanLimits.fromMap(Map<String, dynamic>? map) {
    if (map == null) {
      return const PlanLimits(
        monthlyMessageLimit: null,
        totalCallMinutesPerMonth: null,
        videoCallMinutesPerMonth: null,
        storageQuotaMB: null,
        monthlyDownloadQuotaMB: null,
        maxFileSizeMB: null,
        devicesAllowed: null,
        monthlyReferralLimit: null,
        monthlyEarningsCapUSD: null,
        withdrawalPolicy: WithdrawalPolicy(
          maxAmountUSD: null,
          maxFrequencyPerMonth: null,
          minPoints: null,
        ),
      );
    }
    int? toInt(dynamic value) => value == null
        ? null
        : (value is num ? value.toInt() : int.tryParse('$value'));
    double? toDouble(dynamic value) => value == null
        ? null
        : (value is num ? value.toDouble() : double.tryParse('$value'));

    return PlanLimits(
      monthlyMessageLimit: toInt(map['monthlyMessageLimit']),
      totalCallMinutesPerMonth: toInt(map['totalCallMinutesPerMonth']),
      videoCallMinutesPerMonth: toInt(map['videoCallMinutesPerMonth']),
      storageQuotaMB: toInt(map['storageQuotaMB']),
      monthlyDownloadQuotaMB: toInt(map['monthlyDownloadQuotaMB']),
      maxFileSizeMB: toInt(map['maxFileSizeMB']),
      devicesAllowed: toInt(map['devicesAllowed']),
      monthlyReferralLimit: toInt(map['monthlyReferralLimit']),
      monthlyEarningsCapUSD: toDouble(map['monthlyEarningsCapUSD']),
      withdrawalPolicy: WithdrawalPolicy.fromMap(
          map['withdrawalPolicy'] as Map<String, dynamic>?),
    );
  }

  Map<String, dynamic> toMap() => {
        'monthlyMessageLimit': monthlyMessageLimit,
        'totalCallMinutesPerMonth': totalCallMinutesPerMonth,
        'videoCallMinutesPerMonth': videoCallMinutesPerMonth,
        'storageQuotaMB': storageQuotaMB,
        'monthlyDownloadQuotaMB': monthlyDownloadQuotaMB,
        'maxFileSizeMB': maxFileSizeMB,
        'devicesAllowed': devicesAllowed,
        'monthlyReferralLimit': monthlyReferralLimit,
        'monthlyEarningsCapUSD': monthlyEarningsCapUSD,
        'withdrawalPolicy': withdrawalPolicy.toMap(),
      };
}

class PlanCapabilities {
  final bool noAds;
  final bool noDataSelling;
  final bool minimalDataCollection;
  final bool dataOwnershipCompliance;
  final bool encryptedMessaging;
  final bool groupMessaging;
  final bool customContactLists;
  final String contestAccessLevel;
  final GiftPolicy gifts;
  final String customizationLevel;
  final String supportLevel;
  final bool earlyAccess;

  const PlanCapabilities({
    required this.noAds,
    required this.noDataSelling,
    required this.minimalDataCollection,
    required this.dataOwnershipCompliance,
    required this.encryptedMessaging,
    required this.groupMessaging,
    required this.customContactLists,
    required this.contestAccessLevel,
    required this.gifts,
    required this.customizationLevel,
    required this.supportLevel,
    required this.earlyAccess,
  });

  factory PlanCapabilities.fromMap(Map<String, dynamic>? map) {
    if (map == null) {
      return const PlanCapabilities(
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
      );
    }
    bool toBool(dynamic value) => value == true;
    String toStringLower(dynamic value, String fallback) {
      final str = value?.toString().toLowerCase();
      if (str == null || str.isEmpty) return fallback;
      return str;
    }

    return PlanCapabilities(
      noAds: toBool(map['noAds']),
      noDataSelling: toBool(map['noDataSelling']),
      minimalDataCollection: toBool(map['minimalDataCollection']),
      dataOwnershipCompliance: toBool(map['dataOwnershipCompliance']),
      encryptedMessaging: toBool(map['encryptedMessaging']),
      groupMessaging: toBool(map['groupMessaging']),
      customContactLists: toBool(map['customContactLists']),
      contestAccessLevel:
          toStringLower(map['contestAccessLevel'], ContestAccessLevel.dailyLow),
      gifts: GiftPolicy.fromMap(map['gifts'] as Map<String, dynamic>?),
      customizationLevel:
          toStringLower(map['customizationLevel'], CustomizationLevel.none),
      supportLevel: toStringLower(map['supportLevel'], SupportLevel.standard),
      earlyAccess: toBool(map['earlyAccess']),
    );
  }

  Map<String, dynamic> toMap() => {
        'noAds': noAds,
        'noDataSelling': noDataSelling,
        'minimalDataCollection': minimalDataCollection,
        'dataOwnershipCompliance': dataOwnershipCompliance,
        'encryptedMessaging': encryptedMessaging,
        'groupMessaging': groupMessaging,
        'customContactLists': customContactLists,
        'contestAccessLevel': contestAccessLevel,
        'gifts': gifts.toMap(),
        'customizationLevel': customizationLevel,
        'supportLevel': supportLevel,
        'earlyAccess': earlyAccess,
      };
}

class PlanVariant {
  final String id;
  final String billingCycle; // monthly | annual | lifetime etc.
  final double price;
  final String currency;
  final int validityDays;
  final bool isActive;
  final String? revenueCatProductId;
  final String? revenueCatEntitlementId;

  const PlanVariant({
    required this.id,
    required this.billingCycle,
    required this.price,
    required this.currency,
    required this.validityDays,
    required this.isActive,
    this.revenueCatProductId,
    this.revenueCatEntitlementId,
  });

  factory PlanVariant.fromMap(Map<String, dynamic> map) {
    double toDouble(dynamic value) => value is num
        ? value.toDouble()
        : double.tryParse(value?.toString() ?? '0') ?? 0;
    int toInt(dynamic value, {int fallback = 30}) => value is num
        ? value.toInt()
        : int.tryParse(value?.toString() ?? '') ?? fallback;

    return PlanVariant(
      id: (map['id'] ?? '').toString(),
      billingCycle: (map['billingCycle'] ?? map['variantType'] ?? 'monthly')
          .toString()
          .toLowerCase(),
      price: toDouble(map['price'] ?? 0),
      currency: (map['currency'] ?? 'USD').toString().toUpperCase(),
      validityDays: toInt(map['validityDays'], fallback: 30),
      isActive: map['isActive'] != false,
      revenueCatProductId: map['revenueCatProductId']?.toString(),
      revenueCatEntitlementId: map['revenueCatEntitlementId']?.toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'billingCycle': billingCycle,
        'price': price,
        'currency': currency,
        'validityDays': validityDays,
        'isActive': isActive,
        'revenueCatProductId': revenueCatProductId,
        'revenueCatEntitlementId': revenueCatEntitlementId,
      };
}

class SubscriptionPlanDefinition {
  final String id;
  final String tier;
  final String displayName;
  final bool isActive;
  final int order;
  final List<PlanVariant> variants;
  final PlanLimits limits;
  final PlanCapabilities capabilities;
  final List<String> featureHighlights;
  final DateTime? updatedAt;

  const SubscriptionPlanDefinition({
    required this.id,
    required this.tier,
    required this.displayName,
    required this.isActive,
    required this.order,
    required this.variants,
    required this.limits,
    required this.capabilities,
    required this.featureHighlights,
    required this.updatedAt,
  });

  PlanVariant? primaryVariant({String preferredCycle = 'monthly'}) {
    if (variants.isEmpty) return null;
    final normalizedPreferred = preferredCycle.toLowerCase();
    final match = variants.firstWhere(
      (v) => v.billingCycle == normalizedPreferred,
      orElse: () => variants.first,
    );
    return match;
  }

  factory SubscriptionPlanDefinition.fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> snap) {
    final data = snap.data() ?? const <String, dynamic>{};
    return SubscriptionPlanDefinition._fromData(
      id: snap.id,
      data: data,
    );
  }

  factory SubscriptionPlanDefinition.fromMap(
      String id, Map<String, dynamic> map) {
    return SubscriptionPlanDefinition._fromData(
      id: id,
      data: map,
    );
  }

  static SubscriptionPlanDefinition _fromData({
    required String id,
    required Map<String, dynamic> data,
  }) {
    final rawUpdated = data['updatedAt'];
    DateTime? updatedAt;
    if (rawUpdated is Timestamp) {
      updatedAt = rawUpdated.toDate();
    } else if (rawUpdated is num) {
      updatedAt = DateTime.fromMillisecondsSinceEpoch(rawUpdated.toInt());
    }

    final tier = (data['tier'] ?? id).toString().toLowerCase();
    final displayName = (data['displayName'] ?? data['name'] ?? id).toString();
    final isActive = data['isActive'] != false;
    final order = data['order'] is num ? (data['order'] as num).toInt() : 0;

    final variants = <PlanVariant>[];
    final rawVariants = data['variants'];
    if (rawVariants is List) {
      for (final entry in rawVariants) {
        if (entry is Map<String, dynamic>) {
          variants.add(PlanVariant.fromMap(entry));
        } else if (entry is Map) {
          variants.add(PlanVariant.fromMap(Map<String, dynamic>.from(entry)));
        }
      }
    }

    final featureHighlights = <String>[];
    final rawHighlights = data['featureHighlights'] ?? data['features'];
    if (rawHighlights is List) {
      for (final entry in rawHighlights) {
        if (entry is String && entry.trim().isNotEmpty) {
          featureHighlights.add(entry.trim());
        }
      }
    }

    return SubscriptionPlanDefinition(
      id: id,
      tier: tier,
      displayName: displayName,
      isActive: isActive,
      order: order,
      variants: variants,
      limits: PlanLimits.fromMap((data['limits'] as Map<String, dynamic>?) ??
          (data['quotas'] as Map<String, dynamic>?)),
      capabilities: PlanCapabilities.fromMap(
          data['capabilities'] as Map<String, dynamic>?),
      featureHighlights: featureHighlights,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'tier': tier,
        'displayName': displayName,
        'isActive': isActive,
        'order': order,
        'variants': variants.map((v) => v.toMap()).toList(),
        'limits': limits.toMap(),
        'capabilities': capabilities.toMap(),
        'featureHighlights': featureHighlights,
        'updatedAt': updatedAt?.millisecondsSinceEpoch,
      };
}
