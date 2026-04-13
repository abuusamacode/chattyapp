import 'dart:async';
import 'dart:io';
// import 'dart:developer'; // Removed unused import
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'call_state_machine.dart';
import 'call_types.dart';
import 'call_engine.dart';
import '../integrations/callkit_integration.dart';
import '../integrations/notification_integration.dart';
import '../media/audio_router.dart';
import '../navigation/call_navigator.dart';
import '../persistence/call_repository.dart';
import '../monitoring/call_logger.dart';
import '../media/proximity_service.dart';
import 'package:chattik/app_data/service/multi_device_sync_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/app_data/service/fcm/fcm_service.dart';
import 'package:chattik/app_data/service/notification_service.dart';
import 'package:chattik/screens/dashboard/calls/service/call_service.dart';
import 'package:chattik/screens/dashboard/calls/service/group_call_service.dart';
import 'package:chattik/screens/dashboard/calls/model/group_call_model.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:chattik/app_data/service/encryption/strings_encryption_service.dart';
import 'package:uuid/uuid.dart';
import 'package:chattik/app_data/service/subscription/subscription_enforcer.dart';
import 'package:chattik/app_data/service/analytics/analytics_integration_helper.dart';
import '../util/contact_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/widgets.dart';

/// Single orchestrator for all call operations
/// Replaces ProductionCallManager with cleaner architecture
/// Reference: https://docs.flutter.dev/platform-integration/platform-channels
class CallCoordinator {
  static CallCoordinator? _instance;
  static CallCoordinator get instance => _instance ??= CallCoordinator._();
  CallCoordinator._();

  /// Factory method for provider initialization
  factory CallCoordinator.create() => CallCoordinator.instance;

  // Core dependencies
  late final WidgetRef
      _ref; // For subscription enforcer access and other provider operations
  late final CallStateMachine _stateMachine;
  late final CallEngine _engine;
  late final CallKitIntegration _callKit;
  late final NotificationIntegration _notifications;
  late final AudioRouter _audioRouter;
  late final ProximityService _proximity;
  late final CallNavigator _navigator;
  late final CallRepository _repository;
  final CallLogger _logger = CallLogger.instance;

  bool _isInitialized = false;
  StreamSubscription? _stateSubscription;
  CallStateData? _lastState;

  // Incoming call stream subscriptions
  StreamSubscription<Map<String, dynamic>?>? _incomingCallSub;
  StreamSubscription<GroupCallModel?>? _incomingGroupCallSub;
  String? _lastIncomingCallId;
  String? _lastIncomingGroupCallId;

  // RTDB active call status subscription
  StreamSubscription<DatabaseEvent>? _activeStatusSub;
  // RTDB active group call status subscription
  StreamSubscription<DatabaseEvent>? _activeGroupStatusSub;

  // Track accepted call IDs to guard against race conditions
  final Set<String> _acceptedCallIds = <String>{};
  // Optional channel overrides (e.g., Agora channel != callId)
  final Map<String, String> _channelOverrides = <String, String>{};
  // Calls that should not dispatch invites/notifications (already handled by service)
  final Set<String> _skipInviteCalls = <String>{};

  /// Initialize coordinator with dependency injection
  Future<void> initialize({
    required WidgetRef ref,
    required GlobalKey<NavigatorState> navigatorKey,
  }) async {
    if (_isInitialized) return;

    try {
      _logger.info('Initializing CallCoordinator');

      // Initialize state machine
      _ref = ref;
      _stateMachine = _ref.read(callStateMachineProvider.notifier);

      // Initialize core services
      _engine = CallEngine.instance;
      await _engine.initialize();

      _callKit = CallKitIntegration.instance;
      await _callKit.initialize();

      _notifications = NotificationIntegration.instance;
      await _notifications.initialize();

      _audioRouter = AudioRouter.instance;
      await _audioRouter.initialize();

      // Proximity lock controller
      _proximity = ProximityService.instance;
      await _proximity.initialize();

      _navigator = CallNavigator.instance;
      _navigator.setNavigatorKey(navigatorKey);

      _repository = CallRepository.instance;
      await _repository.initialize();

      // Initialize multi-device sync service
      await MultiDeviceSyncService.instance.initialize();

      // Setup event handlers
      _setupEventHandlers();
      _setupStateListener();

      // Subscribe to incoming call streams so foreground UI is driven by RTDB
      _subscribeIncomingCallStreams();

      // CRITICAL FIX: Restore ongoing call state if app was killed/restarted
      await _restoreOngoingCallState();

      _isInitialized = true;
      _logger.info('CallCoordinator initialized successfully');
    } catch (e, stackTrace) {
      _logger.error('Failed to initialize CallCoordinator', e, stackTrace);
      rethrow;
    }
  }

  void _subscribeIncomingCallStreams() {
    // 1:1 calls
    _incomingCallSub?.cancel();
    _incomingCallSub = CallService().getIncomingCallStream().listen((data) {
      try {
        if (data == null) return;
        final callId = data['callId']?.toString();
        if (callId == null || callId.isEmpty) return;
        if (_lastIncomingCallId == callId && _stateMachine.isActive) return;
        _lastIncomingCallId = callId;

        final myId = FirebaseAuth.instance.currentUser?.phoneNumber;
        final callerId = data['callerId']?.toString();
        final receiverId = data['receiverId']?.toString();
        final contactId =
            (myId != null && myId == receiverId) ? callerId : receiverId;

        final callerName = data['callerName']?.toString() ?? 'Unknown';
        final receiverName = data['receiverName']?.toString() ?? '';
        final contactName =
            (myId != null && myId == receiverId) ? callerName : receiverName;

        final callTypeRaw = data['callType']?.toString() ?? 'voice';
        final callType =
            callTypeRaw.toLowerCase().contains('video') ? 'video' : 'voice';

        final channelName =
            (data['channelName']?.toString() ?? callId).toString();

        final payload = <String, dynamic>{
          'type': 'call',
          'callId': callId,
          'channelName': channelName,
          'callerId': callerId,
          if (contactId != null) 'contactId': contactId,
          'callerName': callerName,
          if (contactName.isNotEmpty) 'contactName': contactName,
          'callType': callType,
          if (data['callerProfileUrl'] != null)
            'callerProfileUrl': data['callerProfileUrl'].toString(),
        };

        handleIncomingCallPayload(payload);
      } catch (e, stack) {
        _logger.warning('Error handling RTDB incoming call stream', {
          'exception': e.toString(),
          'stackTrace': stack.toString(),
        });
      }
    });

    // Group calls
    _incomingGroupCallSub?.cancel();
    _incomingGroupCallSub =
        GroupCallService().getIncomingGroupCallStream().listen((gc) {
      try {
        if (gc == null) return;
        if (_lastIncomingGroupCallId == gc.callId && _stateMachine.isActive) {
          return;
        }
        _lastIncomingGroupCallId = gc.callId;

        String initiatorName = gc.participants.isNotEmpty
            ? gc.participants
                .firstWhere(
                  (p) => p.userId == gc.initiatorId,
                  orElse: () => gc.participants.first,
                )
                .userName
            : 'Group Call';

        final payload = <String, dynamic>{
          'type': 'group_call',
          'callId': gc.callId,
          'channelName': gc.agoraChannelName ?? gc.callId,
          'callType': gc.callType.toString().toLowerCase().contains('video')
              ? 'video'
              : 'voice',
          'callerId': gc.initiatorId,
          'callerName': initiatorName,
          'contactId': gc.groupId,
          'contactName': gc.groupName,
          'isGroupCall': true,
          'participants': gc.participants.map((p) => p.userId).toList(),
        };

        handleIncomingCallPayload(payload);
      } catch (e, stack) {
        _logger.warning('Error handling RTDB incoming group call stream', {
          'exception': e.toString(),
          'stackTrace': stack.toString(),
        });
      }
    });
  }

