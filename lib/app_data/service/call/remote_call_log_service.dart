import 'package:chattik/app_data/data_models/call_log_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// added
import 'package:chattik/app_data/service/database_service.dart';

class RemoteCallLogService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;
  // Phone is kept for backward-compat decryption of call logs encrypted with phone key
  String? get _encId => _auth.currentUser?.phoneNumber;

  CollectionReference<CallLog> _getCallLogsCollection() {
    if (_uid == null) {
      throw Exception('User not authenticated');
    }
    return _firestore
        .collection('Users')
        .doc(_uid)
        .collection('call_logs')
        .withConverter<CallLog>(
          fromFirestore: (snapshot, _) =>
              CallLog.fromJson(snapshot.data()!, _encId ?? _uid!),
          toFirestore: (log, _) => log.toJson(),
        );
  }

  Future<void> addCallLog(CallLog log) async {
    await _getCallLogsCollection().doc(log.callId).set(log);
  }

  Future<List<CallLog>> getCallLogs() async {
    final snapshot = await _getCallLogsCollection().get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  Future<void> deleteCallLog(String callId) async {
    await _getCallLogsCollection().doc(callId).delete();
  }

  Future<void> clearAllCallLogs() async {
    final batch = _firestore.batch();
    final snapshot = await _getCallLogsCollection().get();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();

    // --- NEW: Also clear any mirrored logs in Realtime Database (if present) ---
    final uid = _uid;
    if (uid != null && uid.isNotEmpty) {
      try {
        final ref = DatabaseService.instance.database
            .ref()
            .child('users')
            .child(uid)
            .child('call_logs');
        await ref.remove();
      } catch (e) {
        // Silently ignore; RTDB mirror may not exist.
      }
    }
  }
}
