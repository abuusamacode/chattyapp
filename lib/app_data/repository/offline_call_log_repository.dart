import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import '../local/isar_models/local_call_log_model.dart' as isar_models;
import '../../local_database/local_database_helper.dart';
import '../../local_database/drift/app_drift_database.dart' as drift_db;
import '../service/sync/call_log_sync_service.dart';
import '../service/sync/outbox_processor.dart';
import '../../screens/auth/service/auth_service.dart';
import '../../core/logging/app_logger.dart';
import '../service/call/remote_call_log_service.dart';
import '../service/database_service.dart';

/// OfflineCallLogRepository
/// Streams local call logs immediately (cold start friendly) and syncs with remote when online.
class OfflineCallLogRepository {
  OfflineCallLogRepository._();
  static final OfflineCallLogRepository instance = OfflineCallLogRepository._();

  final _auth = AuthService();
  final _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connSub;
  bool _initialized = false;
  final _logger = AppLogger.instance;

  void init() {
    if (_initialized) return;
    _initialized = true;
    // Listen for connectivity to trigger background sync of unsynced logs
    _connSub = _connectivity.onConnectivityChanged.listen((results) {
      final online = results.any((r) => r != ConnectivityResult.none);
      if (online) {
        debugPrint(
            '📞 OfflineCallLogRepository: connectivity restored -> syncing call logs');
        unawaited(CallLogSyncService.syncNow());
      }
    });
    _logger.i('📞 OfflineCallLogRepository initialized');
  }

  Future<void> dispose() async {
    await _connSub?.cancel();
  }

  /// Stream all call logs for current user in descending time order.
  Stream<List<isar_models.LocalCallLogModel>> streamCallLogs() async* {
    final ownerId = _auth.getCurrentUser()?.phoneNumber;
    if (ownerId == null) {
      yield [];
      return;
    }
    final db = LocalDatabaseHelper.database;
    yield* db.localCallLogsDao.watchCallsByUser(ownerId).map((driftList) {
      // Convert Drift entities to Isar models for backward compatibility
      final list = driftList
          .map((e) => isar_models.LocalCallLogModel.fromDriftRow(e))
          .toList();
      // Sort by timestamp descending
      list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      final unsynced = list.where((e) => !e.synced).length;
      _logger.i(
          '📞 offline_call_logs stream emission count=${list.length} unsynced=$unsynced');
      return list;
    });
  }

  /// Add a new call log (initial row). If online attempt immediate push else queue.
  Future<void> addCallLog({
    required String callId,
    required bool isOutgoing,
    required String callType,
    required String status,
    String? callerId,
    String? calleeId,
    bool isGroup = false,
    String? contactId, // groupId when group call
    DateTime? timestamp,
  }) async {
    final ownerId = _auth.getCurrentUser()?.phoneNumber;
    if (ownerId == null) return;
    final db = LocalDatabaseHelper.database;
    final model = isar_models.LocalCallLogModel.create(
      callId: callId,
      ownerId: ownerId,
      timestamp: timestamp ?? DateTime.now(),
      isOutgoing: isOutgoing,
      status: status,
      callType: callType,
      callerId: callerId,
      calleeId: calleeId,
      isGroup: isGroup,
      contactId: contactId,
      synced: false,
    );
    await db.localCallLogsDao.insertCallLog(model.toDriftCompanion());
    _logger
        .i('📞 added call log id=$callId outgoing=$isOutgoing status=$status');

    final online = await _isOnline();
    if (online) {
      unawaited(CallLogSyncService.pushUnsyncedLogs());
    } else {
      await _queueOutbox(model);
    }
  }

  /// Finalize (update duration/status) and mark for sync.
  Future<void> finalizeCallLog(String callId,
      {int? durationSeconds, String? finalStatus}) async {
    final db = LocalDatabaseHelper.database;
    final existing = await db.localCallLogsDao.getCallLogById(callId);
    if (existing != null) {
      // Convert to Isar model, update fields, then convert back to companion
      final model = isar_models.LocalCallLogModel.fromDriftRow(existing);
      if (durationSeconds != null) model.durationSeconds = durationSeconds;
      if (finalStatus != null) model.status = finalStatus;
      model.updatedAt = DateTime.now();
      model.synced = false; // needs push
      await db.localCallLogsDao.updateCallLog(model.toDriftCompanion());
      _logger.i(
          '📞 finalized call log id=$callId duration=$durationSeconds status=${model.status}');
      // queue if offline else try immediate push
      final online = await _isOnline();
      if (online) {
        unawaited(CallLogSyncService.pushUnsyncedLogs());
      } else {
        await _queueOutbox(model);
      }
    }
  }

  Future<void> syncNow() => CallLogSyncService.syncNow();

  /// CRITICAL FIX: Delete call log from both local DB and Firebase
  Future<void> deleteCallLog(String callId) async {
    final db = LocalDatabaseHelper.database;

    // Delete from local database
    await db.localCallLogsDao.deleteCallLog(callId);
    _logger.i('📞 deleted call log from local DB id=$callId');

    // CRITICAL FIX: Also delete from Firebase (Firestore and RTDB)
    try {
      final remoteService = RemoteCallLogService();
      await remoteService.deleteCallLog(callId);
      _logger.i('📞 deleted call log from Firebase id=$callId');
    } catch (e) {
      _logger.w('📞 failed to delete call log from Firebase id=$callId: $e');
      // Continue even if Firebase deletion fails - local deletion succeeded
    }

    // Also delete from RTDB if it exists there
    try {
      final ownerId = _auth.getCurrentUser()?.phoneNumber;
      if (ownerId != null) {
        // Check if call log exists in RTDB (callLogs/{ownerId}/{callId})
        final rtdbRef =
            DatabaseService.instance.database.ref('callLogs/$ownerId/$callId');
        await rtdbRef.remove();
        _logger.i('📞 deleted call log from RTDB id=$callId');
      }
    } catch (e) {
      _logger.w('📞 failed to delete call log from RTDB id=$callId: $e');
      // Continue even if RTDB deletion fails
    }
  }

