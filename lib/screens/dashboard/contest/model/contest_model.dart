import 'package:cloud_firestore/cloud_firestore.dart';
import 'contest_instance_model.dart';

class ContestModel {
  final String docId;
  final String contestId;
  final String contestName;
  final int winningPrize;
  final int prizePool;
  final String contestType;
  final int entryPrice;
  final int totalWinner;
  final String status;
  final Timestamp createdAt;
  final Timestamp registrationStartDate;
  final Timestamp registrationEndDate;
  final int minParticipants;
  final int maxParticipants;
  final Timestamp startDate;
  final Timestamp endDate;
  final List<ParticipantModel>? participants;
  final List<ContestWinnerModel>? winners;
  final int? entryLimitThreshold;
  final double? increasePercentage;
  final bool? useDynamicPricing;
  final double? contestFeePercentage;
  final double? entryWinnerCoefficient;

  ContestModel({
    required this.docId,
    required this.contestId,
    required this.prizePool,
    required this.registrationStartDate,
    required this.registrationEndDate,
    required this.minParticipants,
    required this.maxParticipants,
    required this.contestName,
    required this.winningPrize,
    required this.contestType,
    required this.entryPrice,
    required this.totalWinner,
    required this.status,
    required this.createdAt,
    required this.startDate,
    required this.endDate,
    this.participants,
    this.winners,
    this.entryLimitThreshold,
    this.increasePercentage,
    this.useDynamicPricing,
    this.contestFeePercentage,
    this.entryWinnerCoefficient,
  });

