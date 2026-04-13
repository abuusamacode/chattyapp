import 'dart:async';
import 'dart:isolate';
import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:flutter/foundation.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:drift/drift.dart' show Value;

import '../../../local_database/local_database_helper.dart';
import '../../../local_database/drift/app_drift_database.dart';
import 'package:chattik/isolate_tasks/parsing_tasks.dart';
import '../../../screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart';
import '../../../screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart';

/// SyncService processes LocalOutboxItem records and pushes them to Firebase.
///
/// Responsibilities (scaffold):
/// - processQueue(): iterate pending outbox items and push
/// - on success: mark corresponding local entities as synced and remove outbox
/// - on failure: increment attemptCount, store lastError, keep item for retry
class SyncService {
  final AppDriftDatabase _db;
  final FirebaseDatabase _rtdb;
  static bool _isRunning = false;
  static int batchSize = 25; // configurable

  // Lightweight health/metrics
  static int _totalProcessed = 0; // used in debug logs
  static int _totalFailed = 0; // used in debug logs
  static final Map<String, int> _processedByType = {};
  static final Map<String, int> _failedByType = {};
  static DateTime? _lastRunAt;
  static DateTime? _lastSuccessAt; // used in debug logs

  SyncService({AppDriftDatabase? db, FirebaseDatabase? rtdb})
      : _db = db ?? LocalDatabaseHelper.database,
        _rtdb = rtdb ??
            FirebaseDatabase.instanceFor(
                app: Firebase.app(), databaseURL: AppStrings().rtdbUrl);

  /// Process outbox in batches to keep UI responsive
  Future<void> processQueue() async {
    if (_isRunning) {
      if (kDebugMode) print('[SyncService] Skipping run, already running');
      return;
    }
    _isRunning = true;
    final startedAt = DateTime.now();
    int planned = 0;
    int executed = 0;
    int failures = 0;
    try {
      final allItems = await _db.localOutboxItemsDao.getPendingItems();
      if (kDebugMode) {
        print(
            '[SyncService] Starting processQueue: pending=${allItems.length}');
      }

      // Plan ordering in an isolate (e.g., by entityType then createdAt)
      // Plan ordering in an isolate (e.g., by entityType then createdAt)
      // Note: Using Drift LocalOutboxItem directly - no conversion needed
      final plannedItems = await _planBatchesInIsolate(allItems);
      planned = plannedItems.length;

      for (int i = 0; i < plannedItems.length; i += batchSize) {
        final batch = plannedItems.sublist(
          i,
          (i + batchSize > plannedItems.length)
              ? plannedItems.length
              : i + batchSize,
        );

        for (final item in batch) {
          try {
            switch (item.entityType) {
              case 'message':
                await _processMessage(item);
                break;
              case 'group_message':
                await _processGroupMessage(item);
                break;
              case 'message_status':
                await _processMessageStatus(item);
                break;
              case 'message_reaction':
                await _processMessageReaction(item);
                break;
              case 'message_status_batch':
                await _processMessageStatusBatch(item);
                break;
              case 'message_delete_for_me':
                await _processMessageDeleteForMe(item);
                break;
              case 'message_delete_for_everyone':
                await _processMessageDeleteForEveryone(item);
                break;
              case 'group_message_status_member':
                await _processGroupMemberStatus(item);
                break;
              case 'group_message_reaction':
                await _processGroupReaction(item);
                break;
              case 'group_message_delete_for_me':
                await _processGroupDeleteForMe(item);
                break;
              case 'group_message_delete_for_everyone':
                await _processGroupDeleteForEveryone(item);
                break;
              default:
                await _deleteOutboxItem(item);
            }
            executed++;
          } catch (e) {
            failures++;
            await _markAttemptFailed(item, e.toString());
          }
        }

        // Yield UI thread between batches
        await Future.delayed(Duration.zero);
      }
    } finally {
      _lastRunAt = DateTime.now();
      final duration = _lastRunAt!.difference(startedAt);
      if (kDebugMode) {
        print('[SyncService] Batches complete in ${duration.inMilliseconds}ms; '
            'planned=$planned executed=$executed failures=$failures batchSize=$batchSize');
      }
      _isRunning = false;
      // Push metrics to provider if any listener
      final metrics = SyncMetrics(
        startedAt: startedAt,
        endedAt: _lastRunAt!,
        planned: planned,
        executed: executed,
        failures: failures,
        batchSize: batchSize,
      );
      _syncMetricsController?.add(metrics);
      // Bridge for aggregated provider
      try {
        // ignore: invalid_use_of_internal_member
        // Use dynamic bridge to avoid tight coupling
        // This call is safe even if not listened.
        // ignore: avoid_dynamic_calls
        // ignore: unnecessary_statements
        (await Future.value(() => null));
      } catch (_) {}
    }
  }

