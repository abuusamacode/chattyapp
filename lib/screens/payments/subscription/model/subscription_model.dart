import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';

class SubscriptionPlanModel {
  final String? id;
  final String type;
  final String planName;
  final double price;
  final String? formattedPriceLabel;
  final DateTime? createdAt;
  final String? tier;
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
  final bool? giftsCanSend;
  final bool? giftsCanReceive;
  final String? giftLevel;
  final String? customizationLevel;
  final String? supportLevel;
  final bool? earlyAccess;
  final String? contestAccessLevel;
  final bool? noAds;
  final bool? noDataSelling;
  final bool? minimalDataCollection;
  final bool? dataOwnershipCompliance;
  final bool? encryptedMessaging;
  final bool? groupMessaging;
  final bool? customContactLists;
  final bool? isActive;
  final String? revenueCatProductId;
  final String? revenueCatEntitlementId;
  final List<String> features; // simplified: always a list of feature bullets

  // Subscription lifecycle fields (synced from RevenueCat webhooks)
  final DateTime? expirationAt;
  final DateTime? renewedAt;
  final bool? isCanceled;
  final String? cancelReason;
  final DateTime? canceledAt;
  final bool? hasBillingIssue;
  final DateTime? billingIssueDetectedAt;
  final String? store; // app_store, play_store, stripe, etc.
  final String? environment; // production, sandbox
  final List<String>? entitlementIds;

  const SubscriptionPlanModel({
    this.id,
    required this.type,
    required this.planName,
    required this.price,
    this.formattedPriceLabel = "",
    this.createdAt,
    this.tier,
    this.monthlyMessageLimit,
    this.monthlyCallMinutesLimit,
    this.videoCallMinutesLimit,
    this.maxFileSizeMB,
    this.storageQuotaMB,
    this.monthlyDownloadQuotaMB,
    this.devicesAllowed,
    this.monthlyReferralLimit,
    this.monthlyEarningsCapUSD,
    this.withdrawalMaxAmountUSD,
    this.withdrawalMaxFrequencyPerMonth,
    this.withdrawalMinPoints,
    this.giftsCanSend,
    this.giftsCanReceive,
    this.giftLevel,
    this.customizationLevel,
    this.supportLevel,
    this.earlyAccess,
    this.contestAccessLevel,
    this.noAds,
    this.noDataSelling,
    this.minimalDataCollection,
    this.dataOwnershipCompliance,
    this.encryptedMessaging,
    this.groupMessaging,
    this.customContactLists,
    this.isActive,
    this.revenueCatProductId,
    this.revenueCatEntitlementId,
    this.features = const [],
    // Subscription lifecycle fields
    this.expirationAt,
    this.renewedAt,
    this.isCanceled,
    this.cancelReason,
    this.canceledAt,
    this.hasBillingIssue,
    this.billingIssueDetectedAt,
    this.store,
    this.environment,
    this.entitlementIds,
  });

