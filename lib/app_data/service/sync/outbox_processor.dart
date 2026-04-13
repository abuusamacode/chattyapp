import 'dart:convert';
import 'package:firebase_database/firebase_database.dart' as rtdb;

import 'package:firebase_core/firebase_core.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart' show Value;

import '../../../local_database/local_database_helper.dart';
import '../../../local_database/drift/app_drift_database.dart';
import '../../../core/logging/app_logger.dart';
import 'package:chattik/app_data/service/database_service.dart';
import '../../../screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart';
import '../../../screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart';

class OutboxProcessor {
  OutboxProcessor._();
  static final OutboxProcessor instance = OutboxProcessor._();

  final AppLogger _logger = AppLogger.instance;

  bool _isRunning = false;
  // Simple priority tuning values
  static const int PRIORITY_HIGH = 2;
  static const int PRIORITY_MEDIUM = 1;
  static const int PRIORITY_LOW = 0;

  // Prevent long starvation of lower priorities: after this many HIGH items processed
  // in a row, allow a medium/low item to run if present.
  static const int _highProcessYieldThreshold = 50;
  int _highProcessedInARow = 0;

  Future<void> processOnce({String reason = 'manual'}) async {
    if (_isRunning) return;
    _isRunning = true;
    final db = LocalDatabaseHelper.database;
    try {
      // Process iteratively, re-loading pending items after each work unit so
      // newly-inserted high-priority items can be picked up quickly.
      while (true) {
        final items = await db.localOutboxItemsDao.getPendingItems();
        if (items.isEmpty) break;

        // Sort in-memory by priority desc then createdAt asc. Use default
        // priority MEDIUM for older items.
        items.sort((a, b) {
          final int pa = a.priority;
          final int pb = b.priority;

          int effPa = pa;
          int effPb = pb;
          // If we've processed many high-priority items in a row, temporarily
          // reduce effective priority of HIGH items so medium/low can make progress.
          if (_highProcessedInARow >= _highProcessYieldThreshold) {
            if (effPa == PRIORITY_HIGH) effPa = PRIORITY_MEDIUM;
            if (effPb == PRIORITY_HIGH) effPb = PRIORITY_MEDIUM;
          }

          if (effPa != effPb) return effPb - effPa; // desc
          return a.createdAt.compareTo(b.createdAt); // asc
        });

        final item = items.first;
        try {
          await _handleItem(item);
          // success -> remove outbox and validate remote/local consistency
          await db.localOutboxItemsDao.deleteItem(item.isarId);
          await _validateAndReconcile(item);

          if ((item.priority) == PRIORITY_HIGH) {
            _highProcessedInARow++;
          } else {
            _highProcessedInARow = 0;
          }
        } catch (e) {
          // increment attempt count and persist error
          await db.localOutboxItemsDao.updateAttemptCount(
            item.isarId,
            item.attemptCount + 1,
          );

          _logger.w('Outbox item failed', {
            'type': item.entityType,
            'id': item.entityId,
            'attempt': item.attemptCount + 1,
            'error': e.toString(),
          });

          // Decide whether to retry later or revert deterministically
          final shouldGiveUp = (item.maxAttempts > 0 &&
                  (item.attemptCount + 1) >= item.maxAttempts) ||
              (item.giveUpAt != null && DateTime.now().isAfter(item.giveUpAt!));

          if (shouldGiveUp) {
            _logger.i('Outbox item giving up and reverting local change', {
              'type': item.entityType,
              'id': item.entityId,
            });
            await _revertLocalChange(item);
            // After revert, remove outbox
            await db.localOutboxItemsDao.deleteItem(item.isarId);
            // Validate after revert
            await _validateAndReconcile(item);
            _highProcessedInARow = 0;
          }
        }
        // loop and reload items so new high-priority items can be handled quickly
      }
    } finally {
      _isRunning = false;
    }
  }

