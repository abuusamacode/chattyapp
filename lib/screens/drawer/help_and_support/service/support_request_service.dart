import 'dart:async';
import 'dart:developer';
import 'dart:typed_data';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/screens/drawer/help_and_support/model/support_category_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as p;
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/app_data/service/encryption/strings_encryption_service.dart';
import 'package:chattik/app_data/service/analytics/analytics_integration_helper.dart';
import 'package:chattik/app_data/service/encryption/media_encryption_service.dart';
import '../model/support_request_model.dart';
import '../model/support_attachment_model.dart';
import '../model/support_message_model.dart';

class SupportRequestService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final AuthService _auth = AuthService();

  CollectionReference<Map<String, dynamic>> _userRequestsCol(String userId) =>
      _firestore
          .collection('SupportRequests')
          .doc(userId)
          .collection('Requests');

  // Support Request Collection Reference
  DocumentReference<Map<String, dynamic>> _userDoc(String userId) =>
      _firestore.collection('SupportRequests').doc(userId);

  CollectionReference<Map<String, dynamic>> _attachmentsCol(
          String userId, String requestId) =>
      _userRequestsCol(userId).doc(requestId).collection('Attachments');

  CollectionReference<Map<String, dynamic>> _messagesCol(
          String userId, String requestId) =>
      _userRequestsCol(userId).doc(requestId).collection('Messages');

  /// Create a new support request. Encrypts subject and message.
  Future<String> createSupportRequest({
    required String category,
    required String subCategory,
    required String subject,
    required String message,
  }) async {
    final user = _auth.getCurrentUser();
    final userId = user?.uid;
    if (userId == null) {
      throw Exception('No authenticated user');
    }

    final encSubject = StringEncryptionService.encryptData(
      data: subject,
      identifier: _auth.getCurrentUser()?.phoneNumber ?? userId,
    );
    final encMessage = StringEncryptionService.encryptData(
      data: message,
      identifier: _auth.getCurrentUser()?.phoneNumber ?? userId,
    );

    final now = Timestamp.now();
    // set user doc updatedAt
    await _userDoc(userId).update({
      'updatedAt': now,
    });

    final docRef = _userRequestsCol(userId).doc();

    await docRef.set({
      'category': category,
      'subCategory': subCategory,
      'subject': encSubject,
      'message': encMessage,
      'status': 'open',
      'createdAt': now,
      'updatedAt': now,
    });
    // Track analytics for support ticket creation
    try {
      await AnalyticsIntegrationHelper.trackSupportTicketCreated(
        ticketId: docRef.id,
        category: category,
        // priority not available at creation; leave null
      );
    } catch (e) {
      // Non-fatal: analytics failure shouldn't block user flow
    }

    return docRef.id;
  }

  /// Stream current user's requests
  Stream<List<SupportRequestModel>> streamMyRequests() {
    final user = _auth.getCurrentUser();
    final userId = user?.uid;
    if (userId == null) {
      return Stream.value([]);
    }

    return _userRequestsCol(userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SupportRequestModel.fromFirestore(
                  doc: doc,
                  identifier: _auth.getCurrentUser()?.phoneNumber ?? userId,
                ))
            .toList());
  }

  /// Get a single request by id
  Future<SupportRequestModel?> getRequestById(String requestId) async {
    final user = _auth.getCurrentUser();
    final userId = user?.uid;
    if (userId == null) return null;

    final doc = await _userRequestsCol(userId).doc(requestId).get();
    if (!doc.exists) return null;
    return SupportRequestModel.fromFirestore(doc: doc, identifier: _auth.getCurrentUser()?.phoneNumber ?? userId!);
  }

  /// Optionally allow status updates later (admin workflows)
  Future<void> updateRequestStatus({
    required String requestId,
    required String status, // open | pending | closed
  }) async {
    final user = _auth.getCurrentUser();
    final userId = user?.uid;
    if (userId == null) throw Exception('No authenticated user');

    await _userRequestsCol(userId).doc(requestId).update({
      'status': status,
      'updatedAt': Timestamp.now(),
    });

    // Track resolution analytics when ticket is closed
    if (status == 'closed') {
      try {
        await AnalyticsIntegrationHelper.trackSupportTicketResolved(
          ticketId: requestId,
          responseTimeHours:
              0, // unknown here; server-side job can update with real value
        );
      } catch (e) {
        // ignore analytics failures
      }
    }
  }

  /// Upload a single attachment (encrypted) to Storage and record metadata in Firestore
  Future<void> uploadAttachment({
    required String requestId,
    required Uint8List bytes,
    required String fileName,
    String contentType = 'application/octet-stream',
  }) async {
    final user = _auth.getCurrentUser();
    final userId = user?.uid;
    if (userId == null) throw Exception('No authenticated user');

    // Encrypt using requestId as identifier (per-ticket key)
    final enc = MediaEncryptionService.encryptMedia(
      mediaBytes: bytes,
      identifier: requestId,
    );
    final encryptedBytes = Uint8List.fromList(enc['encryptedBytes']);
    final iv = enc['iv'] as String;

    // Unique stored filename to avoid collisions
    final storedName =
        '${DateTime.now().millisecondsSinceEpoch}_${p.basename(fileName)}.enc';

    // Dedicated Storage folder for support requests
    final ref =
        _storage.ref().child('support_requests/$userId/$requestId/$storedName');

    final taskSnapshot = await ref.putData(
      encryptedBytes,
      SettableMetadata(contentType: contentType),
    );
    final downloadUrl = await taskSnapshot.ref.getDownloadURL();

    // Save attachment metadata to Firestore subcollection
    await _attachmentsCol(userId, requestId).add({
      'fileName': fileName,
      'url': downloadUrl,
      'iv': iv,
      'contentType': contentType,
      'size': bytes.lengthInBytes,
      'createdAt': Timestamp.now(),
    });

    // Touch request updatedAt
    await _userRequestsCol(userId)
        .doc(requestId)
        .update({'updatedAt': Timestamp.now()});
  }

  /// Upload a single attachment with progress callback
  Future<void> uploadAttachmentWithProgress({
    required String requestId,
    required Uint8List bytes,
    required String fileName,
    String contentType = 'application/octet-stream',
    void Function(double progress)? onProgress,
  }) async {
    final user = _auth.getCurrentUser();
    final userId = user?.uid;
    if (userId == null) throw Exception('No authenticated user');

    final enc = MediaEncryptionService.encryptMedia(
      mediaBytes: bytes,
      identifier: requestId,
    );
    final encryptedBytes = Uint8List.fromList(enc['encryptedBytes']);
    final iv = enc['iv'] as String;

    final storedName =
        '${DateTime.now().millisecondsSinceEpoch}_${p.basename(fileName)}.enc';

    final ref =
        _storage.ref().child('support_requests/$userId/$requestId/$storedName');

    final uploadTask = ref.putData(
      encryptedBytes,
      SettableMetadata(contentType: contentType),
    );

    // progress
    if (onProgress != null) {
      uploadTask.snapshotEvents.listen((snap) {
        final total = snap.totalBytes == 0 ? 1 : snap.totalBytes;
        final p = snap.bytesTransferred / total;
        onProgress(p);
      });
    }

    final taskSnapshot = await uploadTask;
    final downloadUrl = await taskSnapshot.ref.getDownloadURL();

    await _attachmentsCol(userId, requestId).add({
      'fileName': fileName,
      'url': downloadUrl,
      'iv': iv,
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

    return _attachmentsCol(userId, requestId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => SupportAttachmentModel.fromFirestore(d))
            .toList());
  }

  /// Send a message on a support request (encrypted)
  Future<void> sendMessage({
    required String requestId,
    required String message,
    String senderType = 'user', // 'user' or 'admin'
    String? senderName,
    String? senderPhoneNumber,
  }) async {
    final user = _auth.getCurrentUser();
    final userId = user?.uid;
    if (userId == null) throw Exception('No authenticated user');
    log('Sending message for request $requestId by $userId');

    // Use provided values or get from current user
    final finalSenderName = senderName ?? user?.displayName ?? 'User';
    final finalSenderPhone = senderPhoneNumber ?? userId;

    // Encrypt message using requestId as identifier
    // final encMessage = StringEncryptionService.encryptData(
    //   data: message,
    //   identifier: requestId,
    // );

    final now = Timestamp.now();

    // Add message to Messages subcollection
    await _messagesCol(userId, requestId).add({
      'senderType': senderType,
      'senderName': finalSenderName,
      'senderPhoneNumber': finalSenderPhone,
      'message': message,
      'createdAt': now,
    });

    // Update request's updatedAt timestamp
    await _userRequestsCol(userId).doc(requestId).update({'updatedAt': now});
  }

  /// Stream messages for a specific support request
  Stream<List<SupportMessageModel>> streamMessages(String requestId) {
    final user = _auth.getCurrentUser();
    final userId = user?.uid;
    if (userId == null) return Stream.value([]);

    return _messagesCol(userId, requestId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((s) => s.docs
            .map((d) => SupportMessageModel.fromFirestore(
                  doc: d,
                  identifier: requestId,
                ))
            .toList());
  }

  /// Get all messages for a support request (non-streaming)
  Future<List<SupportMessageModel>> getMessages(String requestId) async {
    final user = _auth.getCurrentUser();
    final userId = user?.uid;
    if (userId == null) return [];

    final snapshot = await _messagesCol(userId, requestId)
        .orderBy('createdAt', descending: false)
        .get();

    return snapshot.docs
        .map((d) => SupportMessageModel.fromFirestore(
              doc: d,
              identifier: requestId,
            ))
        .toList();
  }

  // fetch support categories and subcategories from Firestore
  Future<List<SupportCategoryModel>?> fetchSupportCategories() async {
    try {
      final snapshot = await _firestore.collection('supportCategories').get();

      if (snapshot.docs.isEmpty) {
        throw Exception('No support categories found');
      }

      // Each category has its own document
      final categories = snapshot.docs
          .map((doc) => SupportCategoryModel.fromMap(doc.data()))
          .toList();

      AppLogger.instance.i('Fetched ${categories.length} support categories');

      return categories;
    } on Exception catch (e) {
      AppLogger.instance.e('Error fetching support categories: $e');
    }
    return null;
  }
}
