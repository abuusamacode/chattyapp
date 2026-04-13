import 'package:flutter/foundation.dart';

import '../../../local_database/local_database_helper.dart';
import '../../../screens/auth/service/auth_service.dart';

/// CallLogLocalService
/// Local-only maintenance operations for call logs.
/// Does NOT propagate deletions to Firestore / RTDB – strictly clears cached rows.
class CallLogLocalService {
  CallLogLocalService._();

  static final _auth = AuthService();

  /// Clear all local call logs for the current (or provided) ownerId.
  /// Returns number of deleted rows. Remote logs remain intact.
  static Future<int> clearAllLocal({String? ownerId}) async {
    final effectiveOwnerId = ownerId ?? _auth.getCurrentUser()?.phoneNumber;
    if (effectiveOwnerId == null) return 0;

    final db = LocalDatabaseHelper.database;
    final logs = await db.localCallLogsDao.getCallsByUser(effectiveOwnerId);

    if (logs.isEmpty) return 0;

    for (final log in logs) {
      await db.localCallLogsDao.deleteCallLog(log.callId);
    }

    if (kDebugMode) {
      debugPrint(
          '📞 CallLogLocalService: Cleared ${logs.length} local call logs for $effectiveOwnerId (remote untouched)');
    }
    return logs.length;
  }

  /// Clear local call logs older than [age]. Leaves newer entries + remote intact.
  static Future<int> clearOlderThan(Duration age, {String? ownerId}) async {
    final effectiveOwnerId = ownerId ?? _auth.getCurrentUser()?.phoneNumber;
    if (effectiveOwnerId == null) return 0;

    final cutoff = DateTime.now().subtract(age);
    final db = LocalDatabaseHelper.database;
    final allLogs = await db.localCallLogsDao.getCallsByUser(effectiveOwnerId);

    final oldLogs =
        allLogs.where((log) => log.timestamp.isBefore(cutoff)).toList();

    if (oldLogs.isEmpty) return 0;

    for (final log in oldLogs) {
      await db.localCallLogsDao.deleteCallLog(log.callId);
    }

    if (kDebugMode) {
      debugPrint(
          '📞 CallLogLocalService: Cleared ${oldLogs.length} local call logs older than $cutoff for $effectiveOwnerId');
    }
    return oldLogs.length;
  }
}
