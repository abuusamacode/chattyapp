// Call provider with GroupCache integration for call logs (updated)
import 'dart:async';
import 'package:chattik/app_data/service/call/core/call_coordinator.dart';
import 'package:chattik/app_data/service/call/core/call_state_machine.dart';
import 'package:chattik/app_data/service/call/core/call_types.dart'
    as core_types;
import 'package:chattik/screens/auth/provider/user_provider.dart';
import 'package:chattik/screens/dashboard/calls/service/call_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
// usage is recorded via SubscriptionEnforcer; direct repository import removed
import 'package:chattik/app_data/service/subscription/subscription_enforcer.dart';
import 'package:chattik/app_data/service/call/navigation/call_navigator.dart';
import 'package:chattik/app_data/providers/call_log_providers.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/app_data/local/isar_models/local_call_log_model.dart';
import 'package:chattik/app_data/service/sync/contact_sync_service.dart';
import 'package:chattik/app_data/service/call/util/group_cache.dart';
import '../model/call_logs_model.dart';
import '../model/group_call_model.dart';
import '../service/group_call_service.dart';

// NEW CALL SYSTEM PROVIDERS - Single source of truth

// Call Coordinator Provider (Core orchestrator)
final callCoordinatorProvider = Provider<CallCoordinator>((ref) {
  return CallCoordinator.instance;
});

// UNIFIED CALL STATE PROVIDER - Main state provider for all call operations
final unifiedCallStateNotifierProvider =
    StateNotifierProvider<UnifiedCallStateNotifier, UnifiedCallState>(
  (ref) => UnifiedCallStateNotifier(ref),
);

// Stream Providers for real-time updates
final activeCallStreamProvider = StreamProvider<CallStateData>((ref) {
  final stateMachine = ref.watch(callStateMachineProvider.notifier);
  return stateMachine.stream;
});

// Offline-first call logs adapter -> returns List<CallLogsModel> for legacy UI
final callLogsStreamProvider =
    StreamProvider.autoDispose<List<CallLogsModel>>((ref) {
  final logger = AppLogger.instance;
  // Start remote->offline bridge
  ref.watch(startCallLogBridgeProvider);
  // Underlying local models
  final asyncLocal = ref.watch(offlineCallLogsStreamProvider);
  return asyncLocal.when(
    data: (locals) async* {
      logger.i('📞 UI adapter (FAST) mapping ${locals.length} local call logs');
      // 1. Immediate lightweight emit (no enrichment / network lookups)
      final fast = locals.map(_quickMapLocalToUi).toList(growable: false);
      yield fast;
      // 2. Enriched emit (contact + group name resolution)
      try {
        final enriched = await _enrichAndMapLocals(locals, logger);
        // Only emit if different reference (avoid duplicate rebuilds)
        if (!identical(fast, enriched)) {
          logger.i('📞 UI adapter (ENRICHED) emitting ${enriched.length} logs');
          yield enriched;
        }
      } catch (e) {
        logger.w('📞 enrichment failed: $e');
      }
    },
    loading: () async* {
      yield const <CallLogsModel>[]; // empty initial
    },
    error: (_, __) async* {
      yield const <CallLogsModel>[]; // fallback
    },
  );
});

// Simple in-memory cache to avoid repeated lookups
final Map<String, ContactUserModel?> _contactCache = {};

Future<List<CallLogsModel>> _enrichAndMapLocals(
    List<LocalCallLogModel> locals, AppLogger logger) async {
  // Collect candidate person contact IDs (exclude null/empty & group calls)
  final ids = <String>{};
  final groupIds = <String>{};
  for (final l in locals) {
    if (l.isGroup) {
      final gid = l.calleeId ?? l.callerId;
      if (gid != null && gid.isNotEmpty) groupIds.add(gid);
      continue; // skip person id collection
    }
    final id = l.isOutgoing ? (l.calleeId ?? '') : (l.callerId ?? '');
    if (id.isNotEmpty) ids.add(id);
  }
  // Resolve missing person profiles
  for (final id in ids) {
    if (!_contactCache.containsKey(id)) {
      try {
        _contactCache[id] = await ContactSyncService.getLocalContact(id)
            .timeout(const Duration(milliseconds: 300), onTimeout: () => null);
      } catch (_) {
        _contactCache[id] = null;
      }
    }
  }
  // Prime group cache (fire & forget; still await to ensure ordering)
  for (final gid in groupIds) {
    try {
      await GroupCache.instance
          .getGroup(gid)
          .timeout(const Duration(milliseconds: 300), onTimeout: () => null);
    } catch (_) {}
  }
  final enrichedLogs = await Future.wait(locals.map((l) => _mapLocalToUi(l)));
  return enrichedLogs;
}

