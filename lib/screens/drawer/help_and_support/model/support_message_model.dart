import 'package:cloud_firestore/cloud_firestore.dart';

class SupportMessageModel {
  final String id;
  final String senderType; // 'user' or 'admin'
  final String senderName;
  final String senderPhoneNumber;
  final String message; // decrypted for UI
  final Timestamp createdAt;

  SupportMessageModel({
    required this.id,
    required this.senderType,
    required this.senderName,
    required this.senderPhoneNumber,
    required this.message,
    required this.createdAt,
  });

  /// Factory to build from Firestore snapshot and decrypt message
  factory SupportMessageModel.fromFirestore({
    required DocumentSnapshot<Map<String, dynamic>> doc,
    required String identifier, // requestId for encryption/decryption
  }) {
    final data = doc.data() ?? {};

    final encMessage = data['message'] as String? ?? '';
    final message = encMessage.isEmpty ? '' : encMessage;
    // : StringEncryptionService.decryptData(
    //     encryptedData: encMessage, identifier: identifier);

    return SupportMessageModel(
      id: doc.id,
      senderType: data['senderType'] as String? ?? 'user',
      senderName: data['senderName'] as String? ?? '',
      senderPhoneNumber: data['senderPhoneNumber'] as String? ?? '',
      message: message,
      createdAt: data['createdAt'] as Timestamp? ?? Timestamp.now(),
    );
  }

  /// Serialize for Firestore (message must be already encrypted by service)
  Map<String, dynamic> toFirestore({required String encMessage}) {
    return {
      'senderType': senderType,
      'senderName': senderName,
      'senderPhoneNumber': senderPhoneNumber,
      'message': encMessage,
      'createdAt': createdAt,
    };
  }
}
