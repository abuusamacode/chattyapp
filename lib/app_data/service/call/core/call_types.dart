/// Core call system types and enums
/// Centralized type definitions for the call system
library;

enum CallState {
  idle,
  dialing,
  ringing,
  connecting,
  inCall,
  reconnecting,
  ended,
  error
}

enum CallEvent {
  initiate,
  receive,
  answer,
  decline,
  // Remote phone is ringing (for outgoing calls) - intermediate state before connect
  remoteRinging,
  // Both parties ready, media connection establishing
  connect,
  disconnect,
  networkLost,
  networkRestored,
  end,
  error,
  mediaReady,
  tokenRefreshed,
  remoteEnd,
}

enum CallType { voice, video }

enum CallDirection { incoming, outgoing }

enum CallEndReason {
  userHangup,
  remoteHangup,
  declined,
  missed,
  networkError,
  timeout,
  systemError
}

/// Call quality metrics
enum CallQuality { excellent, good, fair, poor, unknown }

/// Audio routing options
enum AudioRoute { earpiece, speaker, bluetooth, wiredHeadset }

/// Video resolution presets
enum VideoResolution {
  low, // 320x240
  medium, // 640x480
  high, // 1280x720
  hd // 1920x1080
}

/// Network connectivity states
enum NetworkState { connected, disconnected, reconnecting, poor }

/// Call participant status for group calls
enum ParticipantStatus { invited, ringing, joined, left, muted, videoOff }

/// Media stream types
enum MediaStreamType { audio, video, screen }

/// Call error types for structured error handling
enum CallErrorType {
  permissionDenied,
  networkUnavailable,
  tokenExpired,
  channelJoinFailed,
  mediaDeviceError,
  systemError,
  userBusy,
  callRejected
}

/// Platform-specific call integration types
enum CallIntegrationType {
  callkit, // iOS CallKit
  telecom, // Android Telecom
  notification // Fallback notifications
}

/// Call metrics for monitoring and analytics
class CallMetrics {
  final String callId;
  final DateTime startTime;
  final DateTime? endTime;
  final CallType callType;
  final CallDirection direction;
  final CallEndReason? endReason;
  final int? duration; // in seconds
  final CallQuality? quality;
  final int? participantCount;
  final List<String> errors;
  final Map<String, dynamic> metadata;

  const CallMetrics({
    required this.callId,
    required this.startTime,
    this.endTime,
    required this.callType,
    required this.direction,
    this.endReason,
    this.duration,
    this.quality,
    this.participantCount,
    this.errors = const [],
    this.metadata = const {},
  });

  CallMetrics copyWith({
    String? callId,
    DateTime? startTime,
    DateTime? endTime,
    CallType? callType,
    CallDirection? direction,
    CallEndReason? endReason,
    int? duration,
    CallQuality? quality,
    int? participantCount,
    List<String>? errors,
    Map<String, dynamic>? metadata,
  }) {
    return CallMetrics(
      callId: callId ?? this.callId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      callType: callType ?? this.callType,
      direction: direction ?? this.direction,
      endReason: endReason ?? this.endReason,
      duration: duration ?? this.duration,
      quality: quality ?? this.quality,
      participantCount: participantCount ?? this.participantCount,
      errors: errors ?? this.errors,
      metadata: metadata ?? this.metadata,
    );
  }
}

/// Call participant model for group calls
class CallParticipant {
  final String userId;
  final String displayName;
  final String? avatarUrl;
  final ParticipantStatus status;
  final bool isAudioMuted;
  final bool isVideoEnabled;
  final DateTime joinedAt;
  final DateTime? leftAt;

  const CallParticipant({
    required this.userId,
    required this.displayName,
    this.avatarUrl,
    required this.status,
    this.isAudioMuted = false,
    this.isVideoEnabled = true,
    required this.joinedAt,
    this.leftAt,
  });

  CallParticipant copyWith({
    String? userId,
    String? displayName,
    String? avatarUrl,
    ParticipantStatus? status,
    bool? isAudioMuted,
    bool? isVideoEnabled,
    DateTime? joinedAt,
    DateTime? leftAt,
  }) {
    return CallParticipant(
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      status: status ?? this.status,
      isAudioMuted: isAudioMuted ?? this.isAudioMuted,
      isVideoEnabled: isVideoEnabled ?? this.isVideoEnabled,
      joinedAt: joinedAt ?? this.joinedAt,
      leftAt: leftAt ?? this.leftAt,
    );
  }
}

/// Structured call error with context
class CallError {
  final CallErrorType type;
  final String message;
  final String? details;
  final DateTime timestamp;
  final Map<String, dynamic> context;

  const CallError({
    required this.type,
    required this.message,
    this.details,
    required this.timestamp,
    this.context = const {},
  });

  @override
  String toString() {
    return 'CallError(type: $type, message: $message, details: $details)';
  }
}

/// Call configuration for different scenarios
class CallConfiguration {
  final CallType type;
  final VideoResolution? videoResolution;
  final AudioRoute preferredAudioRoute;
  final bool enableEchoCancellation;
  final bool enableNoiseSuppression;
  final bool enableAutoGainControl;
  final int maxParticipants;
  final Duration connectionTimeout;
  final Duration ringTimeout;

  const CallConfiguration({
    required this.type,
    this.videoResolution,
    this.preferredAudioRoute = AudioRoute.earpiece,
    this.enableEchoCancellation = true,
    this.enableNoiseSuppression = true,
    this.enableAutoGainControl = true,
    this.maxParticipants = 8,
    this.connectionTimeout = const Duration(seconds: 30),
    this.ringTimeout = const Duration(seconds: 90),
  });

  /// Default configuration for voice calls
  static const voice = CallConfiguration(
    type: CallType.voice,
    preferredAudioRoute: AudioRoute.earpiece,
  );

  /// Default configuration for video calls
  static const video = CallConfiguration(
    type: CallType.video,
    videoResolution: VideoResolution.medium,
    preferredAudioRoute: AudioRoute.speaker,
  );

  /// Configuration for group calls
  static const group = CallConfiguration(
    type: CallType.video,
    videoResolution: VideoResolution.medium,
    preferredAudioRoute: AudioRoute.speaker,
    maxParticipants: 8,
  );
}