Future<CallLogsModel> _mapLocalToUi(LocalCallLogModel m) async {
  final isIncoming = !m.isOutgoing;
  final statusStr = m.status.toLowerCase();
  // Map status to CallStatus
  CallStatus status;
  switch (statusStr) {
    case 'calling':
      status = CallStatus.calling;
      break;
    case 'ringing':
      status = CallStatus.ringing;
      break;
    case 'answered':
    case 'in_call':
      status = CallStatus.answered;
      break;
    case 'ended':
    case 'completed':
      status = CallStatus.ended;
      break;
    case 'missed':
      status = CallStatus.missed;
      break;
    case 'declined':
    case 'rejected':
      status = CallStatus.declined;
      break;
    case 'failed':
      status = CallStatus.failed;
      break;
    case 'busy':
      status = CallStatus.busy;
      break;
    default:
      status = CallStatus.ended;
  }
  final callType = m.callType == 'video' ? CallType.video : CallType.voice;
  // For group calls we treat the group id as whichever participant id is present
  final groupId =
      m.isGroup ? (m.contactId ?? m.calleeId ?? m.callerId ?? '') : null;
  final contactId = m.isGroup
      ? (groupId ?? '')
      : (m.isOutgoing ? (m.calleeId ?? '') : (m.callerId ?? ''));

  String contactName;
  //String? contactAvatar;
  if (m.isGroup) {
    // Try cache for group name, fallback to stored id
    contactName = await GroupCache.instance
            .getGroupName(groupId: groupId)
            .timeout(const Duration(milliseconds: 300),
                onTimeout: () => null) ??
        groupId ??
        'Group';
    //   contactAvatar = null; // group avatar not yet supported
  } else {
    final contact = _contactCache[contactId];
    contactName = contact?.name.name ?? contactId; // fallback
    //  contactAvatar = await contact?.profileImage?.downloadUrl;
  }

  return CallLogsModel(
    callId: m.callId,
    callerId: m.callerId,
    receiverId: m.calleeId,
    contactId: contactId,
    contactName: contactName,
    callerName: null,
    receiverName: null,
    callerProfileUrl: null,
    receiverProfileUrl: null,
    callType: callType,
    callStatus: status,
    timestamp: m.timestamp,
    endTime: m.durationSeconds != null
        ? m.timestamp.add(Duration(seconds: m.durationSeconds!))
        : null,
    duration: m.durationSeconds,
    isMissed: status == CallStatus.missed,
    isIncoming: isIncoming,
    isOutgoing: m.isOutgoing,
    isGroupCall: m.isGroup,
  );
}

// Lightweight, synchronous mapping used for fast first frame (no cache/network lookups)
CallLogsModel _quickMapLocalToUi(LocalCallLogModel m) {
  final isIncoming = !m.isOutgoing;
  final statusStr = m.status.toLowerCase();
  CallStatus status;
  switch (statusStr) {
    case 'calling':
      status = CallStatus.calling;
      break;
    case 'ringing':
      status = CallStatus.ringing;
      break;
    case 'answered':
    case 'in_call':
      status = CallStatus.answered;
      break;
    case 'ended':
    case 'completed':
      status = CallStatus.ended;
      break;
    case 'missed':
      status = CallStatus.missed;
      break;
    case 'declined':
    case 'rejected':
      status = CallStatus.declined;
      break;
    case 'failed':
      status = CallStatus.failed;
      break;
    case 'busy':
      status = CallStatus.busy;
      break;
    default:
      status = CallStatus.ended;
  }
  final callType = m.callType == 'video' ? CallType.video : CallType.voice;
  final groupId =
      m.isGroup ? (m.contactId ?? m.calleeId ?? m.callerId ?? '') : null;
  final contactId = m.isGroup
      ? (groupId ?? '')
      : (m.isOutgoing ? (m.calleeId ?? '') : (m.callerId ?? ''));
  final contactName =
      m.isGroup ? (groupId!.isNotEmpty ? groupId : 'Group') : contactId;
  return CallLogsModel(
    callId: m.callId,
    callerId: m.callerId,
    receiverId: m.calleeId,
    contactId: contactId,
    contactName: contactName,
    callerName: null,
    receiverName: null,
    callerProfileUrl: null,
    receiverProfileUrl: null,
    callType: callType,
    callStatus: status,
    timestamp: m.timestamp,
    endTime: m.durationSeconds != null
        ? m.timestamp.add(Duration(seconds: m.durationSeconds!))
        : null,
    duration: m.durationSeconds,
    isMissed: status == CallStatus.missed,
    isIncoming: isIncoming,
    isOutgoing: m.isOutgoing,
    isGroupCall: m.isGroup,
  );
}