  static ContestModel fromJson(Map<String, dynamic> json) {
    var participantsFromJson = (json['participants'] as List?)
        ?.map((e) => ParticipantModel.fromJson(e as Map<String, dynamic>))
        .toList();

    var winnersFromJson = (json['winners'] as List?)
        ?.map((e) => ContestWinnerModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return ContestModel(
      docId: json['docId'] as String,
      prizePool: (json['prizePool'] as num).toInt(),
      registrationStartDate: json['registrationStartDate'] as Timestamp,
      registrationEndDate: json['registrationEndDate'] as Timestamp,
      minParticipants: (json['minParticipants'] as num).toInt(),
      maxParticipants: (json['maxParticipants'] as num).toInt(),
      contestId: json['contestId'] as String,
      contestName: json['contestName'] as String,
      winningPrize: (json['winningPrize'] as num).toInt(),
      contestType: json['contestType'] as String,
      entryPrice: json['entryPrice'] as int,
      totalWinner: json['totalWinner'] as int,
      status: json['status'] as String,
      createdAt: json['createdAt'] as Timestamp,
      startDate: json['startDate'] as Timestamp,
      endDate: json['endDate'] as Timestamp,
      participants: participantsFromJson,
      winners: winnersFromJson,
      entryLimitThreshold: json['entryLimitThreshold'] as int?,
      increasePercentage: (json['increasePercentage'] as num?)?.toDouble(),
      useDynamicPricing: json['useDynamicPricing'] as bool?,
      contestFeePercentage: (json['contestFeePercentage'] as num?)?.toDouble(),
      entryWinnerCoefficient:
          (json['entryWinnerCoefficient'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'docId': docId,
      'contestId': contestId,
      'prizePool': prizePool,
      'registrationStartDate': registrationStartDate,
      'registrationEndDate': registrationEndDate,
      'minParticipants': minParticipants,
      'maxParticipants': maxParticipants,
      'contestName': contestName,
      'winningPrize': winningPrize,
      'contestType': contestType,
      'entryPrice': entryPrice,
      'totalWinner': totalWinner,
      'status': status,
      'createdAt': createdAt,
      'startDate': startDate,
      'endDate': endDate,
      'participants': participants?.map((e) => e.toJson()).toList(),
      'winners': winners?.map((e) => e.toJson()).toList(),
      if (entryLimitThreshold != null)
        'entryLimitThreshold': entryLimitThreshold,
      if (increasePercentage != null) 'increasePercentage': increasePercentage,
      if (useDynamicPricing != null) 'useDynamicPricing': useDynamicPricing,
      if (contestFeePercentage != null)
        'contestFeePercentage': contestFeePercentage,
      if (entryWinnerCoefficient != null)
        'entryWinnerCoefficient': entryWinnerCoefficient,
    };
  }

  /// Calculate the actual winning prize based on dynamic pricing settings
  /// Returns the calculated prize or the base winningPrize if dynamic pricing is not enabled
  int calculateActualWinningPrize(int totalEntries) {
    // If dynamic pricing is disabled or missing required fields, return base prize
    if (useDynamicPricing != true ||
        entryLimitThreshold == null ||
        increasePercentage == null) {
      return winningPrize;
    }

    // Calculate multiplier based on entry threshold
    // Formula: actualPrize = winningPrize * (1 + floor(totalEntries / threshold) * percentage / 100)
    final multiplier = 1 +
        (totalEntries ~/ entryLimitThreshold!) * (increasePercentage! / 100);
    return (winningPrize * multiplier).toInt();
  }

  /// Calculate the actual prize pool based on dynamic pricing
  /// Returns the calculated prize pool or the base prizePool if dynamic pricing is not enabled
  int calculateActualPrizePool(int totalEntries) {
    final actualWinningPrize = calculateActualWinningPrize(totalEntries);
    return actualWinningPrize * totalWinner;
  }

  /// Convert to JSON format compatible with Cloud Functions (converts Timestamps to ISO strings)
  Map<String, dynamic> toCloudJson() {
    return {
      'docId': docId,
      'contestId': contestId,
      'prizePool': prizePool,
      'registrationStartDate': registrationStartDate.toDate().toIso8601String(),
      'registrationEndDate': registrationEndDate.toDate().toIso8601String(),
      'minParticipants': minParticipants,
      'maxParticipants': maxParticipants,
      'contestName': contestName,
      'winningPrize': winningPrize,
      'contestType': contestType,
      'entryPrice': entryPrice,
      'totalWinner': totalWinner,
      'status': status,
      'createdAt': createdAt.toDate().toIso8601String(),
      'startDate': startDate.toDate().toIso8601String(),
      'endDate': endDate.toDate().toIso8601String(),
      'participants': participants?.map((e) => e.toCloudJson()).toList(),
      'winners': winners?.map((e) => e.toJson()).toList(),
      if (entryLimitThreshold != null)
        'entryLimitThreshold': entryLimitThreshold,
      if (increasePercentage != null) 'increasePercentage': increasePercentage,
      if (useDynamicPricing != null) 'useDynamicPricing': useDynamicPricing,
      if (contestFeePercentage != null)
        'contestFeePercentage': contestFeePercentage,
      if (entryWinnerCoefficient != null)
        'entryWinnerCoefficient': entryWinnerCoefficient,
    };
  }
}

class ContestWinnerModel {
  final String userId;
  final String HDID;

  ContestWinnerModel({
    required this.HDID,
    required this.userId,
  });

  static ContestWinnerModel fromJson(Map<String, dynamic> json) {
    return ContestWinnerModel(
      HDID: json['HDID'] as String,
      userId: json['userId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'HDID': HDID,
      'userId': userId,
    };
  }
}

class ParticipantModel {
  final String HDID;
  final String userId;
  final int entries;
  final String? country;
  final Timestamp joinedAt;

  ParticipantModel({
    required this.HDID,
    required this.userId,
    required this.entries,
    this.country,
    required this.joinedAt,
  });

  static ParticipantModel fromJson(Map<String, dynamic> json) {
    return ParticipantModel(
      entries: (json['entries'] as num).toInt(),
      HDID: json['HDID'] as String,
      userId: json['userId'] as String,
      country: json['country'] as String?,
      joinedAt: json['joinedAt'] as Timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'HDID': HDID,
      'userId': userId,
      'entries': entries,
      if (country != null) 'country': country,
      'joinedAt': joinedAt,
    };
  }

  /// Convert to JSON format compatible with Cloud Functions
  Map<String, dynamic> toCloudJson() {
    return {
      'HDID': HDID,
      'userId': userId,
      'entries': entries,
      if (country != null) 'country': country,
      'joinedAt': joinedAt.toDate().toIso8601String(),
    };
  }
}

enum ContestPhase {
  active,
  registering,
  resultPending,
  closed,
}

extension ContestPhaseExtension on ContestPhase {
  String get label {
    switch (this) {
      case ContestPhase.active:
        return 'Active';
      case ContestPhase.registering:
        return 'Registering';
      case ContestPhase.resultPending:
        return 'Result Pending';
      case ContestPhase.closed:
        return 'Closed';
    }
  }
}

/// Combined model for Contest parent + Instance
/// Used to display instance-level data while retaining parent contest info
class ContestWithInstance {
  final ContestModel contest;
  final ContestInstanceModel instance;
  final String instanceId;

  ContestWithInstance({
    required this.contest,
    required this.instance,
    required this.instanceId,
  });

  /// Get contest name with instance number
  String get displayName =>
      '${contest.contestName} #${instance.instanceNumber}';

  /// Get participants from instance (not parent)
  List<ParticipantModel> get participants => instance.participants;

  /// Get winners from instance (not parent)
  List<ContestWinner> get winners => instance.winners;

  /// Check if user has joined this specific instance
  bool hasUserJoined(String hdid) {
    return instance.participants.any((p) => p.HDID == hdid);
  }

  /// Get instance-specific phase
  ContestPhase getInstancePhase() {
    final now = DateTime.now();
    final regStart = contest.registrationStartDate.toDate();
    final regEnd = contest.registrationEndDate.toDate();
    final instanceEnd = instance.endDate.toDate();

    if (instance.status == 'completed') {
      return ContestPhase.closed;
    }

    if (now.isBefore(regStart)) {
      return ContestPhase.resultPending;
    }

    if (now.isAfter(regStart) && now.isBefore(regEnd)) {
      return ContestPhase.registering;
    }

    if (now.isAfter(regEnd) && now.isBefore(instanceEnd)) {
      return ContestPhase.active;
    }

    return ContestPhase.closed;
  }
}
