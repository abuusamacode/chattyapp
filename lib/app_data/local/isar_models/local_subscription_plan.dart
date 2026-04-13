import '../../../screens/payments/subscription/model/subscription_model.dart';

// Drift-compatible LocalSubscriptionPlan (no Isar annotations)
class LocalSubscriptionPlan {
  int? isarId; // Changed from Id isarId = Isar.autoIncrement

  late String planId; // Firestore / admin id
  late String planName;
  late String type; // monthly | annual | weekly | etc.
  late double price;
  String? formattedPriceLabel;
  String? tier; // freemium | standard | premium | custom
  int? monthlyMessageLimit;
  int? monthlyCallMinutesLimit;
  int? videoCallMinutesLimit;
  int? maxFileSizeMB;
  int? storageQuotaMB;
  int? monthlyDownloadQuotaMB;
  int? devicesAllowed;
  int? monthlyReferralLimit;
  double? monthlyEarningsCapUSD;
  double? withdrawalMaxAmountUSD;
  int? withdrawalMaxFrequencyPerMonth;
  int? withdrawalMinPoints;
  bool? giftsCanSend;
  bool? giftsCanReceive;
  String? giftLevel;
  String? customizationLevel;
  String? supportLevel;
  bool? earlyAccess;
  String? contestAccessLevel;
  bool? noAds;
  bool? noDataSelling;
  bool? minimalDataCollection;
  bool? dataOwnershipCompliance;
  bool? encryptedMessaging;
  bool? groupMessaging;
  bool? customContactLists;
  bool isActive = true;
  String? revenueCatProductId;
  String? revenueCatEntitlementId;
  List<String> features = const [];
  DateTime? createdAt;
  DateTime? updatedAt;

  LocalSubscriptionPlan();

  SubscriptionPlanModel toModel() => SubscriptionPlanModel(
        id: planId,
        type: type,
        planName: planName,
        price: price,
        formattedPriceLabel: formattedPriceLabel,
        createdAt: createdAt,
        tier: tier,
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
        isActive: isActive,
        revenueCatProductId: revenueCatProductId,
        revenueCatEntitlementId: revenueCatEntitlementId,
        features: features,
      );

  static LocalSubscriptionPlan fromModel(SubscriptionPlanModel m) {
    final l = LocalSubscriptionPlan()
      ..planId = m.id ?? m.planName
      ..planName = m.planName
      ..type = m.type
      ..price = m.price
      ..formattedPriceLabel = m.formattedPriceLabel
      ..tier = m.tier
      ..monthlyMessageLimit = m.monthlyMessageLimit
      ..monthlyCallMinutesLimit = m.monthlyCallMinutesLimit
      ..videoCallMinutesLimit = m.videoCallMinutesLimit
      ..maxFileSizeMB = m.maxFileSizeMB
      ..storageQuotaMB = m.storageQuotaMB
      ..monthlyDownloadQuotaMB = m.monthlyDownloadQuotaMB
      ..devicesAllowed = m.devicesAllowed
      ..monthlyReferralLimit = m.monthlyReferralLimit
      ..monthlyEarningsCapUSD = m.monthlyEarningsCapUSD
      ..withdrawalMaxAmountUSD = m.withdrawalMaxAmountUSD
      ..withdrawalMaxFrequencyPerMonth = m.withdrawalMaxFrequencyPerMonth
      ..withdrawalMinPoints = m.withdrawalMinPoints
      ..giftsCanSend = m.giftsCanSend
      ..giftsCanReceive = m.giftsCanReceive
      ..giftLevel = m.giftLevel
      ..customizationLevel = m.customizationLevel
      ..supportLevel = m.supportLevel
      ..earlyAccess = m.earlyAccess
      ..contestAccessLevel = m.contestAccessLevel
      ..noAds = m.noAds
      ..noDataSelling = m.noDataSelling
      ..minimalDataCollection = m.minimalDataCollection
      ..dataOwnershipCompliance = m.dataOwnershipCompliance
      ..encryptedMessaging = m.encryptedMessaging
      ..groupMessaging = m.groupMessaging
      ..customContactLists = m.customContactLists
      ..isActive = m.isActive ?? true
      ..revenueCatProductId = m.revenueCatProductId
      ..revenueCatEntitlementId = m.revenueCatEntitlementId
      ..features = m.features
      ..createdAt = m.createdAt
      ..updatedAt = DateTime.now();
    return l;
  }
}