  void _startWatchingActiveStatus(String callId) {
    try {
      _activeStatusSub?.cancel();
      final db = FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: AppStrings().rtdbUrl,
      );
      _activeStatusSub =
          db.ref('calls/active/$callId/callStatus').onValue.listen((event) {
        if (!event.snapshot.exists) return;
        final status = event.snapshot.value?.toString().toLowerCase();
        _logger.info('RTDB callStatus update: $status for $callId');

        final curState = _stateMachine.value.state;
        switch (status) {
          case 'ringing':
            // Remote phone is ringing - only for outgoing calls in dialing state
            if (curState == CallState.dialing) {
              _stateMachine.handleEvent(CallEvent.remoteRinging);
            }
            break;
          case 'answered':
            // DO NOT trigger CallEvent.connect here - let _waitForConnection()
            // handle it after actual Agora connection is established.
            // Just track that the call was answered for idempotency checks.
            _acceptedCallIds.add(callId);
            _logger
                .info('Remote answered - waiting for connection establishment');
            break;
          case 'declined':
            // Only treat declined as terminal if not already connecting/inCall
            if (curState == CallState.dialing ||
                curState == CallState.ringing) {
              _stateMachine.handleEvent(CallEvent.remoteEnd);
            } else {
              _logger.info('Ignoring declined while in $curState');
            }
            break;
          case 'ended':
          case 'missed':
          case 'failed':
          case 'busy':
            _stateMachine.handleEvent(CallEvent.remoteEnd);
            break;
          default:
            break;
        }
      });
      _logger.info('Subscribed to RTDB callStatus for $callId');
    } catch (e, stack) {
      _logger.warning('Failed to subscribe callStatus', {
        'exception': e.toString(),
        'stackTrace': stack.toString(),
      });
    }
  }

  void _stopWatchingActiveStatus() {
    _activeStatusSub?.cancel();
    _activeStatusSub = null;
  }

  void _startWatchingGroupStatus(String callId) {
    try {
      _activeGroupStatusSub?.cancel();
      final db = FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: AppStrings().rtdbUrl,
      );
      _activeGroupStatusSub =
          db.ref('groupCalls/active/$callId').onValue.listen((event) {
        if (!event.snapshot.exists) return;
        final raw = event.snapshot.value;
        if (raw is! Map) return;
        final data = Map<String, dynamic>.from(raw);
        final status = (data['callStatus']?.toString() ?? '').toLowerCase();
        _logger.info('RTDB group call update: status=$status for $callId');

        final curState = _stateMachine.value.state;
        // Global call status handling
        switch (status) {
          case 'ringing':
            // Group call setup - remote initiator is waiting for participants
            if (curState == CallState.dialing) {
              _stateMachine.handleEvent(CallEvent.remoteRinging);
            }
            break;
          case 'answered':
            // DO NOT trigger CallEvent.connect here - let _waitForConnection()
            // handle it after actual Agora connection is established.
            _logger.info(
                'Group call answered - waiting for connection establishment');
            break;
          case 'ended':
          case 'failed':
            _stateMachine.handleEvent(CallEvent.remoteEnd);
            break;
          default:
            break;
        }

        // Participant-specific handling for this user
        final myId = FirebaseAuth.instance.currentUser?.phoneNumber;
        if (myId == null) return;
        try {
          final participants = (data['participants'] as List?)
                  ?.whereType<dynamic>()
                  .map((e) => e is Map
                      ? Map<String, dynamic>.from(e)
                      : <String, dynamic>{})
                  .toList() ??
              const [];
          final me = participants.firstWhere(
              (p) => (p['userId']?.toString() ?? '') == myId,
              orElse: () => <String, dynamic>{});
          if (me.isEmpty) return;
          final pStatus = (me['status']?.toString() ?? '').toLowerCase();
          _logger.info('My participant status: $pStatus for $callId');

          switch (pStatus) {
            case 'joined':
              // DO NOT trigger CallEvent.connect here either - let _waitForConnection()
              // handle the actual connection verification
              _logger.info(
                  'My status is joined - awaiting connection establishment');
              break;
            case 'declined':
            case 'missed':
              if (curState == CallState.ringing ||
                  curState == CallState.connecting) {
                _stateMachine.handleEvent(CallEvent.remoteEnd);
              }
              break;
            case 'left':
              // If we left while connected, end locally
              if (curState == CallState.inCall) {
                _stateMachine.handleEvent(CallEvent.remoteEnd);
              }
              break;
            default:
              break;
          }
        } catch (e) {
          _logger.warning('Error parsing group participants for $callId: $e');
        }
      });
      _logger.info('Subscribed to RTDB group call for $callId');
    } catch (e, stack) {
      _logger.warning('Failed to subscribe group call', {
        'exception': e.toString(),
        'stackTrace': stack.toString(),
      });
    }
  }

  void _stopWatchingGroupStatus() {
    _activeGroupStatusSub?.cancel();
    _activeGroupStatusSub = null;
  }

  /// Setup event handlers for platform integrations
  void _setupEventHandlers() {
    // CallKit events
    _callKit.onAccept = (callId) async {
      _logger.info('CallKit accept for $callId');
      _acceptedCallIds.add(callId);
      // Trigger coordinator accept immediately
      unawaited(answerCall(callId));
      // Mark connected in background to avoid blocking
      unawaited(_callKit.setConnected(callId));
    };
    _callKit.onDecline = (callId) {
      _logger.info('CallKit decline for $callId');
      declineCall(callId);
    };
    _callKit.onEnd = (callId) {
      _logger.info('CallKit end for $callId');
      // Ignore spurious end events that don't match the active call
      final current = _stateMachine.value;
      if (!_stateMachine.isActive) {
        _logger.warning('Ignoring CallKit end - no active call');
        return;
      }
      if (current.callId != callId) {
        _logger.warning('Ignoring CallKit end for non-current call: $callId', {
          'activeCallId': current.callId,
        });
        return;
      }
      // Do not immediately end while ringing; a real decline will arrive via actionCallDecline or RTDB
      if (current.state == CallState.ringing) {
        _logger.info(
            'Ignoring CallKit end during ringing; waiting for decline/RTDB');
        return;
      }
      endCall();
    };

    // Engine events
    _engine.onUserJoined = _handleUserJoined;
    _engine.onUserLeft = _handleUserLeft;
    _engine.onConnectionStateChanged = _handleConnectionStateChanged;
    _engine.onError = _handleEngineError;

    // Audio routing events
    _audioRouter.onRouteChanged = _handleAudioRouteChanged;

    // Wire notification callbacks
    _notifications.onIncomingCallPayload = handleIncomingCallPayload;
    _notifications.onAnswerAction = (callId) {
      _logger.info('Notification answer tapped for call: $callId');
      answerCall(callId);
    };
    _notifications.onDeclineAction = (callId) {
      _logger.info('Notification decline tapped for call: $callId');
      declineCall(callId);
    };
    _notifications.onNotificationTapAction = (callId) {
      _logger.info('Notification tapped for call: $callId');
      // Bring call UI to foreground depending on current state
      final state = _stateMachine.value;
      if (state.callId == callId) {
        if (state.state == CallState.ringing) {
          _navigator.showIncomingCallScreen(state);
        } else if (state.state == CallState.connecting ||
            state.state == CallState.inCall) {
          _navigator.showActiveCallScreen(state);
        }
      }
    };
  }

  /// Listen to state machine changes and coordinate actions without Riverpod listen
  void _setupStateListener() {
    _lastState = _stateMachine.value;
    _stateSubscription?.cancel();
    _stateSubscription = _stateMachine.stream.listen((current) {
      final previous = _lastState;
      _lastState = current;
      _onStateChanged(previous, current);
    });
  }

  /// Coordinate actions based on state changes
  void _onStateChanged(CallStateData? previous, CallStateData current) {
    final prevState = previous?.state ?? CallState.idle;
    final currentState = current.state;

    _logger.info('State transition: $prevState → $currentState');

    switch (currentState) {
      case CallState.dialing:
        _handleDialingState(current);
        break;
      case CallState.ringing:
        _handleRingingState(current);
        break;
      case CallState.connecting:
        _handleConnectingState(current);
        break;
      case CallState.inCall:
        _handleInCallState(current);
        break;
      case CallState.ended:
        _handleEndedState(current);
        break;
      case CallState.error:
        _handleErrorState(current);
        break;
      default:
        break;
    }
  }

  /// Initiate outgoing call
  Future<bool> initiateCall({
    required String contactId,
    required String contactName,
    required ProfileImageModel? callerPhotoUrl,
    required CallType callType,
    bool isGroupCall = false,
    List<String> participants = const [],
    // New: allow pre-created call session
    String? callIdOverride,
    String? channelNameOverride,
    bool skipNotifications = false,
  }) async {
    if (!_isInitialized) {
      _logger.warning('CallCoordinator not initialized. Ignoring initiateCall');
      return false;
    }
    if (_stateMachine.isActive) {
      _logger.warning('Cannot initiate call - another call is active');
      return false;
    }

    final callId = callIdOverride ?? _generateCallId();
    // Generate an Agora-safe channel name (letters, digits, underscores only)
    final generatedChannel = _generateAgoraChannelName(callId);
    final rawChannel = (channelNameOverride?.isNotEmpty ?? false)
        ? channelNameOverride!
        : generatedChannel;
    final effectiveChannel = _sanitizeOrGenerateChannelName(rawChannel, callId);
    _channelOverrides[callId] = effectiveChannel;

    _logger.info('Initiating call (Optimistic): $callId to $contactId');

    // 1. Optimistic State Update: Transition to dialing immediately
    final success = _stateMachine.handleEvent(CallEvent.initiate, payload: {
      'callId': callId,
      'contactId': contactId,
      'contactName': contactName,
      'callerPhoto': callerPhotoUrl,
      'callerDisplayName': contactName,
      'callType': callType,
      'isGroupCall': isGroupCall,
      'participants': participants,
    });

    if (!success) {
      _logger.error('Failed to transition to dialing state');
      return false;
    }

    // 2. Register overrides/flags immediately
    if (channelNameOverride != null && channelNameOverride.isNotEmpty) {
      _channelOverrides[callId] = effectiveChannel;
    }
    if (skipNotifications) {
      _skipInviteCalls.add(callId);
    }

    // 3. Return TRUE immediately to let UI show the call screen
    // 4. Run checks and heavy lifting in background
    _runInitiationChecks(
      callId: callId,
      callType: callType,
      isGroupCall: isGroupCall,
      participants: participants,
    );

    return true;
  }

  /// Background checks for call initiation (Permissions, Subscription, Analytics)
  Future<void> _runInitiationChecks({
    required String callId,
    required CallType callType,
    required bool isGroupCall,
    required List<String> participants,
  }) async {
    try {
      // A. Subscription Check
      bool allowed = true;
      String? reason;

      try {
        if (callType == CallType.video) {
          final videoCheck = _ref
              .read(subscriptionEnforcerProvider.notifier)
              .canStartVideoCall();
          allowed = videoCheck.allowed;
          reason = videoCheck.reason;
        } else {
          final callCheck =
              _ref.read(subscriptionEnforcerProvider.notifier).canStartCall();
          allowed = callCheck.allowed;
          reason = callCheck.reason;
        }
      } catch (e) {
        _logger.warning('Enforcer check failed, proceeding: $e');
      }

      if (!allowed) {
        _logger.info('Call blocked by enforcer (post-optimistic)');
        // Abort call
        _stateMachine.handleEvent(CallEvent.end);
        if (reason != null) {
          await _navigator.showCallError(reason);
        }
        return;
      }

      // B. Permission Check
      bool permissionsGranted = true;
      if (Platform.isIOS) {
        // iOS checks...
        MethodChannel? cameraChannel =
            Platform.isIOS ? MethodChannel('com.chattick.app/camera') : null;
        final granted =
            await cameraChannel?.invokeMethod<bool>('requestCamera');
        if (granted == false) permissionsGranted = false;

        if (permissionsGranted) {
          MethodChannel? micChannel =
              Platform.isIOS ? MethodChannel('com.chattick.app/mic') : null;
          final micGranted = await micChannel?.invokeMethod<bool>('requestMic');
          if (micGranted == false) permissionsGranted = false;
        }
      } else {
        // Android checks...
        final cameraGranted = await Permission.camera.request();
        if (!cameraGranted.isGranted) permissionsGranted = false;

        if (permissionsGranted) {
          final micGranted = await Permission.microphone.request();
          if (!micGranted.isGranted) permissionsGranted = false;
        }
      }

      if (!permissionsGranted) {
        _logger.info('Call blocked by permissions (post-optimistic)');
        _stateMachine.handleEvent(CallEvent.end);
        // Optional: Show permission error or let OS handle it
        return;
      }

      // C. Analytics
      try {
        await AnalyticsIntegrationHelper.trackCallStarted(
          callType: callType.toString().split('.').last,
          roomId: callId,
          participantCount: isGroupCall ? participants.length + 1 : 2,
        );
      } catch (_) {}
    } catch (e, stack) {
      _logger.error('Error in background initiation checks', e, stack);
      // If something catastrophic happens, end the call
      _stateMachine.handleEvent(CallEvent.end);
    }
  }

  /// Accept incoming call
  Future<bool> answerCall(String callId) async {
    try {
      if (!_isInitialized) {
        _logger.warning('CallCoordinator not initialized. Ignoring answerCall');
        return false;
      }
      final currentState = _stateMachine.value;

      // Idempotency: if already answering/connected for same call, no-op
      if (currentState.callId == callId &&
          (currentState.state == CallState.connecting ||
              currentState.state == CallState.inCall ||
              _acceptedCallIds.contains(callId))) {
        _logger.info('Ignoring duplicate accept for active call');
        return true;
      }

      if (currentState.state != CallState.ringing) {
        // Be lenient: ignore extra accepts after state moved on
        _logger.info('Ignoring accept; state=${currentState.state}');
        return true;
      }

      _logger.info('Accepting call: ${currentState.callId}');
      // Enforce subscription limits for video calls on answer
      try {
        if (currentState.callType == CallType.video) {
          final videoCheck = _ref
              .read(subscriptionEnforcerProvider.notifier)
              .canStartVideoCall();
          if (!videoCheck.allowed) {
            _logger.info('Answer blocked by video enforcer');
            await _navigator.showCallError(
                videoCheck.reason ?? 'Video call minutes exhausted.');
            return false;
          }
        } else {
          final callCheck =
              _ref.read(subscriptionEnforcerProvider.notifier).canStartCall();
          if (!callCheck.allowed) {
            _logger.info('Answer blocked by enforcer');
            await _navigator
                .showCallError(callCheck.reason ?? 'Call minutes exhausted.');
            return false;
          }
        }
      } catch (e) {
        _logger.warning('Enforcer check failed on answer, proceeding: $e');
      }
      _acceptedCallIds.add(callId);

      final ok = _stateMachine.handleEvent(CallEvent.answer);
      if (ok && currentState.callId != null) {
        final isGroup = currentState.isGroupCall;
        final action = isGroup ? 'group_call_answered' : 'call_answered';
        // Publish multi-device sync event
        unawaited(MultiDeviceSyncService.instance.publishCallStateChange(
          callId: currentState.callId!,
          action: action,
          additionalData: {
            'answeredByUserId': FirebaseAuth.instance.currentUser?.phoneNumber,
          },
        ));

        // Update RTDB state so the other party sees real-time changes
        try {
          if (isGroup) {
            await GroupCallService()
                .joinGroupCall(callId: currentState.callId!);
          } else {
            await CallService().answerCall(callId: currentState.callId!);
          }
        } catch (e, stack) {
          _logger.warning('Failed to update RTDB on answer', {
            'exception': e.toString(),
            'stackTrace': stack.toString(),
          });
        }
      }
      return ok;
    } catch (e, stackTrace) {
      _logger.error('Error accepting call', e, stackTrace);
      return false;
    }
  }

  /// Decline incoming call
  Future<bool> declineCall(String callId) async {
    try {
      if (!_isInitialized) {
        _logger
            .warning('CallCoordinator not initialized. Ignoring declineCall');
        return false;
      }
      final currentState = _stateMachine.value;

      // Idempotency: if call already moved on, ignore quietly
      if (currentState.callId == callId &&
          (currentState.state == CallState.connecting ||
              currentState.state == CallState.inCall ||
              currentState.state == CallState.ended)) {
        _logger.info('Ignoring duplicate decline for call that moved on');
        return true;
      }

      if (currentState.state != CallState.ringing) {
        // Be lenient: ignore extra declines after state moved on
        _logger.info('Ignoring decline; state=${currentState.state}');
        return true;
      }

      _logger.info('Declining call: ${currentState.callId}');

      final ok = _stateMachine.handleEvent(CallEvent.decline);
      if (ok && currentState.callId != null) {
        final isGroup = currentState.isGroupCall;
        final action = isGroup ? 'group_call_declined' : 'call_declined';
        // Publish multi-device sync event
        unawaited(MultiDeviceSyncService.instance.publishCallStateChange(
          callId: currentState.callId!,
          action: action,
          additionalData: {
            'declinedByUserId': FirebaseAuth.instance.currentUser?.phoneNumber,
          },
        ));

        // Update RTDB state
        try {
          if (isGroup) {
            await GroupCallService()
                .declineGroupCall(callId: currentState.callId!);
          } else {
            await CallService().declineCall(callId: currentState.callId!);
          }
        } catch (e, stack) {
          _logger.warning('Failed to update RTDB on decline', {
            'exception': e.toString(),
            'stackTrace': stack.toString(),
          });
        }
      }
      return ok;
    } catch (e, stackTrace) {
      _logger.error('Error declining call', e, stackTrace);
      return false;
    }
  }

  /// End active call
  Future<bool> endCall() async {
    try {
      if (!_isInitialized) {
        _logger.warning('CallCoordinator not initialized. Ignoring endCall');
        return false;
      }
      final currentState = _stateMachine.value;
      if (!_stateMachine.isActive) {
        _logger.warning('No active call to end');
        // if call screen is open, close it

        _navigator.dismissCallScreens();

        return false;
      }

      _logger.info('Ending call: ${currentState.callId}');

      final ok = _stateMachine.handleEvent(CallEvent.end);
      if (ok && currentState.callId != null) {
        // Track call ended analytics before state changes
        try {
          await AnalyticsIntegrationHelper.trackCallEnded(
            callType:
                currentState.callType?.toString().split('.').last ?? 'unknown',
            roomId: currentState.callId!,
            durationSeconds: 0, // We don't have start time in this context
            endReason: 'user_ended',
          );
        } catch (e) {
          // Don't fail call end if analytics fails
          _logger.warning('Analytics tracking failed for call end: $e');
        }

        // Publish multi-device sync event
        unawaited(MultiDeviceSyncService.instance.publishCallStateChange(
          callId: currentState.callId!,
          action: 'call_ended',
        ));

        // Update RTDB state
        try {
          if (currentState.isGroupCall) {
            await GroupCallService().leaveGroupCall(
              callId: currentState.callId!,
            );
          } else {
            await CallService().endCall(callId: currentState.callId!);
          }
        } catch (e, stack) {
          _logger.warning('Failed to update RTDB on end', {
            'exception': e.toString(),
            'stackTrace': stack.toString(),
          });
        }
      }
      return ok;
    } catch (e, stackTrace) {
      _logger.error('Error ending call', e, stackTrace);
      return false;
    }
  }

  // State handlers
  void _handleDialingState(CallStateData state) async {
    try {
      // Start CallKit outgoing call
      await _callKit.startOutgoing(
        callId: state.callId!,
        calleeName: state.contactName ?? 'Unknown',
        callType: state.callType!,
        avatar:
            null, // Avoid passing local file path; CallKit prefers remote URLs
      );

      // Start watching RTDB status for this call type
      if (state.isGroupCall) {
        _startWatchingGroupStatus(state.callId!);
      } else {
        _startWatchingActiveStatus(state.callId!);
      }

      // Send call invitation signaling to callee(s) unless suppressed
      if (!_skipInviteCalls.contains(state.callId)) {
        unawaited(_dispatchOutgoingInvitation(state));
      } else {
        _logger.info('Skipping invite dispatch for ${state.callId}');
      }

      // Immediately mark media as ready so UI can show local preview while the
      // actual join proceeds in the connecting state handler
      _stateMachine.handleEvent(CallEvent.mediaReady);

      // Navigate to call screen
      await _navigator.showCallScreen(state);

      // Set connecting timeout
      _setConnectionTimeout(state.callId!);
    } catch (e, stackTrace) {
      _logger.error('Error handling dialing state', e, stackTrace);
      _stateMachine
          .handleEvent(CallEvent.error, payload: {'error': e.toString()});
    }
  }

  void _handleRingingState(CallStateData state) async {
    try {
      // Prefer remote avatar URL if provided via metadata
      String? avatarUrl;
      try {
        final meta = state.callerMetadata;
        if (meta != null) {
          if (meta['avatarUrl'] is String) {
            avatarUrl = meta['avatarUrl'] as String;
          } else if (meta['callerProfileUrl'] is String) {
            avatarUrl = meta['callerProfileUrl'] as String;
          }
        }
      } catch (_) {}

      // Watch RTDB status to react
      if (state.isGroupCall) {
        _startWatchingGroupStatus(state.callId!);
      } else {
        _startWatchingActiveStatus(state.callId!);
      }

      // Show CallKit/ConnectionService incoming call
      await _callKit.showIncoming(
        callId: state.callId!,
        callerName: state.contactName ?? 'Unknown',
        callType: state.callType!,
        avatar: avatarUrl, // remote URL ok for CallKit/ConnectionService
      );

      // If state changed meanwhile (e.g., caller hung up), stop here
      final currentAfterKit = _stateMachine.value;
      if (currentAfterKit.callId != state.callId ||
          currentAfterKit.state != CallState.ringing) {
        _logger.info('Skipping in-app notification/UI; state moved', {
          'forCall': state.callId,
          'currentState': currentAfterKit.state.toString(),
        });
        return;
      }

      // Try to resolve caller photo if not already present
      ProfileImageModel? photo = state.callerPhoto;
      if (photo == null && state.contactId != null) {
        try {
          final doc = await FirebaseFirestore.instance
              .collection('Users')
              .doc(state.contactId)
              .get();
          if (doc.exists && doc.data() != null) {
            final contact = ContactUserModel.fromJson(
              json: doc.data()!,
              identifier: state.contactId!,
            );
            photo = contact.profileImage;
          }
        } catch (e) {
          _logger.warning('Failed to fetch caller photo for notification: $e');
        }
      }

      // Guard again before showing notification
      final currentBeforeNotif = _stateMachine.value;
      if (currentBeforeNotif.callId != state.callId ||
          currentBeforeNotif.state != CallState.ringing) {
        _logger.info('Skipping notification; state moved', {
          'forCall': state.callId,
          'currentState': currentBeforeNotif.state.toString(),
        });
        return;
      }

      // Show notification fallback (supply either avatarUrl or ProfileImageModel)
      await _notifications.showIncomingCall(
        callId: state.callId!,
        contactName: state.contactName!,
        callType: state.callType!,
        contactAvatar: avatarUrl,
        contactPhoto: photo,
      );

      // Guard again before navigating to incoming UI
      final currentBeforeUi = _stateMachine.value;
      if (currentBeforeUi.callId != state.callId ||
          currentBeforeUi.state != CallState.ringing) {
        _logger.info('Skipping incoming call screen; state moved', {
          'forCall': state.callId,
          'currentState': currentBeforeUi.state.toString(),
        });
        return;
      }

      // Navigate to incoming call screen if app is foreground
      await _navigator.showIncomingCallScreen(state);

      // Set ring timeout
      _setRingTimeout(state.callId!);
    } catch (e, stackTrace) {
      _logger.error('Error handling ringing state', e, stackTrace);
      _stateMachine
          .handleEvent(CallEvent.error, payload: {'error': e.toString()});
    }
  }

  void _handleConnectingState(CallStateData state) async {
    try {
      // Update CallKit as connected ASAP to avoid timeout
      await _callKit.setConnected(state.callId!);

      // Clear any ringing notification now that we're connecting
      await _notifications.clearCall(state.callId!);

      // Navigate to call screen for incoming calls
      // The incoming screen will auto-dismiss itself via state listener
      if (state.direction == CallDirection.incoming) {
        await _navigator.showCallScreen(state);
      }

      // Configure audio routing
      await _audioRouter.setOptimalRoute(state.callType!);

      // Enable/disable proximity based on current audio route
      try {
        await _proximity.onCallStarted(
          state.callType!,
          _audioRouter.currentRoute,
        );
      } catch (e) {
        _logger.warning('Proximity onCallStarted failed: $e');
      }

      // Join media channel if not already joined
      if (!_engine.isJoined) {
        String channelToJoin = _channelOverrides[state.callId] ??
            _generateAgoraChannelName(state.callId!);
        // Final guard: sanitize suspicious values coming from payloads
        if (channelToJoin.trim().isEmpty ||
            channelToJoin.toLowerCase() == 'failed to fetch') {
          channelToJoin = _generateAgoraChannelName(state.callId!);
        }
        await _engine.joinChannel(
          channelId: channelToJoin,
          callType: state.callType!,
          uid: _computeAgoraUidForCurrentUser(),
        );
      }

      // Wait for connection establishment
      _waitForConnection(state.callId!);
    } catch (e, stackTrace) {
      _logger.error('Error handling connecting state', e, stackTrace);
      _stateMachine
          .handleEvent(CallEvent.error, payload: {'error': e.toString()});
    }
  }

  void _handleInCallState(CallStateData state) async {
    try {
      // Update CallKit call connected
      await _callKit.setConnected(state.callId!);

      // Navigate to active call screen
      await _navigator.showActiveCallScreen(state);

      // Start call metrics collection
      _startCallMetrics(state);
    } catch (e, stackTrace) {
      _logger.error('Error handling in-call state', e, stackTrace);
    }
  }

  void _handleEndedState(CallStateData state) async {
    try {
      // End CallKit call
      await _callKit.endCall(state.callId!);

      // Leave media channel
      await _engine.leaveChannel();

      // Clear notifications
      await _notifications.clearCall(state.callId!);

      // CRITICAL FIX: Clear persisted ongoing call state
      await _clearOngoingCallState(state.callId!);

      // Stop RTDB watchers
      _stopWatchingActiveStatus();
      _stopWatchingGroupStatus();
      _acceptedCallIds.remove(state.callId);
      _skipInviteCalls.remove(state.callId);
      _channelOverrides.remove(state.callId);

      // Save call log
      await _repository.saveCallLog(state);

      // Record call minutes for subscription enforcement
      if (state.duration > 0) {
        try {
          final durationMinutes = (state.duration / 60).ceil();
          final isVideo = state.callType == CallType.video;

          // Import subscription enforcer to record minutes
          if (_isInitialized) {
            final enforcer = _ref.read(subscriptionEnforcerProvider.notifier);
            await enforcer.recordCallEnd(
              durationMinutes: durationMinutes,
              isVideo: isVideo,
            );
            _logger.info(
                'Recorded call minutes: $durationMinutes${isVideo ? ' (video)' : ' (audio)'}');
          }
        } catch (e) {
          _logger.warning('Failed to record call minutes for subscription: $e');
        }
      }

      // Navigate away from call screens
      await _navigator.dismissCallScreens();

      // Reset state machine
      _stateMachine.reset();

      // Cleanup timers
      _cleanupCall(state.callId!);

      // Ensure proximity disabled
      try {
        await _proximity.onCallEnded();
      } catch (e) {
        _logger.warning('Proximity onCallEnded failed: $e');
      }
    } catch (e, stackTrace) {
      _logger.error('Error handling ended state', e, stackTrace);
    }
  }

  void _handleErrorState(CallStateData state) async {
    try {
      _logger.error('Call error: ${state.error}');

      // End any active integrations
      if (state.callId != null) {
        await _callKit.endCall(state.callId!);
        await _engine.leaveChannel();
        await _notifications.clearCall(state.callId!);
      }

      _acceptedCallIds.remove(state.callId);

      // Show error to user
      await _navigator.showCallError(state.error!);

      // Navigate away from call screens
      await _navigator.dismissCallScreens();

      // Reset after delay
      Timer(const Duration(seconds: 3), () => _stateMachine.reset());

      // Ensure proximity disabled
      try {
        await _proximity.onCallEnded();
      } catch (e) {
        _logger.warning('Proximity onCallEnded (error state) failed: $e');
      }
    } catch (e, stackTrace) {
      _logger.error('Error handling error state', e, stackTrace);
    }
  }

  // Engine event handlers
  void _handleUserJoined(String userId) {
    _logger.info('User joined: $userId');
    // Do NOT trigger CallEvent.connect here - let _waitForConnection()
    // handle the connection transition after verifying both connection and user presence
  }

  void _handleUserLeft(String userId) {
    _logger.info('User left: $userId');
    // Handle participant leaving
  }

  void _handleConnectionStateChanged(String state) {
    _logger.info('Connection state changed: $state');
    final s = state.toLowerCase();
    if (s.contains('connectionstateconnected') ||
        s.contains('connectionstatereconnected')) {
      // Do NOT trigger CallEvent.connect here - let _waitForConnection()
      // handle the connection transition after verifying both connection and user presence
      return;
    }
    if (s.contains('connectionstatedisconnected') ||
        s.contains('connectionstatefailed') ||
        s.contains('connectionstateaborted')) {
      _stateMachine.handleEvent(CallEvent.networkLost);
      return;
    }
    // keep connecting on reconnecting
  }

  void _handleEngineError(String error) {
    _logger.error('Engine error: $error');
    _stateMachine.handleEvent(CallEvent.error, payload: {'error': error});
  }

  void _handleAudioRouteChanged(AudioRoute route) {
    _logger.info('Audio route changed: $route');
    // Update proximity based on new route when in a call-related state
    final st = _stateMachine.value;
    final active = {
      CallState.connecting,
      CallState.inCall,
      CallState.dialing,
      CallState.ringing,
    };
    if (active.contains(st.state) && st.callType != null) {
      // Fire and forget; platform channel may be missing on some platforms
      unawaited(_proximity.updateForRoute(route, st.callType!));
    }
  }

  /// Handle incoming call payload from notifications/FCM/VoIP
  /// CRITICAL FIX: Made async to fetch complete contact data before processing
  Future<void> handleIncomingCallPayload(Map<String, dynamic> payload) async {
    try {
      _logger.info('Handling incoming call payload: $payload');
      final callId = (payload['callId'] ?? payload['channelName'])?.toString();
      final contactName =
          (payload['contactName'] ?? payload['callerName'])?.toString() ??
              'Unknown';
      final contactId =
          (payload['contactId'] ?? payload['callerId'])?.toString();
      final callTypeStr = (payload['callType'] ?? payload['type'])?.toString();

      // Attempt to extract caller photo from multiple possible fields
      // Prefer a ProfileImageModel if payload already contains it
      ProfileImageModel? callerPhoto;
      final dynamic providedPhoto = payload['callerPhoto'];
      if (providedPhoto is ProfileImageModel) {
        callerPhoto = providedPhoto;
      } else {
        // Fallback: capture a remote avatar URL string if available
        final dynamic photoUrl = payload['callerProfileUrl'];
        if (photoUrl is ProfileImageModel) {
          callerPhoto = photoUrl;
        }
      }

      // Structured log: payload parse result
      _logger.info('Incoming payload parsed', {
        'callId': callId,
        'contactName': contactName,
        'contactId': contactId,
        'callType': callTypeStr,
        'hasCallerPhoto': callerPhoto != null,
        'hasAvatarUrl': payload['callerProfileUrl'] != null,
      });

      if (callId == null) {
        _logger.warning('Invalid incoming call payload, missing callId');
        return;
      }

      // If there is already an active call with same id, ignore duplicate
      final current = _stateMachine.value;
      if (current.callId == callId && _stateMachine.isActive) {
        _logger.info('Duplicate incoming payload for active call, ignoring');
        return;
      }

      final callType = (callTypeStr?.toLowerCase().contains('video') ?? false)
          ? CallType.video
          : CallType.voice;

      // Register channel override if provided, but sanitize invalid values
      if (payload['channelName'] is String) {
        final rawChannel = payload['channelName'] as String;
        final sanitized = _sanitizeOrGenerateChannelName(rawChannel, callId);
        _channelOverrides[callId] = sanitized;
      }

      // CRITICAL FIX: Fetch complete contact data before transitioning to ringing
      // This ensures we have proper names instead of phone numbers
      String finalContactName = contactName;
      ProfileImageModel? finalCallerPhoto = callerPhoto;

      if (contactId != null) {
        try {
          // Use ContactCache which now checks local DB first, then Firebase
          final contact = await ContactCache.instance.getContact(contactId);
          if (contact != null) {
            // Use complete name from contact (respects privacy)
            final displayName = contact.name.privacy != PrivacyLevel.private
                ? contact.name.name
                : '@${contact.username}';

            // Only update if we have a proper name (not phone number)
            if (displayName.isNotEmpty && displayName != contactId) {
              finalContactName = displayName;
            }

            // Update photo if available
            if (contact.profileImage != null) {
              finalCallerPhoto = contact.profileImage;
            }

            _logger.info('Enhanced contact data for incoming call', {
              'contactId': contactId,
              'name': finalContactName,
              'hasPhoto': finalCallerPhoto != null,
            });
          }
        } catch (e) {
          _logger.warning('Failed to fetch complete contact data: $e');
          // Continue with provided data if fetch fails
        }
      }

      // Transition FSM to ringing with complete contact data
      _stateMachine.handleEvent(CallEvent.receive, payload: {
        'callId': callId,
        'contactId': contactId,
        'contactName': finalContactName,
        // Provide both photo (if available) and display name
        'callerPhoto': finalCallerPhoto,
        'callerDisplayName': finalContactName,
        'callType': callType,
        'isGroupCall':
            payload['isGroupCall'] == true || payload['type'] == 'group_call',
        'participants': (payload['participants'] is List)
            ? List<String>.from(payload['participants'])
            : <String>[],
        // Carry remote avatar URL through metadata so platform UIs can use it
        'callerMetadata': {
          if (payload['callerProfileUrl'] != null)
            'avatarUrl': payload['callerProfileUrl'].toString(),
        },
      });

      _logger.info('FSM updated to Ringing for incoming call', {
        'callId': callId,
        'ui': 'CallKit/ConnectionService + in-app incoming screen',
      });
    } catch (e, stack) {
      _logger.error('Error handling incoming call payload', e, stack);
    }
  }

  String _sanitizeOrGenerateChannelName(String raw, String callId) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return _generateAgoraChannelName(callId);
    if (trimmed.toLowerCase() == 'failed to fetch') {
      return _generateAgoraChannelName(callId);
    }
    final cleaned = trimmed.replaceAll(RegExp(r'[^A-Za-z0-9_]'), '');
    if (cleaned.isEmpty) return _generateAgoraChannelName(callId);
    return cleaned;
  }

  Future<void> _dispatchOutgoingInvitation(CallStateData state) async {
    try {
      final callId = state.callId!; // we use callId as channelName key
      final receiverId = state.contactId; // phoneNumber of callee
      final isGroup = state.isGroupCall;
      final callTypeName = state.callType == CallType.video ? 'video' : 'voice';

      // Resolve caller identity
      final currentUser = FirebaseAuth.instance.currentUser;
      final callerId =
          currentUser?.phoneNumber ?? currentUser?.uid ?? 'unknown';
      final callerName = currentUser?.displayName ?? callerId;

      // Agora-safe channel name for media
      final channelName =
          _channelOverrides[callId] ?? _generateAgoraChannelName(callId);

      // Note: ProfileImageModel.downloadUrl returns a local file path after decryption.
      // Do NOT include it in outbound FCM payloads as it will break on other devices.
      String? remoteAvatarUrl; // Unknown here

      // Build common payload for logging (exclude local paths)
      final payload = {
        'callId': callId,
        'channelName': channelName,
        'callerId': callerId,
        'callerName': callerName,
        'callType': callTypeName,
        if (isGroup) 'groupId': state.contactId,
        if (state.participants.isNotEmpty) 'participants': state.participants,
      };

      _logger.info('Outgoing call invitation payload', payload);

      if (isGroup) {
        // Group call: send to all participants (excluding self)
        final memberPhoneNumbers = state.participants
            .where((p) => p != callerId)
            .toList(growable: false);
        if (memberPhoneNumbers.isNotEmpty) {
          try {
            await NotificationService.instance.sendGroupCallNotification(
              groupId: state.contactId ?? 'group',
              groupName: state.contactName ?? 'Group',
              memberUids: memberPhoneNumbers,
              callerUid: callerId,
              callId: callId,
              callType: callTypeName,
              callerName: callerName,
              callerProfileUrl:
                  remoteAvatarUrl, // keep null to avoid local path
            );
            _logger.info('Group call invitation dispatched to members', {
              'count': memberPhoneNumbers.length,
            });
          } catch (e, stack) {
            _logger.warning('Failed to send group call notification', {
              'exception': e.toString(),
              'stackTrace': stack.toString(),
            });
          }
        } else {
          _logger.warning('No group participants to notify');
        }
      } else {
        // 1:1 call: create RTDB nodes so receiver's listener fires
        if (receiverId == null || receiverId.isEmpty) {
          _logger.warning('Missing receiverId for outgoing call invite');
          return;
        }

        try {
          await _writeRtdbCallSession(
            callId: callId,
            callerId: callerId,
            receiverId: receiverId,
            callerName: callerName,
            receiverName: state.contactName ?? receiverId,
            callType: callTypeName,
            channelName: channelName,
          );
          _logger.info('RTDB call session created and receiver notified', {
            'callId': callId,
            'receiverId': receiverId,
          });
        } catch (e, stack) {
          _logger.warning('Failed to write RTDB call session', {
            'exception': e.toString(),
            'stackTrace': stack.toString(),
          });
        }

        // 1:1 call: send enhanced call notification with retry
        const int maxAttempts = 3;
        int attempt = 0;
        while (attempt < maxAttempts) {
          attempt++;
          try {
            await FCMService.instance.sendEnhancedCallNotification(
              receiverUid: receiverId,
              callerName: callerName,
              callId: callId,
              callType: callTypeName,
              callerProfileUrl: remoteAvatarUrl, // do not send local path
              additionalData: {
                'channelName': channelName,
                'callerId': callerId,
              },
            );
            _logger.info('Call invitation dispatched', {
              'receiver': receiverId,
              'attempt': attempt,
            });
            break; // success
          } catch (e, stack) {
            _logger.warning('Call invitation dispatch failed', {
              'attempt': attempt,
              'exception': e.toString(),
              'stackTrace': stack.toString(),
            });
            if (attempt >= maxAttempts) {
              _logger.error(
                'Call invitation dispatch failed after retries',
                e,
                stack,
                {
                  'attempts': attempt,
                  'receiver': receiverId,
                },
              );
            } else {
              await Future.delayed(Duration(seconds: 1 << attempt));
            }
          }
        }
      }
    } catch (e, stack) {
      _logger.error('Error dispatching outgoing invitation', e, stack);
    }
  }

  Future<void> _writeRtdbCallSession({
    required String callId,
    required String callerId,
    required String receiverId,
    required String callerName,
    required String receiverName,
    required String callType,
    required String channelName,
  }) async {
    // Mirror legacy CallService storage schema so receiver streams work
    final db = FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: AppStrings().rtdbUrl,
    );

    final encryptedCallerName = StringEncryptionService.encryptData(
        data: callerName, identifier: callId);
    final encryptedReceiverName = StringEncryptionService.encryptData(
        data: receiverName, identifier: callId);

    final callData = {
      'callId': callId,
      'channelName': channelName,
      'callerId': callerId,
      'receiverId': receiverId,
      'callerName': encryptedCallerName,
      'receiverName': encryptedReceiverName,
      'callerProfileUrl': '',
      'callType': callType,
      'callStatus': 'calling',
      'startTime': DateTime.now().millisecondsSinceEpoch,
    };

    await db.ref('calls/active/$callId').set(callData);
    await db.ref('calls/incoming/$receiverId').set({
      ...callData,
      'callStatus': 'ringing',
    });
  }

  // Helper methods
  String _generateCallId() => const Uuid().v4();
  String _generateAgoraChannelName(String id) =>
      id.replaceAll(RegExp(r'[^A-Za-z0-9_]'), '');

  // Compute deterministic Agora UID for this device/user to avoid UID collisions
  int _computeAgoraUidForCurrentUser() {
    final user = FirebaseAuth.instance.currentUser;
    final seed = user?.phoneNumber ?? user?.uid ?? 'anonymous';
    // 32-bit FNV-1a hash
    int h = 0x811C9DC5; // 2166136261
    for (final codeUnit in seed.codeUnits) {
      h ^= codeUnit;
      h = (h * 0x01000193) & 0xFFFFFFFF; // 16777619, keep 32-bit
    }
    h &= 0x7FFFFFFF; // ensure positive 31-bit
    if (h == 0) h = 1;
    return h;
  }

  void _setConnectionTimeout(String callId) {
    Timer(const Duration(seconds: 30), () {
      final currentState = _stateMachine.value;
      if (currentState.callId == callId &&
          currentState.state == CallState.connecting) {
        _stateMachine.handleEvent(CallEvent.error,
            payload: {'error': 'Connection timeout'});
      }
    });
  }

  void _setRingTimeout(String callId) {
    Timer(const Duration(seconds: 60), () async {
      final currentState = _stateMachine.value;
      if (currentState.callId == callId &&
          currentState.state == CallState.ringing) {
        // If group call, mark this participant as declined to stop ringing across devices
        if (currentState.isGroupCall) {
          try {
            await GroupCallService().declineGroupCall(callId: callId);
            await MultiDeviceSyncService.instance.publishCallStateChange(
              callId: callId,
              action: 'group_call_declined',
              additionalData: {
                'declinedByUserId':
                    FirebaseAuth.instance.currentUser?.phoneNumber,
              },
            );
          } catch (e) {
            _logger
                .warning('Failed to mark group call declined on timeout: $e');
          }
        }
        _stateMachine.handleEvent(CallEvent.end);
      }
    });
  }

  void _waitForConnection(String callId) {
    // Wait for both Agora connection and remote user to be present before
    // transitioning to inCall. This ensures the timer only starts when the call
    // is actually connected, not when the app initiates the connection.

    final callState = _stateMachine.value;
    if (callState.callId != callId) {
      _logger.info('Call state mismatch; skipping connection wait');
      return;
    }

    bool connectionEstablished = false;
    bool remoteUserPresent = false;
    StreamSubscription<Map<String, dynamic>>? eventSub;
    Timer? timeout;

    const connectionTimeoutSeconds = 30;

    void checkAndTransition() {
      final current = _stateMachine.value;
      if (current.callId != callId ||
          current.state == CallState.ended ||
          current.state == CallState.error) {
        eventSub?.cancel();
        timeout?.cancel();
        _logger
            .info('Connection wait cancelled; call moved to ${current.state}');
        return;
      }

      if (connectionEstablished && remoteUserPresent) {
        _logger.info('Connection ready: both established and remote present');
        eventSub?.cancel();
        timeout?.cancel();
        // Transition to inCall now that we know media is truly connected
        _stateMachine.handleEvent(CallEvent.connect);
      }
    }

    try {
      // Listen to engine events for connection state and remote user presence
      eventSub = _engine.eventStream.listen((event) {
        final type = event['type']?.toString() ?? '';

        if (type == 'connectionStateChanged') {
          final state = event['state']?.toString() ?? '';
          _logger.info('Connection state: $state');
          // Agora surfaces enum values like
          // "ConnectionStateType.connectionStateConnected" which previously
          // failed our uppercase substring check. Normalize the string so we
          // only detect the actual connected state.
          final normalizedState = state
              .toLowerCase()
              .split('.')
              .last; // e.g. connectionstateconnected
          if (normalizedState == 'connectionstateconnected') {
            connectionEstablished = true;
            checkAndTransition();
          }
        } else if (type == 'userJoined') {
          _logger.info('Remote user joined');
          remoteUserPresent = true;
          checkAndTransition();
        } else if (type == 'userOffline') {
          // If remote disconnects while waiting, reset the flag
          _logger.info('Remote user offline during connection wait');
          remoteUserPresent = false;
          checkAndTransition();
        } else if (type == 'error') {
          _logger.warning(
              'Engine error during connection wait: ${event['message']}');
          eventSub?.cancel();
          timeout?.cancel();
        }
      });

      // Timeout after connectionTimeoutSeconds - if we haven't connected, end the call
      timeout = Timer(const Duration(seconds: connectionTimeoutSeconds), () {
        final current = _stateMachine.value;
        if (current.callId != callId ||
            current.state == CallState.ended ||
            current.state == CallState.error) {
          _logger.info('Connection timeout skipped; call already ended');
          eventSub?.cancel();
          return;
        }

        _logger.warning(
            'Connection timeout after $connectionTimeoutSeconds seconds');
        eventSub?.cancel();

        // Transition to error and end call
        _stateMachine.handleEvent(
          CallEvent.error,
          payload: {'error': 'Connection timeout - unable to establish media'},
        );
      });

      _logger.info('Waiting for connection and remote user presence...');
    } catch (e, stackTrace) {
      _logger.error('Error setting up connection wait', e, stackTrace);
      eventSub?.cancel();
      timeout?.cancel();
      _stateMachine.handleEvent(
        CallEvent.error,
        payload: {'error': e.toString()},
      );
    }
  }

  void _startCallMetrics(CallStateData state) {
    // Implementation for call metrics collection
  }

  void _cleanupCall(String callId) {
    // Implementation for call cleanup
  }

  /// Toggle mute state
  Future<void> toggleMute() async {
    try {
      if (!_isInitialized) {
        _logger.warning('CallCoordinator not initialized. Ignoring toggleMute');
        return;
      }
      await _engine.toggleMute();
      _logger.info('Toggled mute');
    } catch (e, stackTrace) {
      _logger.error('Failed to toggle mute', e, stackTrace);
    }
  }

  /// Toggle video state
  Future<void> toggleVideo() async {
    try {
      if (!_isInitialized) {
        _logger
            .warning('CallCoordinator not initialized. Ignoring toggleVideo');
        return;
      }
      await _engine.toggleVideo();
      _logger.info('Toggled video');
    } catch (e, stackTrace) {
      _logger.error('Failed to toggle video', e, stackTrace);
    }
  }

  /// Switch camera
  Future<void> switchCamera() async {
    try {
      if (!_isInitialized) {
        _logger
            .warning('CallCoordinator not initialized. Ignoring switchCamera');
        return;
      }
      await _engine.switchCamera();
      _logger.info('Switched camera');
    } catch (e, stackTrace) {
      _logger.error('Failed to switch camera', e, stackTrace);
    }
  }

  /// Reconnect call after network failure
  Future<bool> reconnectCall(String callId) async {
    try {
      _logger.info('Reconnecting call: $callId');
      await _engine.leaveChannel();
      await Future.delayed(const Duration(seconds: 2));
      final channelToJoin =
          _channelOverrides[callId] ?? _generateAgoraChannelName(callId);
      await _engine.joinChannel(
        channelId: channelToJoin,
        callType: _stateMachine.value.callType!,
        uid: _computeAgoraUidForCurrentUser(),
      );
      return true;
    } catch (e, stackTrace) {
      _logger.error('Failed to reconnect call', e, stackTrace);
      return false;
    }
  }

  /// Rejoin call after engine failure
  Future<bool> rejoinCall(String callId) async {
    try {
      _logger.info('Rejoining call: $callId');
      await _engine.initialize();
      final channelToJoin =
          _channelOverrides[callId] ?? _generateAgoraChannelName(callId);
      await _engine.joinChannel(
        channelId: channelToJoin,
        callType: _stateMachine.value.callType!,
        uid: _computeAgoraUidForCurrentUser(),
      );
      return true;
    } catch (e, stackTrace) {
      _logger.error('Failed to rejoin call', e, stackTrace);
      return false;
    }
  }

  /// Refresh token and rejoin
  Future<bool> refreshTokenAndRejoin(String callId) async {
    try {
      _logger.info('Refreshing token and rejoining: $callId');
      // Implementation would get new token from server
      await _engine.renewToken('new_token');
      return true;
    } catch (e, stackTrace) {
      _logger.error('Failed to refresh token', e, stackTrace);
      return false;
    }
  }

  /// Get engine instance
  CallEngine get engine => _engine;

  /// Get notification integration
  NotificationIntegration get notificationIntegration => _notifications;

  /// Set as primary coordinator
  void setPrimary(bool isPrimary) {
    _logger.info('Set as primary: $isPrimary');
  }

  /// Check if coordinator is primary
  bool get isPrimary => true;

  /// Migrate active call from legacy system
  Future<void> migrateActiveCall(Map<String, dynamic> callData) async {
    try {
      _logger.info('Migrating active call: ${callData['callId']}');
      // Implementation for migrating call state
    } catch (e, stackTrace) {
      _logger.error('Failed to migrate active call', e, stackTrace);
    }
  }

  /// CRITICAL FIX: Persist ongoing call state for restoration if app is killed
  Future<void> _persistOngoingCallState(CallStateData state) async {
    try {
      if (state.callId == null) return;

      final prefs = await SharedPreferences.getInstance();
      final stateJson = {
        'callId': state.callId,
        'contactId': state.contactId,
        'contactName': state.contactName,
        'callType': state.callType?.toString(),
        'isGroupCall': state.isGroupCall,
        'direction': state.direction.toString(),
        'startTime': state.startTime?.millisecondsSinceEpoch,
        'duration': state.duration,
        'state': state.state.toString(),
        'channelName': _channelOverrides[state.callId] ?? state.callId,
      };

      await prefs.setString('ongoing_call_state', jsonEncode(stateJson));
      await prefs.setString('ongoing_call_id', state.callId!);
      _logger.info('Persisted ongoing call state: ${state.callId}');
    } catch (e) {
      _logger.warning('Failed to persist ongoing call state: $e');
    }
  }

  /// CRITICAL FIX: Clear persisted ongoing call state
  Future<void> _clearOngoingCallState(String callId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedCallId = prefs.getString('ongoing_call_id');

      // Only clear if it matches the current call
      if (storedCallId == callId) {
        await prefs.remove('ongoing_call_state');
        await prefs.remove('ongoing_call_id');
        _logger.info('Cleared ongoing call state: $callId');
      }
    } catch (e) {
      _logger.warning('Failed to clear ongoing call state: $e');
    }
  }

  /// CRITICAL FIX: Restore ongoing call state when app resumes from killed state
  Future<void> _restoreOngoingCallState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stateJsonString = prefs.getString('ongoing_call_state');
      final callId = prefs.getString('ongoing_call_id');

      if (stateJsonString == null || callId == null) {
        return; // No ongoing call to restore
      }

      final stateJson = jsonDecode(stateJsonString) as Map<String, dynamic>;

      // Check if call is still active in Firebase/RTDB
      final activeCallData = await _repository.getActiveCallData(callId);
      if (activeCallData == null) {
        // Call is no longer active, clear persisted state
        await _clearOngoingCallState(callId);
        _logger.info(
            'Ongoing call $callId no longer active, cleared persisted state');
        return;
      }

      // Verify CallKit still has this call active
      final callKitActive = await _callKit.isSupported();
      if (callKitActive) {
        final activeCalls = await _callKit.activeCalls();
        final hasActiveCall = activeCalls.any((call) {
          final extra = call['extra'] as Map?;
          final originalId = extra?['originalCallId']?.toString();
          return originalId == callId || call['id']?.toString() == callId;
        });

        if (!hasActiveCall) {
          // CallKit doesn't have this call, but Firebase does - restore it
          _logger.info('Restoring ongoing call state: $callId');
          await _restoreCallFromState(stateJson, activeCallData);
        } else {
          // CallKit already has it, just sync state
          _logger.info('CallKit already has call $callId, syncing state');
        }
      } else {
        // CallKit not supported, restore from state
        await _restoreCallFromState(stateJson, activeCallData);
      }
    } catch (e, stackTrace) {
      _logger.error('Failed to restore ongoing call state', e, stackTrace);
      // Clear corrupted state
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('ongoing_call_state');
        await prefs.remove('ongoing_call_id');
      } catch (_) {}
    }
  }

  /// Restore call from persisted state and active call data
  Future<void> _restoreCallFromState(
    Map<String, dynamic> stateJson,
    Map<String, dynamic> activeCallData,
  ) async {
    try {
      final callId = stateJson['callId'] as String?;
      if (callId == null) return;

      // Reconstruct CallStateData from persisted state and active call data
      final callTypeStr = stateJson['callType'] as String? ?? 'voice';
      final callType = callTypeStr.toLowerCase().contains('video')
          ? CallType.video
          : CallType.voice;

      final directionStr = stateJson['direction'] as String? ?? 'outgoing';
      final direction = directionStr.toLowerCase().contains('incoming')
          ? CallDirection.incoming
          : CallDirection.outgoing;

      final stateStr = stateJson['state'] as String? ?? 'inCall';
      CallState targetState;
      try {
        targetState = CallState.values.firstWhere(
          (s) => s.toString().split('.').last == stateStr,
          orElse: () => CallState.inCall,
        );
      } catch (_) {
        targetState = CallState.inCall;
      }

      // Fetch complete contact data
      final contactId = stateJson['contactId'] as String?;
      String contactName = stateJson['contactName'] as String? ?? 'Unknown';
      ProfileImageModel? callerPhoto;

      if (contactId != null && contactId.isNotEmpty) {
        final contact = await ContactCache.instance.getContact(contactId);
        if (contact != null) {
          contactName = contact.name.privacy != PrivacyLevel.private
              ? contact.name.name
              : '@${contact.username}';
          callerPhoto = contact.profileImage;
        }
      }

      // Transition state machine to the restored state
      final payload = {
        'callId': callId,
        'contactId': contactId,
        'contactName': contactName,
        'callerPhoto': callerPhoto,
        'callerDisplayName': contactName,
        'callType': callType,
        'isGroupCall': stateJson['isGroupCall'] as bool? ?? false,
        'direction': direction,
      };

      // Set channel override if stored
      final channelName = stateJson['channelName'] as String?;
      if (channelName != null && channelName != callId) {
        _channelOverrides[callId] = channelName;
      }

      // Transition to appropriate state
      switch (targetState) {
        case CallState.inCall:
        case CallState.connecting:
          // Restore to inCall state
          _stateMachine.handleEvent(CallEvent.connect, payload: payload);
          _logger.info('Restored call to inCall state: $callId');
          break;
        case CallState.ringing:
          // Restore to ringing state (incoming call)
          _stateMachine.handleEvent(CallEvent.receive, payload: payload);
          _logger.info('Restored call to ringing state: $callId');
          break;
        case CallState.dialing:
          // Restore to dialing state (outgoing call)
          _stateMachine.handleEvent(CallEvent.initiate, payload: payload);
          _logger.info('Restored call to dialing state: $callId');
          break;
        default:
          // For other states, just clear persisted state
          await _clearOngoingCallState(callId);
          break;
      }
    } catch (e, stackTrace) {
      _logger.error('Failed to restore call from state', e, stackTrace);
    }
  }

  /// Handle app lifecycle state changes
  void handleAppLifecycleStateChange(AppLifecycleState state) {
    if (!_isInitialized) return;

    final currentCallState = _stateMachine.value;
    final isInActiveCall = currentCallState.state == CallState.inCall ||
        currentCallState.state == CallState.connecting;

    switch (state) {
      case AppLifecycleState.resumed:
        // App resumed - restore call state if needed
        _logger.info('App resumed, checking for ongoing calls');
        if (isInActiveCall && currentCallState.callId != null) {
          // Re-persist state to ensure it's up to date
          _persistOngoingCallState(currentCallState);
        } else {
          // Check for persisted state that might need restoration
          _restoreOngoingCallState();
        }
        break;

      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        // App backgrounded - persist state for restoration
        _logger.info('App backgrounded, persisting call state');
        if (isInActiveCall && currentCallState.callId != null) {
          _persistOngoingCallState(currentCallState);
        }
        break;

      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        // App killed/terminated - persist state for restoration
        _logger.info('App terminated, persisting call state');
        if (isInActiveCall && currentCallState.callId != null) {
          _persistOngoingCallState(currentCallState);
        }
        break;
    }
  }

  /// Dispose coordinator
  void dispose() {
    _stateSubscription?.cancel();
    _incomingCallSub?.cancel();
    _incomingGroupCallSub?.cancel();
    _activeStatusSub?.cancel();
    _activeGroupStatusSub?.cancel();
    _engine.dispose();
    _callKit.dispose();
    _notifications.dispose();
    _audioRouter.dispose();
    _proximity.dispose();

    // Dispose multi-device sync service
    MultiDeviceSyncService.instance.dispose();
  }
}

/// Provider for call coordinator
final callCoordinatorProvider = Provider<CallCoordinator>((ref) {
  return CallCoordinator.instance;
});
