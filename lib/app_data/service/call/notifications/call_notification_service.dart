// filepath: /Users/mac/astuteTech/Chattick/lib/app_data/service/call/notifications/call_notification_service.dart
import 'dart:async';
import 'dart:math';
import 'package:cloud_functions/cloud_functions.dart';
import '../../call/core/call_types.dart';
import '../../call/monitoring/call_logger.dart';

class CallNotificationService {
  static CallNotificationService? _instance;
  static CallNotificationService get instance =>
      _instance ??= CallNotificationService._();
  CallNotificationService._();

  final CallLogger _logger = CallLogger.instance;
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  /// Send a call invitation to recipients. Backend will decide platform-specific
  /// push (Android FCM data, iOS PushKit/CallKit VOIP).
  Future<bool> sendCallInvitation({
    required String callId,
    required String channelName,
    required String callerId,
    required String callerName,
    required CallType callType,
    List<String> recipientUserIds = const [],
    String? groupId,
    Map<String, dynamic> extra = const {},
  }) async {
    final payload = {
      'callId': callId,
      'channelName': channelName,
      'callerId': callerId,
      'callerName': callerName,
      'callType': callType == CallType.video ? 'video' : 'audio',
      'groupId': groupId,
      'recipientUserIds': recipientUserIds,
      'extra': extra,
    };

    const maxAttempts = 3;
    int attempt = 0;
    while (attempt < maxAttempts) {
      attempt++;
      try {
        final result =
            await _functions.httpsCallable('sendCallInvitation').call(payload);
        final ok = (result.data as Map?)?['ok'] == true;
        if (ok == true) {
          _logger.info('Call invitation sent for $callId');
          return true;
        }
        throw Exception('Backend returned not ok');
      } catch (e, stack) {
        final delay = pow(2, attempt).toInt();
        _logger.warning(
            'sendCallInvitation attempt $attempt failed: $e. Retrying in ${delay}s');
        if (attempt >= maxAttempts) {
          _logger.error(
              'sendCallInvitation failed after $attempt attempts', e, stack);
          return false;
        }
        await Future.delayed(Duration(seconds: delay));
      }
    }
    return false;
  }
}
