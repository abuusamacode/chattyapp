class MessageStatusTimestamps {
  final DateTime sentAt;
  final DateTime? deliveredAt;
  final DateTime? seenAt;
  final DateTime? failedAt;

  const MessageStatusTimestamps({
    required this.sentAt,
    this.deliveredAt,
    this.seenAt,
    this.failedAt,
  });

  static MessageStatusTimestamps fromJson(Map<String, dynamic> json) {
    // Safely parse sentAt with fallback to current time if missing
    final int sentAtMs =
        json['sentAt'] as int? ?? DateTime.now().millisecondsSinceEpoch;

    return MessageStatusTimestamps(
      sentAt: DateTime.fromMillisecondsSinceEpoch(sentAtMs),
      deliveredAt: json['deliveredAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['deliveredAt'] as int)
          : null,
      seenAt: json['seenAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['seenAt'] as int)
          : null,
      failedAt: json['failedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['failedAt'] as int)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sentAt': sentAt.millisecondsSinceEpoch,
      if (deliveredAt != null)
        'deliveredAt': deliveredAt!.millisecondsSinceEpoch,
      if (seenAt != null) 'seenAt': seenAt!.millisecondsSinceEpoch,
      if (failedAt != null) 'failedAt': failedAt!.millisecondsSinceEpoch,
    };
  }

  MessageStatusTimestamps copyWith({
    DateTime? sentAt,
    DateTime? deliveredAt,
    DateTime? seenAt,
    DateTime? failedAt,
  }) {
    return MessageStatusTimestamps(
      sentAt: sentAt ?? this.sentAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      seenAt: seenAt ?? this.seenAt,
      failedAt: failedAt ?? this.failedAt,
    );
  }

  /// Get the latest available timestamp
  DateTime get latestTimestamp {
    return seenAt ?? deliveredAt ?? sentAt;
  }

  /// Get the current status based on available timestamps
  String get currentStatus {
    if (failedAt != null) return 'failed';
    if (seenAt != null) return 'seen';
    if (deliveredAt != null) return 'delivered';
    return 'sent';
  }
}

/// For group messages - tracks status timestamps per member
class GroupMemberStatusTimestamps {
  final String memberId;
  final MessageStatusTimestamps timestamps;

  const GroupMemberStatusTimestamps({
    required this.memberId,
    required this.timestamps,
  });

  static GroupMemberStatusTimestamps fromJson(
      String memberId, Map<String, dynamic> json) {
    return GroupMemberStatusTimestamps(
      memberId: memberId,
      timestamps: MessageStatusTimestamps.fromJson(json),
    );
  }

  Map<String, dynamic> toJson() {
    return timestamps.toJson();
  }
}

/// Collection of member status timestamps for group messages
class GroupMessageStatusTimestamps {
  final Map<String, MessageStatusTimestamps> memberTimestamps;

  GroupMessageStatusTimestamps({
    required this.memberTimestamps,
  });

  static GroupMessageStatusTimestamps fromJson(Map<String, dynamic> json) {
    final Map<String, MessageStatusTimestamps> memberTimestamps = {};

    for (final entry in json.entries) {
      try {
        // Skip nested objects that aren't member timestamps (e.g., 'memberTimestamps' key)
        if (entry.value is! Map) continue;

        memberTimestamps[entry.key] = MessageStatusTimestamps.fromJson(
          Map<String, dynamic>.from(entry.value),
        );
      } catch (e) {
        // Skip invalid entries silently to prevent spam
        // Can log for debugging if needed: print('Skipping invalid timestamp for ${entry.key}: $e');
        continue;
      }
    }

    return GroupMessageStatusTimestamps(memberTimestamps: memberTimestamps);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> result = {};
    for (final entry in memberTimestamps.entries) {
      result[entry.key] = entry.value.toJson();
    }
    return result;
  }

  /// Get timestamps for a specific member
  MessageStatusTimestamps? getTimestampsForMember(String memberId) {
    return memberTimestamps[memberId];
  }

  /// Update timestamps for a specific member
  void updateMemberTimestamps(
      String memberId, MessageStatusTimestamps timestamps) {
    memberTimestamps[memberId] = timestamps;
  }

  /// Get list of members who have seen the message
  List<String> get seenByMembers {
    return memberTimestamps.entries
        .where((entry) => entry.value.seenAt != null)
        .map((entry) => entry.key)
        .toList();
  }

  /// Get list of members who have received the message
  List<String> get deliveredToMembers {
    return memberTimestamps.entries
        .where((entry) => entry.value.deliveredAt != null)
        .map((entry) => entry.key)
        .toList();
  }

  /// Get overall message status based on all members
  String getOverallStatus() {
    if (memberTimestamps.isEmpty) return 'sent';

    final statuses =
        memberTimestamps.values.map((t) => t.currentStatus).toList();

    if (statuses.any((s) => s == 'failed')) return 'failed';
    if (statuses.every((s) => s == 'seen')) return 'seen';
    if (statuses.any((s) => s == 'delivered')) return 'delivered';
    return 'sent';
  }
}
