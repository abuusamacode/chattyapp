import 'dart:async';
import 'package:chattik/isolate_tasks/encryption_tasks.dart';
import 'package:chattik/app_data/service/notification_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chattik/app_data/service/database_service.dart';
import 'package:flutter/foundation.dart';
import '../../../auth/service/auth_service.dart';
import '../../../drawer/manage_contacts/model/contact_user_model.dart';
import '../model/call_logs_model.dart';

class CallService {

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _authService = AuthService();

  /// Stream to listen for incoming calls
  Stream<Map<String, dynamic>?> getIncomingCallStream() {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) return Stream.value(null);

    return DatabaseService.instance.database
        .ref('calls/incoming/$myId')
        .onValue
        .asyncMap((event) async {
      if (!event.snapshot.exists) return null;

      final callData = Map<String, dynamic>.from(event.snapshot.value as Map);

      // Extract callId and decrypt using it as identifier
      final callId = callData['callId'] ?? '';
      final decryptedJson = <String, dynamic>{};

      await Future.forEach(callData.entries, (MapEntry keyValue) async {
        final key = keyValue.key as String;
        final value = keyValue.value;
        if (value is String &&
            key != 'callStatus' &&
            key != 'callerId' &&
            key != 'receiverId' &&
            key != 'callId' &&
            key != 'callType') {
          // Decrypt encrypted fields using callId as identifier
          try {
            decryptedJson[key] = await decryptStringOffMainIsolate(
              encryptedData: value,
              identifier: callId,
            );
          } catch (e) {
            debugPrint('Error decrypting $key in incoming call: $e');
            decryptedJson[key] = "Failed to fetch";
          }
        } else {
          // Keep unencrypted fields as is
          decryptedJson[key] = value;
        }
      });

      // If decryption failed for names, fetch from Firestore as fallback
      try {
        final callerId = decryptedJson['callerId']?.toString();
        final receiverId = decryptedJson['receiverId']?.toString();

        if ((decryptedJson['callerName'] == null ||
                decryptedJson['callerName'] == 'Failed to fetch' ||
                (decryptedJson['callerName'] as String).isEmpty) &&
            callerId != null &&
            callerId.isNotEmpty) {
          final doc = await _firestore.collection('Users').doc(callerId).get();
          if (doc.exists && doc.data() != null) {
            final contact = ContactUserModel.fromJson(
                json: doc.data()!, identifier: callerId);
            decryptedJson['callerName'] = contact.name.name;
          }
        }

        if ((decryptedJson['receiverName'] == null ||
                decryptedJson['receiverName'] == 'Failed to fetch' ||
                (decryptedJson['receiverName'] as String).isEmpty) &&
            receiverId != null &&
            receiverId.isNotEmpty) {
          final doc =
              await _firestore.collection('Users').doc(receiverId).get();
          if (doc.exists && doc.data() != null) {
            final contact = ContactUserModel.fromJson(
                json: doc.data()!, identifier: receiverId);
            decryptedJson['receiverName'] = contact.name.name;
          }
        }
      } catch (e) {
        debugPrint('Error fetching fallback names for incoming call: $e');
      }

      // Sanitize placeholders for UI
      if (decryptedJson['callerName'] == 'Failed to fetch' ||
          decryptedJson['callerName'] == null) {
        decryptedJson['callerName'] = 'Unknown';
      }
      if (decryptedJson['receiverName'] == 'Failed to fetch' ||
          decryptedJson['receiverName'] == null) {
        decryptedJson['receiverName'] = 'Unknown';
      }

      return decryptedJson;
    });
  }

  /// Initiate a call
  Future<String?> initiateCall({
    required String receiverId,
    required CallType callType,
    required ContactUserModel receiverDetails,
    Function(String error)? onError,
  }) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      debugPrint(
          'initiateCall: myId=$myId, receiverId=$receiverId, callType=$callType');
      if (myId == null) {
        onError?.call("User not authenticated");
        return null;
      }

      // Get caller details
      final myDoc = await _firestore.collection('Users').doc(myId).get();
      debugPrint('initiateCall: myDoc.exists=${myDoc.exists}');
      if (!myDoc.exists) {
        onError?.call("Caller details not found");
        return null;
      }
      final myData = myDoc.data()!;
      debugPrint('initiateCall: myData=$myData');
      // Decrypt caller name and profile
      final encryptedCallerName = myData['name']?['name'] ?? '';
      String decryptedCallerName = '';
      try {
        decryptedCallerName = encryptedCallerName.isNotEmpty
            ? await decryptStringOffMainIsolate(
                encryptedData: encryptedCallerName, identifier: myId)
            : '';
      } catch (e) {
        debugPrint(
            'Error decrypting caller name: $e, data=$encryptedCallerName');
      }
      final encryptedCallerProfile = myData['profileImage']?['url'] ?? '';
      String decryptedCallerProfile = '';
      try {
        decryptedCallerProfile = encryptedCallerProfile.isNotEmpty
            ? await decryptStringOffMainIsolate(
                encryptedData: encryptedCallerProfile, identifier: myId)
            : '';
      } catch (e) {
        debugPrint(
            'Error decrypting caller profile: $e, data=$encryptedCallerProfile');
      }
      // Get receiver name directly from ContactUserModel (already decrypted)
      String decryptedReceiverName = receiverDetails.name.name;

      final callId = DatabaseService.instance.database.ref().push().key!;
      debugPrint('initiateCall: callId=$callId');

      // Store participant IDs unencrypted and other data encrypted
      final callData = {
        'callId': callId,
        'callerId': myId, // Store unencrypted for proper decryption
        'receiverId': receiverId, // Store unencrypted for proper decryption
        'callerName': await encryptStringOffMainIsolate(
          data: decryptedCallerName,
          identifier: callId,
        ),
        'receiverName': await encryptStringOffMainIsolate(
          data: decryptedReceiverName,
          identifier: callId,
        ),
        'callerProfileUrl': decryptedCallerProfile.isNotEmpty
            ? await encryptStringOffMainIsolate(
                data: decryptedCallerProfile,
                identifier: callId,
              )
            : '',
        'callType': callType.toString(),
        'callStatus': CallStatus.calling.toString(),
        'startTime': DateTime.now().millisecondsSinceEpoch,
      };
      debugPrint('initiateCall: callData=$callData');

      // Create call session
      await DatabaseService.instance.database.ref('calls/active/$callId').set(callData);
      debugPrint('initiateCall: call session created');

      // Notify receiver via Firebase Realtime Database
      await DatabaseService.instance.database.ref('calls/incoming/$receiverId').set({
        ...callData,
        'callStatus': CallStatus.ringing.toString(),
      });
      debugPrint('initiateCall: receiver notified via RTDB');

      // Send FCM notification to receiver
      try {
        await NotificationService.instance.sendCallNotification(
          receiverUid: receiverId,
          callerName:
              decryptedCallerName.isNotEmpty ? decryptedCallerName : 'Unknown',
          callId: callId,
          callType: callType.name,
          callerProfileUrl: decryptedCallerProfile,
        );
        debugPrint('initiateCall: FCM notification sent');
      } catch (e) {
        debugPrint('Error sending call notification: $e');
        // Don't fail the call if notification fails
      }

      return callId;
    } catch (e) {
      debugPrint('1-Error initiating call: $e');
      onError?.call("Failed to initiate call: $e");
      return null;
    }
  }

  /// Answer an incoming call
  Future<void> answerCall({
    required String callId,
    Function(String error)? onError,
  }) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) {
        onError?.call("User not authenticated");
        return;
      }

      // Update call status to answered only if not already terminal
      final callRef = DatabaseService.instance.database.ref('calls/active/$callId');
      final snap = await callRef.get();
      if (!snap.exists) return;
      final data = Map<String, dynamic>.from(snap.value as Map);
      final current = (data['callStatus'] as String?)?.toLowerCase() ?? '';
      if (current == 'declined' || current == 'ended' || current == 'failed') {
        // Do not overwrite terminal states
      } else {
        await callRef.update({
          'callStatus': CallStatus.answered.toString(),
          'answeredTime': DateTime.now().millisecondsSinceEpoch,
        });
      }

      // Remove from incoming calls
      await DatabaseService.instance.database.ref('calls/incoming/$myId').remove();
    } catch (e) {
      debugPrint('Error answering call: $e');
      onError?.call("Failed to answer call: $e");
    }
  }

  /// Decline an incoming call
  Future<void> declineCall({
    required String callId,
    Function(String error)? onError,
  }) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) {
        onError?.call("User not authenticated");
        return;
      }

      final callRef = DatabaseService.instance.database.ref('calls/active/$callId');
      final snap = await callRef.get();
      if (!snap.exists) return;
      final data = Map<String, dynamic>.from(snap.value as Map);
      final current = (data['callStatus'] as String?)?.toLowerCase() ?? '';

      // Only set declined if still in pre-answer states
      if (current == 'calling' || current == 'ringing') {
        await callRef.update({
          'callStatus': CallStatus.declined.toString(),
          'endTime': DateTime.now().millisecondsSinceEpoch,
        });
      } else {
        debugPrint('Ignoring decline; current status=$current');
      }

      // Remove from incoming calls
      await DatabaseService.instance.database.ref('calls/incoming/$myId').remove();

      // Add to call logs when terminal
      if (current == 'calling' || current == 'ringing') {
        await _addToCallLogs(callId);
      }
    } catch (e) {
      debugPrint('Error declining call: $e');
      onError?.call("Failed to decline call: $e");
    }
  }

  /// End an active call
  Future<void> endCall({
    required String callId,
    Function(String error)? onError,
  }) async {
    try {
      final callRef = DatabaseService.instance.database.ref('calls/active/$callId');
      final snapshot = await callRef.get();

      if (snapshot.exists) {
        final callData = Map<String, dynamic>.from(snapshot.value as Map);
        final startTime = callData['startTime'] as int? ?? 0;
        final endTime = DateTime.now().millisecondsSinceEpoch;
        final duration =
            ((endTime - startTime) / 1000).round(); // Convert to seconds

        // Update call with end time and duration
        await callRef.update({
          'callStatus': CallStatus.ended.toString(),
          'endTime': endTime,
          'duration': duration,
        });

        // Update user's call minutes in Firestore
        final myId = _authService.getCurrentUser()?.phoneNumber;
        if (myId != null && duration > 0) {
          final durationInMinutes =
              (duration / 60).ceil(); // Round up to nearest minute
          await FirebaseFirestore.instance
              .collection('Users')
              .doc(myId)
              .update({
            'callMinutes': FieldValue.increment(durationInMinutes),
          });
        }

        // Clean up incoming calls
        await DatabaseService.instance.database
            .ref('calls/incoming/${callData['callerId']}')
            .remove();
        await DatabaseService.instance.database
            .ref('calls/incoming/${callData['receiverId']}')
            .remove();

        // Add to call logs
        await _addToCallLogs(callId);
      }
    } catch (e) {
      debugPrint('Error ending call: $e');
      onError?.call("Failed to end call: $e");
    }
  }

  /// Get call status stream
  Stream<CallStatus?> getCallStatusStream(String callId) {
    return DatabaseService.instance.database
        .ref('calls/active/$callId/callStatus')
        .onValue
        .map((event) {
      if (event.snapshot.exists) {
        return CallStatus.fromString(event.snapshot.value as String);
      }
      return null;
    });
  }

  /// Stream call logs for the current user
  Stream<List<CallLogsModel>> getCallLogsStream() {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) return Stream.value([]);

    return DatabaseService.instance.database
        .ref('callLogs/$myId')
        .orderByChild('startTime')
        .onValue
        .map((event) {
      final List<CallLogsModel> callLogs = [];

      if (event.snapshot.exists) {
        final data = Map<dynamic, dynamic>.from(event.snapshot.value as Map);

        for (final entry in data.entries) {
          try {
            final callLog = CallLogsModel.fromJson(
              json: Map<String, dynamic>.from(entry.value),
              callId: entry.key,
              currentUserId: myId,
            );
            callLogs.add(callLog);
          } catch (e) {
            debugPrint('Error parsing call log: $e');
          }
        }
      }

      // Sort by start time (newest first)
      callLogs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return callLogs;
    });
  }

  /// Add call to logs
  Future<void> _addToCallLogs(String callId) async {
    try {
      final callRef = DatabaseService.instance.database.ref('calls/active/$callId');
      final snapshot = await callRef.get();

      if (snapshot.exists) {
        final callData = Map<String, dynamic>.from(snapshot.value as Map);

        // Extract unencrypted IDs and callId for decryption
        final callerId = callData['callerId'] ?? '';
        final receiverId = callData['receiverId'] ?? '';
        final callIdFromData = callData['callId'] ?? callId;

        // Decrypt encrypted fields using callId as identifier
        final decryptedCallData = <String, dynamic>{};
        for (final entry in callData.entries) {
          final key = entry.key;
          final value = entry.value;
          if (value is String &&
              key != 'callStatus' &&
              key != 'callerId' &&
              key != 'receiverId' &&
              key != 'callId' &&
              key != 'callType') {
            try {
              decryptedCallData[key] = await decryptStringOffMainIsolate(
                encryptedData: value,
                identifier: callIdFromData,
              );
            } catch (e) {
              debugPrint('Error decrypting $key in call logs: $e');
              decryptedCallData[key] = "Failed to fetch";
            }
          } else {
            // Keep unencrypted fields as is
            decryptedCallData[key] = value;
          }
        }

        final callStatus = decryptedCallData['callStatus'] ?? '';

        // Prepare caller log (outgoing) - store as plain text in user-specific logs
        final callerLog = Map<String, dynamic>.from(decryptedCallData);
        callerLog['direction'] = 'outgoing';
        callerLog['isMissed'] =
            callStatus == 'missed' || callStatus == 'declined';

        // Prepare receiver log (incoming) - store as plain text in user-specific logs
        final receiverLog = Map<String, dynamic>.from(decryptedCallData);
        receiverLog['direction'] = 'incoming';
        receiverLog['isMissed'] =
            callStatus == 'missed' || callStatus == 'declined';

        // Debug prints for diagnosis
        debugPrint('Writing caller log for $callerId/$callId');
        debugPrint('Writing receiver log for $receiverId/$callId');

        // Add to both caller and receiver logs (store as plain text in user-specific collections)
        try {
          await DatabaseService.instance.database.ref('callLogs/$callerId/$callId').set(callerLog);
        } catch (e) {
          debugPrint('Error writing caller log: $e');
        }
        try {
          await DatabaseService.instance.database
              .ref('callLogs/$receiverId/$callId')
              .set(receiverLog);
        } catch (e) {
          debugPrint('Error writing receiver log: $e');
        }

        // Remove from active calls
        await callRef.remove();
      }
    } catch (e) {
      debugPrint('Error adding to call logs: $e');
    }
  }

  /// Handle missed call
  Future<void> handleMissedCall(String callId) async {
    try {
      // Update call status to missed
      await DatabaseService.instance.database.ref('calls/active/$callId').update({
        'callStatus': CallStatus.missed.toString(),
        'endTime': DateTime.now().millisecondsSinceEpoch,
      });

      // Add to call logs
      await _addToCallLogs(callId);

      // Clean up incoming call notifications
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId != null) {
        await DatabaseService.instance.database.ref('calls/incoming/$myId').remove();
      }
    } catch (e) {
      debugPrint('Error handling missed call: $e');
    }
  }

  /// Clear all call logs
  Future<void> clearCallLogs() async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId != null) {
        await DatabaseService.instance.database.ref('callLogs/$myId').remove();
      }
    } catch (e) {
      debugPrint('Error clearing call logs: $e');
    }
  }

  /// Delete specific call log
  Future<void> deleteCallLog(String callId) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId != null) {
        await DatabaseService.instance.database.ref('callLogs/$myId/$callId').remove();
      }
    } catch (e) {
      debugPrint('Error deleting call log: $e');
    }
  }

  /// Check if user is currently in a call
  Future<bool> isUserInCall(String userId) async {
    try {
      final snapshot = await DatabaseService.instance.database.ref('calls/incoming/$userId').get();
      return snapshot.exists;
    } catch (e) {
      debugPrint('Error checking if user is in call: $e');
      return false;
    }
  }

  /// Cleanup expired calls (calls that are stuck in calling/ringing state)
  Future<void> cleanupExpiredCalls() async {
    try {
      final activeCalls = await DatabaseService.instance.database.ref('calls/active').get();
      if (!activeCalls.exists) return;

      final now = DateTime.now().millisecondsSinceEpoch;
      final expiredThreshold = 2 * 60 * 1000; // 2 minutes

      final data = Map<dynamic, dynamic>.from(activeCalls.value as Map);

      for (final entry in data.entries) {
        final callData = Map<String, dynamic>.from(entry.value);
        final startTime = callData['startTime'] ?? 0;
        final status =
            CallStatus.fromString(callData['callStatus'] ?? 'missed');

        // If call has been ringing/calling for more than 2 minutes, mark as missed
        if ((status == CallStatus.calling || status == CallStatus.ringing) &&
            (now - startTime) > expiredThreshold) {
          await handleMissedCall(entry.key);
        }
      }
    } catch (e) {
      debugPrint('Error cleaning up expired calls: $e');
    }
  }
}