import 'dart:async';
import 'dart:convert';

import 'package:chattik/app_data/service/sync/outbox_processor.dart';
import 'package:drift/drift.dart' show Value;

import '../../local_database/local_database_helper.dart';
import '../../local_database/drift/app_drift_database.dart' as drift_db;
import '../../screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart';
import '../../screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart';

/// MessagesRepository abstracts enqueueing local changes for background sync.
abstract class MessagesRepository {
  // Reads - Individual chats
  Stream<List<LocalMessageModel>> watchTail(
    String chatRoomId, {
    int limit = 50,
  });

  Future<List<LocalMessageModel>> loadOlder(
    String chatRoomId, {
    required DateTime before,
    int limit = 50,
  });

  // Reads - Group chats
  Stream<List<LocalGroupMessageModel>> watchGroupTail(
    String groupId, {
    int limit = 50,
  });

  Future<List<LocalGroupMessageModel>> loadGroupOlder(
    String groupId, {
    required DateTime before,
    int limit = 50,
  });

  /// Enqueue a message outbox item. Caller is expected to have already
  /// written the message to Isar via LocalChatService.
  Future<void> enqueueMessageOutbox({
    required LocalMessageModel localMessage,
    required Map<String, dynamic> firebasePayload,
  });

  Future<void> enqueueStatusUpdate({
    required String chatRoomId,
    required String messageId,
    required String newStatus,
  });

  Future<void> enqueueStatusBatchUpdate({
    required String chatRoomId,
    required List<String> messageIds,
    required String newStatus,
  });

  Future<void> enqueueReactionUpdate({
    required String chatRoomId,
    required String messageId,
    required String? reaction,
  });

  Future<void> enqueueDeleteForMe({
    required String chatRoomId,
    required String messageId,
    required String userId,
  });

  Future<void> enqueueDeleteForEveryone({
    required String chatRoomId,
    required String messageId,
  });

  // Group chat variants
  Future<void> enqueueGroupMessageOutbox({
    required String groupId,
    required String messageId,
    required Map<String, dynamic> firebasePayload,
  });

  Future<void> enqueueGroupMemberStatusUpdate({
    required String groupId,
    required String messageId,
    required String memberId,
    required String status,
  });

  Future<void> enqueueGroupReactionUpdate({
    required String groupId,
    required String messageId,
    required String userId,
    required String? reaction,
  });

  Future<void> enqueueGroupDeleteForMe({
    required String groupId,
    required String messageId,
    required String userId,
  });

  Future<void> enqueueGroupDeleteForEveryone({
    required String groupId,
    required String messageId,
  });

  // Convenience APIs (new): high-level helpers used by services/UI
  // Individual chats
  Future<void> addReaction({
    required String chatRoomId,
    required String messageId,
    required String emoji,
  });

  Future<void> removeReaction({
    required String chatRoomId,
    required String messageId,
  });

  Future<void> updateDeliveryStatus({
    required String chatRoomId,
    required String messageId,
  });

  Future<void> updateSeenStatus({
    required String chatRoomId,
    required String messageId,
  });

  // Group chats
  Future<void> groupAddReaction({
    required String groupId,
    required String messageId,
    required String userId,
    required String emoji,
  });

  Future<void> groupRemoveReaction({
    required String groupId,
    required String messageId,
    required String userId,
  });

  Future<void> groupUpdateDeliveryStatus({
    required String groupId,
    required String messageId,
    required String memberId,
  });

  Future<void> groupUpdateSeenStatus({
    required String groupId,
    required String messageId,
    required String memberId,
  });
}

class MessagesRepositoryImpl implements MessagesRepository {
  final drift_db.AppDriftDatabase _db;

  MessagesRepositoryImpl({drift_db.AppDriftDatabase? db})
      : _db = db ?? LocalDatabaseHelper.database;