  /// Insert a new outbox item and trigger processing. This is intended for
  /// producers that want to request immediate processing (especially useful
  /// for high-priority items). This method is safe to call from multiple
  /// places; the processor ensures only one active run at a time.
  Future<void> enqueueAndProcess(LocalOutboxItem item) async {
    final db = LocalDatabaseHelper.database;
    await db.localOutboxItemsDao.insertItem(
      LocalOutboxItemsCompanion(
        entityType: Value(item.entityType),
        entityId: Value(item.entityId),
        payloadJson: Value(item.payloadJson),
        priority: Value(item.priority),
        maxAttempts: Value(item.maxAttempts),
        giveUpAt: Value(item.giveUpAt),
        createdAt: Value(item.createdAt),
      ),
    );

    // Kick the processor if it's not already running. If it is running, the
    // main loop reloads pending items between items so the newly-inserted
    // item will be picked up shortly.
    if (!_isRunning) {
      // Fire-and-forget; callers do not need to await the processing here.
      processOnce(reason: 'enqueue');
    }
  }

  Future<void> _handleItem(LocalOutboxItem item) async {
    final payload = jsonDecode(item.payloadJson) as Map<String, dynamic>;
    switch (item.entityType) {
      case 'message':
        await _pushMessage(payload);
        break;
      case 'message_status':
      case 'message_status_batch':
        await _pushMessageStatus(payload);
        break;
      case 'message_reaction':
        await _pushMessageReaction(payload);
        break;
      case 'message_delete_for_me':
      case 'message_delete_for_everyone':
        await _pushMessageDelete(payload);
        break;
      case 'message_star':
        await _pushMessageStar(payload);
        break;
      case 'message_pin':
        await _pushMessagePin(payload);
        break;
      case 'group_message':
      case 'group_message_status_member':
      case 'group_message_reaction':
      case 'group_message_delete_for_me':
      case 'group_message_delete_for_everyone':
        await _pushGroupPayload(payload, item.entityType);
        break;
      case 'group_message_star':
        await _pushGroupMessageStar(payload);
        break;
      case 'group_message_pin':
        await _pushGroupMessagePin(payload);
        break;
      case 'call_log':
        await _pushCallLog(payload);
        break;
      default:
        // Unknown types are ignored for forward-compatibility
        break;
    }
  }

  Future<void> _pushMessage(Map<String, dynamic> payload) async {
    // Expected: { chatRoomId, messageId, payload: {...firebase fields...} }
    final String chatRoomId = payload['chatRoomId'] as String;
    final String messageId = payload['messageId'] as String;
    final Map<String, dynamic> message =
        Map<String, dynamic>.from(payload['payload'] as Map);

    final ref = DatabaseService.instance.database
        .ref('chatRooms/$chatRoomId/messages/$messageId');
    await ref.set(message);
  }

  Future<void> _pushMessageStatus(Map<String, dynamic> payload) async {
    // Single: { chatRoomId, messageId, newStatus }
    // Batch:  { chatRoomId, messageIds: [...], newStatus }
    final String chatRoomId = payload['chatRoomId'] as String;
    final String newStatus = payload['newStatus'] as String;

    // Ensure Firebase is initialized
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    final db = DatabaseService.instance.database;

    if (payload.containsKey('messageIds')) {
      final List<dynamic> idsDyn = payload['messageIds'] as List<dynamic>;
      final List<String> ids = idsDyn.map((e) => e.toString()).toList();
      final updates = <String, Object?>{};
      for (final id in ids) {
        updates['chatRooms/$chatRoomId/messages/$id/status'] = newStatus;
      }
      await db.ref().update(updates);
    } else {
      final String messageId = payload['messageId'] as String;
      await db
          .ref('chatRooms/$chatRoomId/messages/$messageId')
          .update({'status': newStatus});
    }
  }

  Future<void> _pushMessageReaction(Map<String, dynamic> payload) async {
    // { chatRoomId, messageId, reaction }
    final String chatRoomId = payload['chatRoomId'] as String;
    final String messageId = payload['messageId'] as String;
    final reaction = payload['reaction']; // nullable to clear

    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    final ref = DatabaseService.instance.database
        .ref('chatRooms/$chatRoomId/messages/$messageId');
    await ref.update({'reaction': reaction});
  }

