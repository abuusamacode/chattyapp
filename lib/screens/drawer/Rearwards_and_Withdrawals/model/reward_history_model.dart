import 'package:cloud_firestore/cloud_firestore.dart';

class RewardHistoryModel{
  final String docId;
  final String description;
  final int reward;
  final String status;
  final Timestamp addedAt;

  RewardHistoryModel({
    required this.docId,
    required this.description,
    required this.reward,
    required this.status,
    required this.addedAt,
  });


  factory RewardHistoryModel.fromJson(Map<String, dynamic> json) {
    return RewardHistoryModel(
      docId: json['docId']  as String,
      description: json['description']  as String,
      reward:  json['reward']  as int,
      status: json['status']  as String,
      addedAt: json['addedAt']  as Timestamp,
    );
  }
}