import 'dart:async';

import 'package:chattik/app_data/repository/call_log_repository.dart';
import 'package:chattik/app_data/service/call/local_call_log_service.dart';
import 'package:chattik/app_data/service/call/remote_call_log_service.dart';
// Prefer offline-first repository stream
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/offline_call_log_repository.dart';
import '../local/isar_models/local_call_log_model.dart';
import 'package:chattik/screens/dashboard/calls/service/call_service.dart';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

final localCallLogServiceProvider =
    Provider<LocalCallLogService>((ref) => LocalCallLogService());

final remoteCallLogServiceProvider =
    Provider<RemoteCallLogService>((ref) => RemoteCallLogService());

final callLogRepositoryProvider = Provider<CallLogRepository>((ref) {
  final localService = ref.watch(localCallLogServiceProvider);
  final remoteService = ref.watch(remoteCallLogServiceProvider);
  return CallLogRepository(localService, remoteService);
});

// final callLogManagerProvider = Provider<CallLogManager>((ref) {
//   final repository = ref.watch(callLogRepositoryProvider);
//   return CallLogManager(repository);
// });

final callLogsStreamProvider = StreamProvider<List<LocalCallLogModel>>((ref) {
  // Use the offline repository as the primary source of truth for UI
  return ref.watch(offlineCallLogRepositoryProvider).streamCallLogs();
});

// Offline-first local call logs (preferred going forward)
final offlineCallLogRepositoryProvider =
    Provider<OfflineCallLogRepository>((ref) {
  final repo = OfflineCallLogRepository.instance;
  repo.init();
  ref.onDispose(() => repo.dispose());
  return repo;
});

final offlineCallLogsStreamProvider =
    StreamProvider.autoDispose<List<LocalCallLogModel>>((ref) {
  return ref.watch(offlineCallLogRepositoryProvider).streamCallLogs();
});

/// Bridge: import legacy remote RTDB call logs into offline Drift database so UI shows history.
final _remoteToOfflineBridgeProvider = Provider.autoDispose<void>((ref) {
  final repo = ref.watch(offlineCallLogRepositoryProvider);
  final callService = CallService();
  final connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? connSub;
  StreamSubscription? remoteSub;

  Future<void> startRemoteSub() async {
    // Avoid double subscription
    if (remoteSub != null) return;
    remoteSub = callService.getCallLogsStream().listen((remoteLogs) async {
      if (kDebugMode) {
        debugPrint('📞 Bridge received remote logs len=${remoteLogs.length}');
      }
      for (final log in remoteLogs) {
        final bool isGroup = log.isGroupCall;
        final String? groupId = isGroup ? log.contactId : null;
        final ownerId =
            log.isOutgoing ? (log.callerId ?? '') : (log.receiverId ?? '');
        if (ownerId.isEmpty) continue;
        await repo.upsertRemoteLog(
          callId: log.callId,
          ownerId: ownerId,
          isOutgoing: log.isOutgoing,
          callType: log.callType.toString(),
          status: log.callStatus.toString(),
          timestamp: log.timestamp,
          durationSeconds: log.duration,
          callerId: isGroup ? groupId : log.callerId,
          calleeId: isGroup ? groupId : log.receiverId,
          isGroup: isGroup,
          contactId: groupId,
        );
      }
    });
  }

  Future<void> ensureOnlineThenStart() async {
    try {
      final results = await connectivity.checkConnectivity();
      final online = results.any((r) => r != ConnectivityResult.none);
      if (online) {
        await startRemoteSub();
      } else {
        // Listen for first online event then start
        connSub = connectivity.onConnectivityChanged.listen((payload) async {
          List<ConnectivityResult> list;
          if (payload is ConnectivityResult) {
            list = payload;
          } else {
            list = payload;
          }

          final nowOnline = list.any((r) => r != ConnectivityResult.none);
          if (nowOnline) {
            await startRemoteSub();
            await connSub?.cancel();
            connSub = null;
          }
        });
      }
    } catch (_) {
      // On error just attempt subscription optimistically
      await startRemoteSub();
    }
  }

  // Kick process
  ensureOnlineThenStart();

  ref.onDispose(() async {
    await remoteSub?.cancel();
    await connSub?.cancel();
  });
});

// Ensure bridge is started when any consumer reads this provider (side-effect)
final startCallLogBridgeProvider = Provider<void>((ref) {
  ref.watch(_remoteToOfflineBridgeProvider);
});