  // Individual chat reads
  @override
  Stream<List<LocalMessageModel>> watchTail(String chatRoomId,
      {int limit = 50}) {
    // Watch latest messages, descending, then return ascending for UI
    return _db.localMessagesDao
        .watchMessagesByChatRoomDesc(chatRoomId, limit: limit)
        .map((driftRows) =>
            driftRows.map((row) => LocalMessageModel.fromDriftRow(row)).toList()
              ..sort((a, b) =>
                  a.timestamp.compareTo(b.timestamp))); // Reverse to ascending
  }

  @override
  Future<List<LocalMessageModel>> loadOlder(String chatRoomId,
      {required DateTime before, int limit = 50}) async {
    final driftRows = await _db.localMessagesDao.getMessagesBefore(
      chatRoomId,
      before,
      limit: limit,
    );
    final list =
        driftRows.map((row) => LocalMessageModel.fromDriftRow(row)).toList();
    return list.reversed.toList(); // Reverse to ascending
  }

  // Group chat reads
  @override
  Stream<List<LocalGroupMessageModel>> watchGroupTail(String groupId,
      {int limit = 50}) {
    // Watch latest group messages, descending, then return ascending for UI
    return _db.localGroupMessagesDao
        .watchMessagesByGroupIdDesc(groupId, limit: limit)
        .map((driftRows) => driftRows
            .map((row) => LocalGroupMessageModel.fromDriftRow(row))
            .toList()
          ..sort((a, b) =>
              a.timestamp.compareTo(b.timestamp))); // Reverse to ascending
  }

  @override
  Future<List<LocalGroupMessageModel>> loadGroupOlder(String groupId,
      {required DateTime before, int limit = 50}) async {
    final driftRows = await _db.localGroupMessagesDao.getMessagesBefore(
      groupId,
      before,
      limit: limit,
    );
    final list = driftRows
        .map((row) => LocalGroupMessageModel.fromDriftRow(row))
        .toList();
    return list.reversed.toList(); // Reverse to ascending
  }

  @override
  Future<void> enqueueMessageOutbox({
    required LocalMessageModel localMessage,
    required Map<String, dynamic> firebasePayload,
  }) async {
    // Mark message as not yet synced and bump version/update time
    final msgRow =
        await _db.localMessagesDao.getMessageById(localMessage.messageId);
    if (msgRow != null) {
      final msg = LocalMessageModel.fromDriftRow(msgRow);
      final updatedMsg = msg.copyWith(
        isSynced: false,
        version: msg.version + 1,
        updatedAt: DateTime.now(),
      );
      final companion = updatedMsg.toDriftCompanion().copyWith(
            isarId: Value(msgRow.isarId),
          );
      await _db.localMessagesDao.updateMessage(companion);
    }

    // Create outbox item
    final item = drift_db.LocalOutboxItemsCompanion.insert(
      entityType: 'message',
      entityId: Value(localMessage.messageId),
      payloadJson: jsonEncode({
        'chatRoomId': localMessage.chatRoomId,
        'messageId': localMessage.messageId,
        'payload': firebasePayload,
      }),
      createdAt: Value(DateTime.now()),
      preChangeSnapshotJson: Value(jsonEncode({
        'message': localMessage.message,
        'status': localMessage.status,
        'reaction': localMessage.reaction,
        'deletedBy': localMessage.deletedBy,
        'isSynced': localMessage.isSynced,
        'version': localMessage.version,
        'updatedAt': localMessage.updatedAt.millisecondsSinceEpoch,
      })),
      maxAttempts: const Value(5),
      priority: const Value(1), // MEDIUM
      attemptCount: const Value(0),
    );
    await _db.localOutboxItemsDao.insertItem(item);
  }

