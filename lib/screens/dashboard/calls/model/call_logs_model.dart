class CallLogsModel {
  final String callId;
  final String? callerId;
  final String? receiverId;
  final String contactId; // Can be individual contact or group ID
  final String contactName; // Individual name or group name
  final String? callerName;
  final String? receiverName;
  final String? callerProfileUrl; // changed from ProfileImageModel?
  final String? receiverProfileUrl; // changed from ProfileImageModel?
  final CallType callType;
  final CallStatus callStatus;
  final DateTime timestamp; // Renamed from startTime for consistency
  final DateTime? endTime;
  final int? duration; // in seconds
  final bool isMissed;
  final bool isIncoming;
  final bool isOutgoing;
  final bool isGroupCall; // New field to identify group calls

  CallLogsModel({
    required this.callId,
    this.callerId,
    this.receiverId,
    required this.contactId,
    required this.contactName,
    this.callerName,
    this.receiverName,
    this.callerProfileUrl, // changed from ProfileImageModel?
    this.receiverProfileUrl, // changed from ProfileImageModel?
    required this.callType,
    required this.callStatus,
    required this.timestamp,
    this.endTime,
    this.duration,
    required this.isMissed,
    required this.isIncoming,
    required this.isOutgoing,
    this.isGroupCall = false,
  });

  factory CallLogsModel.fromJson({
    required Map<String, dynamic> json,
    required String callId,
    required String currentUserId,
  }) {
    final isGroupCall = json['isGroupCall'] ?? false;

    // Fix group call logic: for group calls, check initiatorId
    final bool isIncoming;
    final bool isOutgoing;

    if (isGroupCall) {
      // For group calls, initiator = outgoing, others = incoming
      final initiatorId = json['initiatorId'] ?? json['callerId'];
      isOutgoing = initiatorId == currentUserId;
      isIncoming = !isOutgoing;
    } else {
      // For individual calls, use the original logic
      isIncoming = json['receiverId'] == currentUserId;
      isOutgoing = json['callerId'] == currentUserId;
    }

    final isMissed = json['callStatus'] == 'missed' ||
        (json['callStatus'] == 'declined' && isIncoming);

    return CallLogsModel(
      callId: callId,
      callerId: json['callerId'],
      receiverId: json['receiverId'],
      contactId: json['contactId'] ??
          (isGroupCall
              ? json['groupId']
              : (isIncoming ? json['callerId'] : json['receiverId'])),
      contactName: json['contactName'] ??
          (isGroupCall
              ? json['groupName']
              : (isIncoming ? json['callerName'] : json['receiverName'])),
      callerName: json['callerName'],
      receiverName: json['receiverName'],
      callerProfileUrl: json['callerProfileUrl'] as String?,
      receiverProfileUrl: json['receiverProfileUrl'] as String?,
      callType: CallType.fromString(json['callType'] ?? 'voice'),
      callStatus: CallStatus.fromString(json['callStatus'] ?? 'missed'),
      timestamp: DateTime.fromMillisecondsSinceEpoch(
          json['timestamp'] ?? json['startTime'] ?? 0),
      endTime: json['endTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['endTime'])
          : null,
      duration: json['duration'],
      isMissed: isMissed,
      isIncoming: isIncoming,
      isOutgoing: isOutgoing,
      isGroupCall: isGroupCall,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'callerId': callerId,
      'receiverId': receiverId,
      'contactId': contactId,
      'contactName': contactName,
      'callerName': callerName,
      'receiverName': receiverName,
      'callerProfileUrl': callerProfileUrl,
      'receiverProfileUrl': receiverProfileUrl,
      'callType': callType.toString(),
      'callStatus': callStatus.toString(),
      'timestamp': timestamp.millisecondsSinceEpoch,
      'endTime': endTime?.millisecondsSinceEpoch,
      'duration': duration,
      'isGroupCall': isGroupCall,
    };
  }

  String get displayName {
    if (isGroupCall) return contactName;
    return isIncoming
        ? (callerName ?? contactName)
        : (receiverName ?? contactName);
  }

  // Keep a helper if needed by UI in the future
  String? get displayProfileUrl {
    if (isGroupCall) {
      return null; // Groups don't have profile URLs in this context
    }
    return isIncoming ? callerProfileUrl : receiverProfileUrl;
  }

  String get statusText {
    if (isGroupCall) {
      if (isMissed) return 'Missed group call';
      if (isIncoming) return 'Incoming group call';
      if (isOutgoing) return 'Outgoing group call';
      return 'Group call';
    }

    if (isMissed) return 'Missed';
    if (isIncoming) return 'Incoming';
    if (isOutgoing) return 'Outgoing';
    return 'Unknown';
  }

  String get formattedDuration {
    if (duration == null || duration == 0) return '';
    final hours = duration! ~/ 3600;
    final minutes = (duration! % 3600) ~/ 60;
    final seconds = duration! % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }

  // Helper getter for call direction icon
  String get directionIcon {
    if (isGroupCall) return 'group';
    if (isMissed) return 'missed';
    if (isIncoming) return 'incoming';
    if (isOutgoing) return 'outgoing';
    return 'unknown';
  }
}

enum CallType {
  voice,
  video;

  static CallType fromString(String type) {
    switch (type.toLowerCase()) {
      case 'video':
        return CallType.video;
      case 'voice':
      default:
        return CallType.voice;
    }
  }

  @override
  String toString() {
    switch (this) {
      case CallType.voice:
        return 'voice';
      case CallType.video:
        return 'video';
    }
  }
}

enum CallStatus {
  calling,
  ringing,
  answered,
  ended,
  missed,
  declined,
  busy,
  failed;

  static CallStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'calling':
        return CallStatus.calling;
      case 'ringing':
        return CallStatus.ringing;
      case 'answered':
        return CallStatus.answered;
      case 'ended':
        return CallStatus.ended;
      case 'missed':
        return CallStatus.missed;
      case 'declined':
        return CallStatus.declined;
      case 'busy':
        return CallStatus.busy;
      case 'failed':
        return CallStatus.failed;
      default:
        return CallStatus.missed;
    }
  }

  @override
  String toString() {
    switch (this) {
      case CallStatus.calling:
        return 'calling';
      case CallStatus.ringing:
        return 'ringing';
      case CallStatus.answered:
        return 'answered';
      case CallStatus.ended:
        return 'ended';
      case CallStatus.missed:
        return 'missed';
      case CallStatus.declined:
        return 'declined';
      case CallStatus.busy:
        return 'busy';
      case CallStatus.failed:
        return 'failed';
    }
  }
}
