import 'dart:async';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import '../core/call_types.dart';
import '../core/call_state_machine.dart';
import '../monitoring/call_logger.dart';
// Use real screens
import 'package:chattik/screens/dashboard/calls/voice_call_screen.dart'
    as voice_ui;
import 'package:chattik/screens/dashboard/calls/video_call_screen.dart'
    as video_ui;
import 'package:chattik/screens/dashboard/calls/group_voice_call_screen.dart'
    as group_voice_ui;
import 'package:chattik/screens/dashboard/calls/group_video_call_screen.dart'
    as group_video_ui;
import 'package:chattik/screens/dashboard/calls/incoming_call_screen.dart'
    as incoming_ui;
import 'package:chattik/screens/dashboard/calls/model/call_logs_model.dart'
    as log_model;
import 'package:chattik/screens/dashboard/calls/model/group_call_model.dart'
    as group_model;
import 'package:chattik/app_data/service/call/util/contact_cache.dart';

/// Centralized call navigation controller
/// Prevents double-push/double-present and manages call screen lifecycle
/// Reference: https://docs.flutter.dev/ui/navigation
class CallNavigator {
  static CallNavigator? _instance;
  static CallNavigator get instance => _instance ??= CallNavigator._();
  CallNavigator._();

  GlobalKey<NavigatorState>? _navigatorKey;
  final CallLogger _logger = CallLogger.instance;

  // Track active call screens to prevent duplicates
  String? _activeCallScreenId;
  bool _isNavigating = false;
  final Set<String> _activeRoutes = {};

  void setNavigatorKey(GlobalKey<NavigatorState> key) {
    _navigatorKey = key;
  }

  NavigatorState? get _navigator => _navigatorKey?.currentState;

  /// Show call screen with idempotent presentation
  Future<void> showCallScreen(CallStateData state) async {
    if (_isNavigating || _activeCallScreenId == state.callId) {
      _logger.info('Call screen already active or navigating: ${state.callId}');
      return;
    }

    if (state.state == CallState.ended || state.state == CallState.error) {
      _logger
          .info('Skipping showCallScreen for terminal state: ${state.state}');
      return;
    }

    try {
      _isNavigating = true;
      _activeCallScreenId = state.callId;

      final navigator = _navigator;
      if (navigator == null) {
        _logger.error('Navigator not available');
        return;
      }

      await Future<void>.delayed(Duration.zero);

      // Determine screen type
      Widget screen;
      if (state.isGroupCall) {
        final group = _toGroupModel(state);
        screen = state.callType == CallType.video
            ? group_video_ui.GroupVideoCallScreen(
                groupCall: group,
                isIncoming: state.direction == CallDirection.incoming)
            : group_voice_ui.GroupVoiceCallScreen(
                groupCall: group,
                isIncoming: state.direction == CallDirection.incoming);
      } else {
        final contactDetail = await _getContactDetails(state.contactId);
        screen = state.callType == CallType.video
            ? video_ui.VideoCallScreen(
                contactDetail: contactDetail,
                isIncoming: state.direction == CallDirection.incoming,
                callId: state.callId,
              )
            : voice_ui.VoiceCallScreen(
                contactDetail: contactDetail,
                isIncoming: state.direction == CallDirection.incoming,
                callId: state.callId,
              );
      }

      // Push on top, keep back stack so we can pop to the right previous screen
      await navigator.push(
        MaterialPageRoute(
          builder: (context) => screen,
          settings: RouteSettings(name: '/call/${state.callId}'),
        ),
      );

      _activeRoutes.add('/call/${state.callId}');
      _logger.info('Navigated to call screen: ${state.callId}');
    } catch (e, stackTrace) {
      _logger.error('Error showing call screen', e, stackTrace);
    } finally {
      _isNavigating = false;
    }
  }

  /// Show incoming call screen
  Future<void> showIncomingCallScreen(CallStateData state) async {
    if (_isNavigating) {
      _logger.info('Already navigating, skipping incoming call screen');
      return;
    }

    // Avoid navigating if terminal or already in-call
    if (state.state == CallState.ended || state.state == CallState.error) {
      _logger
          .info('Skipping incoming screen for terminal state: ${state.state}');
      return;
    }

    try {
      _isNavigating = true;

      final navigator = _navigator;
      if (navigator == null) {
        _logger.error('Navigator not available for incoming call');
        return;
      }

      // Check if app is in foreground
      final context = navigator.context;
      if (!_isAppInForeground(context)) {
        _logger.info('App not in foreground, skipping custom incoming screen');
        return;
      }

      // Defer to next frame to avoid navigator lock
      await Future<void>.delayed(Duration.zero);

      // Try to provide caller photo for avatar rendering
      // OPTIMIZATION: Do not await here to ensure instant UI.
      // Check cache synchronously if possible, otherwise let the screen fetch it.
      var callerPhoto = state.callerPhoto;
      if (callerPhoto == null && state.contactId != null) {
         // Check memory cache only
         final cached = ContactCache.instance.getContactSync(state.contactId);
         callerPhoto = cached?.profileImage;
      }

      // Map CallStateData to the map structure expected by IncomingCallScreen
      final callData = <String, dynamic>{
        'callId': state.callId ?? '',
        // For incoming calls, the caller is the contact in state
        'callerId': state.contactId ?? '',
        'callerName': state.contactName ?? 'Unknown',
        // Provide caller photo for avatar rendering if available
        'callerPhotoUrl': callerPhoto,
        'callType': state.callType == CallType.video ? 'video' : 'voice',
      };

      Widget screen = incoming_ui.IncomingCallScreen(callData: callData);

      await navigator.push(
        MaterialPageRoute(
          builder: (context) => screen,
          settings: RouteSettings(name: '/incoming/${state.callId}'),
          fullscreenDialog: true,
        ),
      );

      _activeRoutes.add('/incoming/${state.callId}');
      _logger.info('Showed incoming call screen: ${state.callId}');
    } catch (e, stackTrace) {
      _logger.error('Error showing incoming call screen', e, stackTrace);
    } finally {
      _isNavigating = false;
    }
  }