  @override
  Future<void> enqueueGroupMessageOutbox({
    required String groupId,
    required String messageId,
    required Map<String, dynamic> firebasePayload,
  }) async {
    // Update local group message state like individual messages
    final localGroupMsgRow =
        await _db.localGroupMessagesDao.getMessageById(messageId);
    if (localGroupMsgRow != null) {
      final localGroupMsg =
          LocalGroupMessageModel.fromDriftRow(localGroupMsgRow);
      final updatedMsg = localGroupMsg.copyWith(
        isSynced: false,
        version: localGroupMsg.version + 1,
        updatedAt: DateTime.now(),
      );
      final companion = updatedMsg.toDriftCompanion().copyWith(
            isarId: Value(localGroupMsgRow.isarId),
          );
      await _db.localGroupMessagesDao.updateMessage(companion);
    }

    // Create outbox item
    final item = drift_db.LocalOutboxItemsCompanion.insert(
      entityType: 'group_message',
      entityId: Value(messageId),
      payloadJson: jsonEncode({
        'groupId': groupId,
        'messageId': messageId,
        'payload': firebasePayload,
      }),
      createdAt: Value(DateTime.now()),
      preChangeSnapshotJson: Value(jsonEncode({
        'isSynced': false,
        'version': 0,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      })),
      maxAttempts: const Value(5),
      priority: const Value(1), // MEDIUM
      attemptCount: const Value(0),
    );
    await _db.localOutboxItemsDao.insertItem(item);
  }

  @override
  Future<void> enqueueStatusUpdate({
    required String chatRoomId,
    required String messageId,
    required String newStatus,
  }) async {
    String? previousStatus;
    final msgRow = await _db.localMessagesDao.getMessageById(messageId);
    if (msgRow != null) {
      final msg = LocalMessageModel.fromDriftRow(msgRow);
      previousStatus = msg.status;
      final updatedMsg = msg.copyWith(
        status: newStatus,
        isSynced: false,
        version: msg.version + 1,
        updatedAt: DateTime.now(),
      );
      final companion = updatedMsg.toDriftCompanion().copyWith(
            isarId: Value(msgRow.isarId),
          );
      await _db.localMessagesDao.updateMessage(companion);
    }

    // Create outbox item with high priority
    final item = drift_db.LocalOutboxItemsCompanion.insert(
      entityType: 'message_status',
      entityId: Value(messageId),
      payloadJson: jsonEncode({
        'chatRoomId': chatRoomId,
        'messageId': messageId,
        'newStatus': newStatus,
      }),
      createdAt: Value(DateTime.now()),
      preChangeSnapshotJson: Value(jsonEncode({
        'messageId': messageId,
        'previousStatus': previousStatus,
      })),
      maxAttempts: const Value(5),
      priority: const Value(OutboxProcessor.PRIORITY_HIGH),
      attemptCount: const Value(0),
    );
    await _db.localOutboxItemsDao.insertItem(item);

    // Kick the processor to pick up this high-priority item quickly.
    unawaited(OutboxProcessor.instance.processOnce(reason: 'status_update'));
  }

  @override
  Future<void> enqueueStatusBatchUpdate({
    required String chatRoomId,
    required List<String> messageIds,
    required String newStatus,
  }) async {
    // Update local messages optimistically
    for (final id in messageIds) {
      final msgRow = await _db.localMessagesDao.getMessageById(id);
      if (msgRow != null) {
        final msg = LocalMessageModel.fromDriftRow(msgRow);
        final updatedMsg = msg.copyWith(
          status: newStatus,
          isSynced: false,
          version: msg.version + 1,
          updatedAt: DateTime.now(),
        );
        final companion = updatedMsg.toDriftCompanion().copyWith(
              isarId: Value(msgRow.isarId),
            );
        await _db.localMessagesDao.updateMessage(companion);
      }
    }

    // Create outbox item with high priority
    final item = drift_db.LocalOutboxItemsCompanion.insert(
      entityType: 'message_status_batch',
      entityId: Value('${chatRoomId}_${DateTime.now().millisecondsSinceEpoch}'),
      payloadJson: jsonEncode({
        'chatRoomId': chatRoomId,
        'messageIds': messageIds,
        'newStatus': newStatus,
      }),
      createdAt: Value(DateTime.now()),
      preChangeSnapshotJson: Value(jsonEncode({'messageIds': messageIds})),
      maxAttempts: const Value(5),
      priority: const Value(OutboxProcessor.PRIORITY_HIGH),
      attemptCount: const Value(0),
    );
    await _db.localOutboxItemsDao.insertItem(item);

    unawaited(OutboxProcessor.instance.processOnce(reason: 'status_batch'));
  }

