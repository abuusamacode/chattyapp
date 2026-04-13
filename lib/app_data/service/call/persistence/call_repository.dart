import 'dart:async';
import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import '../core/call_types.dart';
import '../core/call_state_machine.dart';
import '../monitoring/call_logger.dart';
import '../../../service/encryption/strings_encryption_service.dart';
import '../../../../screens/auth/service/auth_service.dart';
import '../../../../screens/dashboard/calls/model/call_logs_model.dart'
    hide CallType;
import 'package:uuid/uuid.dart';

/// Unified call data repository replacing CallService
/// Handles Firebase operations, encryption, and call logs
/// Reference: https://firebase.flutter.dev/docs/firestore/usage
class CallRepository {
  static CallRepository? _instance;
  static CallRepository get instance => _instance ??= CallRepository._();
  CallRepository._();

  final FirebaseDatabase _realTimeDb = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();
  final CallLogger _logger = CallLogger.instance;

  bool _isInitialized = false;
  final StreamController<Map<String, dynamic>?> _incomingCallController =
      StreamController.broadcast();
  StreamSubscription? _incomingCallSubscription;

  Stream<Map<String, dynamic>?> get incomingCallStream =>
      _incomingCallController.stream;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _logger.info('Initializing CallRepository');
      await _setupIncomingCallListener();
      _isInitialized = true;
      _logger.info('CallRepository initialized');
    } catch (e, stackTrace) {
      _logger.error('Failed to initialize CallRepository', e, stackTrace);
      rethrow;
    }
  }

  /// Setup listener for incoming calls
  Future<void> _setupIncomingCallListener() async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) return;

    _incomingCallSubscription =
        _realTimeDb.ref('calls/incoming/$myId').onValue.listen((event) {
      if (event.snapshot.exists) {
        final callData = Map<String, dynamic>.from(event.snapshot.value as Map);
        final decryptedData = _decryptCallData(callData);
        _incomingCallController.add(decryptedData);
      } else {
        _incomingCallController.add(null);
      }
    });
  }

  /// Decrypt call data using callId as identifier
  Map<String, dynamic> _decryptCallData(Map<String, dynamic> callData) {
    final callId = callData['callId'] ?? '';
    final decryptedData = <String, dynamic>{};

    callData.forEach((key, value) {
      if (value is String && _isEncryptedField(key)) {
        try {
          decryptedData[key] = StringEncryptionService.decryptData(
            encryptedData: value,
            identifier: callId,
          );
        } catch (e) {
          _logger.warning('Failed to decrypt field $key: $e');
          decryptedData[key] = "Failed to decrypt";
        }
      } else {
        decryptedData[key] = value;
      }
    });

    return decryptedData;
  }

  /// Check if field should be encrypted
  bool _isEncryptedField(String key) {
    const encryptedFields = [
      'callerName',
      'receiverName',
      'callerProfileUrl',
    ];
    return encryptedFields.contains(key);
  }

  /// Create new call session
  Future<String?> createCall({
    required String receiverId,
    required CallType callType,
    required String receiverName,
    required String callerName,
    String? callerProfileUrl,
  }) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) {
        throw CallError(
          type: CallErrorType.systemError,
          message: 'User not authenticated',
          timestamp: DateTime.now(),
        );
      }

      final callId = _generateCallId();
      _logger.info('Creating call session: $callId');

      // Encrypt sensitive data
      final callData = {
        'callId': callId,
        'callerId': myId,
        'receiverId': receiverId,
        'callerName': StringEncryptionService.encryptData(
          data: callerName,
          identifier: callId,
        ),
        'receiverName': StringEncryptionService.encryptData(
          data: receiverName,
          identifier: callId,
        ),
        'callerProfileUrl': callerProfileUrl?.isNotEmpty == true
            ? StringEncryptionService.encryptData(
                data: callerProfileUrl!,
                identifier: callId,
              )
            : '',
        'callType': callType.toString(),
        'callStatus': 'calling',
        'startTime': DateTime.now().millisecondsSinceEpoch,
      };

      // Create active call session
      await _realTimeDb.ref('calls/active/$callId').set(callData);

      // Notify receiver
      await _realTimeDb.ref('calls/incoming/$receiverId').set({
        ...callData,
        'callStatus': 'ringing',
      });

      _logger.info('Call session created successfully: $callId');
      return callId;
    } catch (e, stackTrace) {
      _logger.error('Failed to create call session', e, stackTrace);
      return null;
    }
  }

  /// Update call status
  Future<void> updateCallStatus({
    required String callId,
    required String status,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final updateData = {
        'callStatus': status,
        'lastUpdated': DateTime.now().millisecondsSinceEpoch,
        if (additionalData != null) ...additionalData,
      };

      await _realTimeDb.ref('calls/active/$callId').update(updateData);
      _logger.info('Updated call status: $callId -> $status');
    } catch (e, stackTrace) {
      _logger.error('Failed to update call status', e, stackTrace);
    }
  }

  /// Answer call
  Future<void> answerCall(String callId) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return;

      await updateCallStatus(
        callId: callId,
        status: 'answered',
        additionalData: {
          'answeredTime': DateTime.now().millisecondsSinceEpoch,
        },
      );

      // Remove from incoming calls
      await _realTimeDb.ref('calls/incoming/$myId').remove();
      _logger.info('Call answered: $callId');
    } catch (e, stackTrace) {
      _logger.error('Failed to answer call', e, stackTrace);
    }
  }

  /// Decline call
  Future<void> declineCall(String callId) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return;

      await updateCallStatus(
        callId: callId,
        status: 'declined',
        additionalData: {
          'endTime': DateTime.now().millisecondsSinceEpoch,
        },
      );

      // Remove from incoming calls
      await _realTimeDb.ref('calls/incoming/$myId').remove();

      // Add to call logs
      await _moveToCallLogs(callId);
      _logger.info('Call declined: $callId');
    } catch (e, stackTrace) {
      _logger.error('Failed to decline call', e, stackTrace);
    }
  }

  /// End active call
  Future<void> endCall(String callId) async {
    try {
      final callRef = _realTimeDb.ref('calls/active/$callId');
      final snapshot = await callRef.get();

      if (snapshot.exists) {
        final callData = Map<String, dynamic>.from(snapshot.value as Map);
        final startTime = callData['startTime'] as int? ?? 0;
        final endTime = DateTime.now().millisecondsSinceEpoch;
        final duration = ((endTime - startTime) / 1000).round();

        await updateCallStatus(
          callId: callId,
          status: 'ended',
          additionalData: {
            'endTime': endTime,
            'duration': duration,
          },
        );

        // Update user's call minutes
        await _updateUserCallMinutes(duration);

        // Clean up incoming calls
        await _cleanupIncomingCalls(callData);

        // Move to call logs
        await _moveToCallLogs(callId);
        _logger.info('Call ended: $callId, duration: ${duration}s');
      }
    } catch (e, stackTrace) {
      _logger.error('Failed to end call', e, stackTrace);
    }
  }

  /// Save call log from state data
  Future<void> saveCallLog(CallStateData stateData) async {
    try {
      if (stateData.callId == null) return;

      final callId = stateData.callId!;
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return;

      // Resolve caller/receiver ids based on direction
      final isOutgoing = stateData.direction == CallDirection.outgoing;
      final callerId = isOutgoing ? myId : stateData.contactId;
      final receiverId = isOutgoing ? stateData.contactId : myId;

      final startTimeMs = stateData.startTime?.millisecondsSinceEpoch ??
          DateTime.now().millisecondsSinceEpoch;

      final logData = {
        'callId': callId,
        'callerId': callerId,
        'receiverId': receiverId,
        'callerName': isOutgoing ? 'You' : stateData.contactName,
        'receiverName': !isOutgoing ? 'You' : stateData.contactName,
        // Do NOT store ProfileImageModel or local file paths in logs
        // 'callerProfileUrl': null,
        // 'receiverProfileUrl': null,
        'callType': stateData.callType.toString(),
        'callStatus': stateData.state.toString(),
        'direction': stateData.direction.toString(),
        'startTime': startTimeMs,
        'timestamp': startTimeMs,
        'duration': stateData.duration,
        'isMissed':
            stateData.state == CallState.ended && stateData.duration == 0,
        'isGroupCall': stateData.isGroupCall,
        if (stateData.isGroupCall) 'groupId': stateData.contactId,
        if (stateData.isGroupCall) 'groupName': stateData.contactName,
        if (!stateData.isGroupCall) 'contactId': stateData.contactId,
        if (!stateData.isGroupCall) 'contactName': stateData.contactName,
      };

      await _realTimeDb.ref('callLogs/$myId/$callId').set(logData);

      // Note: Call minutes recording for subscription enforcement
      // will be handled by the call coordinator through the subscription enforcer

      _logger.info('Saved call log: $callId');
    } catch (e, stackTrace) {
      _logger.error('Failed to save call log', e, stackTrace);
    }
  }

  /// Get call logs stream
  Stream<List<CallLogsModel>> getCallLogsStream() {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) return Stream.value([]);

    return _realTimeDb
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
            _logger.warning('Error parsing call log: $e');
          }
        }
      }

      // Sort by start time (newest first)
      callLogs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return callLogs;
    });
  }

  /// Clear all call logs
  Future<void> clearCallLogs() async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId != null) {
        await _realTimeDb.ref('callLogs/$myId').remove();
        _logger.info('Cleared all call logs');
      }
    } catch (e, stackTrace) {
      _logger.error('Failed to clear call logs', e, stackTrace);
    }
  }

  /// Delete specific call log
  Future<void> deleteCallLog(String callId) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId != null) {
        await _realTimeDb.ref('callLogs/$myId/$callId').remove();
        _logger.info('Deleted call log: $callId');
      }
    } catch (e, stackTrace) {
      _logger.error('Failed to delete call log', e, stackTrace);
    }
  }

  /// Check if user is currently in a call
  Future<bool> isUserInCall(String userId) async {
    try {
      final snapshot = await _realTimeDb.ref('calls/incoming/$userId').get();
      return snapshot.exists;
    } catch (e, stackTrace) {
      _logger.error('Failed to check if user is in call', e, stackTrace);
      return false;
    }
  }

  /// Get active call data
  Future<Map<String, dynamic>?> getActiveCallData(String callId) async {
    try {
      final snapshot = await _realTimeDb.ref('calls/active/$callId').get();
      if (snapshot.exists) {
        final callData = Map<String, dynamic>.from(snapshot.value as Map);
        return _decryptCallData(callData);
      }
      return null;
    } catch (e, stackTrace) {
      _logger.error('Failed to get active call data', e, stackTrace);
      return null;
    }
  }

  /// Cleanup expired calls
  Future<void> cleanupExpiredCalls() async {
    try {
      final activeCalls = await _realTimeDb.ref('calls/active').get();
      if (!activeCalls.exists) return;

      final now = DateTime.now().millisecondsSinceEpoch;
      const expiredThreshold = 2 * 60 * 1000; // 2 minutes

      final data = Map<dynamic, dynamic>.from(activeCalls.value as Map);

      for (final entry in data.entries) {
        final callData = Map<String, dynamic>.from(entry.value);
        final startTime = callData['startTime'] ?? 0;
        final status = callData['callStatus'] ?? 'unknown';

        if ((status == 'calling' || status == 'ringing') &&
            (now - startTime) > expiredThreshold) {
          await _handleMissedCall(entry.key);
        }
      }
    } catch (e, stackTrace) {
      _logger.error('Failed to cleanup expired calls', e, stackTrace);
    }
  }

  // Helper methods

  String _generateCallId() => const Uuid().v4();

  Future<void> _updateUserCallMinutes(int duration) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId != null && duration > 0) {
        final durationInMinutes = (duration / 60).ceil();
        await _firestore.collection('Users').doc(myId).update({
          'callMinutes': FieldValue.increment(durationInMinutes),
        });
      }
    } catch (e, stackTrace) {
      _logger.error('Failed to update user call minutes', e, stackTrace);
    }
  }

  Future<void> _cleanupIncomingCalls(Map<String, dynamic> callData) async {
    try {
      final callerId = callData['callerId'];
      final receiverId = callData['receiverId'];

      if (callerId != null) {
        await _realTimeDb.ref('calls/incoming/$callerId').remove();
      }
      if (receiverId != null) {
        await _realTimeDb.ref('calls/incoming/$receiverId').remove();
      }
    } catch (e, stackTrace) {
      _logger.error('Failed to cleanup incoming calls', e, stackTrace);
    }
  }

  Future<void> _moveToCallLogs(String callId) async {
    try {
      final callRef = _realTimeDb.ref('calls/active/$callId');
      final snapshot = await callRef.get();

      if (snapshot.exists) {
        final callData = Map<String, dynamic>.from(snapshot.value as Map);
        final decryptedData = _decryptCallData(callData);

        final callerId = decryptedData['callerId'];
        final receiverId = decryptedData['receiverId'];
        final callStatus = decryptedData['callStatus'] ?? 'ended';

        // Ensure timestamp for UI sorting
        decryptedData['timestamp'] =
            decryptedData['timestamp'] ?? decryptedData['startTime'];

        // Remove any non-serializable avatar objects that might have been added upstream
        decryptedData.remove('callerProfileUrl');
        decryptedData.remove('receiverProfileUrl');

        // Create logs for both participants
        if (callerId != null) {
          final callerLog = Map<String, dynamic>.from(decryptedData);
          callerLog['direction'] = 'outgoing';
          callerLog['isMissed'] =
              callStatus == 'missed' || callStatus == 'declined';
          await _realTimeDb.ref('callLogs/$callerId/$callId').set(callerLog);
        }

        if (receiverId != null) {
          final receiverLog = Map<String, dynamic>.from(decryptedData);
          receiverLog['direction'] = 'incoming';
          receiverLog['isMissed'] =
              callStatus == 'missed' || callStatus == 'declined';
          await _realTimeDb
              .ref('callLogs/$receiverId/$callId')
              .set(receiverLog);
        }

        // Remove from active calls
        await callRef.remove();
      }
    } catch (e, stackTrace) {
      _logger.error('Failed to move call to logs', e, stackTrace);
    }
  }

  Future<void> _handleMissedCall(String callId) async {
    try {
      await updateCallStatus(
        callId: callId,
        status: 'missed',
        additionalData: {
          'endTime': DateTime.now().millisecondsSinceEpoch,
        },
      );

      await _moveToCallLogs(callId);

      // Clean up incoming call notifications
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId != null) {
        await _realTimeDb.ref('calls/incoming/$myId').remove();
      }
    } catch (e, stackTrace) {
      _logger.error('Failed to handle missed call', e, stackTrace);
    }
  }

  void dispose() {
    _incomingCallSubscription?.cancel();
    _incomingCallController.close();
    _logger.info('CallRepository disposed');
  }
}