// Legacy service providers (for backward compatibility)
final callServiceProvider = Provider<CallService>((ref) => CallService());
final groupCallServiceProvider =
    Provider<GroupCallService>((ref) => GroupCallService());

// Legacy stream providers for existing UI screens
final callStatusStreamProvider =
    StreamProvider.family<CallStatus?, String>((ref, callId) {
  final service = ref.watch(callServiceProvider);
  return service.getCallStatusStream(callId);
});

final groupCallStatusStreamProvider =
    StreamProvider.family<GroupCallModel?, String>((ref, callId) {
  final service = ref.watch(groupCallServiceProvider);
  return service.getGroupCallStatusStream(callId);
});

// BACKWARD COMPATIBILITY ALIASES - Point to unified provider
final currentCallProvider = unifiedCallStateNotifierProvider;
final currentCallStateProvider = unifiedCallStateNotifierProvider;
final currentGroupCallProvider = unifiedCallStateNotifierProvider;
final productionCallLogsStreamProvider = callLogsStreamProvider;

final isInCallProvider = Provider<bool>((ref) {
  final callState = ref.watch(unifiedCallStateNotifierProvider);
  return callState.isInCall;
});

/// Unified call state model that handles both individual and group calls
class UnifiedCallState {
  final String? callId;
  final bool isInCall;
  final bool isIncoming;
  final bool isOutgoing;
  final CallType? callType;
  final CallStatus? callStatus;
  final String? contactName;
  final String? contactId;
  final DateTime? startTime;
  final int callDuration;
  final bool isMuted;
  final bool isVideoEnabled;
  final bool isSpeakerEnabled;
  final bool isFrontCamera;
  final List<GroupCallParticipant> participants;
  final String? error;
  final bool isGroupCall;

  const UnifiedCallState({
    this.callId,
    this.isInCall = false,
    this.isIncoming = false,
    this.isOutgoing = false,
    this.callType,
    this.callStatus,
    this.contactName,
    this.contactId,
    this.startTime,
    this.callDuration = 0,
    this.isMuted = false,
    this.isVideoEnabled = false,
    this.isSpeakerEnabled = false,
    this.isFrontCamera = true,
    this.participants = const [],
    this.error,
    this.isGroupCall = false,
  });

  UnifiedCallState copyWith({
    String? callId,
    bool? isInCall,
    bool? isIncoming,
    bool? isOutgoing,
    CallType? callType,
    CallStatus? callStatus,
    String? contactName,
    String? contactId,
    DateTime? startTime,
    int? callDuration,
    bool? isMuted,
    bool? isVideoEnabled,
    bool? isSpeakerEnabled,
    bool? isFrontCamera,
    List<GroupCallParticipant>? participants,
    String? error,
    bool? isGroupCall,
  }) {
    return UnifiedCallState(
      callId: callId ?? this.callId,
      isInCall: isInCall ?? this.isInCall,
      isIncoming: isIncoming ?? this.isIncoming,
      isOutgoing: isOutgoing ?? this.isOutgoing,
      callType: callType ?? this.callType,
      callStatus: callStatus ?? this.callStatus,
      contactName: contactName ?? this.contactName,
      contactId: contactId ?? this.contactId,
      startTime: startTime ?? this.startTime,
      callDuration: callDuration ?? this.callDuration,
      isMuted: isMuted ?? this.isMuted,
      isVideoEnabled: isVideoEnabled ?? this.isVideoEnabled,
      isSpeakerEnabled: isSpeakerEnabled ?? this.isSpeakerEnabled,
      isFrontCamera: isFrontCamera ?? this.isFrontCamera,
      participants: participants ?? this.participants,
      error: error ?? this.error,
      isGroupCall: isGroupCall ?? this.isGroupCall,
    );
  }
}

