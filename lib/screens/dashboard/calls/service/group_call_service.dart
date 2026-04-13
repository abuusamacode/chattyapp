import 'dart:async';
import 'package:chattik/app_data/service/encryption/strings_encryption_service.dart';
import 'package:chattik/app_data/service/notification_service.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chattik/app_data/service/database_service.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../auth/service/auth_service.dart';
import '../../../drawer/manage_groups/model/group_chat_model.dart';
import '../model/call_logs_model.dart';
import '../model/group_call_model.dart';

class GroupCallService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _authService = AuthService();
  final _uuid = Uuid();

  /// Safe type conversion helper for Firebase Realtime Database data
  Map<String, dynamic> _safeCastToMap(dynamic data) {
    if (data == null) return {};

    if (data is Map<String, dynamic>) {
      return data;
    }

    if (data is Map) {
      final result = <String, dynamic>{};
      data.forEach((key, value) {
        final stringKey = key.toString();
        if (value is Map) {
          result[stringKey] = _safeCastToMap(value);
        } else if (value is List) {
          result[stringKey] = value.map((item) {
            if (item is Map) {
              return _safeCastToMap(item);
            }
            return item;
          }).toList();
        } else {
          result[stringKey] = value;
        }
      });
      return result;
    }

    return {};
  }

  /// Stream to listen for incoming group calls
  Stream<GroupCallModel?> getIncomingGroupCallStream() {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) return Stream.value(null);

    return DatabaseService.instance.database
        .ref('groupCalls/incoming/$myId')
        .onValue
        .map((event) {
      if (event.snapshot.value == null) return null;

      // Safe type casting for Firebase Realtime Database data
      final data = _safeCastToMap(event.snapshot.value);
      return GroupCallModel.fromJson(data);
    });
  }

  /// Initiate a group call
  Future<String?> initiateGroupCall({
    required GroupChatModel groupModel,
    required CallType callType,
    Function(String error)? onError,
  }) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) {
        onError?.call("User not authenticated");
        return null;
      }

      // Check if user has permission to start calls
      final isAdmin = groupModel.groupAdmins.contains(myId);
      final canStartCall = callType == CallType.video
          ? (groupModel.permissions.allowVideoCalls == 'Everyone' ||
              (groupModel.permissions.allowVideoCalls == 'Admin' && isAdmin))
          : (groupModel.permissions.allowAudioCalls == 'Everyone' ||
              (groupModel.permissions.allowAudioCalls == 'Admin' && isAdmin));

      if (!canStartCall) {
        // log the current permissions and admin status for debugging
        AppLogger.instance.e(
            "User $myId attempted to start a ${callType.name} call. Admin status: $isAdmin, Permissions: ${groupModel.permissions.allowAudioCalls}");
        onError?.call(
            "You don't have permission to start ${callType.name} calls in this group, I am admin: $isAdmin");
        return null;
      } else {}

      final callId = _uuid.v4();
      final channelName = 'group_${groupModel.groupId}_$callId';
      final now = DateTime.now();

      // Get caller details
      final myDoc = await _firestore.collection('Users').doc(myId).get();
      if (!myDoc.exists) {
        onError?.call("User details not found");
        return null;
      }

      final myData = myDoc.data()!;

      // Extract and decrypt caller name properly
      String myName = '';
      try {
        final nameData = myData['name'];
        if (nameData is Map) {
          final encryptedName = nameData['name'] ?? '';
          myName = encryptedName.isNotEmpty
              ? StringEncryptionService.decryptData(
                  encryptedData: encryptedName,
                  identifier: myId,
                )
              : 'Unknown User';
        } else if (nameData is String) {
          myName = StringEncryptionService.decryptData(
            encryptedData: nameData,
            identifier: myId,
          );
        } else {
          myName = 'Unknown User';
        }
      } catch (e) {
        debugPrint('Error decrypting user name: $e');
        myName = 'Unknown User';
      }

      // Create participants list
      final participants = <GroupCallParticipant>[];

      // Add initiator as joined
      participants.add(GroupCallParticipant(
        userId: myId,
        userName: myName,
        status: GroupCallParticipantStatus.joined,
        joinTime: now,
      ));

      // Add other group members as invited (limit to 5 participants total)
      const int maxParticipants = 5;
      for (final member in groupModel.members) {
        if (member.phone.completePhoneNo != myId) {
          // Check if we've reached the maximum participant limit
          if (participants.length >= maxParticipants) {
            debugPrint(
                'Group call limited to $maxParticipants participants. Skipping remaining members.');
            break;
          }

          // Check if member has calls muted
          final memberSettings = groupModel.customSettings;
          final isMuted = callType == CallType.video
              ? memberSettings.muteVideoCalls
              : memberSettings.muteVoiceCalls;

          if (!isMuted) {
            // Get profile URL safely
            String? profileUrl;
            try {
              if (member.profileImage?.image != null) {
                final file = await member.profileImage!.image!;
                profileUrl =
                    file?.path; // Use local path instead of downloadUrl
              }
            } catch (e) {
              debugPrint('Error getting profile URL for member: $e');
              profileUrl = null;
            }

            participants.add(GroupCallParticipant(
              userId: member.phone.completePhoneNo,
              userName: member.name.name,
              userProfileUrl: profileUrl,
              status: GroupCallParticipantStatus.invited,
            ));
          }
        }
      }

      final groupCall = GroupCallModel(
        callId: callId,
        groupId: groupModel.groupId,
        groupName: groupModel.groupName,
        callType: callType,
        callStatus: CallStatus.calling,
        initiatorId: myId,
        participants: participants,
        startTime: now,
        agoraChannelName: channelName,
      );

      // Store group call data
      final activePath = 'groupCalls/active/$callId';
      final activeRef = DatabaseService.instance.database.ref(activePath);
      await activeRef.set(groupCall.toJson());
      // Verify write
      try {
        final verifyActive = await activeRef.get();
        debugPrint(
            '[RTDB] Wrote active call: path=$activePath exists=${verifyActive.exists}');
      } catch (verifyErr) {
        debugPrint('[RTDB] Verify active write failed: $verifyErr');
      }

      // Notify all participants via Firebase Realtime Database
      for (final participant in participants) {
        if (participant.userId != myId &&
            participant.status == GroupCallParticipantStatus.invited) {
          final incomingPath = 'groupCalls/incoming/${participant.userId}';
          final incomingRef =
              DatabaseService.instance.database.ref(incomingPath);
          await incomingRef.set(groupCall.toJson());
          // Verify write per participant
          try {
            final verifyIncoming = await incomingRef.get();
            debugPrint(
                '[RTDB] Wrote incoming: path=$incomingPath exists=${verifyIncoming.exists}');
          } catch (verifyErr) {
            debugPrint(
                '[RTDB] Verify incoming write failed for ${participant.userId}: $verifyErr');
          }
        }
      }

      // Send FCM notifications to all invited participants
      try {
        final memberPhoneNumbers = participants
            .where((p) =>
                p.userId != myId &&
                p.status == GroupCallParticipantStatus.invited)
            .map((p) => p.userId)
            .toList();

        if (memberPhoneNumbers.isNotEmpty) {
          // Send push notifications
          await NotificationService.instance.sendGroupCallNotification(
            callerUid: myId,
            groupId: groupModel.groupId,
            groupName: groupModel.groupName,
            callId: callId,
            callType: callType.name,
            memberUids: memberPhoneNumbers,
            callerName: myName.isNotEmpty ? myName : 'Unknown',
            callerProfileUrl: null, // Can be enhanced later
          );
          debugPrint(
              'Group call FCM notifications sent to ${memberPhoneNumbers.length} members');
        }
      } catch (e) {
        debugPrint('Error sending group call notifications: $e');
        // Don't fail the call if notification fails
      }

      debugPrint('Group call initiated: $callId');
      return callId;
    } on FirebaseException catch (e) {
      final msg =
          'Firebase error initiating group call: code=${e.code} message=${e.message}';
      debugPrint(msg);
      onError?.call(msg);
      return null;
    } catch (e) {
      debugPrint('Error initiating group call: $e');
      onError?.call("Failed to initiate group call: $e");
      return null;
    }
  }

  /// Join a group call
  Future<void> joinGroupCall({
    required String callId,
    Function(String error)? onError,
  }) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) {
        onError?.call("User not authenticated");
        return;
      }

      final callRef =
          DatabaseService.instance.database.ref('groupCalls/active/$callId');
      final snapshot = await callRef.get();

      if (!snapshot.exists) {
        onError?.call("Call not found");
        return;
      }

      // Safe type casting for Firebase Realtime Database data
      final callData = _safeCastToMap(snapshot.value);
      if (callData.isEmpty) {
        onError?.call("Call data not found");
        return;
      }

      final groupCall = GroupCallModel.fromJson(callData);

      // Check if call is at maximum capacity (5 participants)
      const int maxParticipants = 5;
      final currentJoinedCount = groupCall.participants
          .where((p) => p.status == GroupCallParticipantStatus.joined)
          .length;

      if (currentJoinedCount >= maxParticipants) {
        onError?.call(
            "Call has reached maximum capacity ($maxParticipants participants)");
        return;
      }

      // Update participant status
      final updatedParticipants = groupCall.participants.map((p) {
        if (p.userId == myId) {
          return p.copyWith(
            status: GroupCallParticipantStatus.joined,
            joinTime: DateTime.now(),
          );
        }
        return p;
      }).toList();

      // Check if this is the first non-initiator participant to join
      final joinedParticipants = updatedParticipants
          .where((p) => p.status == GroupCallParticipantStatus.joined)
          .toList();

      final nonInitiatorJoined = joinedParticipants
          .any((p) => p.userId != groupCall.initiatorId && p.userId == myId);

      // Prepare updates
      final updates = <String, dynamic>{
        'participants': updatedParticipants.map((p) => p.toJson()).toList(),
      };

      // If a non-initiator participant joins, change call status to answered
      if (nonInitiatorJoined && groupCall.callStatus != CallStatus.answered) {
        updates['callStatus'] = CallStatus.answered.toString();
        updates['answeredTime'] = DateTime.now().millisecondsSinceEpoch;
      }

      await callRef.update(updates);

      // Remove from incoming calls
      await DatabaseService.instance.database
          .ref('groupCalls/incoming/$myId')
          .remove();

      debugPrint('Joined group call: $callId');
    } catch (e) {
      debugPrint('Error joining group call: $e');
      onError?.call("Failed to join call: $e");
    }
  }

  /// Decline a group call
  Future<void> declineGroupCall({
    required String callId,
    Function(String error)? onError,
  }) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) {
        onError?.call("User not authenticated");
        return;
      }

      final callRef =
          DatabaseService.instance.database.ref('groupCalls/active/$callId');
      final snapshot = await callRef.get();

      if (!snapshot.exists) {
        await DatabaseService.instance.database
            .ref('groupCalls/incoming/$myId')
            .remove();
        return;
      }

      // Safe type casting for Firebase Realtime Database data
      final callData = _safeCastToMap(snapshot.value);
      if (callData.isEmpty) {
        await DatabaseService.instance.database
            .ref('groupCalls/incoming/$myId')
            .remove();
        return;
      }

      final groupCall = GroupCallModel.fromJson(callData);

      // Update participant status
      final updatedParticipants = groupCall.participants.map((p) {
        if (p.userId == myId) {
          return p.copyWith(status: GroupCallParticipantStatus.declined);
        }
        return p;
      }).toList();

      await callRef.update({
        'participants': updatedParticipants.map((p) => p.toJson()).toList(),
      });

      // Remove from incoming calls
      await DatabaseService.instance.database
          .ref('groupCalls/incoming/$myId')
          .remove();

      debugPrint('Declined group call: $callId');
    } catch (e) {
      debugPrint('Error declining group call: $e');
      onError?.call("Failed to decline call: $e");
    }
  }

  /// Leave a group call
  Future<void> leaveGroupCall({
    required String callId,
    Function(String error)? onError,
  }) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) {
        onError?.call("User not authenticated");
        return;
      }

      final callRef =
          DatabaseService.instance.database.ref('groupCalls/active/$callId');
      final snapshot = await callRef.get();

      if (!snapshot.exists) return;

      // Safe type casting for Firebase Realtime Database data
      final callData = _safeCastToMap(snapshot.value);
      if (callData.isEmpty) return;

      final groupCall = GroupCallModel.fromJson(callData);

      // Update participant status
      final updatedParticipants = groupCall.participants.map((p) {
        if (p.userId == myId) {
          return p.copyWith(
            status: GroupCallParticipantStatus.left,
            leaveTime: DateTime.now(),
          );
        }
        return p;
      }).toList();

      await callRef.update({
        'participants': updatedParticipants.map((p) => p.toJson()).toList(),
      });

      // Check if call should end (only initiator left or no one joined)
      final activeParticipants = updatedParticipants
          .where((p) => p.status == GroupCallParticipantStatus.joined)
          .toList();

      if (activeParticipants.isEmpty ||
          (activeParticipants.length == 1 && groupCall.initiatorId == myId)) {
        await endGroupCall(callId: callId);
      }

      debugPrint('Left group call: $callId');
    } catch (e) {
      debugPrint('Error leaving group call: $e');
      onError?.call("Failed to leave call: $e");
    }
  }

  /// End a group call
  Future<void> endGroupCall({
    required String callId,
    Function(String error)? onError,
  }) async {
    try {
      final callRef =
          DatabaseService.instance.database.ref('groupCalls/active/$callId');
      final snapshot = await callRef.get();

      if (!snapshot.exists) return;

      // Safe type casting for Firebase Realtime Database data
      final callData = _safeCastToMap(snapshot.value);
      if (callData.isEmpty) return;

      final groupCall = GroupCallModel.fromJson(callData);

      final endTime = DateTime.now();
      final duration = endTime.difference(groupCall.startTime).inSeconds;

      // Update call with end time and duration
      await callRef.update({
        'callStatus': CallStatus.ended.toString(),
        'endTime': endTime.millisecondsSinceEpoch,
        'duration': duration,
      });

      // Update call minutes for participants who actually joined the call
      if (duration > 0) {
        final durationInMinutes =
            (duration / 60).ceil(); // Round up to nearest minute

        for (final participant in groupCall.participants) {
          // Only count time for participants who actually joined
          if (participant.status == GroupCallParticipantStatus.joined) {
            try {
              await FirebaseFirestore.instance
                  .collection('Users')
                  .doc(participant.userId)
                  .update({
                'callMinutes': FieldValue.increment(durationInMinutes),
              });
            } catch (e) {
              debugPrint(
                  'Error updating call minutes for ${participant.userId}: $e');
            }
          }
        }
      }

      // Remove all incoming call notifications
      for (final participant in groupCall.participants) {
        await DatabaseService.instance.database
            .ref('groupCalls/incoming/${participant.userId}')
            .remove();
      }

      // Add to call logs for all participants
      await _addToGroupCallLogs(callId);

      // Move to call history after a delay
      Timer(Duration(seconds: 10), () async {
        try {
          // Get the latest call data with proper type casting
          final historySnapshot = await callRef.get();
          if (historySnapshot.exists) {
            final historyCallData = _safeCastToMap(historySnapshot.value);
            if (historyCallData.isNotEmpty) {
              await DatabaseService.instance.database
                  .ref('groupCalls/history/$callId')
                  .set(historyCallData);
            }
          }
          await callRef.remove();
        } catch (e) {
          debugPrint('Error moving call to history: $e');
          // Still try to remove the active call even if history save fails
          try {
            await callRef.remove();
          } catch (removeError) {
            debugPrint('Error removing active call: $removeError');
          }
        }
      });

      debugPrint('Group call ended: $callId');
    } catch (e) {
      debugPrint('Error ending group call: $e');
      onError?.call("Failed to end call: $e");
    }
  }

  /// Get group call status stream
  Stream<GroupCallModel?> getGroupCallStatusStream(String callId) {
    return DatabaseService.instance.database
        .ref('groupCalls/active/$callId')
        .onValue
        .map((event) {
      if (event.snapshot.value == null) return null;

      // Safe type casting for Firebase Realtime Database data
      final data = _safeCastToMap(event.snapshot.value);
      return GroupCallModel.fromJson(data);
    });
  }

  /// Update participant media state (mute/unmute, video on/off)
  Future<void> updateParticipantMediaState({
    required String callId,
    required String participantId,
    bool? isMuted,
    bool? isVideoEnabled,
    Function(String error)? onError,
  }) async {
    try {
      final callRef =
          DatabaseService.instance.database.ref('groupCalls/active/$callId');
      final snapshot = await callRef.get();

      if (!snapshot.exists) {
        onError?.call("Call not found");
        return;
      }

      // Safe type casting for Firebase Realtime Database data
      final callData = _safeCastToMap(snapshot.value);
      if (callData.isEmpty) {
        onError?.call("Call data not found");
        return;
      }

      final groupCall = GroupCallModel.fromJson(callData);

      // Update participant media state
      final updatedParticipants = groupCall.participants.map((p) {
        if (p.userId == participantId) {
          return p.copyWith(
            isMuted: isMuted ?? p.isMuted,
            isVideoEnabled: isVideoEnabled ?? p.isVideoEnabled,
          );
        }
        return p;
      }).toList();

      await callRef.update({
        'participants': updatedParticipants.map((p) => p.toJson()).toList(),
      });
    } catch (e) {
      debugPrint('Error updating participant media state: $e');
      onError?.call("Failed to update media state: $e");
    }
  }

  /// Add group call to logs
  Future<void> _addToGroupCallLogs(String callId) async {
    try {
      final callRef =
          DatabaseService.instance.database.ref('groupCalls/active/$callId');
      final snapshot = await callRef.get();

      if (!snapshot.exists) return;

      // Safe type casting for Firebase Realtime Database data
      final callData = _safeCastToMap(snapshot.value);
      if (callData.isEmpty) return;

      final groupCall = GroupCallModel.fromJson(callData);

      debugPrint(
          'Adding group call logs for ${groupCall.participants.length} participants');

      // Create call logs for each participant - store in Realtime Database like individual calls
      for (final participant in groupCall.participants) {
        try {
          // Calculate if the call was missed for this participant
          final isMissed =
              participant.status == GroupCallParticipantStatus.invited ||
                  participant.status == GroupCallParticipantStatus.ringing ||
                  participant.status == GroupCallParticipantStatus.missed;

          final isIncoming = participant.userId != groupCall.initiatorId;
          final isOutgoing = participant.userId == groupCall.initiatorId;

          // Get initiator details
          final initiator = groupCall.participants.firstWhere(
            (p) => p.userId == groupCall.initiatorId,
            orElse: () => participant, // fallback
          );

          final callLog = {
            'callId': callId,
            'contactId': groupCall.groupId,
            'contactName': groupCall.groupName,
            'callerId': groupCall.initiatorId,
            'receiverId': participant.userId,
            'callerName': initiator.userName,
            'receiverName': participant.userName,
            'callerProfileUrl': initiator.userProfileUrl ?? '',
            'receiverProfileUrl': participant.userProfileUrl ?? '',
            'callType': groupCall.callType.toString(),
            'callStatus': _getParticipantCallStatus(participant).toString(),
            'timestamp': groupCall.startTime.millisecondsSinceEpoch,
            'startTime': groupCall
                .startTime.millisecondsSinceEpoch, // For backward compatibility
            'endTime': groupCall.endTime?.millisecondsSinceEpoch,
            'duration': groupCall.duration ?? 0,
            'isGroupCall': true,
            'isIncoming': isIncoming,
            'isOutgoing': isOutgoing,
            'isMissed': isMissed,
            'direction': isIncoming ? 'incoming' : 'outgoing',
          };

          // Store in Realtime Database like individual calls
          await DatabaseService.instance.database
              .ref('callLogs/${participant.userId}/$callId')
              .set(callLog);

          debugPrint('Created call log for participant: ${participant.userId}');
        } catch (e) {
          debugPrint(
              'Error creating call log for participant ${participant.userId}: $e');
        }
      }

      debugPrint('Successfully added group call logs for call: $callId');
    } catch (e) {
      debugPrint('Error adding group call to logs: $e');
    }
  }

  /// Get call status for individual participant
  CallStatus _getParticipantCallStatus(GroupCallParticipant participant) {
    switch (participant.status) {
      case GroupCallParticipantStatus.joined:
        return CallStatus.answered;
      case GroupCallParticipantStatus.declined:
        return CallStatus.declined;
      case GroupCallParticipantStatus.left:
        return CallStatus.ended;
      case GroupCallParticipantStatus.missed:
        return CallStatus.missed;
      default:
        return CallStatus.missed;
    }
  }

  /// Clean up expired group calls
  Future<void> cleanupExpiredGroupCalls() async {
    try {
      final now = DateTime.now();
      final expiredTime = now.subtract(Duration(minutes: 30));

      final activeCallsRef =
          DatabaseService.instance.database.ref('groupCalls/active');
      final snapshot = await activeCallsRef.get();

      if (snapshot.exists) {
        // Safe type casting for Firebase Realtime Database data
        final calls = _safeCastToMap(snapshot.value);
        if (calls.isEmpty) return;

        for (final entry in calls.entries) {
          final callData = _safeCastToMap(entry.value);
          final startTime =
              DateTime.fromMillisecondsSinceEpoch(callData['startTime'] ?? 0);

          if (startTime.isBefore(expiredTime)) {
            await endGroupCall(callId: entry.key);
          }
        }
      }
    } catch (e) {
      debugPrint('Error cleaning up expired group calls: $e');
    }
  }
}
