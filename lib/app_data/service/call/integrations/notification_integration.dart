import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../core/call_types.dart';
import '../monitoring/call_logger.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';

/// Cross-platform notification integration for call system
/// Handles FCM, local notifications, and VoIP push notifications
/// Reference: https://pub.dev/packages/flutter_local_notifications
class NotificationIntegration {
  static NotificationIntegration? _instance;
  static NotificationIntegration get instance =>
      _instance ??= NotificationIntegration._();
  NotificationIntegration._();

  final CallLogger _logger = CallLogger.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  static const String _callChannelId = 'calls';
  static const String _callChannelName = 'Calls';
  static const String _msgChannelId = 'messages';
  static const String _msgChannelName = 'Messages';

  // Callbacks to integrate with CallCoordinator without circular deps
  void Function(Map<String, dynamic> payload)? onIncomingCallPayload;
  void Function(String callId)? onAnswerAction;
  void Function(String callId)? onDeclineAction;
  void Function(String callId)? onNotificationTapAction;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _logger.info('Initializing notification integration');

      await _setupLocalNotifications();
      await _setupPlatformChannels();

      _isInitialized = true;
      _logger.info('Notification integration initialized');
    } catch (e, stackTrace) {
      _logger.error('Failed to initialize notifications', e, stackTrace);
    }
  }

  Future<void> _setupLocalNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    final iosSettings = DarwinInitializationSettings(
      requestSoundPermission: false,
      requestBadgePermission: false,
      requestAlertPermission: false,
      notificationCategories: <DarwinNotificationCategory>[
        DarwinNotificationCategory(
          'CALL_CATEGORY',
          actions: <DarwinNotificationAction>[
            DarwinNotificationAction.plain(
              'answer',
              'Answer',
              options: {DarwinNotificationActionOption.foreground},
            ),
            DarwinNotificationAction.plain(
              'decline',
              'Decline',
              options: {DarwinNotificationActionOption.destructive},
            ),
          ],
          options: <DarwinNotificationCategoryOption>{
            DarwinNotificationCategoryOption.customDismissAction,
          },
        ),
      ],
    );

    final settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channel for calls (and messages) on Android
    if (Platform.isAndroid) {
      await _createAndroidNotificationChannels();
    }
  }

  Future<void> _createAndroidNotificationChannels() async {
    // Calls channel (high priority for heads-up/full-screen)
    const callsChannel = AndroidNotificationChannel(
      _callChannelId,
      _callChannelName,
      description: 'Notifications for incoming calls',
      importance: Importance.max,
      enableVibration: true,
      playSound: true,
      // Avoid referencing a raw sound resource if not bundled
      // sound: RawResourceAndroidNotificationSound('call_ringtone'),
    );

    // Messages channel (default importance)
    const messagesChannel = AndroidNotificationChannel(
      _msgChannelId,
      _msgChannelName,
      description: 'Notifications for messages',
      importance: Importance.defaultImportance,
      enableVibration: true,
      playSound: true,
    );

    final plugin = _localNotifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await plugin?.createNotificationChannel(callsChannel);
    await plugin?.createNotificationChannel(messagesChannel);
  }

  Future<void> _setupPlatformChannels() async {
    // Setup platform-specific notification handling
    if (Platform.isIOS) {
      await _setupVoIPNotifications();
    } else if (Platform.isAndroid) {
      await _setupFCMNotifications();
    }
  }

  Future<void> _setupVoIPNotifications() async {
    try {
      const channel = MethodChannel('chattick/voip_notifications');
      channel.setMethodCallHandler(_handleVoIPNotification);
    } catch (e, stackTrace) {
      _logger.error('Error setting up VoIP notifications', e, stackTrace);
    }
  }

  Future<void> _setupFCMNotifications() async {
    try {
      const channel = MethodChannel('chattick/fcm_notifications');
      channel.setMethodCallHandler(_handleFCMNotification);
    } catch (e, stackTrace) {
      _logger.error('Error setting up FCM notifications', e, stackTrace);
    }
  }

  Future<dynamic> _handleVoIPNotification(MethodCall call) async {
    switch (call.method) {
      case 'onVoIPNotificationReceived':
        final payload = Map<String, dynamic>.from(call.arguments);
        await _processIncomingCallNotification(payload);
        break;
    }
  }

  Future<dynamic> _handleFCMNotification(MethodCall call) async {
    switch (call.method) {
      case 'onFCMCallNotificationReceived':
        final payload = Map<String, dynamic>.from(call.arguments);
        await _processIncomingCallNotification(payload);
        break;
    }
  }

  /// Exposed for unit tests and external triggers
  Future<void> processIncomingCallPayload(Map<String, dynamic> payload) async {
    await _processIncomingCallNotification(payload);
  }

  Future<void> _processIncomingCallNotification(
      Map<String, dynamic> payload) async {
    try {
      _logger.info('Processing incoming call payload: $payload');
      final callId =
          payload['callId'] as String? ?? payload['channelName'] as String?;
      final contactName =
          payload['contactName'] as String? ?? payload['callerName'] as String?;
      final callType = payload['callType'] as String?;

      // Bubble up to coordinator first to handle dedup + CallKit
      if (onIncomingCallPayload != null) {
        onIncomingCallPayload!.call(payload);
        return; // Coordinator will decide UI
      }

      // Fallback: show local notification
      if (callId != null && contactName != null) {
        await showIncomingCall(
          callId: callId,
          contactName: contactName,
          callType: callType == 'video' ? CallType.video : CallType.voice,
        );
      }
    } catch (e, stackTrace) {
      _logger.error(
          'Error processing incoming call notification', e, stackTrace);
    }
  }

  /// Show incoming call notification
  Future<void> showIncomingCall({
    required String callId,
    required String contactName,
    required CallType callType,
    String? contactAvatar,
    ProfileImageModel? contactPhoto,
    Map<String, dynamic>? extra,
  }) async {
    if (!_isInitialized) return;

    try {
      _logger.info('Showing incoming call notification: $callId');

      // Resolve avatar file path if provided via ProfileImageModel
      String? avatarFilePath;
      try {
        if (contactPhoto != null) {
          avatarFilePath = await contactPhoto.downloadUrl;
        } else if (contactAvatar != null && contactAvatar.isNotEmpty) {
          // Provided string may be a remote URL; attachments require local files on iOS
          avatarFilePath = contactAvatar;
        }
      } catch (e) {
        _logger
            .warning('Failed to resolve contact avatar for notification: $e');
      }

      // Sanitize image path for iOS attachments (must be a valid local file)
      avatarFilePath = _sanitizeLocalImagePath(avatarFilePath);

      if (Platform.isAndroid) {
        await _showAndroidCallNotification(
          callId: callId,
          contactName: contactName,
          callType: callType,
          avatarFilePath: avatarFilePath,
        );
      } else if (Platform.isIOS) {
        await _showIOSCallNotification(
          callId: callId,
          contactName: contactName,
          callType: callType,
          avatarFilePath: avatarFilePath,
        );
      }
    } catch (e, stackTrace) {
      _logger.error('Error showing incoming call notification', e, stackTrace);
    }
  }

  String? _sanitizeLocalImagePath(String? path) {
    if (path == null || path.isEmpty) return null;
    // Skip remote URLs
    final lower = path.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return null;
    }
    String p = path;
    if (lower.startsWith('file://')) {
      try {
        p = Uri.parse(path).toFilePath();
      } catch (_) {}
    }
    final file = File(p);
    if (!file.existsSync()) {
      _logger
          .warning('Skipping notification image, file not found', {'path': p});
      return null;
    }
    // Allow common image types
    const exts = ['.png', '.jpg', '.jpeg', '.gif', '.heic', '.heif', '.webp'];
    final hasExt = exts.any((e) => p.toLowerCase().endsWith(e));
    if (!hasExt) {
      _logger.warning(
          'Skipping notification image, unsupported type', {'path': p});
      return null;
    }
    return p;
  }

  Future<void> _showAndroidCallNotification({
    required String callId,
    required String contactName,
    required CallType callType,
    String? avatarFilePath,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _callChannelId,
      _callChannelName,
      channelDescription: 'Incoming call notifications',
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.call,
      fullScreenIntent: true,
      autoCancel: false,
      ongoing: true,
      enableVibration: true,
      playSound: true,
      // sound: const RawResourceAndroidNotificationSound('call_ringtone'),
      largeIcon:
          avatarFilePath != null ? FilePathAndroidBitmap(avatarFilePath) : null,
      actions: const [
        AndroidNotificationAction(
          'answer',
          'Answer',
          icon: DrawableResourceAndroidBitmap('ic_call_answer'),
          showsUserInterface: true,
        ),
        AndroidNotificationAction(
          'decline',
          'Decline',
          icon: DrawableResourceAndroidBitmap('ic_call_decline'),
          cancelNotification: true,
        ),
      ],
    );

    final notificationDetails = NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      callId.hashCode,
      'Incoming ${callType.name} call',
      contactName,
      notificationDetails,
      payload: callId,
    );
  }

  Future<void> _showIOSCallNotification({
    required String callId,
    required String contactName,
    required CallType callType,
    String? avatarFilePath,
  }) async {
    final iosDetails = DarwinNotificationDetails(
      categoryIdentifier: 'CALL_CATEGORY',
      threadIdentifier: 'call_thread',
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'call_ringtone.aiff',
      interruptionLevel: InterruptionLevel.critical,
      attachments: (avatarFilePath != null)
          ? [
              // Attach only if sanitized path is valid
              DarwinNotificationAttachment(avatarFilePath),
            ]
          : null,
    );

    final notificationDetails = NotificationDetails(iOS: iosDetails);

    await _localNotifications.show(
      callId.hashCode,
      'Incoming ${callType.name} call',
      contactName,
      notificationDetails,
      payload: callId,
    );
  }

  /// Show incoming call notification (alias for showIncomingCall)
  Future<void> showIncomingCallNotification({
    required String callId,
    required String contactName,
    required CallType callType,
  }) async {
    await showIncomingCall(
      callId: callId,
      contactName: contactName,
      callType: callType,
    );
  }

  /// Clear call notification
  Future<void> clearCall(String callId) async {
    try {
      await _localNotifications.cancel(callId.hashCode);
      _logger.info('Cleared call notification: $callId');
    } catch (e, stackTrace) {
      _logger.error('Error clearing call notification', e, stackTrace);
    }
  }

  /// Clear all call notifications
  Future<void> clearAllCalls() async {
    try {
      await _localNotifications.cancelAll();
      _logger.info('Cleared all call notifications');
    } catch (e, stackTrace) {
      _logger.error('Error clearing all call notifications', e, stackTrace);
    }
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;
    final actionId = response.actionId;

    _logger.info('Notification tapped: $actionId, payload: $payload');

    if (payload != null) {
      switch (actionId) {
        case 'answer':
          _handleNotificationAnswer(payload);
          break;
        case 'decline':
          _handleNotificationDecline(payload);
          break;
        default:
          _handleNotificationTap(payload);
      }
    }
  }

  void _handleNotificationAnswer(String callId) {
    _logger.info('Notification answer action: $callId');
    onAnswerAction?.call(callId);
  }

  void _handleNotificationDecline(String callId) {
    _logger.info('Notification decline action: $callId');
    onDeclineAction?.call(callId);
  }

  void _handleNotificationTap(String callId) {
    _logger.info('Notification tap: $callId');
    onNotificationTapAction?.call(callId);
  }

  /// Show call ended notification
  Future<void> showCallEnded({
    required String callId,
    required String contactName,
    required Duration duration,
    required CallEndReason reason,
  }) async {
    if (!_isInitialized) return;

    try {
      final reasonText = _getEndReasonText(reason);
      final durationText = _formatDuration(duration);

      const androidDetails = AndroidNotificationDetails(
        'call_ended',
        'Call Ended',
        channelDescription: 'Call ended notifications',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        autoCancel: true,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentSound: false,
      );

      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _localNotifications.show(
        'call_ended_$callId'.hashCode,
        'Call $reasonText',
        '$contactName • $durationText',
        notificationDetails,
      );
    } catch (e, stackTrace) {
      _logger.error('Error showing call ended notification', e, stackTrace);
    }
  }

  String _getEndReasonText(CallEndReason reason) {
    switch (reason) {
      case CallEndReason.userHangup:
      case CallEndReason.remoteHangup:
        return 'ended';
      case CallEndReason.declined:
        return 'declined';
      case CallEndReason.missed:
        return 'missed';
      case CallEndReason.networkError:
        return 'failed';
      case CallEndReason.timeout:
        return 'timed out';
      case CallEndReason.systemError:
        return 'failed';
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;

    if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  void dispose() {
    _logger.info('NotificationIntegration disposed');
    // Local notifications plugin handles cleanup automatically
  }
}