  /// Show active call screen (when answering)
  Future<void> showActiveCallScreen(CallStateData state) async {
    // Remove incoming call screen first
    await _dismissIncomingCallScreen(state.callId);

    // Show active call screen
    await showCallScreen(state);
  }

  /// Dismiss all call-related screens
  Future<void> dismissCallScreens() async {
    if (_isNavigating) {
      _logger.info('Already navigating, queuing dismiss');
      await Future.delayed(const Duration(milliseconds: 200));
    }

    try {
      _isNavigating = true;

      final navigator = _navigator;
      if (navigator == null) {
        _logger.warning('Navigator not available for dismissal');
        return;
      }

      // Defer one microtask to guarantee navigator stack sync
      await Future<void>.delayed(Duration.zero);

      // Pop all call-related routes and incoming screens, return to last non-call route
      navigator.popUntil((route) {
        final name = route.settings.name ?? '';
        final isCallRoute =
            name.startsWith('/call/') || name.startsWith('/incoming/');
        if (isCallRoute) {
          _activeRoutes.remove(name);
        }
        return !isCallRoute; // stop popping when we reach a non-call route
      });

      _activeCallScreenId = null;
      _logger.info('Dismissed call screens');
    } catch (e, stackTrace) {
      _logger.error('Error dismissing call screens', e, stackTrace);
    } finally {
      _isNavigating = false;
    }
  }

  /// Dismiss specific incoming call screen
  Future<void> _dismissIncomingCallScreen(String? callId) async {
    if (callId == null) return;

    try {
      final navigator = _navigator;
      if (navigator == null) return;

      await Future<void>.delayed(Duration.zero);

      navigator.popUntil((route) {
        final name = route.settings.name ?? '';
        final isIncoming = name == '/incoming/$callId';
        if (isIncoming) {
          _activeRoutes.remove(name);
        }
        return !isIncoming; // stop when we've popped the incoming route
      });

      _logger.info('Dismissed incoming call screen: $callId');
    } catch (e, stackTrace) {
      _logger.error('Error dismissing incoming call screen', e, stackTrace);
    }
  }

  /// Show call error dialog
  Future<void> showCallError(String error) async {
    try {
      final navigator = _navigator;
      if (navigator == null) return;

      await showDialog(
        context: navigator.context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title:  Text(AppLocalizations.of(context)!.callError),
          content: Text(error),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child:  Text(AppLocalizations.of(context)!.ok),
            ),
          ],
        ),
      );
    } catch (e, stackTrace) {
      _logger.error('Error showing call error dialog', e, stackTrace);
    }
  }

  /// Check if app is in foreground
  bool _isAppInForeground(BuildContext context) {
    try {
      return WidgetsBinding.instance.lifecycleState ==
          AppLifecycleState.resumed;
    } catch (e) {
      return true; // Assume foreground if we can't determine
    }
  }

  /// Get current call screen route
  String? getCurrentCallRoute() {
    try {
      final navigator = _navigator;
      if (navigator == null) return null;

      final currentRoute = ModalRoute.of(navigator.context);
      final routeName = currentRoute?.settings.name ?? '';

      if (routeName.startsWith('/call/') ||
          routeName.startsWith('/incoming/')) {
        return routeName;
      }
    } catch (e) {
      _logger.warning('Error getting current call route: $e');
    }
    return null;
  }

  /// Check if currently showing call screen
  bool get isShowingCallScreen => _activeCallScreenId != null;

  /// Check if currently navigating
  bool get isNavigating => _isNavigating;

  // Helper to create a minimal GroupCallModel from CallStateData
  group_model.GroupCallModel _toGroupModel(CallStateData state) {
    final callStatus = _mapCallStateToLogStatus(state.state);
    return group_model.GroupCallModel(
      callId: state.callId ?? '',
      groupId: state.contactId ?? '',
      groupName: state.contactName ?? 'Group',
      callType: _mapCallType(state.callType),
      callStatus: callStatus,
      initiatorId: '',
      participants: state.participants
          .map((id) => group_model.GroupCallParticipant(
                userId: id,
                userName: id,
                status: group_model.GroupCallParticipantStatus.invited,
              ))
          .toList(),
      startTime: state.startTime ?? DateTime.now(),
      duration: state.duration,
    );
  }

  log_model.CallType _mapCallType(CallType? t) {
    if (t == CallType.video) return log_model.CallType.video;
    return log_model.CallType.voice;
  }

  log_model.CallStatus _mapCallStateToLogStatus(CallState s) {
    switch (s) {
      case CallState.dialing:
        return log_model.CallStatus.calling;
      case CallState.ringing:
        return log_model.CallStatus.ringing;
      case CallState.connecting:
        return log_model.CallStatus.calling;
      case CallState.inCall:
        return log_model.CallStatus.answered;
      case CallState.ended:
        return log_model.CallStatus.ended;
      case CallState.error:
        return log_model.CallStatus.failed;
      case CallState.reconnecting:
        return log_model.CallStatus.calling;
      case CallState.idle:
        return log_model.CallStatus.ended;
    }
  }

  Future<ContactUserModel?> _getContactDetails(String? userId) async {
    try {
      return await ContactCache.instance.getContact(userId);
    } catch (e) {
      _logger.warning('Failed to fetch contact details for $userId: $e');
      return null;
    }
  }
}
