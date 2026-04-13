import 'dart:async';

import 'package:chattik/app_data/data_models/call_log_model.dart';
import 'package:chattik/app_data/service/call/local_call_log_service.dart';
import 'package:chattik/app_data/service/call/remote_call_log_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class CallLogRepository {
  final LocalCallLogService _localService;
  final RemoteCallLogService _remoteService;
  StreamSubscription? _connectivitySubscription;

  CallLogRepository(this._localService, this._remoteService) {
    _init();
  }

  void _init() {
    _connectivitySubscription =
        Connectivity().onConnectivityChanged.listen((results) {
      // connectivity_plus >= 5 emits a List<ConnectivityResult>
      final hasConnection = results.any((r) => r != ConnectivityResult.none);
      if (hasConnection) {
        synchronizeCallLogs();
      }
    });
    synchronizeCallLogs(); // Initial sync
  }

  Stream<List<CallLog>> getCallLogs() {
    return _localService.getCallLogsStream();
  }

  Future<void> addCallLog(CallLog log) async {
    log.syncStatus = SyncStatus.pending;
    await _localService.addCallLog(log);
    synchronizeCallLogs();
  }

  /// Finalize a call log by updating status, end time, and duration.
  Future<void> finalizeCallLog(
    String callId, {
    required CallStatus finalStatus,
    DateTime? endTime,
    int? durationSeconds,
  }) async {
    await _localService.finalizeCallLog(
      callId,
      finalStatus: finalStatus,
      endTime: endTime,
      durationSeconds: durationSeconds,
    );
    synchronizeCallLogs();
  }

  Future<void> synchronizeCallLogs() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.none)) {
      return;
    }

    final unsyncedLogs = await _localService.getUnsyncedCallLogs();
    for (final log in unsyncedLogs) {
      try {
        await _remoteService.addCallLog(log);
        await _localService.updateCallLogSyncStatus(
            log.callId, SyncStatus.synced);
      } catch (e) {
        await _localService.updateCallLogSyncStatus(
            log.callId, SyncStatus.failed);
      }
    }
  }

  Future<void> deleteCallLog(String callId) async {
    await _localService.deleteCallLog(callId);
    try {
      await _remoteService.deleteCallLog(callId);
    } catch (e) {
      // Handle remote deletion failure if necessary
    }
  }

  Future<void> clearAllCallLogs() async {
    await _localService.clearAllCallLogs();
    try {
      await _remoteService.clearAllCallLogs();
    } catch (e) {
      // Handle remote clear failure if necessary
    }
  }

  void dispose() {
    _connectivitySubscription?.cancel();
  }
}