  @override
  Future<void> enqueueReactionUpdate({
    required String chatRoomId,
    required String messageId,
    required String? reaction,
  }) async {
    String? previousReaction;
    final msgRow = await _db.localMessagesDao.getMessageById(messageId);
    if (msgRow != null) {
      final msg = LocalMessageModel.fromDriftRow(msgRow);
      previousReaction = msg.reaction;
      final updatedMsg = msg.copyWith(
        reaction: reaction,
        isSynced: false,
        version: msg.version + 1,
        updatedAt: DateTime.now(),
      );
      final companion = updatedMsg.toDriftCompanion().copyWith(
            isarId: Value(msgRow.isarId),
          );
      await _db.localMessagesDao.updateMessage(companion);
    }

    final item = drift_db.LocalOutboxItemsCompanion.insert(
      entityType: 'message_reaction',
      entityId: Value(messageId),
      payloadJson: jsonEncode({
        'chatRoomId': chatRoomId,
        'messageId': messageId,
        'reaction': reaction,
      }),
      createdAt: Value(DateTime.now()),
      preChangeSnapshotJson:
          Value(jsonEncode({'previousReaction': previousReaction})),
      maxAttempts: const Value(5),
      priority: const Value(1), // MEDIUM
      attemptCount: const Value(0),
    );
    await _db.localOutboxItemsDao.insertItem(item);
  }

  @override
  Future<void> enqueueDeleteForMe({
    required String chatRoomId,
    required String messageId,
    required String userId,
  }) async {
    List<String>? deletedBy;
    final msgRow = await _db.localMessagesDao.getMessageById(messageId);
    if (msgRow != null) {
      final msg = LocalMessageModel.fromDriftRow(msgRow);
      final updatedDeletedBy = List<String>.from(msg.deletedBy);
      if (!updatedDeletedBy.contains(userId)) {
        updatedDeletedBy.add(userId);
      }
      deletedBy = updatedDeletedBy;
      final updatedMsg = msg.copyWith(
        deletedBy: updatedDeletedBy,
        isSynced: false,
        version: msg.version + 1,
        updatedAt: DateTime.now(),
      );
      final companion = updatedMsg.toDriftCompanion().copyWith(
            isarId: Value(msgRow.isarId),
          );
      await _db.localMessagesDao.updateMessage(companion);
    }

    final item = drift_db.LocalOutboxItemsCompanion.insert(
      entityType: 'message_delete_for_me',
      entityId: Value(messageId),
      payloadJson: jsonEncode({
        'chatRoomId': chatRoomId,
        'messageId': messageId,
        'userId': userId,
      }),
      createdAt: Value(DateTime.now()),
      preChangeSnapshotJson: Value(jsonEncode({'deletedBy': deletedBy})),
      maxAttempts: const Value(5),
      priority: const Value(1), // MEDIUM
      attemptCount: const Value(0),
    );
    await _db.localOutboxItemsDao.insertItem(item);
  }

