import '../isar_models/local_call_log_model.dart';

/// Mapper utilities for call log offline/remote transformations.
class LocalCallLogMapper {
  static Map<String, dynamic> toRemoteJson(LocalCallLogModel m) {
    return {
      'callId': m.callId,
      'callerId': m.callerId,
      'calleeId': m.calleeId,
      'contactId': m.contactId, // groupId for group calls
      'timestamp': m.timestamp.millisecondsSinceEpoch,
      'durationSeconds': m.durationSeconds,
      'status': m.status,
      'isOutgoing': m.isOutgoing,
      'callType': m.callType,
      'isGroup': m.isGroup,
      'updatedAt': m.updatedAt.millisecondsSinceEpoch,
    }..removeWhere((_, v) => v == null);
  }

  static LocalCallLogModel fromRemoteJson(
    Map<String, dynamic> json, {
    required String ownerId,
  }) {
    final model = LocalCallLogModel.create(
      callId: json['callId'] as String,
      ownerId: ownerId,
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
      isOutgoing: (json['isOutgoing'] as bool?) ?? false,
      status: (json['status'] as String?) ?? 'missed',
      callType: (json['callType'] as String?) ?? 'voice',
      callerId: json['callerId'] as String?,
      calleeId: json['calleeId'] as String?,
      isGroup: (json['isGroup'] as bool?) ?? false,
      contactId: json['contactId'] as String?,
      durationSeconds: json['durationSeconds'] as int?,
      synced: true,
    );
    // Preserve remote updatedAt if provided
    final updatedAtMs = json['updatedAt'] as int?;
    if (updatedAtMs != null) {
      model.updatedAt = DateTime.fromMillisecondsSinceEpoch(updatedAtMs);
    }
    return model;
  }
}