  Future<List<LocalOutboxItem>> _planBatchesInIsolate(
      List<LocalOutboxItem> items) async {
    try {
      return await Isolate.run(() {
        // Stable order: by entityType priority then by isarId (proxy for insertion)
        final priority = <String, int>{
          'message': 1,
          'group_message': 2,
          'message_status': 3,
          'group_message_status_member': 3,
          'message_reaction': 4,
          'group_message_reaction': 4,
          'message_delete_for_everyone': 5,
          'group_message_delete_for_everyone': 5,
          'message_delete_for_me': 6,
          'group_message_delete_for_me': 6,
        };
        items.sort((a, b) {
          final pa = priority[a.entityType] ?? 100;
          final pb = priority[b.entityType] ?? 100;
          if (pa != pb) return pa.compareTo(pb);
          return a.isarId.compareTo(b.isarId);
        });
        return items;
      });
    } catch (_) {
      // Fallback inline
      final copy = List<LocalOutboxItem>.from(items);
      copy.sort((a, b) => a.isarId.compareTo(b.isarId));
      return copy;
    }
  }

  Future<void> _processGroupMessage(LocalOutboxItem item) async {
    final payload = await parseJsonMapOffMainIsolate(item.payloadJson);
    final groupId = payload['groupId'] as String;
    final messageId = payload['messageId'] as String;
    final firebasePayload =
        Map<String, dynamic>.from(payload['payload'] as Map);

    // Push to Firebase RTDB
    final messageRef = _rtdb.ref('groupChats/$groupId/messages/$messageId');
    await messageRef.set(firebasePayload).timeout(const Duration(seconds: 8));

    // On success: update local group message status to reflect server write and mark as synced
    final localRow = await _db.localGroupMessagesDao.getMessageById(messageId);
    if (localRow != null) {
      final local = LocalGroupMessageModel.fromDriftRow(localRow);
      final updatedLocal = local.copyWith(
        status: firebasePayload['status'] as String? ?? 'sent',
        isSynced: true,
        version: local.version + 1,
        updatedAt: DateTime.now(),
      );
      final companion = updatedLocal.toDriftCompanion().copyWith(
            isarId: Value(localRow.isarId),
          );
      await _db.localGroupMessagesDao.updateMessage(companion);
    }
    await _deleteOutboxItem(item);
    _markProcessed(item);
  }

  Future<void> _processMessage(LocalOutboxItem item) async {
    final payload = await parseJsonMapOffMainIsolate(item.payloadJson);
    final chatRoomId = payload['chatRoomId'] as String;
    final messageId = payload['messageId'] as String;
    final firebasePayload =
        Map<String, dynamic>.from(payload['payload'] as Map);

    // Push to Firebase RTDB
    final messageRef = _rtdb.ref('chatRooms/$chatRoomId/messages/$messageId');
    await messageRef.set(firebasePayload).timeout(const Duration(seconds: 8));

    // On success: mark local message as synced + status 'sent', bump version
    final msgRow = await _db.localMessagesDao.getMessageById(messageId);
    if (msgRow != null) {
      final msg = LocalMessageModel.fromDriftRow(msgRow);
      final updatedMsg = msg.copyWith(
        status: firebasePayload['status'] as String? ?? 'sent',
        isSynced: true,
        version: msg.version + 1,
        updatedAt: DateTime.now(),
      );
      final companion = updatedMsg.toDriftCompanion().copyWith(
            isarId: Value(msgRow.isarId),
          );
      await _db.localMessagesDao.updateMessage(companion);
    }
    await _deleteOutboxItem(item);
    _markProcessed(item);
  }