/// Unified call state notifier that manages all call operations
class UnifiedCallStateNotifier extends StateNotifier<UnifiedCallState> {
  // Removed local timer; rely on FSM duration updates
  StreamSubscription? _callStateSubscription;
  CallCoordinator? _callCoordinator;
  final Ref _ref;

  UnifiedCallStateNotifier(this._ref) : super(const UnifiedCallState()) {
    _initializeCallStateListener();
    _initializeCallCoordinator();
  }

  void _initializeCallStateListener() {
    // Listen to CallStateMachine stream and map to UnifiedCallState
    _callStateSubscription?.cancel();
    final fsm = _ref.read(callStateMachineProvider.notifier);
    _callStateSubscription = fsm.stream.listen((callState) {
      try {
        // Map core state to UI state
        final uiStatus = _mapFsmStateToUiStatus(callState.state);
        final isInCall = callState.state != core_types.CallState.idle;
        final isAnswered = callState.state == core_types.CallState.inCall;

        // Safely map call type (preserve previous if null)
        final mappedCallType = callState.callType != null
            ? _mapCoreCallType(callState.callType!)
            : state.callType;

        // Safely derive direction (preserve previous if null)
        final bool nextIsIncoming =
            callState.direction == core_types.CallDirection.incoming;
        final bool nextIsOutgoing =
            callState.direction == core_types.CallDirection.outgoing;

        // Safely compute video state when callType may be null
        final bool nextVideoEnabled;
        if (callState.callType == core_types.CallType.video) {
          nextVideoEnabled = isAnswered || state.isVideoEnabled;
        } else if (callState.callType == core_types.CallType.voice) {
          nextVideoEnabled = false;
        } else {
          // callType is null: keep previous value
          nextVideoEnabled = state.isVideoEnabled;
        }

        state = state.copyWith(
          callId: callState.callId ?? state.callId,
          isInCall: isInCall,
          // Derive incoming/outgoing from FSM direction (null-safe)
          isIncoming: nextIsIncoming,
          isOutgoing: nextIsOutgoing,
          callType: mappedCallType,
          callStatus: uiStatus,
          contactName: callState.contactName ?? state.contactName,
          contactId: callState.contactId ?? state.contactId,
          // Only set startTime if it isn't already set and we're entering/within a call
          startTime:
              state.startTime ?? (isInCall ? DateTime.now() : state.startTime),
          // Use FSM duration as source of truth
          callDuration: callState.duration,
          isVideoEnabled: nextVideoEnabled,
          isGroupCall: callState.isGroupCall,
          // Participants list is managed elsewhere; keep as-is unless provided in state
          participants: state.participants,
          error: callState.error,
        );

        if (uiStatus == CallStatus.ended) {
          // CallCoordinator records call minutes centrally (avoids double counting).
          _resetCallState();
        }

        // Mid-call enforcement: if we're in-call, estimate elapsed minutes and
        // verify against subscription remaining minutes. If we've exceeded the
        // remaining quota, end the call and surface a message.
        try {
          if (isAnswered && callState.duration > 0) {
            final elapsedMinutes = (callState.duration + 59) ~/ 60;
            final enforcer = _ref.read(subscriptionEnforcerProvider);
            // Check total remaining first
            final totalRemaining = enforcer.totalCallMinutesRemaining;
            if (totalRemaining != null && elapsedMinutes > totalRemaining) {
              // End call and show error
              unawaited(CallCoordinator.instance.endCall());
              unawaited(CallNavigator.instance.showCallError(
                  'Call minutes exhausted. Upgrade your plan or wait until next month.'));
            } else if (state.callType == CallType.video) {
              final videoRemaining = enforcer.remainingVideoMinutes;
              if (videoRemaining != null && elapsedMinutes > videoRemaining) {
                unawaited(CallCoordinator.instance.endCall());
                unawaited(CallNavigator.instance.showCallError(
                    'Video call minutes exhausted. Upgrade your plan or wait until next month.'));
              }
            }
          }
        } catch (_) {
          // best-effort only; do not crash on enforcer read errors
        }
      } catch (e) {
        state = state.copyWith(error: 'State mapping error: $e');
      }
    });
  }

