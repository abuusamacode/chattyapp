import 'package:chattik/app_data/data_models/call_log_model.dart';
import '../../../local_database/local_database_helper.dart';
import '../../../screens/auth/service/auth_service.dart';
import '../../local/isar_models/local_call_log_model.dart' as isar_models;

class LocalCallLogService {
  final AuthService _auth = AuthService();
  final db = LocalDatabaseHelper.database;

  // Convert CallLog to LocalCallLogModel (Isar)
  isar_models.LocalCallLogModel _callLogToLocal(CallLog log, String ownerId) {
    return isar_models.LocalCallLogModel.create(
      callId: log.callId,
      ownerId: ownerId,
      timestamp: log.timestamp,
      isOutgoing: log.isOutgoing,
      status: _callStatusToString(log.callStatus),
      callType: log.callType.name,
      callerId: log.callerId,
      calleeId: log.receiverId,
      isGroup: log.isGroupCall,
      contactId: log.contactId,
      durationSeconds: log.duration,
      synced: log.syncStatus == SyncStatus.synced,
    );
  }

  // Convert LocalCallLogModel (Isar) to CallLog
  CallLog _localToCallLog(isar_models.LocalCallLogModel local) {
    final log = CallLog()
      ..callId = local.callId
      ..callerId = local.callerId
      ..receiverId = local.calleeId
      ..contactId = local.contactId ?? ''
      ..callType = CallType.values.firstWhere(
        (e) => e.name == local.callType,
        orElse: () => CallType.voice,
      )
      ..callStatus = _stringToCallStatus(local.status)
      ..timestamp = local.timestamp
      ..duration = local.durationSeconds
      ..isGroupCall = local.isGroup
      ..syncStatus = local.synced ? SyncStatus.synced : SyncStatus.pending;

    // Calculate endTime if duration is available
    if (local.durationSeconds != null) {
      log.endTime =
          local.timestamp.add(Duration(seconds: local.durationSeconds!));
    }

    return log;
  }

  String _callStatusToString(CallStatus status) {
    return status.name;
  }

  CallStatus _stringToCallStatus(String status) {
    return CallStatus.values.firstWhere(
      (e) => e.name == status,
      orElse: () => CallStatus.missed,
    );
  }

  Future<void> addCallLog(CallLog log) async {
    final ownerId = _auth.getCurrentUser()?.phoneNumber;
    if (ownerId == null) return;

    final local = _callLogToLocal(log, ownerId);
    final companion = local.toDriftCompanion();
    await db.localCallLogsDao.insertCallLog(companion);
  }

  /// Upsert a call log (put will replace existing by unique callId index)
  Future<void> upsertCallLog(CallLog log) async {
    final ownerId = _auth.getCurrentUser()?.phoneNumber;
    if (ownerId == null) return;

    final local = _callLogToLocal(log, ownerId);
    final companion = local.toDriftCompanion();
    // Check if exists
    final existing = await db.localCallLogsDao.getCallLogById(log.callId);
    if (existing != null) {
      // Update existing
      await db.localCallLogsDao.updateCallLog(companion);
    } else {
      // Insert new
      await db.localCallLogsDao.insertCallLog(companion);
    }
  }

  /// Fetch a call log by its callId
  Future<CallLog?> getCallLogById(String callId) async {
    final driftRow = await db.localCallLogsDao.getCallLogById(callId);
    if (driftRow == null) return null;

    final local = isar_models.LocalCallLogModel.fromDriftRow(driftRow);
    return _localToCallLog(local);
  }

  Future<void> updateCallLogSyncStatus(String callId, SyncStatus status) async {
    final driftRow = await db.localCallLogsDao.getCallLogById(callId);
    if (driftRow == null) return;

    final local = isar_models.LocalCallLogModel.fromDriftRow(driftRow);
    local.synced = status == SyncStatus.synced;
    local.updatedAt = DateTime.now();

    final companion = local.toDriftCompanion();
    await db.localCallLogsDao.updateCallLog(companion);
  }

  /// Finalize a call log by updating end time, duration, and status.
  /// If the log does not exist, create a minimal one.
  Future<void> finalizeCallLog(
    String callId, {
    required CallStatus finalStatus,
    DateTime? endTime,
    int? durationSeconds,
  }) async {
    final ownerId = _auth.getCurrentUser()?.phoneNumber;
    if (ownerId == null) return;

    final driftRow = await db.localCallLogsDao.getCallLogById(callId);
    final now = DateTime.now();

    isar_models.LocalCallLogModel local;
    if (driftRow != null) {
      local = isar_models.LocalCallLogModel.fromDriftRow(driftRow);
    } else {
      // Create minimal one
      local = isar_models.LocalCallLogModel.create(
        callId: callId,
        ownerId: ownerId,
        timestamp: now,
        isOutgoing: false,
        status: finalStatus.name,
        callType: CallType.voice.name,
        isGroup: false,
        synced: false,
      );
    }

    // Update fields
    local.status = finalStatus.name;
    local.updatedAt = DateTime.now();

    // Compute duration if not provided
    if (durationSeconds != null) {
      local.durationSeconds = durationSeconds;
    } else if (endTime != null) {
      final seconds = endTime.difference(local.timestamp).inSeconds;
      local.durationSeconds = seconds >= 0 ? seconds : 0;
    }

    // Mark as pending for sync
    local.synced = false;

    final companion = local.toDriftCompanion();
    if (driftRow != null) {
      await db.localCallLogsDao.updateCallLog(companion);
    } else {
      await db.localCallLogsDao.insertCallLog(companion);
    }
  }

  Stream<List<CallLog>> getCallLogsStream() async* {
    final ownerId = _auth.getCurrentUser()?.phoneNumber;
    if (ownerId == null) {
      yield <CallLog>[];
      return;
    }

    await for (final driftRows
        in db.localCallLogsDao.watchCallsByUser(ownerId)) {
      final logs = driftRows.map((row) {
        final local = isar_models.LocalCallLogModel.fromDriftRow(row);
        return _localToCallLog(local);
      }).toList()
        ..sort((a, b) =>
            b.timestamp.compareTo(a.timestamp)); // Sort descending by timestamp
      yield logs;
    }
  }

  Future<List<CallLog>> getUnsyncedCallLogs() async {
    final ownerId = _auth.getCurrentUser()?.phoneNumber;
    if (ownerId == null) return [];

    final driftRows = await db.localCallLogsDao.getCallsByUser(ownerId);
    final unsynced = driftRows.where((row) => !row.synced).toList();

    return unsynced.map((row) {
      final local = isar_models.LocalCallLogModel.fromDriftRow(row);
      return _localToCallLog(local);
    }).toList();
  }

  Future<void> deleteCallLog(String callId) async {
    await db.localCallLogsDao.deleteCallLog(callId);
  }

  Future<void> clearAllCallLogs() async {
    final ownerId = _auth.getCurrentUser()?.phoneNumber;
    if (ownerId == null) return;

    final logs = await db.localCallLogsDao.getCallsByUser(ownerId);
    for (final log in logs) {
      await db.localCallLogsDao.deleteCallLog(log.callId);
    }
  }
}
