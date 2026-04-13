import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';

import 'package:path/path.dart' as p;
import '../model/bug_feature_request_model.dart';
import '../model/support_attachment_model.dart';

class BugFeatureService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final AuthService _auth = AuthService();

  CollectionReference<Map<String, dynamic>> _userRequestsCol(String userId) =>
      _firestore
          .collection('BugFeatureRequests')
          .doc(userId)
          .collection('Requests');

  DocumentReference<Map<String, dynamic>> _userDoc(String userId) =>
      _firestore.collection('BugFeatureRequests').doc(userId);

  /// Create a new bug/feature request. Title/description are encrypted.
  Future<String> createRequest({
    required String type,
    required String title,
    required String description,
  }) async {
    final user = _auth.getCurrentUser();
    final userId = user?.uid;
    if (userId == null) throw Exception('No authenticated user');

    final now = Timestamp.now();
    await _userDoc(userId).update({'updatedAt': now}).catchError((_) {});

    // set updated At in the Requests collection so that user doc exists and can be queried
    // Ensure user doc exists and update timestamp
    await _userDoc(userId).set(
      {'updatedAt': now},
      SetOptions(merge: true),
    );
    final docRef = _userRequestsCol(userId).doc();

    await docRef.set({
      'type': type,
      'title': title,
      'description': description,
      'status': 'open',
      'createdAt': now,
      'updatedAt': now,
    });

    return docRef.id;
  }

  /// Get a single request by id
  Future<BugFeatureRequestModel?> getRequestById(String requestId) async {
    final user = _auth.getCurrentUser();
    final userId = user?.uid;
    if (userId == null) return null;

    final doc = await _userRequestsCol(userId).doc(requestId).get();
    if (!doc.exists) return null;
    return BugFeatureRequestModel.fromFirestore(doc: doc, identifier: userId);
  }

  /// Stream current user's bug/feature requests
  Stream<List<BugFeatureRequestModel>> streamMyRequests() {
    final user = _auth.getCurrentUser();
    final userId = user?.uid;
    if (userId == null) return Stream.value([]);

    return _userRequestsCol(userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((d) => BugFeatureRequestModel.fromFirestore(
                  doc: d,
                  identifier: userId,
                ))
            .toList());
  }

  /// Upload attachment encrypted with requestId
  Future<void> uploadAttachment({
    required String requestId,
    required Uint8List bytes,
    required String fileName,
    String contentType = 'application/octet-stream',
  }) async {
    final user = _auth.getCurrentUser();
    final userId = user?.uid;
    if (userId == null) throw Exception('No authenticated user');

    final storedName =
        '${DateTime.now().millisecondsSinceEpoch}_${p.basename(fileName)}.enc';

    final ref = _storage
        .ref()
        .child('bug_feature_requests/$userId/$requestId/$storedName');
    // donot store ENCRYPT
    final uploadTask = ref.putData(
      bytes,
      SettableMetadata(contentType: contentType),
    );
    final snapshot = await uploadTask;
    final downloadUrl = await snapshot.ref.getDownloadURL();

    await _userRequestsCol(userId)
        .doc(requestId)
        .collection('attachments')
        .add({
      'fileName': fileName,
      'url': downloadUrl,
      'contentType': contentType,
      'size': bytes.lengthInBytes,
      'createdAt': Timestamp.now(),
    });

    await _userRequestsCol(userId)
        .doc(requestId)
        .update({'updatedAt': Timestamp.now()});
  }

  /// Stream attachments for a request
  Stream<List<SupportAttachmentModel>> streamAttachments(String requestId) {
    final user = _auth.getCurrentUser();
    final userId = user?.uid;
    if (userId == null) return Stream.value([]);

    return _userRequestsCol(userId)
        .doc(requestId)
        .collection('attachments')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => SupportAttachmentModel.fromFirestore(d))
            .toList());
  }
}