  // CallCoordinator records call minutes centrally (avoids double-counting).

  CallStatus _mapFsmStateToUiStatus(core_types.CallState fsmState) {
    switch (fsmState) {
      case core_types.CallState.dialing:
        return CallStatus.calling;
      case core_types.CallState.ringing:
        return CallStatus.ringing;
      case core_types.CallState.connecting:
        return CallStatus.calling; // show as connecting on UI text layer
      case core_types.CallState.inCall:
        return CallStatus.answered;
      case core_types.CallState.ended:
        return CallStatus.ended;
      case core_types.CallState.error:
        return CallStatus.ended;
      case core_types.CallState.idle:
        return state.callStatus ?? CallStatus.calling;
      case core_types.CallState.reconnecting:
        return state.callStatus ?? CallStatus.calling;
    }
  }

  void _initializeCallCoordinator() {
    try {
      _callCoordinator = CallCoordinator.instance;
    } catch (e) {
      state = state.copyWith(error: 'Failed to initialize CallCoordinator: $e');
    }
  }

  // Legacy methods removed - state management now handled by CallStateMachine

  void _resetCallState() {
    state = const UnifiedCallState();
  }

  CallType _mapCoreCallType(core_types.CallType callType) {
    switch (callType) {
      case core_types.CallType.voice:
        return CallType.voice;
      case core_types.CallType.video:
        return CallType.video;
    }
  }

  void updateMediaState() {
    // Media state is now managed by CallCoordinator
    // This method can be used to sync UI state if needed
  }