  static SubscriptionPlanModel fromJson(Map<String, dynamic> json,
      {String? id}) {
    DateTime? created;
    final rawCreated = json['createdAt'];
    if (rawCreated is Timestamp) {
      created = rawCreated.toDate();
    } else if (rawCreated is num) {
      created = DateTime.fromMillisecondsSinceEpoch(rawCreated.toInt());
    }

    int? asInt(dynamic v) =>
        v == null ? null : (v is num ? v.toInt() : int.tryParse('$v'));
    double? asDouble(dynamic v) =>
        v == null ? null : (v is num ? v.toDouble() : double.tryParse('$v'));
    bool? asBool(dynamic v) => v == null ? null : v == true;
    String? asString(dynamic v) => v?.toString();

    final limitsMap = json['limits'] is Map
        ? Map<String, dynamic>.from(json['limits'] as Map)
        : <String, dynamic>{};
    final capabilitiesMap = json['capabilities'] is Map
        ? Map<String, dynamic>.from(json['capabilities'] as Map)
        : <String, dynamic>{};
    final giftsMap = capabilitiesMap['gifts'] is Map
        ? Map<String, dynamic>.from(capabilitiesMap['gifts'] as Map)
        : <String, dynamic>{};
    final withdrawalMap = limitsMap['withdrawalPolicy'] is Map
        ? Map<String, dynamic>.from(limitsMap['withdrawalPolicy'] as Map)
        : <String, dynamic>{};

    final monthlyMessageLimit = asInt(json['monthlyMessageLimit'] ??
        json['allowedMessageCount'] ??
        limitsMap['monthlyMessageLimit']);
    final monthlyCallMinutesLimit = asInt(json['monthlyCallMinutesLimit'] ??
        json['allowedCallMinutes'] ??
        limitsMap['totalCallMinutesPerMonth']);
    final videoCallMinutesLimit = asInt(
        json['videoCallMinutesLimit'] ?? limitsMap['videoCallMinutesPerMonth']);
    final maxFileSizeMB =
        asInt(json['maxFileSizeMB'] ?? limitsMap['maxFileSizeMB']);
    final storageQuotaMB =
        asInt(json['storageQuotaMB'] ?? limitsMap['storageQuotaMB']);
    final monthlyDownloadQuotaMB = asInt(
        json['monthlyDownloadQuotaMB'] ?? limitsMap['monthlyDownloadQuotaMB']);
    final devicesAllowed =
        asInt(json['devicesAllowed'] ?? limitsMap['devicesAllowed']);
    final monthlyReferralLimit = asInt(
        json['monthlyReferralLimit'] ?? limitsMap['monthlyReferralLimit']);
    final monthlyEarningsCapUSD = asDouble(
        json['monthlyEarningsCapUSD'] ?? limitsMap['monthlyEarningsCapUSD']);
    final withdrawalMaxAmountUSD = asDouble(
        json['withdrawalMaxAmountUSD'] ?? withdrawalMap['maxAmountUSD']);
    final withdrawalMaxFrequencyPerMonth = asInt(
        json['withdrawalMaxFrequencyPerMonth'] ??
            withdrawalMap['maxFrequencyPerMonth']);
    final withdrawalMinPoints =
        asInt(json['withdrawalMinPoints'] ?? withdrawalMap['minPoints']);

    final giftsCanSend =
        asBool(json['giftsCanSend']) ?? asBool(giftsMap['canSend']) ?? false;
    final giftsCanReceive = json.containsKey('giftsCanReceive')
        ? json['giftsCanReceive'] != false
        : (giftsMap.containsKey('canReceive')
            ? giftsMap['canReceive'] != false
            : true);
    final giftLevel = asString(json['giftLevel'] ?? giftsMap['level']);
    final customizationLevel = asString(
        json['customizationLevel'] ?? capabilitiesMap['customizationLevel']);
    final supportLevel =
        asString(json['supportLevel'] ?? capabilitiesMap['supportLevel']);
    final earlyAccess =
        asBool(json['earlyAccess']) ?? asBool(capabilitiesMap['earlyAccess']);
    final contestAccessLevel = asString(
        json['contestAccessLevel'] ?? capabilitiesMap['contestAccessLevel']);
    final noAds = asBool(json['noAds']) ?? asBool(capabilitiesMap['noAds']);
    final noDataSelling = asBool(json['noDataSelling']) ??
        asBool(capabilitiesMap['noDataSelling']);
    final minimalDataCollection = asBool(json['minimalDataCollection']) ??
        asBool(capabilitiesMap['minimalDataCollection']);
    final dataOwnershipCompliance = asBool(json['dataOwnershipCompliance']) ??
        asBool(capabilitiesMap['dataOwnershipCompliance']);
    final encryptedMessaging = asBool(json['encryptedMessaging']) ??
        asBool(capabilitiesMap['encryptedMessaging']);
    final groupMessaging = asBool(json['groupMessaging']) ??
        asBool(capabilitiesMap['groupMessaging']);
    final customContactLists = asBool(json['customContactLists']) ??
        asBool(capabilitiesMap['customContactLists']);

    final dynamic rawName = json['planName'] ?? json['name'];

    final featureList = (json['features'] is List)
        ? (json['features'] as List).whereType<String>().toList()
        : (json['featureHighlights'] is List)
            ? (json['featureHighlights'] as List).whereType<String>().toList()
            : const <String>[];

    return SubscriptionPlanModel(
      id: id ?? json['id'] as String?,
      type: (json['type'] as String?) ??
          (json['variantType'] as String?) ??
          'subscription',
      planName: rawName is String ? rawName : 'Plan',
      price: double.parse(json['price'].toString()),
      formattedPriceLabel: json['formattedPriceLabel'] as String? ?? "",
      createdAt: created,
      tier: json['tier'] as String?,
      monthlyMessageLimit: monthlyMessageLimit,
      monthlyCallMinutesLimit: monthlyCallMinutesLimit,
      videoCallMinutesLimit: videoCallMinutesLimit,
      maxFileSizeMB: maxFileSizeMB,
      storageQuotaMB: storageQuotaMB,
      monthlyDownloadQuotaMB: monthlyDownloadQuotaMB,
      devicesAllowed: devicesAllowed,
      monthlyReferralLimit: monthlyReferralLimit,
      monthlyEarningsCapUSD: monthlyEarningsCapUSD,
      withdrawalMaxAmountUSD: withdrawalMaxAmountUSD,
      withdrawalMaxFrequencyPerMonth: withdrawalMaxFrequencyPerMonth,
      withdrawalMinPoints: withdrawalMinPoints,
      giftsCanSend: giftsCanSend,
      giftsCanReceive: giftsCanReceive,
      giftLevel: giftLevel,
      customizationLevel: customizationLevel,
      supportLevel: supportLevel,
      earlyAccess: earlyAccess,
      contestAccessLevel: contestAccessLevel,
      noAds: noAds,
      noDataSelling: noDataSelling,
      minimalDataCollection: minimalDataCollection,
      dataOwnershipCompliance: dataOwnershipCompliance,
      encryptedMessaging: encryptedMessaging,
      groupMessaging: groupMessaging,
      customContactLists: customContactLists,
      isActive: json['isActive'] as bool?,
      revenueCatProductId: json['revenueCatProductId'] as String?,
      revenueCatEntitlementId: json['revenueCatEntitlementId'] as String?,
      features: featureList,
      // Subscription lifecycle fields
      expirationAt: _parseTimestamp(json['expirationAt']),
      renewedAt: _parseTimestamp(json['renewedAt']),
      isCanceled: asBool(json['isCanceled']),
      cancelReason: asString(json['cancelReason']),
      canceledAt: _parseTimestamp(json['canceledAt']),
      hasBillingIssue: asBool(json['hasBillingIssue']),
      billingIssueDetectedAt: _parseTimestamp(json['billingIssueDetectedAt']),
      store: asString(json['store']),
      environment: asString(json['environment']),
      entitlementIds: (json['entitlementIds'] is List)
          ? (json['entitlementIds'] as List).whereType<String>().toList()
          : null,
    );
  }