  @override
  Future<void> enqueueDeleteForEveryone({
    required String chatRoomId,
    required String messageId,
  }) async {
    // Local delete for everyone should already be applied by caller if needed
    final item = drift_db.LocalOutboxItemsCompanion.insert(
      entityType: 'message_delete_for_everyone',
      entityId: Value(messageId),
      payloadJson: jsonEncode({
        'chatRoomId': chatRoomId,
        'messageId': messageId,
      }),
      createdAt: Value(DateTime.now()),
      preChangeSnapshotJson: Value(jsonEncode({'wasPresent': true})),
      maxAttempts: const Value(5),
      priority: const Value(1), // MEDIUM
      attemptCount: const Value(0),
    );
    await _db.localOutboxItemsDao.insertItem(item);
  }

  @override
  Future<void> enqueueGroupMemberStatusUpdate({
    required String groupId,
    required String messageId,
    required String memberId,
    required String status,
  }) async {
    // Optimistically update local memberStatusesJson
    final localRow = await _db.localGroupMessagesDao.getMessageById(messageId);
    if (localRow != null) {
      final local = LocalGroupMessageModel.fromDriftRow(localRow);
      final Map<String, String> map = {};
      if (local.memberStatusesJson.isNotEmpty) {
        for (final pair in local.memberStatusesJson.split(',')) {
          final parts = pair.split(':');
          if (parts.length == 2) {
            map[parts[0]] = parts[1];
          }
        }
      }
      map[memberId] = status;
      final updatedLocal = local.copyWith(
        memberStatusesJson:
            map.entries.map((e) => '${e.key}:${e.value}').join(','),
      );
      final companion = updatedLocal.toDriftCompanion().copyWith(
            isarId: Value(localRow.isarId),
          );
      await _db.localGroupMessagesDao.updateMessage(companion);
    }

    // Create outbox item with high priority
    final item = drift_db.LocalOutboxItemsCompanion.insert(
      entityType: 'group_message_status_member',
      entityId: Value(messageId),
      payloadJson: jsonEncode({
        'groupId': groupId,
        'messageId': messageId,
        'memberId': memberId,
        'status': status,
      }),
      createdAt: Value(DateTime.now()),
      preChangeSnapshotJson: Value(jsonEncode({'memberId': memberId})),
      maxAttempts: const Value(5),
      priority: const Value(OutboxProcessor.PRIORITY_HIGH),
      attemptCount: const Value(0),
    );
    await _db.localOutboxItemsDao.insertItem(item);

    // Kick the processor to pick up this high-priority group status item.
    unawaited(OutboxProcessor.instance.processOnce(reason: 'group_status'));
  }

  @override
  Future<void> enqueueGroupReactionUpdate({
    required String groupId,
    required String messageId,
    required String userId,
    required String? reaction,
  }) async {
    // Optimistically update local group message reactions for offline-first UI
    // CRITICAL FIX: Update updatedAt and version to ensure stream detects the change
    final localRow = await _db.localGroupMessagesDao.getMessageById(messageId);
    if (localRow != null) {
      final local = LocalGroupMessageModel.fromDriftRow(localRow);
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final List<String> current =
          List<String>.from(local.reactions ?? const []);
      current.removeWhere((e) => e.startsWith('$userId:'));
      if (reaction != null) {
        current.add('$userId:$reaction:$nowMs');
      }
      final updatedLocal = local.copyWith(
        reactions: current,
        updatedAt:
            DateTime.now(), // CRITICAL FIX: Update timestamp to trigger stream
        version: local.version +
            1, // CRITICAL FIX: Increment version to trigger stream
      );
      final companion = updatedLocal.toDriftCompanion().copyWith(
            isarId: Value(localRow.isarId),
          );
      await _db.localGroupMessagesDao.updateMessage(companion);
    }

    final item = drift_db.LocalOutboxItemsCompanion.insert(
      entityType: 'group_message_reaction',
      entityId: Value(messageId),
      payloadJson: jsonEncode({
        'groupId': groupId,
        'messageId': messageId,
        'userId': userId,
        'reaction': reaction,
      }),
      createdAt: Value(DateTime.now()),
      preChangeSnapshotJson: Value(jsonEncode({'userId': userId})),
      maxAttempts: const Value(5),
      priority: const Value(1), // MEDIUM
      attemptCount: const Value(0),
    );
    await _db.localOutboxItemsDao.insertItem(item);
  }