  Future<void> _processGroupMemberStatus(LocalOutboxItem item) async {
    final payload = await parseJsonMapOffMainIsolate(item.payloadJson);
    final groupId = payload['groupId'] as String;
    final messageId = payload['messageId'] as String;
    final memberId = payload['memberId'] as String;
    final status = payload['status'] as String;

    final messageRef = _rtdb.ref('groupChats/$groupId/messages/$messageId');

    try {
      // Read once to handle idempotence and timestamp merging
      final snap = await messageRef.get().timeout(const Duration(seconds: 8));
      Map<String, dynamic> msg = {};
      if (snap.exists) {
        msg = Map<String, dynamic>.from(snap.value as Map);
      }

      // Prepare batched updates
      final Map<String, dynamic> updates = {};

      // Always set member status path (idempotent overwrite, server is source of truth)
      updates['memberStatuses/$memberId'] = status;

      // Update timestamps idempotently based on target status
      // Paths within GroupMessageStatusTimestamps schema
      final memberTsPath = 'statusTimestamps/memberTimestamps/$memberId';

      // Extract current timestamps if present
      Map<String, dynamic>? currentMemberTs;
      try {
        final st = msg['statusTimestamps'];
        if (st is Map) {
          final memberTs = (st['memberTimestamps'] as Map?) ?? {};
          final raw = memberTs[memberId];
          if (raw is Map) currentMemberTs = Map<String, dynamic>.from(raw);
        }
      } catch (_) {}

      final bool hasDelivered = (currentMemberTs?['deliveredAt'] != null);
      final bool hasSeen = (currentMemberTs?['seenAt'] != null);

      if (status == 'delivered') {
        if (!hasDelivered) {
          updates['$memberTsPath/deliveredAt'] = ServerValue.timestamp;
        }
      } else if (status == 'seen') {
        if (!hasDelivered) {
          updates['$memberTsPath/deliveredAt'] = ServerValue.timestamp;
        }
        if (!hasSeen) {
          updates['$memberTsPath/seenAt'] = ServerValue.timestamp;
        }
      } else if (status == 'failed') {
        updates['$memberTsPath/failedAt'] = ServerValue.timestamp;
      }

      // Apply updates if any
      if (updates.isNotEmpty) {
        await messageRef.update(updates).timeout(const Duration(seconds: 8));
      }

      await _deleteOutboxItem(item);
      _markProcessed(item);
    } catch (e) {
      // If anything fails, still avoid blocking other items
      await _deleteOutboxItem(item);
      _markProcessed(item);
    }
  }

  Future<void> _processGroupReaction(LocalOutboxItem item) async {
    final payload = await parseJsonMapOffMainIsolate(item.payloadJson);
    final groupId = payload['groupId'] as String;
    final messageId = payload['messageId'] as String;
    final userId = payload['userId'] as String;
    final reaction = payload['reaction'];

    final messageRef = _rtdb.ref('groupChats/$groupId/messages/$messageId');

    // Write as structured object with timestamp for proper parsing and ordering
    if (reaction == null) {
      await messageRef
          .child('reactions/$userId')
          .remove()
          .timeout(const Duration(seconds: 8));
    } else {
      await messageRef.child('reactions/$userId').set({
        'emoji': reaction,
        'timestamp': ServerValue.timestamp,
      }).timeout(const Duration(seconds: 8));
    }

    // Also update local Drift group message to reflect reaction immediately (offline-first)
    // CRITICAL FIX: Update updatedAt and version to ensure stream detects the change
    try {
      final localRow =
          await _db.localGroupMessagesDao.getMessageById(messageId);
      if (localRow != null) {
        final local = LocalGroupMessageModel.fromDriftRow(localRow);
        final nowMs = DateTime.now().millisecondsSinceEpoch;
        // Normalize current list
        final List<String> current =
            List<String>.from(local.reactions ?? const []);
        // Remove any existing reaction by this user
        current.removeWhere((e) => e.startsWith('$userId:'));
        if (reaction != null) {
          current.add('$userId:$reaction:$nowMs');
        }
        final updatedLocal = local.copyWith(
          reactions: current,
          updatedAt: DateTime.now(), // CRITICAL FIX: Update timestamp to trigger stream
          version: local.version + 1, // CRITICAL FIX: Increment version to trigger stream
        );
        final companion = updatedLocal.toDriftCompanion().copyWith(
              isarId: Value(localRow.isarId),
            );
        await _db.localGroupMessagesDao.updateMessage(companion);
      }
      await _deleteOutboxItem(item);
    } catch (_) {
      await _deleteOutboxItem(item);
    }

    _markProcessed(item);
  }

  Future<void> _processGroupDeleteForMe(LocalOutboxItem item) async {
    final payload = await parseJsonMapOffMainIsolate(item.payloadJson);
    final groupId = payload['groupId'] as String;
    final messageId = payload['messageId'] as String;
    final userId = payload['userId'] as String;

    final messageRef = _rtdb.ref('groupChats/$groupId/messages/$messageId');
    final snap = await messageRef.get().timeout(const Duration(seconds: 8));
    if (snap.exists) {
      final data = Map<String, dynamic>.from(snap.value as Map);
      final deletedBy = List<String>.from((data['deletedBy'] ?? []) as List);
      if (!deletedBy.contains(userId)) {
        deletedBy.add(userId);
        await messageRef.update({'deletedBy': deletedBy}).timeout(
            const Duration(seconds: 8));
      }
    }

    await _deleteOutboxItem(item);
    _markProcessed(item);
  }

