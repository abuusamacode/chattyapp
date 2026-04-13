import 'package:cloud_firestore/cloud_firestore.dart';

class SubscriptionUsage {
  final String monthKey; // YYYYMM
  final int messagesSent;
  final int callMinutesUsed;
  final int videoMinutesUsed;
  final int storageUsedMB;
  final int downloadsUsedMB;
  final int referralsUsed;
  final double earningsThisMonth;
  final int withdrawalsThisMonth;
  final DateTime? updatedAt;

  const SubscriptionUsage({
    required this.monthKey,
    required this.messagesSent,
    required this.callMinutesUsed,
    this.videoMinutesUsed = 0,
    this.storageUsedMB = 0,
    this.downloadsUsedMB = 0,
    this.referralsUsed = 0,
    this.earningsThisMonth = 0.0,
    this.withdrawalsThisMonth = 0,
    this.updatedAt,
  });

  SubscriptionUsage copyWith({
    String? monthKey,
    int? messagesSent,
    int? callMinutesUsed,
    int? videoMinutesUsed,
    int? storageUsedMB,
    int? downloadsUsedMB,
    int? referralsUsed,
    double? earningsThisMonth,
    int? withdrawalsThisMonth,
    DateTime? updatedAt,
  }) {
    return SubscriptionUsage(
      monthKey: monthKey ?? this.monthKey,
      messagesSent: messagesSent ?? this.messagesSent,
      callMinutesUsed: callMinutesUsed ?? this.callMinutesUsed,
      videoMinutesUsed: videoMinutesUsed ?? this.videoMinutesUsed,
      storageUsedMB: storageUsedMB ?? this.storageUsedMB,
      downloadsUsedMB: downloadsUsedMB ?? this.downloadsUsedMB,
      referralsUsed: referralsUsed ?? this.referralsUsed,
      earningsThisMonth: earningsThisMonth ?? this.earningsThisMonth,
      withdrawalsThisMonth: withdrawalsThisMonth ?? this.withdrawalsThisMonth,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'monthKey': monthKey,
        'messagesSent': messagesSent,
        'callMinutesUsed': callMinutesUsed,
        'videoMinutesUsed': videoMinutesUsed,
        'storageUsedMB': storageUsedMB,
        'downloadsUsedMB': downloadsUsedMB,
        'referralsUsed': referralsUsed,
        'earningsThisMonth': earningsThisMonth,
        'withdrawalsThisMonth': withdrawalsThisMonth,
        'updatedAt': updatedAt == null ? null : Timestamp.fromDate(updatedAt!),
      };

  static SubscriptionUsage fromJson(Map<String, dynamic> json) {
    final ts = json['updatedAt'];
    DateTime? updated;
    if (ts is Timestamp) updated = ts.toDate();

    int toInt(dynamic value) => value is num ? value.toInt() : 0;
    double toDouble(dynamic value) => value is num ? value.toDouble() : 0.0;

    return SubscriptionUsage(
      monthKey: (json['monthKey'] ?? '').toString(),
      messagesSent: toInt(json['messagesSent']),
      callMinutesUsed: toInt(json['callMinutesUsed']),
      videoMinutesUsed: toInt(json['videoMinutesUsed']),
      storageUsedMB: toInt(json['storageUsedMB']),
      downloadsUsedMB: toInt(json['downloadsUsedMB']),
      referralsUsed: toInt(json['referralsUsed']),
      earningsThisMonth: toDouble(json['earningsThisMonth']),
      withdrawalsThisMonth: toInt(json['withdrawalsThisMonth']),
      updatedAt: updated,
    );
  }

  static SubscriptionUsage fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> snap) {
    final data = snap.data() ?? const {};
    return fromJson(data);
  }
}
