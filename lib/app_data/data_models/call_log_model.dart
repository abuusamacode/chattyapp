// CallLog data model - used for business logic and Firestore
// Not stored in local database (use LocalCallLogModel for Drift storage)
class CallLog {
  int? id; // Optional ID field (not used for storage)

  late String callId;

  String? callerId;
  String? receiverId;

  late String contactId; // Individual or group ID
  String? contactName; // Individual or group name

  String? callerName;
  String? callerProfileUrl;

  String? receiverName;
  String? receiverProfileUrl;

  late CallType callType;

  late CallStatus callStatus;

  late DateTime timestamp;
  DateTime? endTime;
  int? duration; // in seconds

  late bool isGroupCall;

  late SyncStatus syncStatus;

  // Helper properties for UI logic, not stored in DB
  bool get isMissed =>
      callStatus == CallStatus.missed || callStatus == CallStatus.declined;

  bool get isIncoming => callStatus == CallStatus.incoming;

  bool get isOutgoing => callStatus == CallStatus.outgoing;

  CallLog();

  Map<String, dynamic> toJson() => {
        'callId': callId,
        'callerId': callerId,
        'receiverId': receiverId,
        'contactId': contactId,
        'contactName': contactName,
        'callerName': callerName,
        'callerProfileUrl': callerProfileUrl,
        'receiverName': receiverName,
        'receiverProfileUrl': receiverProfileUrl,
        'callType': callType.name,
        'callStatus': callStatus.name,
        'timestamp': timestamp.millisecondsSinceEpoch,
        'endTime': endTime?.millisecondsSinceEpoch,
        'duration': duration,
        'isGroupCall': isGroupCall,
      };

  factory CallLog.fromJson(Map<String, dynamic> json, String currentUserId) {
    final log = CallLog();
    log.callId = json['callId'];
    log.callerId = json['callerId'];
    log.receiverId = json['receiverId'];
    log.contactId = json['contactId'];
    log.contactName = json['contactName'];
    log.callerName = json['callerName'];
    log.callerProfileUrl = json['callerProfileUrl'];
    log.receiverName = json['receiverName'];
    log.receiverProfileUrl = json['receiverProfileUrl'];
    log.callType = CallType.values.byName(json['callType'] ?? 'voice');
    log.callStatus = CallStatus.values.byName(json['callStatus'] ?? 'missed');
    log.timestamp = DateTime.fromMillisecondsSinceEpoch(json['timestamp']);
    log.endTime = json['endTime'] != null
        ? DateTime.fromMillisecondsSinceEpoch(json['endTime'])
        : null;
    log.duration = json['duration'];
    log.isGroupCall = json['isGroupCall'] ?? false;
    log.syncStatus = SyncStatus.synced; // Data from remote is always synced
    return log;
  }
}

enum CallType { voice, video }

enum CallStatus {
  incoming,
  outgoing,
  answered,
  missed,
  declined,
  ended,
  failed,
}

enum SyncStatus {
  pending,
  synced,
  failed,
}
