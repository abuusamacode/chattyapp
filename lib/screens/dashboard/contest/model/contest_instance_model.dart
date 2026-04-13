import 'package:cloud_firestore/cloud_firestore.dart';
import 'contest_model.dart'; // Import ParticipantModel

class ContestInstanceModel {
  final String instanceId;
  final int instanceNumber;
  final Timestamp startDate;
  final Timestamp endDate;
  final List<ParticipantModel> participants;
  final List<ContestWinner> winners;
  final String status; // "pending", "active", "completed", "cancelled"
  final String? cloudTaskName;
  final Timestamp createdAt;
  final int? actualWinningPrize; // Calculated dynamically based on entries
  final int? actualPrizePool; // Calculated dynamically based on entries
  final int? numberOfWinners; // Calculated based on entry coefficient
  final int? displayPrizePool; // Prize pool before fee deduction

  ContestInstanceModel({
    required this.instanceId,
    required this.instanceNumber,
    required this.startDate,
    required this.endDate,
    required this.participants,
    required this.winners,
    required this.status,
    this.cloudTaskName,
    required this.createdAt,
    this.actualWinningPrize,
    this.actualPrizePool,
    this.numberOfWinners,
    this.displayPrizePool,
  });

  factory ContestInstanceModel.fromJson(Map<String, dynamic> json) {
    return ContestInstanceModel(
      instanceId: json['instanceId'] as String,
      instanceNumber: json['instanceNumber'] as int,
      startDate: json['startDate'] as Timestamp,
      endDate: json['endDate'] as Timestamp,
      participants: (json['participants'] as List<dynamic>?)
              ?.map((e) => ParticipantModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      winners: (json['winners'] as List<dynamic>?)
              ?.map((e) => ContestWinner.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      status: json['status'] as String,
      cloudTaskName: json['cloudTaskName'] as String?,
      createdAt: json['createdAt'] as Timestamp,
      actualWinningPrize: json['actualWinningPrize'] as int?,
      actualPrizePool: json['actualPrizePool'] as int?,
      numberOfWinners: json['numberOfWinners'] as int?,
      displayPrizePool: json['displayPrizePool'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'instanceId': instanceId,
      'instanceNumber': instanceNumber,
      'startDate': startDate,
      'endDate': endDate,
      'participants': participants.map((p) => p.toJson()).toList(),
      'winners': winners.map((w) => w.toJson()).toList(),
      'status': status,
      'cloudTaskName': cloudTaskName,
      'createdAt': createdAt,
      if (actualWinningPrize != null) 'actualWinningPrize': actualWinningPrize,
      if (actualPrizePool != null) 'actualPrizePool': actualPrizePool,
      if (numberOfWinners != null) 'numberOfWinners': numberOfWinners,
      if (displayPrizePool != null) 'displayPrizePool': displayPrizePool,
    };
  }

  bool get isActive {
    final now = Timestamp.now();
    return now.compareTo(startDate) >= 0 && now.compareTo(endDate) <= 0;
  }

  bool get isCompleted => status == 'completed';

  bool get isPending => status == 'pending';

  bool get hasWinners => winners.isNotEmpty;

  bool get hasParticipants => participants.isNotEmpty;

  bool get isFull {
    // This would need maxParticipants from parent contest
    // For now, just check if we have participants
    return false; // To be implemented with maxParticipants check
  }
}

class ContestWinner {
  final String userId;
  final String? HDID;

  ContestWinner({
    required this.userId,
    this.HDID,
  });

  factory ContestWinner.fromJson(Map<String, dynamic> json) {
    return ContestWinner(
      userId: json['userId'] as String,
      HDID: json['HDID'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'HDID': HDID,
    };
  }
}