  @override
  Future<void> enqueueGroupDeleteForMe({
    required String groupId,
    required String messageId,
    required String userId,
  }) async {
    final item = drift_db.LocalOutboxItemsCompanion.insert(
      entityType: 'group_message_delete_for_me',
      entityId: Value(messageId),
      payloadJson: jsonEncode({
        'groupId': groupId,
        'messageId': messageId,
        'userId': userId,
      }),
      createdAt: Value(DateTime.now()),
      preChangeSnapshotJson: Value(jsonEncode({'userId': userId})),
      maxAttempts: const Value(5),
      priority: const Value(1), // MEDIUM
      attemptCount: const Value(0),
    );
    await _db.localOutboxItemsDao.insertItem(item);
  }

  @override
  Future<void> enqueueGroupDeleteForEveryone({
    required String groupId,
    required String messageId,
  }) async {
    final item = drift_db.LocalOutboxItemsCompanion.insert(
      entityType: 'group_message_delete_for_everyone',
      entityId: Value(messageId),
      payloadJson: jsonEncode({
        'groupId': groupId,
        'messageId': messageId,
      }),
      createdAt: Value(DateTime.now()),
      preChangeSnapshotJson: Value(jsonEncode({'wasPresent': true})),
      maxAttempts: const Value(5),
      priority: const Value(1), // MEDIUM
      attemptCount: const Value(0),
    );
    await _db.localOutboxItemsDao.insertItem(item);
  }

  // Convenience implementations
  @override
  Future<void> addReaction({
    required String chatRoomId,
    required String messageId,
    required String emoji,
  }) async {
    await enqueueReactionUpdate(
      chatRoomId: chatRoomId,
      messageId: messageId,
      reaction: emoji,
    );
  }

  @override
  Future<void> removeReaction({
    required String chatRoomId,
    required String messageId,
  }) async {
    await enqueueReactionUpdate(
      chatRoomId: chatRoomId,
      messageId: messageId,
      reaction: null,
    );
  }

  @override
  Future<void> updateDeliveryStatus({
    required String chatRoomId,
    required String messageId,
  }) async {
    await enqueueStatusUpdate(
      chatRoomId: chatRoomId,
      messageId: messageId,
      newStatus: 'delivered',
    );
  }

  @override
  Future<void> updateSeenStatus({
    required String chatRoomId,
    required String messageId,
  }) async {
    await enqueueStatusUpdate(
      chatRoomId: chatRoomId,
      messageId: messageId,
      newStatus: 'seen',
    );
  }

  @override
  Future<void> groupAddReaction({
    required String groupId,
    required String messageId,
    required String userId,
    required String emoji,
  }) async {
    await enqueueGroupReactionUpdate(
      groupId: groupId,
      messageId: messageId,
      userId: userId,
      reaction: emoji,
    );
  }

  @override
  Future<void> groupRemoveReaction({
    required String groupId,
    required String messageId,
    required String userId,
  }) async {
    await enqueueGroupReactionUpdate(
      groupId: groupId,
      messageId: messageId,
      userId: userId,
      reaction: null,
    );
  }

  @override
  Future<void> groupUpdateDeliveryStatus({
    required String groupId,
    required String messageId,
    required String memberId,
  }) async {
    await enqueueGroupMemberStatusUpdate(
      groupId: groupId,
      messageId: messageId,
      memberId: memberId,
      status: 'delivered',
    );
  }

  @override
  Future<void> groupUpdateSeenStatus({
    required String groupId,
    required String messageId,
    required String memberId,
  }) async {
    await enqueueGroupMemberStatusUpdate(
      groupId: groupId,
      messageId: messageId,
      memberId: memberId,
      status: 'seen',
    );
  }
}