  Future<void> _pushMessageDelete(Map<String, dynamic> payload) async {
    // delete_for_me: { chatRoomId, messageId, userId }
    // delete_for_everyone: { chatRoomId, messageId }
    final String chatRoomId = payload['chatRoomId'] as String;
    final String messageId = payload['messageId'] as String;

    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    final db = DatabaseService.instance.database;

    if (payload.containsKey('userId')) {
      final String userId = payload['userId'] as String;
      final deletedRef =
          db.ref('chatRooms/$chatRoomId/messages/$messageId/deletedBy');
      try {
        // Use a transaction to atomically append the userId to the deletedBy list
        await deletedRef.runTransaction((mutableData) {
          // Initialize list - handle both null (field doesn't exist) and existing list
          List<dynamic> list = [];
          if (mutableData != null) {
            final current = (mutableData as dynamic).value;
            if (current != null && current is List) {
              list = List<dynamic>.from(current);
            }
          }
          // Add userId if not already present
          if (!list.contains(userId)) {
            list.add(userId);
          }
          // Set the value (creates field if it doesn't exist, updates if it does)
          (mutableData as dynamic).value = list;
          return rtdb.Transaction.success(mutableData);
        });
      } catch (_) {
        // Fallback: best-effort read-modify-write if transaction fails
        final snap = await deletedRef.get();
        List<dynamic> list = [];
        if (snap.exists && snap.value is List) {
          list = List<dynamic>.from(snap.value as List);
        }
        if (!list.contains(userId)) {
          list.add(userId);
          await deletedRef.set(list);
        }
      }
    } else {
      await db.ref('chatRooms/$chatRoomId/messages/$messageId').remove();
    }
  }

  Future<void> _pushMessageStar(Map<String, dynamic> payload) async {
    // { chatRoomId, messageId, isStarred, userId }
    final String chatRoomId = payload['chatRoomId'] as String;
    final String messageId = payload['messageId'] as String;
    final bool isStarred = payload['isStarred'] as bool;
    final String userId = payload['userId'] as String;

    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    final db = DatabaseService.instance.database;

    // Update message's isStarred field
    await db
        .ref('chatRooms/$chatRoomId/messages/$messageId')
        .update({'isStarred': isStarred});

    // Update user's starred messages collection
    final starredRef = db.ref('users/$userId/starredMessages');
    final starredKey = '$chatRoomId:$messageId';

    if (isStarred) {
      await starredRef.child(starredKey).set({
        'chatRoomId': chatRoomId,
        'messageId': messageId,
        'isGroup': false,
        'starredAt': DateTime.now().millisecondsSinceEpoch,
      });
    } else {
      await starredRef.child(starredKey).remove();
    }
  }

  Future<void> _pushMessagePin(Map<String, dynamic> payload) async {
    // { chatRoomId, messageId, isPinned, userId }
    final String chatRoomId = payload['chatRoomId'] as String;
    final String messageId = payload['messageId'] as String;
    final bool isPinned = payload['isPinned'] as bool;

    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    final db = DatabaseService.instance.database;

    // Update message's isPinned field
    await db
        .ref('chatRooms/$chatRoomId/messages/$messageId')
        .update({'isPinned': isPinned});
  }

