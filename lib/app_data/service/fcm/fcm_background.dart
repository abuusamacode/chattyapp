import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart' as fci;
import 'package:flutter_callkit_incoming/entities/call_kit_params.dart' as fci;
import 'package:flutter_callkit_incoming/entities/notification_params.dart'
    as fci;
import 'package:uuid/uuid.dart';

/// Top-level background handler for FCM
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    // Ensure Firebase is initialized in background isolate
    await Firebase.initializeApp();

    final data = message.data;
    final type = (data['type'] ?? '').toString();
    if (type != 'call' && type != 'group_call') return;

    final originalId = (data['callId'] ?? data['channelName'] ?? '').toString();
    final uuidRegex = RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}\$');
    final kitId = originalId.isNotEmpty && uuidRegex.hasMatch(originalId)
        ? originalId
        : const Uuid().v5(
            Uuid.NAMESPACE_URL,
            originalId.isEmpty
                ? DateTime.now().millisecondsSinceEpoch.toString()
                : originalId);

    final isVideo =
        (data['callType'] ?? '').toString().toLowerCase() == 'video';
    final callerName = (data['callerName'] ??
            data['contactName'] ??
            data['groupName'] ??
            'Incoming call')
        .toString();
    final avatarUrl = (data['callerProfileUrl'] ?? '').toString();

    final params = fci.CallKitParams(
      id: kitId,
      nameCaller: callerName,
      appName: 'Chattick',
      avatar: avatarUrl,
      type: isVideo ? 1 : 0,
      duration: 60,
      textAccept: 'Accept',
      textDecline: 'Decline',
      missedCallNotification: const fci.NotificationParams(
        showNotification: true,
        isShowCallback: false,
        subtitle: 'Missed call',
        callbackText: 'Call back',
      ),
      extra: {
        ...data.map((k, v) => MapEntry(k, v.toString())),
        'originalCallId': originalId.isEmpty ? kitId : originalId,
        'kitId': kitId,
      },
    );

    await fci.FlutterCallkitIncoming.showCallkitIncoming(params);
  } catch (_) {
    // Avoid throwing in background isolate
  }
}

/// Optional compat background handler (not registered). Use enhanced handler in background_message_handler.dart
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandlerCompat(
    RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
    final data = message.data;
    final type = (data['type'] ?? '').toString();
    if (type != 'call' && type != 'group_call') return;

    final originalId = (data['callId'] ?? data['channelName'] ?? '').toString();
    final uuidRegex = RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}\$');
    final kitId = originalId.isNotEmpty && uuidRegex.hasMatch(originalId)
        ? originalId
        : const Uuid().v5(
            Uuid.NAMESPACE_URL,
            originalId.isEmpty
                ? DateTime.now().millisecondsSinceEpoch.toString()
                : originalId);

    final isVideo =
        (data['callType'] ?? '').toString().toLowerCase() == 'video';
    final callerName = (data['callerName'] ??
            data['contactName'] ??
            data['groupName'] ??
            'Incoming call')
        .toString();
    final avatarUrl = (data['callerProfileUrl'] ?? '').toString();

    final params = fci.CallKitParams(
      id: kitId,
      nameCaller: callerName,
      appName: 'Chattick',
      avatar: avatarUrl,
      type: isVideo ? 1 : 0,
      duration: 60,
      textAccept: 'Accept',
      textDecline: 'Decline',
      missedCallNotification: const fci.NotificationParams(
        showNotification: true,
        isShowCallback: false,
        subtitle: 'Missed call',
        callbackText: 'Call back',
      ),
      extra: {
        ...data.map((k, v) => MapEntry(k, v.toString())),
        'originalCallId': originalId.isEmpty ? kitId : originalId,
        'kitId': kitId,
      },
    );

    await fci.FlutterCallkitIncoming.showCallkitIncoming(params);
  } catch (_) {}
}
