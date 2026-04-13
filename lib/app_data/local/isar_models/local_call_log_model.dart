import 'package:drift/drift.dart' show Value;
import '../../../local_database/drift/app_drift_database.dart' as drift_db;

/// LocalCallLogModel
/// Offline-first persisted call log entry.
/// Only minimal normalized fields stored; any UI enrichment (names, avatars)
/// can be resolved lazily via contacts cache.
///
/// This is a Drift-compatible model. It works with Drift through mapper functions
/// (`fromDriftRow` and `toDriftCompanion`). The Isar annotations have been removed
/// to make it independent of Isar.
class LocalCallLogModel {
  int? isarId; // Changed from Id isarId = Isar.autoIncrement

  /// Unique call identifier (shared with remote) – indexed & unique for upsert.
  late String callId;

  /// Owner (current logged in user) – included to allow multi‑account in future.
  late String ownerId;

  /// Participants
  String? callerId;
  String? calleeId;

  /// Direction relative to owner.
  late bool isOutgoing;

  /// Epoch millis timestamp of call start.
  late DateTime timestamp;

  /// Duration (seconds) – nullable until finalized.
  int? durationSeconds;

  /// Call status (missed / answered / rejected / outgoing / ended / failed ...)
  late String status;

  /// Type (voice / video)
  late String callType;

  /// Group call flag
  bool isGroup = false;

  /// For group calls the remote contactId holds the groupId; store explicitly for accurate mapping
  String? contactId;

  /// Whether this row has been successfully synced to remote.
  bool synced = false;

  /// Updated at – used for conflict resolution (latest wins)
  late DateTime updatedAt;

  /// Convenience factory
  static LocalCallLogModel create({
    required String callId,
    required String ownerId,
    required DateTime timestamp,
    required bool isOutgoing,
    required String status,
    required String callType,
    String? callerId,
    String? calleeId,
    bool isGroup = false,
    String? contactId,
    int? durationSeconds,
    bool synced = false,
  }) {
    return LocalCallLogModel()
      ..isarId = null // Will be set by Drift on insert
      ..callId = callId
      ..ownerId = ownerId
      ..timestamp = timestamp
      ..isOutgoing = isOutgoing
      ..status = status
      ..callType = callType
      ..callerId = callerId
      ..calleeId = calleeId
      ..isGroup = isGroup
      ..contactId = contactId
      ..durationSeconds = durationSeconds
      ..synced = synced
      ..updatedAt = DateTime.now();
  }

  /// Convert from Drift row to LocalCallLogModel
  static LocalCallLogModel fromDriftRow(drift_db.LocalCallLogModel row) {
    return LocalCallLogModel()
      ..isarId = row.isarId
      ..callId = row.callId
      ..ownerId = row.ownerId
      ..callerId = row.callerId
      ..calleeId = row.calleeId
      ..isOutgoing = row.isOutgoing
      ..timestamp = row.timestamp
      ..updatedAt = row.updatedAt
      ..durationSeconds = row.durationSeconds
      ..status = row.status
      ..callType = row.callType
      ..isGroup = row.isGroup
      ..contactId = row.contactId
      ..synced = row.synced;
  }

  /// Convert to Drift companion for insert/update
  drift_db.LocalCallLogModelsCompanion toDriftCompanion() {
    return drift_db.LocalCallLogModelsCompanion(
      isarId: isarId != null ? Value(isarId!) : const Value.absent(),
      callId: Value(callId),
      ownerId: Value(ownerId),
      callerId: callerId != null ? Value(callerId) : const Value.absent(),
      calleeId: calleeId != null ? Value(calleeId) : const Value.absent(),
      isOutgoing: Value(isOutgoing),
      timestamp: Value(timestamp),
      updatedAt: Value(updatedAt),
      durationSeconds: durationSeconds != null
          ? Value(durationSeconds)
          : const Value.absent(),
      status: Value(status),
      callType: Value(callType),
      isGroup: Value(isGroup),
      contactId: contactId != null ? Value(contactId) : const Value.absent(),
      synced: Value(synced),
    );
  }
}