  /// CRITICAL FIX: Clear all call logs from both local DB and Firebase
  Future<void> clearAllCallLogs() async {
    final ownerId = _auth.getCurrentUser()?.phoneNumber;
    if (ownerId == null) return;
    final db = LocalDatabaseHelper.database;

    // Delete from local database
    await db.localCallLogsDao.deleteCallLogsByOwner(ownerId);
    _logger.w('📞 cleared all call logs from local DB for owner=$ownerId');

    // CRITICAL FIX: Also clear from Firebase (Firestore and RTDB)
    try {
      final remoteService = RemoteCallLogService();
      await remoteService.clearAllCallLogs();
      _logger.w('📞 cleared all call logs from Firebase for owner=$ownerId');
    } catch (e) {
      _logger.w(
          '📞 failed to clear call logs from Firebase for owner=$ownerId: $e');
      // Continue even if Firebase deletion fails - local deletion succeeded
    }

    // Also clear from RTDB if it exists there
    try {
      final rtdbRef =
          DatabaseService.instance.database.ref('callLogs/$ownerId');
      await rtdbRef.remove();
      _logger.w('📞 cleared all call logs from RTDB for owner=$ownerId');
    } catch (e) {
      _logger
          .w('📞 failed to clear call logs from RTDB for owner=$ownerId: $e');
      // Continue even if RTDB deletion fails
    }
  }

  /// Upsert a remote log (bridge import). Marks row as synced.
  /// Only writes if missing or status/duration changed.
  Future<void> upsertRemoteLog({
    required String callId,
    required String ownerId,
    required bool isOutgoing,
    required String callType,
    required String status,
    required DateTime timestamp,
    int? durationSeconds,
    String? callerId,
    String? calleeId,
    bool isGroup = false,
    String? contactId, // groupId when group call
  }) async {
    final db = LocalDatabaseHelper.database;
    final existing = await db.localCallLogsDao.getCallLogById(callId);
    if (existing == null) {
      final m = isar_models.LocalCallLogModel.create(
        callId: callId,
        ownerId: ownerId,
        timestamp: timestamp,
        isOutgoing: isOutgoing,
        status: status,
        callType: callType,
        callerId: callerId,
        calleeId: calleeId,
        isGroup: isGroup,
        contactId: contactId,
        durationSeconds: durationSeconds,
        synced: true,
      );
      await db.localCallLogsDao.insertCallLog(m.toDriftCompanion());
      _logger.i(
          '📞 bridge import new call log id=$callId status=$status dur=$durationSeconds');
    } else {
      final model = isar_models.LocalCallLogModel.fromDriftRow(existing);
      final changed =
          model.status != status || model.durationSeconds != durationSeconds;
      if (changed) {
        model.status = status;
        model.durationSeconds = durationSeconds;
        model.isOutgoing = isOutgoing; // ensure correct direction
        model.callType = callType;
        model.callerId = callerId;
        model.calleeId = calleeId;
        model.isGroup = isGroup;
        if (contactId != null) model.contactId = contactId;
        model.updatedAt = DateTime.now();
        model.synced = true;
        await db.localCallLogsDao.updateCallLog(model.toDriftCompanion());
        _logger.i(
            '📞 bridge updated call log id=$callId status=$status dur=$durationSeconds');
      }
    }
  }

  Future<bool> _isOnline() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return false;
    }
  }

  Future<void> _queueOutbox(isar_models.LocalCallLogModel model) async {
    final db = LocalDatabaseHelper.database;
    final companion = drift_db.LocalOutboxItemsCompanion(
      entityType: Value('call_log'),
      entityId: Value(model.callId),
      payloadJson:
          Value(jsonEncode({'type': 'call_log', 'data': _serialize(model)})),
      preChangeSnapshotJson: Value(jsonEncode(_serialize(model))),
      maxAttempts: Value(5),
      priority: Value(OutboxProcessor.PRIORITY_HIGH),
    );
    await db.localOutboxItemsDao.insertItem(companion);

    // Trigger processor to pick this up quickly (do not await)
    unawaited(OutboxProcessor.instance.processOnce(reason: 'call_log'));
  }

  Map<String, dynamic> _serialize(isar_models.LocalCallLogModel m) => {
        'ownerId': _auth.getCurrentUser()?.phoneNumber,
        'callId': m.callId,
        'callerId': m.callerId,
        'calleeId': m.calleeId,
        'contactId': m.contactId,
        'timestamp': m.timestamp.millisecondsSinceEpoch,
        'durationSeconds': m.durationSeconds,
        'status': m.status,
        'isOutgoing': m.isOutgoing,
        'callType': m.callType,
        'isGroup': m.isGroup,
        'updatedAt': m.updatedAt.millisecondsSinceEpoch,
      }..removeWhere((_, v) => v == null);
}
