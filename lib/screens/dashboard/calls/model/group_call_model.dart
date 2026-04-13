import 'call_logs_model.dart';

class GroupCallModel {
  final String callId;
  final String groupId;
  final String groupName;
  final CallType callType;
  final CallStatus callStatus;
  final String initiatorId;
  final List<GroupCallParticipant> participants;
  final DateTime startTime;
  final DateTime? endTime;
  final int? duration; // in seconds
  final String? agoraChannelName;
  final String? agoraToken;

  GroupCallModel({
    required this.callId,
    required this.groupId,
    required this.groupName,
    required this.callType,
    required this.callStatus,
    required this.initiatorId,
    required this.participants,
    required this.startTime,
    this.endTime,
    this.duration,
    this.agoraChannelName,
    this.agoraToken,
  });

  factory GroupCallModel.fromJson(Map<String, dynamic> json) {
    return GroupCallModel(
      callId: json['callId'] ?? '',
      groupId: json['groupId'] ?? '',
      groupName: json['groupName'] ?? '',
      callType: CallType.fromString(json['callType'] ?? 'voice'),
      callStatus: CallStatus.fromString(json['callStatus'] ?? 'calling'),
      initiatorId: json['initiatorId'] ?? '',
      participants: _parseParticipants(json['participants']),
      startTime: DateTime.fromMillisecondsSinceEpoch(json['startTime'] ?? 0),
      endTime: json['endTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['endTime'])
          : null,
      duration: json['duration'],
      agoraChannelName: json['agoraChannelName'],
      agoraToken: json['agoraToken'],
    );
  }

  /// Safely parse participants list to handle null/invalid data
  static List<GroupCallParticipant> _parseParticipants(
      dynamic participantsData) {
    try {
      if (participantsData == null) return [];

      if (participantsData is! List) return [];

      final participants = <GroupCallParticipant>[];

      for (final item in participantsData) {
        try {
          if (item != null && item is Map<String, dynamic>) {
            participants.add(GroupCallParticipant.fromJson(item));
          } else if (item != null && item is Map) {
            // Convert Map to Map<String, dynamic>
            final convertedMap = <String, dynamic>{};
            item.forEach((key, value) {
              convertedMap[key.toString()] = value;
            });
            participants.add(GroupCallParticipant.fromJson(convertedMap));
          }
        } catch (e) {
          print('Error parsing individual participant: $e');
          // Skip invalid participant data instead of crashing
          continue;
        }
      }

      return participants;
    } catch (e) {
      print('Error parsing participants list: $e');
      return [];
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'callId': callId,
      'groupId': groupId,
      'groupName': groupName,
      'callType': callType.toString(),
      'callStatus': callStatus.toString(),
      'initiatorId': initiatorId,
      'participants': participants.map((p) => p.toJson()).toList(),
      'startTime': startTime.millisecondsSinceEpoch,
      'endTime': endTime?.millisecondsSinceEpoch,
      'duration': duration,
      'agoraChannelName': agoraChannelName,
      'agoraToken': agoraToken,
    };
  }

  GroupCallModel copyWith({
    String? callId,
    String? groupId,
    String? groupName,
    CallType? callType,
    CallStatus? callStatus,
    String? initiatorId,
    List<GroupCallParticipant>? participants,
    DateTime? startTime,
    DateTime? endTime,
    int? duration,
    String? agoraChannelName,
    String? agoraToken,
  }) {
    return GroupCallModel(
      callId: callId ?? this.callId,
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      callType: callType ?? this.callType,
      callStatus: callStatus ?? this.callStatus,
      initiatorId: initiatorId ?? this.initiatorId,
      participants: participants ?? this.participants,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      agoraChannelName: agoraChannelName ?? this.agoraChannelName,
      agoraToken: agoraToken ?? this.agoraToken,
    );
  }
}

class GroupCallParticipant {
  final String userId;
  final String userName;
  final String? userProfileUrl;
  final GroupCallParticipantStatus status;
  final DateTime? joinTime;
  final DateTime? leaveTime;
  final bool isMuted;
  final bool isVideoEnabled;
  final int? agoraUid;