  Future<void> _pushGroupPayload(
      Map<String, dynamic> payload, String type) async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    final db = DatabaseService.instance.database;
    switch (type) {
      case 'group_message':
        // { groupId, messageId, payload }
        final String groupId = payload['groupId'] as String;
        final String messageId = payload['messageId'] as String;
        final Map<String, dynamic> message =
            Map<String, dynamic>.from(payload['payload'] as Map);
        await db.ref('groupChats/$groupId/messages/$messageId').set(message);
        break;
      case 'group_message_status_member':
        // { groupId, messageId, memberId, status }
        final String groupId = payload['groupId'] as String;
        final String messageId = payload['messageId'] as String;
        final String memberId = payload['memberId'] as String;
        final String status = payload['status'] as String;
        await db
            .ref(
                'groupChats/$groupId/messages/$messageId/memberStatuses/$memberId')
            .set(status);
        break;
      case 'group_message_delete_for_me':
        // { groupId, messageId, userId }
        final String groupId = payload['groupId'] as String;
        final String messageId = payload['messageId'] as String;
        final String userId = payload['userId'] as String;
        final deletedRef =
            db.ref('groupChats/$groupId/messages/$messageId/deletedBy');
        try {
          await deletedRef.runTransaction((mutableData) {
            // Initialize list - handle both null (field doesn't exist) and existing list
            List<dynamic> list = [];
            if (mutableData != null) {
              final current = (mutableData as dynamic).value;
              if (current != null && current is List) {
                list = List<dynamic>.from(current);
              }
            }
            // Add userId if not already present
            if (!list.contains(userId)) {
              list.add(userId);
            }
            // Set the value (creates field if it doesn't exist, updates if it does)
            (mutableData as dynamic).value = list;
            return rtdb.Transaction.success(mutableData);
          });
        } catch (_) {
          final snap = await deletedRef.get();
          List<dynamic> list = [];
          if (snap.exists && snap.value is List) {
            list = List<dynamic>.from(snap.value as List);
          }
          if (!list.contains(userId)) {
            list.add(userId);
            await deletedRef.set(list);
          }
        }
        break;
      case 'group_message_delete_for_everyone':
        // { groupId, messageId }
        final String groupId = payload['groupId'] as String;
        final String messageId = payload['messageId'] as String;
        await db.ref('groupChats/$groupId/messages/$messageId').remove();
        break;
    }
  }

  Future<void> _pushGroupMessageStar(Map<String, dynamic> payload) async {
    // { groupId, messageId, isStarred, userId }
    final String groupId = payload['groupId'] as String;
    final String messageId = payload['messageId'] as String;
    final bool isStarred = payload['isStarred'] as bool;
    final String userId = payload['userId'] as String;

    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    final db = DatabaseService.instance.database;

    // Update message's isStarred field
    await db
        .ref('groupChats/$groupId/messages/$messageId')
        .update({'isStarred': isStarred});

    // Update user's starred messages collection
    final starredRef = db.ref('users/$userId/starredMessages');
    final starredKey = '$groupId:$messageId';

    if (isStarred) {
      await starredRef.child(starredKey).set({
        'chatRoomId': groupId,
        'messageId': messageId,
        'isGroup': true,
        'starredAt': DateTime.now().millisecondsSinceEpoch,
      });
    } else {
      await starredRef.child(starredKey).remove();
    }
  }

  Future<void> _pushGroupMessagePin(Map<String, dynamic> payload) async {
    // { groupId, messageId, isPinned, userId }
    final String groupId = payload['groupId'] as String;
    final String messageId = payload['messageId'] as String;
    final bool isPinned = payload['isPinned'] as bool;

    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    final db = DatabaseService.instance.database;

    // Update message's isPinned field
    await db
        .ref('groupChats/$groupId/messages/$messageId')
        .update({'isPinned': isPinned});
  }

  Future<void> _pushCallLog(Map<String, dynamic> payload) async {
    // { type: 'call_log', data: { ownerId, callId, ...fields } }
    final data = Map<String, dynamic>.from(payload['data'] as Map);
    final ownerId = data['ownerId'] as String?;
    if (ownerId == null) return; // cannot push without owner
    final callId = data['callId'] as String;

    // Ensure Firebase is initialized
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    final fs = FirebaseFirestore.instance;
    await fs
        .collection('Users')
        .doc(ownerId)
        .collection('call_logs')
        .doc(callId)
        .set(data, SetOptions(merge: true));

    // Mark local call log as synced if present
    try {
      final db = LocalDatabaseHelper.database;
      final existing = await db.localCallLogsDao.getCallLogById(callId);
      if (existing != null) {
        final companion = LocalCallLogModelsCompanion(
          isarId: Value(existing.isarId),
          synced: const Value(true),
          updatedAt: Value(DateTime.now()),
        );
        await db.localCallLogsDao.updateCallLog(companion);
      }
    } catch (_) {}
  }

  // Attempt to revert local state deterministically using preChangeSnapshotJson
  /// Migrated to Drift - Phase 6 complete
  /// This method reverts local changes when outbox operations fail.
  Future<void> _revertLocalChange(LocalOutboxItem item) async {
    final db = LocalDatabaseHelper.database;
    try {
      final snapJson = item.preChangeSnapshotJson;
      switch (item.entityType) {
        case 'message':
          // If snapshot exists, restore fields; otherwise delete local message
          final msgRow =
              await db.localMessagesDao.getMessageById(item.entityId ?? '');
          if (snapJson != null && msgRow != null) {
            final Map<String, dynamic> snap = jsonDecode(snapJson);
            final msg = LocalMessageModel.fromDriftRow(msgRow);
            final updatedMsg = msg.copyWith(
              message: snap['message'] as String? ?? msg.message,
              status: snap['status'] as String? ?? msg.status,
              reaction: snap['reaction'] as String? ?? msg.reaction,
              deletedBy: snap['deletedBy'] != null
                  ? List<String>.from(
                      (snap['deletedBy'] as List).map((e) => e.toString()))
                  : msg.deletedBy,
              isSynced: snap['isSynced'] as bool? ?? msg.isSynced,
              version: snap['version'] as int? ?? msg.version,
              updatedAt: snap['updatedAt'] != null
                  ? DateTime.fromMillisecondsSinceEpoch(
                      snap['updatedAt'] as int)
                  : msg.updatedAt,
            );
            final companion = updatedMsg.toDriftCompanion().copyWith(
                  isarId: Value(msgRow.isarId),
                );
            await db.localMessagesDao.updateMessage(companion);
          } else if (msgRow != null) {
            // no snapshot => this was probably a create; remove it
            await db.localMessagesDao.deleteMessage(item.entityId ?? '');
          }
          break;

        case 'group_message':
          final localRow = await db.localGroupMessagesDao
              .getMessageById(item.entityId ?? '');
          if (snapJson != null && localRow != null) {
            // basic restore (best effort)
            final Map<String, dynamic> snap = jsonDecode(snapJson);
            final local = LocalGroupMessageModel.fromDriftRow(localRow);
            final updatedLocal = local.copyWith(
              isSynced: snap['isSynced'] as bool? ?? local.isSynced,
              version: snap['version'] as int? ?? local.version,
              updatedAt: snap['updatedAt'] != null
                  ? DateTime.fromMillisecondsSinceEpoch(
                      snap['updatedAt'] as int)
                  : local.updatedAt,
            );
            final companion = updatedLocal.toDriftCompanion().copyWith(
                  isarId: Value(localRow.isarId),
                );
            await db.localGroupMessagesDao.updateMessage(companion);
          } else if (localRow != null) {
            await db.localGroupMessagesDao.deleteMessage(item.entityId ?? '');
          }
          break;

        case 'message_pin':
        case 'message_star':
          // Revert pin/star status changes
          final payload = jsonDecode(item.payloadJson) as Map<String, dynamic>;
          final messageId = payload['messageId'] as String;
          final isPinned = item.entityType == 'message_pin'
              ? payload['isPinned'] as bool
              : null;
          final isStarred = item.entityType == 'message_star'
              ? payload['isStarred'] as bool
              : null;

          final msgRow = await db.localMessagesDao.getMessageById(messageId);
          if (msgRow != null) {
            final msg = LocalMessageModel.fromDriftRow(msgRow);
            final updatedMsg = msg.copyWith(
              isPinned: isPinned != null
                  ? !isPinned
                  : msg.isPinned, // Revert to opposite
              isStarred: isStarred != null
                  ? !isStarred
                  : msg.isStarred, // Revert to opposite
            );
            final companion = updatedMsg.toDriftCompanion().copyWith(
                  isarId: Value(msgRow.isarId),
                );
            await db.localMessagesDao.updateMessage(companion);
          }
          break;

        case 'group_message_pin':
        case 'group_message_star':
          // Revert group message pin/star status changes
          final payload = jsonDecode(item.payloadJson) as Map<String, dynamic>;
          final messageId = payload['messageId'] as String;
          final isPinned = item.entityType == 'group_message_pin'
              ? payload['isPinned'] as bool
              : null;
          final isStarred = item.entityType == 'group_message_star'
              ? payload['isStarred'] as bool
              : null;

          final msgRow =
              await db.localGroupMessagesDao.getMessageById(messageId);
          if (msgRow != null) {
            final msg = LocalGroupMessageModel.fromDriftRow(msgRow);
            final updatedMsg = msg.copyWith(
              isPinned: isPinned != null
                  ? !isPinned
                  : msg.isPinned, // Revert to opposite
              isStarred: isStarred != null
                  ? !isStarred
                  : msg.isStarred, // Revert to opposite
            );
            final companion = updatedMsg.toDriftCompanion().copyWith(
                  isarId: Value(msgRow.isarId),
                );
            await db.localGroupMessagesDao.updateMessage(companion);
          }
          break;
        case 'call_log':
          final existingRow =
              await db.localCallLogsDao.getCallLogById(item.entityId ?? '');
          if (snapJson != null && existingRow != null) {
            final Map<String, dynamic> snap = jsonDecode(snapJson);
            // restore commonly used fields - Note: LocalCallLogModel needs to be checked for structure
            // For now, using direct companion update
            final companion = LocalCallLogModelsCompanion(
              isarId: Value(existingRow.isarId),
              durationSeconds: snap['durationSeconds'] != null
                  ? Value(snap['durationSeconds'] as int)
                  : Value(existingRow.durationSeconds),
              status: snap['status'] != null
                  ? Value(snap['status'] as String)
                  : Value(existingRow.status),
              updatedAt: snap['updatedAt'] != null
                  ? Value(DateTime.fromMillisecondsSinceEpoch(
                      snap['updatedAt'] as int))
                  : Value(existingRow.updatedAt),
              synced: snap['isSynced'] != null
                  ? Value(snap['isSynced'] as bool)
                  : Value(existingRow.synced),
            );
            await db.localCallLogsDao.updateCallLog(companion);
          } else if (existingRow != null) {
            // if snapshot absent, delete the created log
            await db.localCallLogsDao.deleteCallLog(item.entityId ?? '');
          }
          break;
        default:
          // Unknown entity: best-effort delete by entityId if present
          if (item.entityId != null) {
            try {
              // attempt common deletions
              await db.localMessagesDao.deleteMessage(item.entityId!);
              await db.localGroupMessagesDao.deleteMessage(item.entityId!);
              await db.localCallLogsDao.deleteCallLog(item.entityId!);
            } catch (_) {}
          }
      }
    } catch (e) {
      _logger.w('Failed to revert local change', {'error': e.toString()});
    }
  }

  // After success or revert, ensure local/remote are consistent and try to self-correct.
  /// Migrated to Drift - Phase 6 complete
  /// This method validates and reconciles outbox items with remote state.
  Future<void> _validateAndReconcile(LocalOutboxItem item) async {
    final driftDb = LocalDatabaseHelper.database;
    try {
      final payload = jsonDecode(item.payloadJson) as Map<String, dynamic>;
      switch (item.entityType) {
        case 'message':
        case 'message_status':
        case 'message_status_batch':
        case 'message_reaction':
        case 'message_delete_for_me':
        case 'message_delete_for_everyone':
          // Individual chat message reconciliation with client-priority.
          final chatRoomId = payload['chatRoomId'] as String;
          final String? messageId = payload['messageId'] as String?;
          if (Firebase.apps.isEmpty) await Firebase.initializeApp();
          final rtdb = DatabaseService.instance.database;

          if (messageId != null) {
            final ref = rtdb.ref('chatRooms/$chatRoomId/messages/$messageId');
            final snap = await ref.get();
            final localRow =
                await driftDb.localMessagesDao.getMessageById(messageId);
            if (snap.exists) {
              final remote = Map<String, dynamic>.from(snap.value as Map);
              if (localRow != null) {
                final local = LocalMessageModel.fromDriftRow(localRow);
                final bool localHasPending = local.isSynced == false;
                LocalMessageModel updatedLocal;
                if (localHasPending) {
                  // preserve local message content/status/reaction until our local outbox succeeds
                  List<String> deletedBy = local.deletedBy;
                  try {
                    final remoteDeleted = remote['deletedBy'];
                    if (remoteDeleted is List) {
                      deletedBy = List<String>.from(
                          remoteDeleted.map((e) => e.toString()));
                    }
                  } catch (_) {}
                  updatedLocal = local.copyWith(
                    deletedBy: deletedBy,
                    updatedAt: DateTime.now(),
                  );
                } else {
                  // safe to apply remote authoritative fields
                  List<String> deletedBy = local.deletedBy;
                  try {
                    final remoteDeleted = remote['deletedBy'];
                    if (remoteDeleted is List) {
                      deletedBy = List<String>.from(
                          remoteDeleted.map((e) => e.toString()));
                    }
                  } catch (_) {}
                  updatedLocal = local.copyWith(
                    status: remote['status'] as String? ?? local.status,
                    reaction: remote['reaction'] as String? ?? local.reaction,
                    deletedBy: deletedBy,
                    isSynced: true,
                    updatedAt: DateTime.now(),
                  );
                }
                final companion = updatedLocal.toDriftCompanion().copyWith(
                      isarId: Value(localRow.isarId),
                    );
                await driftDb.localMessagesDao.updateMessage(companion);
              }
            } else {
              // remote missing -> if this was a delete-for-everyone operation, remove local copy
              if (item.entityType == 'message_delete_for_everyone') {
                if (localRow != null) {
                  await driftDb.localMessagesDao.deleteMessage(messageId);
                }
              }
            }
          } else if (payload.containsKey('messageIds')) {
            final List<dynamic> idsDyn = payload['messageIds'] as List<dynamic>;
            final ids = idsDyn.map((e) => e.toString()).toList();
            for (final id in ids) {
              final ref = rtdb.ref('chatRooms/$chatRoomId/messages/$id');
              final snap = await ref.get();
              final localRow =
                  await driftDb.localMessagesDao.getMessageById(id);
              if (snap.exists) {
                final remote = Map<String, dynamic>.from(snap.value as Map);
                if (localRow != null) {
                  final local = LocalMessageModel.fromDriftRow(localRow);
                  final bool localHasPending = local.isSynced == false;
                  LocalMessageModel updatedLocal;
                  if (localHasPending) {
                    List<String> deletedBy = local.deletedBy;
                    try {
                      final remoteDeleted = remote['deletedBy'];
                      if (remoteDeleted is List) {
                        deletedBy = List<String>.from(
                            remoteDeleted.map((e) => e.toString()));
                      }
                    } catch (_) {}
                    updatedLocal = local.copyWith(
                      deletedBy: deletedBy,
                      updatedAt: DateTime.now(),
                    );
                  } else {
                    List<String> deletedBy = local.deletedBy;
                    try {
                      final remoteDeleted = remote['deletedBy'];
                      if (remoteDeleted is List) {
                        deletedBy = List<String>.from(
                            remoteDeleted.map((e) => e.toString()));
                      }
                    } catch (_) {}
                    updatedLocal = local.copyWith(
                      status: remote['status'] as String? ?? local.status,
                      reaction: remote['reaction'] as String? ?? local.reaction,
                      deletedBy: deletedBy,
                      isSynced: true,
                      updatedAt: DateTime.now(),
                    );
                  }
                  final companion = updatedLocal.toDriftCompanion().copyWith(
                        isarId: Value(localRow.isarId),
                      );
                  await driftDb.localMessagesDao.updateMessage(companion);
                }
              } else {
                if (item.entityType == 'message_delete_for_everyone') {
                  if (localRow != null) {
                    await driftDb.localMessagesDao.deleteMessage(id);
                  }
                }
              }
            }
          }
          break;
        case 'call_log':
          final data = Map<String, dynamic>.from(payload['data'] as Map);
          final ownerId = data['ownerId'] as String?;
          final callId = data['callId'] as String;
          if (ownerId == null) return;
          if (Firebase.apps.isEmpty) await Firebase.initializeApp();
          final fs = FirebaseFirestore.instance;
          final doc = await fs
              .collection('Users')
              .doc(ownerId)
              .collection('call_logs')
              .doc(callId)
              .get();
          final localRow =
              await driftDb.localCallLogsDao.getCallLogById(callId);
          if (doc.exists) {
            final remote = doc.data()!;
            if (localRow != null) {
              final companion = LocalCallLogModelsCompanion(
                isarId: Value(localRow.isarId),
                status: remote['status'] != null
                    ? Value(remote['status'] as String)
                    : Value(localRow.status),
                durationSeconds: remote['durationSeconds'] != null
                    ? Value(remote['durationSeconds'] as int)
                    : Value(localRow.durationSeconds),
                synced: const Value(true),
                updatedAt: Value(DateTime.now()),
              );
              await driftDb.localCallLogsDao.updateCallLog(companion);
            }
          } else {
            // remote not present: nothing to reconcile
          }
          break;
        default:
          // For other entities we attempt simple checks when possible (future work)
          break;
      }
    } catch (e) {
      _logger.w('Validation/reconciliation failed', {'error': e.toString()});
    }
  }
}
