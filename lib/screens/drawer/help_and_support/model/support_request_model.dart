// filepath: /Users/mac/astuteTech/Chattick/lib/screens/drawer/help_and_support/model/support_request_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chattik/app_data/service/encryption/strings_encryption_service.dart';

class SupportRequestModel {
  final String id;
  final String category;
  final String subCategory;
  final String subject; // decrypted for UI
  final String message; // decrypted for UI
  final String status; // open | pending | closed
  final Timestamp createdAt;
  final Timestamp updatedAt;

  SupportRequestModel({
    required this.id,
    required this.category,
    required this.subCategory,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Factory to build from Firestore snapshot and decrypt fields
  factory SupportRequestModel.fromFirestore({
    required DocumentSnapshot<Map<String, dynamic>> doc,
    required String identifier, // user phoneNumber
  }) {
    final data = doc.data() ?? {};

    final encSubject = data['subject'] as String? ?? '';
    final encMessage = data['message'] as String? ?? '';

    final subject = encSubject.isEmpty
        ? ''
        : StringEncryptionService.decryptData(
            encryptedData: encSubject, identifier: identifier);
    final message = encMessage.isEmpty
        ? ''
        : StringEncryptionService.decryptData(
            encryptedData: encMessage, identifier: identifier);

    return SupportRequestModel(
      id: doc.id,
      category: data['category'] as String? ?? 'General',
      subCategory: data['subCategory'] as String? ?? 'General',
      subject: subject,
      message: message,
      status: data['status'] as String? ?? 'open',
      createdAt: data['createdAt'] as Timestamp? ?? Timestamp.now(),
      updatedAt: data['updatedAt'] as Timestamp? ?? Timestamp.now(),
    );
  }

  /// Serialize for Firestore (subject/message must be already encrypted by service)
  Map<String, dynamic> toFirestore({
    required String encSubject,
    required String encMessage,
  }) {
    return {
      'category': category,
      'subCategory': subCategory,
      'subject': encSubject,
      'message': encMessage,
      'status': status,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