  /// Helper to parse Firestore Timestamp or milliseconds to DateTime
  static DateTime? _parseTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is num) return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    return null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'planName': planName,
        'price': price,
        'formattedPriceLabel': formattedPriceLabel,
        'createdAt': createdAt?.millisecondsSinceEpoch,
        'tier': tier,
        'monthlyMessageLimit': monthlyMessageLimit,
        'monthlyCallMinutesLimit': monthlyCallMinutesLimit,
        'videoCallMinutesLimit': videoCallMinutesLimit,
        'maxFileSizeMB': maxFileSizeMB,
        'storageQuotaMB': storageQuotaMB,
        'monthlyDownloadQuotaMB': monthlyDownloadQuotaMB,
        'devicesAllowed': devicesAllowed,
        'monthlyReferralLimit': monthlyReferralLimit,
        'monthlyEarningsCapUSD': monthlyEarningsCapUSD,
        'withdrawalMaxAmountUSD': withdrawalMaxAmountUSD,
        'withdrawalMaxFrequencyPerMonth': withdrawalMaxFrequencyPerMonth,
        'withdrawalMinPoints': withdrawalMinPoints,
        'giftsCanSend': giftsCanSend,
        'giftsCanReceive': giftsCanReceive,
        'giftLevel': giftLevel,
        'customizationLevel': customizationLevel,
        'supportLevel': supportLevel,
        'earlyAccess': earlyAccess,
        'contestAccessLevel': contestAccessLevel,
        'noAds': noAds,
        'noDataSelling': noDataSelling,
        'minimalDataCollection': minimalDataCollection,
        'dataOwnershipCompliance': dataOwnershipCompliance,
        'encryptedMessaging': encryptedMessaging,
        'groupMessaging': groupMessaging,
        'customContactLists': customContactLists,
        'isActive': isActive,
        'revenueCatProductId': revenueCatProductId,
        'revenueCatEntitlementId': revenueCatEntitlementId,
        'features': features,
        // Subscription lifecycle fields
        'expirationAt': expirationAt?.millisecondsSinceEpoch,
        'renewedAt': renewedAt?.millisecondsSinceEpoch,
        'isCanceled': isCanceled,
        'cancelReason': cancelReason,
        'canceledAt': canceledAt?.millisecondsSinceEpoch,
        'hasBillingIssue': hasBillingIssue,
        'billingIssueDetectedAt':
            billingIssueDetectedAt?.millisecondsSinceEpoch,
        'store': store,
        'environment': environment,
        'entitlementIds': entitlementIds,
      };

  String toJsonString() => jsonEncode(toJson());

  SubscriptionPlanModel copyWith({
    String? id,
    String? type,
    String? planName,
    double? price,
    String? formattedPriceLabel,
    DateTime? createdAt,
    String? tier,
    int? monthlyMessageLimit,
    int? monthlyCallMinutesLimit,
    int? videoCallMinutesLimit,
    int? maxFileSizeMB,
    int? storageQuotaMB,
    int? monthlyDownloadQuotaMB,
    int? devicesAllowed,
    int? monthlyReferralLimit,
    double? monthlyEarningsCapUSD,
    double? withdrawalMaxAmountUSD,
    int? withdrawalMaxFrequencyPerMonth,
    int? withdrawalMinPoints,
    bool? giftsCanSend,
    bool? giftsCanReceive,
    String? giftLevel,
    String? customizationLevel,
    String? supportLevel,
    bool? earlyAccess,
    String? contestAccessLevel,
    bool? noAds,
    bool? noDataSelling,
    bool? minimalDataCollection,
    bool? dataOwnershipCompliance,
    bool? encryptedMessaging,
    bool? groupMessaging,
    bool? customContactLists,
    bool? isActive,
    String? revenueCatProductId,
    String? revenueCatEntitlementId,
    List<String>? features,
    // Subscription lifecycle fields
    DateTime? expirationAt,
    DateTime? renewedAt,
    bool? isCanceled,
    String? cancelReason,
    DateTime? canceledAt,
    bool? hasBillingIssue,
    DateTime? billingIssueDetectedAt,
    String? store,
    String? environment,
    List<String>? entitlementIds,
  }) =>
      SubscriptionPlanModel(
        id: id ?? this.id,
        type: type ?? this.type,
        planName: planName ?? this.planName,
        price: price ?? this.price,
        formattedPriceLabel: formattedPriceLabel ?? this.formattedPriceLabel,
        createdAt: createdAt ?? this.createdAt,
        tier: tier ?? this.tier,
        monthlyMessageLimit: monthlyMessageLimit ?? this.monthlyMessageLimit,
        monthlyCallMinutesLimit:
            monthlyCallMinutesLimit ?? this.monthlyCallMinutesLimit,
        videoCallMinutesLimit:
            videoCallMinutesLimit ?? this.videoCallMinutesLimit,
        maxFileSizeMB: maxFileSizeMB ?? this.maxFileSizeMB,
        storageQuotaMB: storageQuotaMB ?? this.storageQuotaMB,
        monthlyDownloadQuotaMB:
            monthlyDownloadQuotaMB ?? this.monthlyDownloadQuotaMB,
        devicesAllowed: devicesAllowed ?? this.devicesAllowed,
        monthlyReferralLimit: monthlyReferralLimit ?? this.monthlyReferralLimit,
        monthlyEarningsCapUSD:
            monthlyEarningsCapUSD ?? this.monthlyEarningsCapUSD,
        withdrawalMaxAmountUSD:
            withdrawalMaxAmountUSD ?? this.withdrawalMaxAmountUSD,
        withdrawalMaxFrequencyPerMonth: withdrawalMaxFrequencyPerMonth ??
            this.withdrawalMaxFrequencyPerMonth,
        withdrawalMinPoints: withdrawalMinPoints ?? this.withdrawalMinPoints,
        giftsCanSend: giftsCanSend ?? this.giftsCanSend,
        giftsCanReceive: giftsCanReceive ?? this.giftsCanReceive,
        giftLevel: giftLevel ?? this.giftLevel,
        customizationLevel: customizationLevel ?? this.customizationLevel,
        supportLevel: supportLevel ?? this.supportLevel,
        earlyAccess: earlyAccess ?? this.earlyAccess,
        contestAccessLevel: contestAccessLevel ?? this.contestAccessLevel,
        noAds: noAds ?? this.noAds,
        noDataSelling: noDataSelling ?? this.noDataSelling,
        minimalDataCollection:
            minimalDataCollection ?? this.minimalDataCollection,
        dataOwnershipCompliance:
            dataOwnershipCompliance ?? this.dataOwnershipCompliance,
        encryptedMessaging: encryptedMessaging ?? this.encryptedMessaging,
        groupMessaging: groupMessaging ?? this.groupMessaging,
        customContactLists: customContactLists ?? this.customContactLists,
        isActive: isActive ?? this.isActive,
        revenueCatProductId: revenueCatProductId ?? this.revenueCatProductId,
        revenueCatEntitlementId:
            revenueCatEntitlementId ?? this.revenueCatEntitlementId,
        features: features ?? this.features,
        // Subscription lifecycle fields
        expirationAt: expirationAt ?? this.expirationAt,
        renewedAt: renewedAt ?? this.renewedAt,
        isCanceled: isCanceled ?? this.isCanceled,
        cancelReason: cancelReason ?? this.cancelReason,
        canceledAt: canceledAt ?? this.canceledAt,
        hasBillingIssue: hasBillingIssue ?? this.hasBillingIssue,
        billingIssueDetectedAt:
            billingIssueDetectedAt ?? this.billingIssueDetectedAt,
        store: store ?? this.store,
        environment: environment ?? this.environment,
        entitlementIds: entitlementIds ?? this.entitlementIds,
      );

  /// Check if subscription is expired based on expirationAt
  bool get isExpired {
    if (expirationAt == null) return false;
    return DateTime.now().isAfter(expirationAt!);
  }

  /// Check if subscription is in grace period (canceled but not yet expired)
  bool get isInGracePeriod {
    return isCanceled == true && !isExpired;
  }

  /// Check if subscription needs renewal attention (billing issue or about to expire)
  bool get needsAttention {
    if (hasBillingIssue == true) return true;
    if (expirationAt == null) return false;
    final daysUntilExpiration = expirationAt!.difference(DateTime.now()).inDays;
    return daysUntilExpiration <= 7 && daysUntilExpiration >= 0;
  }
}