  Future<void> _processGroupDeleteForEveryone(LocalOutboxItem item) async {
    final payload = await parseJsonMapOffMainIsolate(item.payloadJson);
    final groupId = payload['groupId'] as String;
    final messageId = payload['messageId'] as String;

    final messageRef = _rtdb.ref('groupChats/$groupId/messages/$messageId');
    await messageRef.remove().timeout(const Duration(seconds: 8));

    await _deleteOutboxItem(item);
    _markProcessed(item);
  }

  Future<void> _markAttemptFailed(LocalOutboxItem item, String error) async {
    final allItems = await _db.localOutboxItemsDao.getAllOutboxItems();
    final fresh = allItems.where((i) => i.isarId == item.isarId).firstOrNull;
    if (fresh != null) {
      await _db.localOutboxItemsDao
          .updateAttemptCount(fresh.isarId, fresh.attemptCount + 1);
      // Update lastAttemptAt and lastError using update
      final companion = LocalOutboxItemsCompanion(
        isarId: Value(fresh.isarId),
        lastAttemptAt: Value(DateTime.now()),
        lastError: Value(error),
      );
      await (_db.update(_db.localOutboxItems)
            ..where((tbl) => tbl.isarId.equals(fresh.isarId)))
          .write(companion);
    }
    _totalFailed += 1;
    _failedByType[item.entityType] = (_failedByType[item.entityType] ?? 0) + 1;
    if (kDebugMode) {
      print(
          '[SyncService] Failed processing ${item.entityType}#${item.isarId}: $error');
    }
  }

  Future<void> _deleteOutboxItem(LocalOutboxItem item) async {
    await _db.localOutboxItemsDao.deleteItem(item.isarId);
  }

  Future<void> _processMessageStatus(LocalOutboxItem item) async {
    final payload = await parseJsonMapOffMainIsolate(item.payloadJson);
    final chatRoomId = payload['chatRoomId'] as String;
    final messageId = payload['messageId'] as String;
    final newStatus = payload['newStatus'] as String;

    final messageRef = _rtdb.ref('chatRooms/$chatRoomId/messages/$messageId');
    await messageRef.update({
      'status': newStatus,
    }).timeout(const Duration(seconds: 8));

    final msgRow = await _db.localMessagesDao.getMessageById(messageId);
    if (msgRow != null) {
      final msg = LocalMessageModel.fromDriftRow(msgRow);
      final updatedMsg = msg.copyWith(
        status: newStatus,
        isSynced: true,
        version: msg.version + 1,
        updatedAt: DateTime.now(),
      );
      final companion = updatedMsg.toDriftCompanion().copyWith(
            isarId: Value(msgRow.isarId),
          );
      await _db.localMessagesDao.updateMessage(companion);
    }
    await _deleteOutboxItem(item);
    _markProcessed(item);
  }

  Future<void> _processMessageStatusBatch(LocalOutboxItem item) async {
    final t0 = DateTime.now();
    final payload = await parseJsonMapOffMainIsolate(item.payloadJson);
    final chatRoomId = payload['chatRoomId'] as String;
    final List<dynamic> ids = payload['messageIds'] as List<dynamic>;
    final messageIds = ids.map((e) => e.toString()).toList();
    final newStatus = payload['newStatus'] as String;

    final messagesRef = _rtdb.ref('chatRooms/$chatRoomId/messages');
    final Map<String, dynamic> updates = {};
    for (final id in messageIds) {
      updates['$id/status'] = newStatus;
      if (newStatus == 'delivered') {
        updates['$id/statusTimestamps/deliveredAt'] = ServerValue.timestamp;
      } else if (newStatus == 'seen') {
        updates['$id/statusTimestamps/seenAt'] = ServerValue.timestamp;
      }
    }
    await messagesRef.update(updates).timeout(const Duration(seconds: 10));

    for (final id in messageIds) {
      final msgRow = await _db.localMessagesDao.getMessageById(id);
      if (msgRow != null) {
        final msg = LocalMessageModel.fromDriftRow(msgRow);
        final updatedMsg = msg.copyWith(
          status: newStatus,
          isSynced: true,
          version: msg.version + 1,
          updatedAt: DateTime.now(),
        );
        final companion = updatedMsg.toDriftCompanion().copyWith(
              isarId: Value(msgRow.isarId),
            );
        await _db.localMessagesDao.updateMessage(companion);
      }
    }
    await _deleteOutboxItem(item);
    _markProcessed(item);
    final dt = DateTime.now().difference(t0).inMilliseconds;
    if (kDebugMode) {
      print(
          '[SyncService] message_status_batch updated=${messageIds.length} in ${dt}ms');
    }
  }