  GroupCallParticipant({
    required this.userId,
    required this.userName,
    this.userProfileUrl,
    required this.status,
    this.joinTime,
    this.leaveTime,
    this.isMuted = false,
    this.isVideoEnabled = true,
    this.agoraUid,
  });

  factory GroupCallParticipant.fromJson(Map<String, dynamic> json) {
    try {
      return GroupCallParticipant(
        userId: json['userId']?.toString() ?? '',
        userName: json['userName']?.toString() ?? 'Unknown User',
        userProfileUrl: json['userProfileUrl']?.toString(),
        status: GroupCallParticipantStatus.fromString(
            json['status']?.toString() ?? 'invited'),
        joinTime: json['joinTime'] != null
            ? DateTime.fromMillisecondsSinceEpoch(json['joinTime'] is int
                ? json['joinTime']
                : int.tryParse(json['joinTime'].toString()) ?? 0)
            : null,
        leaveTime: json['leaveTime'] != null
            ? DateTime.fromMillisecondsSinceEpoch(json['leaveTime'] is int
                ? json['leaveTime']
                : int.tryParse(json['leaveTime'].toString()) ?? 0)
            : null,
        isMuted: json['isMuted'] == true ||
            json['isMuted']?.toString().toLowerCase() == 'true',
        isVideoEnabled: json['isVideoEnabled'] != false &&
            json['isVideoEnabled']?.toString().toLowerCase() != 'false',
        agoraUid: json['agoraUid'] is int
            ? json['agoraUid']
            : int.tryParse(json['agoraUid']?.toString() ?? ''),
      );
    } catch (e) {
      print('Error creating GroupCallParticipant from JSON: $e');
      // Return a default participant if parsing fails completely
      return GroupCallParticipant(
        userId: json['userId']?.toString() ?? '',
        userName: 'Unknown User',
        status: GroupCallParticipantStatus.invited,
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'userProfileUrl': userProfileUrl,
      'status': status.toString(),
      'joinTime': joinTime?.millisecondsSinceEpoch,
      'leaveTime': leaveTime?.millisecondsSinceEpoch,
      'isMuted': isMuted,
      'isVideoEnabled': isVideoEnabled,
      'agoraUid': agoraUid,
    };
  }

  GroupCallParticipant copyWith({
    String? userId,
    String? userName,
    String? userProfileUrl,
    GroupCallParticipantStatus? status,
    DateTime? joinTime,
    DateTime? leaveTime,
    bool? isMuted,
    bool? isVideoEnabled,
    int? agoraUid,
  }) {
    return GroupCallParticipant(
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userProfileUrl: userProfileUrl ?? this.userProfileUrl,
      status: status ?? this.status,
      joinTime: joinTime ?? this.joinTime,
      leaveTime: leaveTime ?? this.leaveTime,
      isMuted: isMuted ?? this.isMuted,
      isVideoEnabled: isVideoEnabled ?? this.isVideoEnabled,
      agoraUid: agoraUid ?? this.agoraUid,
    );
  }
}

enum GroupCallParticipantStatus {
  invited,
  ringing,
  joined,
  declined,
  left,
  missed;

  static GroupCallParticipantStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'invited':
        return GroupCallParticipantStatus.invited;
      case 'ringing':
        return GroupCallParticipantStatus.ringing;
      case 'joined':
        return GroupCallParticipantStatus.joined;
      case 'declined':
        return GroupCallParticipantStatus.declined;
      case 'left':
        return GroupCallParticipantStatus.left;
      case 'missed':
        return GroupCallParticipantStatus.missed;
      default:
        return GroupCallParticipantStatus.invited;
    }
  }

  @override
  String toString() {
    return name;
  }
}
