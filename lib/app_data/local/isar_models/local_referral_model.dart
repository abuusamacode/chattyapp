import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;

/// Local cache for referral relationships
/// Stores referrals where this user is the inviter or invitee
/// Drift-compatible LocalReferralModel (no Isar annotations)
class LocalReferralModel {
  int? id; // Changed from Id id = Isar.autoIncrement

  /// Unique referral ID from Firestore
  late String referralId;

  /// User ID of the person who made the referral
  late String inviterId;

  /// User ID of the person who was referred
  late String inviteeId;

  /// Name of the person who was referred (for display purposes)
  late String inviteeName;

  /// The referral code used
  late String referralCode;

  /// Method used for attribution: install_referrer, universal_link, manual
  late String method;

  /// Total reward earned from this referral so far
  late double rewardEarned;

  /// Points earned from this referral (primary field for points-based system)
  late double pointsEarned;

  /// Type of purchase: "points_purchase", "subscription_basic", "subscription_pro", etc.
  String? purchaseType;

  /// Whether this referral has been flagged for fraud
  late bool fraudFlag;

  /// Timestamp when referral was created
  late DateTime createdAt;

  /// Timestamp when locally synced
  late DateTime lastSyncedAt;

  /// Whether local changes need to be pushed to server
  late bool needsSync;

  LocalReferralModel();

  factory LocalReferralModel.fromFirestore(
      Map<String, dynamic> data, String id) {
    return LocalReferralModel()
      ..referralId = id
      ..inviterId = data['inviterId'] ?? ''
      ..inviteeId = data['inviteeId'] ?? ''
      ..inviteeName = data['inviteeName'] ?? 'Unknown'
      ..referralCode = data['referralCode'] ?? ''
      ..method = data['method'] ?? 'unknown'
      ..rewardEarned = (data['rewardEarned'] ?? 0).toDouble()
      ..pointsEarned =
          (data['pointsEarned'] ?? data['rewardEarned'] ?? 0).toDouble()
      ..purchaseType = data['purchaseType'] as String?
      ..fraudFlag = data['fraudFlag'] ?? false
      ..createdAt =
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now()
      ..lastSyncedAt = DateTime.now()
      ..needsSync = false;
  }

  Map<String, dynamic> toFirestore() {
    return {
      'inviterId': inviterId,
      'inviteeId': inviteeId,
      'inviteeName': inviteeName,
      'referralCode': referralCode,
      'method': method,
      'rewardEarned': rewardEarned,
      'pointsEarned': pointsEarned,
      'purchaseType': purchaseType,
      'fraudFlag': fraudFlag,
      'createdAt': createdAt,
    };
  }
}

/// Local cache for reward ledger entries
/// Drift-compatible LocalRewardLedgerModel (no Isar annotations)
class LocalRewardLedgerModel {
  int? id; // Changed from Id id = Isar.autoIncrement

  /// Unique entry ID from Firestore
  late String entryId;

  /// User ID of the inviter who earned the reward
  late String inviterId;

  /// User ID of the invitee who made the purchase
  late String inviteeId;

  /// Event type: purchase, bonus, etc.
  late String event;

  /// Reward amount
  late double amount;

  /// Currency code
  late String currency;

  /// Product ID that triggered the reward
  String? productId;

  /// Platform: android, ios, web
  String? platform;

  /// Timestamp of the reward
  late DateTime timestamp;

  /// Hash chain previous hash
  late String prevHash;

  /// Hash chain entry hash
  late String entryHash;

  /// Whether entry has been verified
  late bool verified;

  /// Timestamp when locally synced
  late DateTime lastSyncedAt;

  LocalRewardLedgerModel();

  factory LocalRewardLedgerModel.fromFirestore(
      Map<String, dynamic> data, String id) {
    return LocalRewardLedgerModel()
      ..entryId = id
      ..inviterId = data['inviterId'] ?? ''
      ..inviteeId = data['inviteeId'] ?? ''
      ..event = data['event'] ?? 'purchase'
      ..amount = (data['amount'] ?? 0).toDouble()
      ..currency = data['currency'] ?? 'USD'
      ..productId = data['productId']
      ..platform = data['platform']
      ..timestamp =
          (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now()
      ..prevHash = data['prevHash'] ?? ''
      ..entryHash = data['entryHash'] ?? ''
      ..verified = data['verified'] ?? false
      ..lastSyncedAt = DateTime.now();
  }
}

/// Local cache for user's referral stats
/// Drift-compatible LocalReferralSummaryModel (no Isar annotations)
class LocalReferralSummaryModel {
  int? id; // Changed from Id id = Isar.autoIncrement

  /// User ID (should be current user's phone number)
  late String userId;

  /// User's unique referral code
  late String referralCode;

  /// Total points earned from all referrals
  late double totalReferralEarnings;

  /// Total number of successful referrals
  late int referralCount;

  /// Timestamp of last successful sync
  late DateTime lastSyncedAt;

  /// Whether local data needs refresh from server
  late bool needsRefresh;

  LocalReferralSummaryModel();

  factory LocalReferralSummaryModel.create(String userId, String code) {
    return LocalReferralSummaryModel()
      ..userId = userId
      ..referralCode = code
      ..totalReferralEarnings = 0.0
      ..referralCount = 0
      ..lastSyncedAt = DateTime.now()
      ..needsRefresh = false;
  }

  void updateFromServer(double earnings, int count) {
    totalReferralEarnings = earnings;
    referralCount = count;
    lastSyncedAt = DateTime.now();
    needsRefresh = false;
  }
}

/// Pending referral claim (before signup)
/// Drift-compatible LocalPendingReferralModel (no Isar annotations)
class LocalPendingReferralModel {
  int? id; // Changed from Id id = Isar.autoIncrement

  /// Referral code captured from deep link or manual entry
  late String referralCode;

  /// Method used: install_referrer, universal_link, manual
  late String method;

  /// Device hash for fraud prevention
  String? deviceHash;

  /// Timestamp when captured
  late DateTime capturedAt;

  /// Whether claim has been submitted to server
  late bool claimed;

  /// Timestamp when claim was submitted
  DateTime? claimedAt;

  LocalPendingReferralModel();

  factory LocalPendingReferralModel.create(
    String code,
    String method, {
    String? deviceHash,
  }) {
    return LocalPendingReferralModel()
      ..referralCode = code
      ..method = method
      ..deviceHash = deviceHash
      ..capturedAt = DateTime.now()
      ..claimed = false;
  }
}