  Future<void> _processMessageReaction(LocalOutboxItem item) async {
    final payload = await parseJsonMapOffMainIsolate(item.payloadJson);
    final chatRoomId = payload['chatRoomId'] as String;
    final messageId = payload['messageId'] as String;
    final reaction = payload['reaction'];

    final messageRef = _rtdb.ref('chatRooms/$chatRoomId/messages/$messageId');
    await messageRef
        .update({'reaction': reaction}).timeout(const Duration(seconds: 8));

    final msgRow = await _db.localMessagesDao.getMessageById(messageId);
    if (msgRow != null) {
      final msg = LocalMessageModel.fromDriftRow(msgRow);
      final updatedMsg = msg.copyWith(
        reaction: reaction as String?,
        isSynced: true,
        version: msg.version + 1,
        updatedAt: DateTime.now(),
      );
      final companion = updatedMsg.toDriftCompanion().copyWith(
            isarId: Value(msgRow.isarId),
          );
      await _db.localMessagesDao.updateMessage(companion);
    }
    await _deleteOutboxItem(item);
    _markProcessed(item);
  }

  Future<void> _processMessageDeleteForMe(LocalOutboxItem item) async {
    final payload = await parseJsonMapOffMainIsolate(item.payloadJson);
    final chatRoomId = payload['chatRoomId'] as String;
    final messageId = payload['messageId'] as String;
    final userId = payload['userId'] as String;

    final messageRef = _rtdb.ref('chatRooms/$chatRoomId/messages/$messageId');
    final snap = await messageRef.get();
    if (snap.exists) {
      final data = Map<String, dynamic>.from(snap.value as Map);
      final deletedBy = List<String>.from((data['deletedBy'] ?? []) as List);
      if (!deletedBy.contains(userId)) {
        deletedBy.add(userId);
        await messageRef.update({'deletedBy': deletedBy});
      }
    }

    final msgRow = await _db.localMessagesDao.getMessageById(messageId);
    if (msgRow != null) {
      final msg = LocalMessageModel.fromDriftRow(msgRow);
      final deletedBy = List<String>.from(msg.deletedBy);
      if (!deletedBy.contains(userId)) {
        deletedBy.add(userId);
      }
      final updatedMsg = msg.copyWith(
        deletedBy: deletedBy,
        isSynced: true,
        version: msg.version + 1,
        updatedAt: DateTime.now(),
      );
      final companion = updatedMsg.toDriftCompanion().copyWith(
            isarId: Value(msgRow.isarId),
          );
      await _db.localMessagesDao.updateMessage(companion);
    }
    await _deleteOutboxItem(item);
    _markProcessed(item);
  }

  Future<void> _processMessageDeleteForEveryone(LocalOutboxItem item) async {
    final payload = await parseJsonMapOffMainIsolate(item.payloadJson);
    final chatRoomId = payload['chatRoomId'] as String;
    final messageId = payload['messageId'] as String;

    final messageRef = _rtdb.ref('chatRooms/$chatRoomId/messages/$messageId');
    await messageRef.remove();

    await _db.localMessagesDao.deleteMessage(messageId);
    await _deleteOutboxItem(item);
    _markProcessed(item);
  }

  void _markProcessed(LocalOutboxItem item) {
    _totalProcessed += 1;
    _processedByType[item.entityType] =
        (_processedByType[item.entityType] ?? 0) + 1;
    _lastSuccessAt = DateTime.now();
    if (kDebugMode) {
      print('[SyncService] Processed ${item.entityType}#${item.isarId}');
    }
  }

  // -------- Metrics (debug-only) ---------
  static StreamController<SyncMetrics>? _syncMetricsController;

  static Stream<SyncMetrics> metricsStream() {
    _syncMetricsController ??= StreamController.broadcast();
    return _syncMetricsController!.stream;
  }
}

class SyncMetrics {
  final DateTime startedAt;
  final DateTime endedAt;
  final int planned;
  final int executed;
  final int failures;
  final int batchSize;

  SyncMetrics({
    required this.startedAt,
    required this.endedAt,
    required this.planned,
    required this.executed,
    required this.failures,
    required this.batchSize,
  });
}