  /// Convert between CallType enums
  // Type conversion handled by CallStateMachineCallKit synchronization
  Future<void> initiateCall({
    required String receiverId,
    required CallType callType,
    required ContactUserModel receiverDetails,
  }) async {
    try {
      if (_callCoordinator == null) {
        throw Exception('CallCoordinator not initialized');
      }

      // Get current user's photo URL
      final currentUser = _ref.read(userProvider);
      final callerPhotoUrl = currentUser?.profileImage;

      // Convert UI CallType to core CallType
      final coreCallType = callType == CallType.video
          ? core_types.CallType.video
          : core_types.CallType.voice;

      await _callCoordinator!.initiateCall(
        contactId: receiverId,
        contactName: receiverDetails.name.name,
        callerPhotoUrl: callerPhotoUrl,
        callType: coreCallType,
      );

      // Update state to reflect outgoing call
      state = state.copyWith(
        callId: receiverId, // Temporary until we get actual call ID
        isInCall: true,
        isOutgoing: true,
        isIncoming: false,
        callType: callType,
        callStatus: CallStatus.calling,
        contactName: receiverDetails.name.name,
        contactId: receiverId,
        startTime: DateTime.now(),
        isVideoEnabled: callType == CallType.video,
        error: null,
        isGroupCall: false,
        callDuration: 0,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> initiateGroupCall({
    required GroupChatModel groupModel,
    required CallType callType,
  }) async {
    try {
      if (_callCoordinator == null) {
        throw Exception('CallCoordinator not initialized');
      }

      // 1) Create the group call session in RTDB so receivers get the stream
      String? detailedError;
      final callId =
          await _ref.read(groupCallServiceProvider).initiateGroupCall(
                groupModel: groupModel,
                callType: callType,
                onError: (msg) {
                  detailedError = msg;
                },
              );

      if (callId == null) {
        // Surface detailed error if available
        throw Exception(detailedError ?? 'Failed to create group call session');
      }

      // 2) Start coordinator with overrides so media/session start locally
      final coreCallType = callType == CallType.video
          ? core_types.CallType.video
          : core_types.CallType.voice;
      final channelName = 'group_${groupModel.groupId}_$callId';

      final ok = await _callCoordinator!.initiateCall(
        contactId: groupModel.groupId,
        contactName: groupModel.groupName,
        callerPhotoUrl: _ref.read(userProvider)?.profileImage,
        callType: coreCallType,
        isGroupCall: true,
        participants: groupModel.members
            .map((m) => m.phone.completePhoneNo)
            .where((id) => id != _ref.read(userProvider)?.phone.completePhoneNo)
            .toList(growable: false),
        callIdOverride: callId,
        channelNameOverride: channelName,
        skipNotifications: true, // we've already notified/written RTDB above
      );

      if (!ok) throw Exception('Failed to start coordinator');

      // Optimistic UI state until FSM stream updates
      state = state.copyWith(
        callId: callId,
        isInCall: true,
        isIncoming: false,
        isOutgoing: true,
        callType: callType,
        callStatus: CallStatus.calling,
        contactName: groupModel.groupName,
        contactId: groupModel.groupId,
        startTime: DateTime.now(),
        isVideoEnabled: callType == CallType.video,
        error: null,
        isGroupCall: true,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> acceptCall({String? callId}) async {
    try {
      if (_callCoordinator == null) {
        throw Exception('CallCoordinator not initialized');
      }

      final id = callId ?? state.callId;
      if (id == null) {
        state = state.copyWith(error: 'No call to accept');
        return;
      }
      if (state.isGroupCall) {
        // Delegate to group path if current session is group
        await acceptGroupCall(callId: id);
        return;
      }

      await _callCoordinator!.answerCall(id);

      // Update state to reflect accepted call
      state = state.copyWith(
        callStatus: CallStatus.answered,
        isVideoEnabled:
            state.callType == CallType.video ? true : state.isVideoEnabled,
        error: null,
        // duration driven by FSM; don't start local timer
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> acceptGroupCall({String? callId}) async {
    try {
      if (_callCoordinator == null) {
        throw Exception('CallCoordinator not initialized');
      }
      final id = callId ?? state.callId;
      if (id == null) {
        state = state.copyWith(error: 'No call to accept');
        return;
      }
      await _callCoordinator!.answerCall(id);
      state = state.copyWith(
        callStatus: CallStatus.answered,
        isVideoEnabled:
            state.callType == CallType.video ? true : state.isVideoEnabled,
        error: null,
        // duration driven by FSM; don't start local timer
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> declineCall() async {
    if (state.callId != null) {
      try {
        if (_callCoordinator == null) {
          throw Exception('CallCoordinator not initialized');
        }

        await _callCoordinator!.declineCall(state.callId!);

        // Update state to reflect declined call
        state = state.copyWith(
          callStatus: CallStatus.ended,
          isInCall: false,
          error: null,
        );
        _resetCallState();
      } catch (e) {
        state = state.copyWith(error: e.toString());
      }
    }
  }

  Future<void> declineGroupCall() async {
    if (state.callId != null) {
      try {
        if (_callCoordinator == null) {
          throw Exception('CallCoordinator not initialized');
        }

        await _callCoordinator!.declineCall(state.callId!);

        // Update state to reflect declined group call
        state = state.copyWith(
          callStatus: CallStatus.ended,
          isInCall: false,
          error: null,
        );
        _resetCallState();
      } catch (e) {
        state = state.copyWith(error: e.toString());
      }
    }
  }

  Future<void> endCall() async {
    try {
      if (_callCoordinator == null) {
        state = state.copyWith(error: 'CallCoordinator not initialized');
        return;
      }

      await _callCoordinator!.endCall();

      // Update state to reflect ended call
      state = state.copyWith(
        callStatus: CallStatus.ended,
        isInCall: false,
        error: null,
      );
      _resetCallState();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> toggleMute() async {
    try {
      if (_callCoordinator == null) {
        state = state.copyWith(error: 'CallCoordinator not initialized');
        return;
      }

      await _callCoordinator!.toggleMute();

      // Update state to reflect mute toggle
      state = state.copyWith(
        isMuted: !state.isMuted,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> toggleVideo() async {
    try {
      if (_callCoordinator == null) {
        state = state.copyWith(error: 'CallCoordinator not initialized');
        return;
      }

      await _callCoordinator!.toggleVideo();

      // Update state to reflect video toggle
      state = state.copyWith(
        isVideoEnabled: !state.isVideoEnabled,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> switchCamera() async {
    try {
      if (_callCoordinator == null) {
        state = state.copyWith(error: 'CallCoordinator not initialized');
        return;
      }

      await _callCoordinator!.switchCamera();

      // Update state to reflect camera switch
      state = state.copyWith(
        isFrontCamera: !state.isFrontCamera,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> toggleSpeaker() async {
    try {
      if (_callCoordinator == null) {
        state = state.copyWith(error: 'CallCoordinator not initialized');
        return;
      }

      await _callCoordinator!.engine.toggleSpeaker();

      state = state.copyWith(
        isSpeakerEnabled: !state.isSpeakerEnabled,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  // Backward compatibility methods
  Future<void> answerCall() async => acceptCall();
  Future<void> endActiveCall() async => endCall();
  Future<void> joinGroupCall() async => acceptGroupCall();
  Future<void> endActiveGroupCall() async => endCall();

  void updateCallDuration(int seconds) {
    state = state.copyWith(callDuration: seconds);
  }

  void updateParticipants(List<GroupCallParticipant> participants) =>
      state = state.copyWith(participants: participants);

  void updateGroupCallStatus(CallStatus status) =>
      state = state.copyWith(callStatus: status);

  void updateGroupCallDuration(int seconds) => updateCallDuration(seconds);

  // Backward compatibility helpers for legacy UI screens
  void receiveIncomingCall({
    required String callId,
    required CallType callType,
    required String contactName,
    Future<dynamic>? contactProfile,
  }) {
    state = state.copyWith(
      callId: callId,
      isInCall: true,
      isIncoming: true,
      isOutgoing: false,
      callType: callType,
      callStatus: CallStatus.ringing,
      contactName: contactName,
      startTime: DateTime.now(),
      isVideoEnabled: callType == CallType.video,
      error: null,
      isGroupCall: false,
    );
  }

  void startOutgoingCall({
    required String callId,
    required CallType callType,
    required String contactName,
    Future<dynamic>? contactProfile,
  }) {
    state = state.copyWith(
      callId: callId,
      isInCall: true,
      isIncoming: false,
      isOutgoing: true,
      callType: callType,
      callStatus: CallStatus.calling,
      contactName: contactName,
      startTime: DateTime.now(),
      isVideoEnabled: callType == CallType.video,
      error: null,
      isGroupCall: false,
    );
  }

  void receiveIncomingGroupCall({
    required String callId,
    required String groupId,
    required String groupName,
    required CallType callType,
    required List<GroupCallParticipant> participants,
    String? agoraChannelName,
  }) {
    state = state.copyWith(
      callId: callId,
      isInCall: true,
      isIncoming: true,
      isOutgoing: false,
      callType: callType,
      callStatus: CallStatus.ringing,
      contactName: groupName,
      participants: participants,
      startTime: DateTime.now(),
      isVideoEnabled: callType == CallType.video,
      error: null,
      isGroupCall: true,
    );
  }

  @override
  void dispose() {
    _callStateSubscription?.cancel();
    super.dispose();
  }
}

/// Call quality state model (single source)
class CallQualityState {
  final int signalStrength; // 0 (worst) .. 4 (best)
  final int latency; // ms (approx)
  final String networkType; // Wi-Fi, Mobile, None, Unknown
  final int txKbps;
  final int rxKbps;
  final DateTime lastUpdated;

  bool get isGoodQuality => signalStrength >= 2 && latency < 200;

  CallQualityState({
    this.signalStrength = 2,
    this.latency = 0,
    this.networkType = 'Unknown',
    this.txKbps = 0,
    this.rxKbps = 0,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.fromMillisecondsSinceEpoch(0);

  CallQualityState copyWith({
    int? signalStrength,
    int? latency,
    String? networkType,
    int? txKbps,
    int? rxKbps,
    DateTime? lastUpdated,
  }) {
    return CallQualityState(
      signalStrength: signalStrength ?? this.signalStrength,
      latency: latency ?? this.latency,
      networkType: networkType ?? this.networkType,
      txKbps: txKbps ?? this.txKbps,
      rxKbps: rxKbps ?? this.rxKbps,
      lastUpdated: lastUpdated ?? DateTime.now(),
    );
  }
}

class CallQualityNotifier extends StateNotifier<CallQualityState> {
  final Ref _ref;
  StreamSubscription? _engineSub;
  StreamSubscription? _connSub;

  CallQualityNotifier(this._ref) : super(CallQualityState()) {
    _listenConnectivity();
    _listenEngineEvents();
  }

  void _listenConnectivity() async {
    final connectivity = Connectivity();
    try {
      final initial = await connectivity.checkConnectivity();
      _updateNetworkType(_describeConnectivity(initial));
    } catch (_) {}

    _connSub = connectivity.onConnectivityChanged.listen((dynamic payload) {
      try {
        List<ConnectivityResult> results;
        if (payload is ConnectivityResult) {
          results = [payload];
        } else if (payload is List<ConnectivityResult>) {
          results = payload;
        } else {
          return;
        }
        if (results.isEmpty) return;
        _updateNetworkType(_describeConnectivity(results));
      } catch (_) {}
    });
  }

  void _updateNetworkType(String type) {
    state = state.copyWith(networkType: type);
  }

  String _describeConnectivity(List<ConnectivityResult> results) {
    if (results.contains(ConnectivityResult.wifi)) return 'Wi-Fi';
    if (results.contains(ConnectivityResult.mobile)) return 'Mobile';
    if (results.contains(ConnectivityResult.ethernet)) return 'Ethernet';
    if (results.contains(ConnectivityResult.vpn)) return 'VPN';
    if (results.every((r) => r == ConnectivityResult.none)) return 'None';
    return 'Unknown';
  }

  void _listenEngineEvents() {
    try {
      final coordinator = _ref.read(callCoordinatorProvider);
      _engineSub?.cancel();
      _engineSub = coordinator.engine.eventStream.listen((event) {
        final type = event['type']?.toString();
        if (type == 'networkQuality') {
          final txQ = event['txQuality']?.toString() ?? 'unknown';
          final rxQ = event['rxQuality']?.toString() ?? 'unknown';
          final bars = _mapQualityToBars(txQ, rxQ);
          final latency = _mapQualityToLatency(txQ, rxQ);
          state = state.copyWith(signalStrength: bars, latency: latency);
        } else if (type == 'rtcStats') {
          final tx = (event['txKBitRate'] as int?) ?? 0;
          final rx = (event['rxKBitRate'] as int?) ?? 0;
          state = state.copyWith(txKbps: tx, rxKbps: rx);
        }
      });
    } catch (_) {}
  }

  int _mapQualityToBars(String txQ, String rxQ) {
    int mapOne(String q) {
      final s = q.toLowerCase();
      if (s.contains('excellent')) return 4;
      if (s.contains('good')) return 3;
      if (s.contains('poor')) return 2;
      if (s.contains('bad')) return 1;
      if (s.contains('verybad') ||
          s.contains('very_bad') ||
          s.contains('very bad')) {
        return 0;
      }
      return 1;
    }

    final tx = mapOne(txQ);
    final rx = mapOne(rxQ);
    return tx < rx ? tx : rx;
  }

  int _mapQualityToLatency(String txQ, String rxQ) {
    int mapOne(String q) {
      final s = q.toLowerCase();
      if (s.contains('excellent')) return 20;
      if (s.contains('good')) return 60;
      if (s.contains('poor')) return 150;
      if (s.contains('bad')) return 300;
      if (s.contains('verybad') ||
          s.contains('very_bad') ||
          s.contains('very bad')) {
        return 500;
      }
      return 200;
    }

    final tx = mapOne(txQ);
    final rx = mapOne(rxQ);
    return tx > rx ? tx : rx;
  }

  @override
  void dispose() {
    _engineSub?.cancel();
    _connSub?.cancel();
    super.dispose();
  }
}

final callQualityProvider =
    StateNotifierProvider<CallQualityNotifier, CallQualityState>(
  (ref) => CallQualityNotifier(ref),
);
