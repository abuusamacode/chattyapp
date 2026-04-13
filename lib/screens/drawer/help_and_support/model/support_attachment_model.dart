// filepath: /Users/mac/astuteTech/Chattick/lib/screens/drawer/help_and_support/model/support_attachment_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class SupportAttachmentModel {
  final String id;
  final String fileName;
  final String url;
  final String iv; // base64 IV for decrypt
  final String contentType;
  final int size;
  final Timestamp createdAt;

  SupportAttachmentModel({
    required this.id,
    required this.fileName,
    required this.url,
    required this.iv,
    required this.contentType,
    required this.size,
    required this.createdAt,
  });

  factory SupportAttachmentModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return SupportAttachmentModel(
      id: doc.id,
      fileName: data['fileName'] as String? ?? 'file',
      url: data['url'] as String? ?? '',
      iv: data['iv'] as String? ?? '',
      contentType: data['contentType'] as String? ?? 'application/octet-stream',
      size: (data['size'] as num?)?.toInt() ?? 0,
      createdAt: data['createdAt'] as Timestamp? ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'fileName': fileName,
        'url': url,
        'iv': iv,
        'contentType': contentType,
        'size': size,
        'createdAt': createdAt,
      };
}
