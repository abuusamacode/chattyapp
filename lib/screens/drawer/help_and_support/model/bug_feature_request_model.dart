import 'package:cloud_firestore/cloud_firestore.dart';

class BugFeatureRequestModel {
  final String id;
  final String type; // 'bug' | 'feature'
  final String title; // decrypted for UI
  final String description; // decrypted for UI
  final String status; // open | pending | closed
  final Timestamp createdAt;
  final Timestamp updatedAt;

  BugFeatureRequestModel({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BugFeatureRequestModel.fromFirestore({
    required DocumentSnapshot<Map<String, dynamic>> doc,
    required String identifier,
  }) {
    final data = doc.data() ?? {};

    final encTitle = data['title'] as String? ?? '';
    final encDesc = data['description'] as String? ?? '';

    return BugFeatureRequestModel(
      id: doc.id,
      type: data['type'] as String? ?? 'bug',
      title: encTitle,
      description: encDesc,
      status: data['status'] as String? ?? 'open',
      createdAt: data['createdAt'] as Timestamp? ?? Timestamp.now(),
      updatedAt: data['updatedAt'] as Timestamp? ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toFirestore({
    required String encTitle,
    required String encDescription,
  }) {
    return {
      'type': type,
      'title': encTitle,
      'description': encDescription,
      'status': status,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
