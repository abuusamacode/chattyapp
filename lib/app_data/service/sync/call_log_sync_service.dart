import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart' show Value;
import '../../../screens/auth/service/auth_service.dart';
import '../../../local_database/local_database_helper.dart';
import '../../../local_database/drift/app_drift_database.dart';

/// 📞 CallLogSyncService
/// Handles bidirectional synchronization between local Isar cache and Firestore.
/// Conflict resolution: latest updatedAt wins.
class CallLogSyncService {
  static final _auth = AuthService();
  static final _firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>>? _collection(
      String ownerId) {
    return _firestore.collection('Users').doc(ownerId).collection('call_logs');
  }

  /// Pull remote logs and merge locally.
  static Future<int> pullRemote() async {
    final ownerId = _auth.getCurrentUser()?.phoneNumber;
    if (ownerId == null) return 0;
    final col = _collection(ownerId)!;
    final snap = await col.get();
    if (snap.docs.isEmpty) return 0;

    final db = LocalDatabaseHelper.database;
    int merged = 0;

    for (final doc in snap.docs) {
      final data = doc.data();
      // Ensure callId present
      final callId = (data['callId'] ?? doc.id) as String;
      final timestamp = DateTime.fromMillisecondsSinceEpoch(
        (data['timestamp'] as int?) ?? DateTime.now().millisecondsSinceEpoch,
      );
      final updatedAt = DateTime.fromMillisecondsSinceEpoch(
        (data['updatedAt'] as int?) ?? timestamp.millisecondsSinceEpoch,
      );

      final existing = await db.localCallLogsDao.getCallLogById(callId);

      if (existing == null || existing.updatedAt.isBefore(updatedAt)) {
        // Insert or update call log
        await db.localCallLogsDao.insertCallLog(
          LocalCallLogModelsCompanion(
            callId: Value(callId),
            ownerId: Value(ownerId),
            callerId: Value(data['callerId'] as String?),
            calleeId: Value(data['calleeId'] as String?),
            isOutgoing: Value((data['isOutgoing'] as bool?) ?? false),
            timestamp: Value(timestamp),
            durationSeconds: Value(data['durationSeconds'] as int?),
            status: Value((data['status'] as String?) ?? 'missed'),
            callType: Value((data['callType'] as String?) ?? 'voice'),
            isGroup: Value((data['isGroup'] as bool?) ?? false),
            contactId: Value(data['contactId'] as String?),
            synced: const Value(true),
            updatedAt: Value(updatedAt),
          ),
        );
        merged++;
      }
    }

    if (kDebugMode) {
      debugPrint('📞 CallLogSyncService: pull merged $merged remote logs');
    }
    return merged;
  }

  /// Push unsynced local logs.
  static Future<int> pushUnsyncedLogs() async {
    final ownerId = _auth.getCurrentUser()?.phoneNumber;
    if (ownerId == null) return 0;
    final db = LocalDatabaseHelper.database;
    final unsynced = await db.localCallLogsDao.getCallsByUser(ownerId);
    int pushed = 0;
    for (final log in unsynced.where((l) => !l.synced)) {
      try {
        // Convert Drift model directly to JSON instead of using mapper
        final data = {
          'callId': log.callId,
          'callerId': log.callerId,
          'calleeId': log.calleeId,
          'contactId': log.contactId, // groupId for group calls
          'timestamp': log.timestamp.millisecondsSinceEpoch,
          'durationSeconds': log.durationSeconds,
          'status': log.status,
          'isOutgoing': log.isOutgoing,
          'callType': log.callType,
          'isGroup': log.isGroup,
          'updatedAt': log.updatedAt.millisecondsSinceEpoch,
        }..removeWhere((_, v) => v == null);

        await _collection(ownerId)!
            .doc(log.callId)
            .set(data, SetOptions(merge: true));
        // Mark as synced in Drift
        await db.localCallLogsDao.updateCallLog(
          LocalCallLogModelsCompanion(
            isarId: Value(log.isarId),
            synced: const Value(true),
          ),
        );
        pushed++;
      } catch (e) {
        if (kDebugMode) {
          debugPrint('📞 CallLogSyncService: push failed ${log.callId}: $e');
        }
      }
    }
    if (kDebugMode) {
      debugPrint('📞 CallLogSyncService: pushed $pushed unsynced logs');
    }
    return pushed;
  }

  /// Full sync: pull then push (pull first to avoid overwriting newer remote logs)
  static Future<void> syncNow() async {
    try {
      await pullRemote();
      await pushUnsyncedLogs();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('📞 CallLogSyncService: syncNow error $e');
      }
    }
  }
}
