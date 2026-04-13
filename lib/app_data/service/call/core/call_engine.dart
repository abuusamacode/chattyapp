import 'dart:async';
import 'dart:io';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:chattik/app_data/agora_config.dart';
import 'package:chattik/app_data/service/call/token/agora_token_service.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import '../media/media_permissions.dart';
import '../monitoring/call_logger.dart';
import 'call_types.dart';

/// Enhanced Agora engine wrapper with production-grade error handling
/// Replaces EnhancedAgoraService with cleaner interface
/// Reference: https://api-ref.agora.io/en/video-sdk/flutter/6.x/API/class_irtcengine.html
class CallEngine {
  static CallEngine? _instance;
  static CallEngine get instance => _instance ??= CallEngine._();
  CallEngine._();

  RtcEngine? _engine;
  bool _isInitialized = false;
  bool _isJoined = false;
  bool _isJoining = false;
  String? _currentChannelId;
  CallType? _currentCallType;
  // Removed unused _localUid field
  final Map<int, bool> _remoteUsers = {};

  // Media state
  bool _isMuted = false;
  bool _isVideoEnabled = true;
  bool _isSpeakerEnabled = false;
  bool _isFrontCamera = true;

  final CallLogger _logger = CallLogger.instance;
  final AgoraTokenService _tokenService = AgoraTokenService();
  final StreamController<Map<String, dynamic>> _eventController =
      StreamController.broadcast();

  // Event callbacks
  Function(String userId)? onUserJoined;
  Function(String userId)? onUserLeft;
  Function(String state)? onConnectionStateChanged;
  Function(String error)? onError;
  Function()? onJoinSuccess;

  // Getters
  RtcEngine? get engine => _engine;
  bool get isInitialized => _isInitialized;
  bool get isJoined => _isJoined;
  bool get isJoining => _isJoining;
  String? get currentChannelId => _currentChannelId;
  bool get isMuted => _isMuted;
  bool get isVideoEnabled => _isVideoEnabled;
  bool get isSpeakerEnabled => _isSpeakerEnabled;
  bool get isFrontCamera => _isFrontCamera;
  Stream<Map<String, dynamic>> get eventStream => _eventController.stream;
  static const MethodChannel _channel = MethodChannel('com.chattick.app/mic');
  static MethodChannel? cameraChannel =
      Platform.isIOS ? MethodChannel('com.chattick.app/camera') : null;

  /// Initialize Agora engine with production configuration
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _logger.info('Initializing CallEngine');

      // Check permissions first
      await _requestPermissions();

      // Create and initialize engine
      _engine = createAgoraRtcEngine();
      await _engine!.initialize(RtcEngineContext(
        appId: AgoraConfig.appId,
        channelProfile: ChannelProfileType.channelProfileCommunication,
        audioScenario: AudioScenarioType.audioScenarioGameStreaming,
      ));

      // Configure engine settings
      await _configureEngine();

      // Setup event handlers
      _setupEventHandlers();

      _isInitialized = true;
      _logger.info('CallEngine initialized successfully');
    } catch (e, stackTrace) {
      _logger.error('Failed to initialize CallEngine', e, stackTrace);
      throw CallError(
        type: CallErrorType.systemError,
        message: 'Failed to initialize call engine',
        details: e.toString(),
        timestamp: DateTime.now(),
      );
    }
  }

  /// Request necessary permissions
  Future<void> _requestPermissions() async {
    try {
      // Use method channel for iOS microphone permission
      if (Platform.isIOS) {
        // Always call native method first for reliability
        final granted = await _channel.invokeMethod<bool>('requestMic');
        if (granted == true) return;
        throw CallError(
          type: CallErrorType.permissionDenied,
          message:
              'Microphone permission denied. Please enable it in iOS Settings.',
          timestamp: DateTime.now(),
        );
      } else {
        final micStatus =
            await MediaPermissions.instance.requestMicrophonePermission();

        if (micStatus != PermissionStatus.granted) {
          throw CallError(
            type: CallErrorType.permissionDenied,
            message: 'Microphone permission denied',
            timestamp: DateTime.now(),
          );
        }
      }

      if (Platform.isIOS) {
        // Always call native method first for reliability
        final granted =
            await cameraChannel?.invokeMethod<bool>('requestCamera');
        if (granted == true) return;
        throw CallError(
          type: CallErrorType.permissionDenied,
          message:
              'Camera permission denied. Please enable it in iOS Settings.',
          timestamp: DateTime.now(),
        );
      } else {
        final cameraStatus =
            await MediaPermissions.instance.requestCameraPermission();
        if (cameraStatus != PermissionStatus.granted) {
          throw CallError(
            type: CallErrorType.permissionDenied,
            message: 'Camera permission denied',
            timestamp: DateTime.now(),
          );
        }
      }

      _logger.info(
          'All required permissions granted for ${_currentCallType?.name} call');
    } catch (e) {
      _logger.error('Permission request failed', e);
      rethrow;
    }
  }

  /// Configure engine with optimal settings
  Future<void> _configureEngine() async {
    await _engine!.enableAudio();
    await _engine!.enableVideo();

    // Set audio profile for voice calls
    await _engine!.setAudioProfile(
      profile: AudioProfileType.audioProfileDefault,
      scenario: AudioScenarioType.audioScenarioGameStreaming,
    );

    // Enable dual stream mode for better video quality management
    await _engine!.enableDualStreamMode(enabled: true);

    // Configure video encoder
    await _engine!.setVideoEncoderConfiguration(
      const VideoEncoderConfiguration(
        dimensions: VideoDimensions(width: 640, height: 480),
        frameRate: 15,
        bitrate: 0, // Auto bitrate
      ),
    );
  }

  /// Setup comprehensive event handlers
  void _setupEventHandlers() {
    _engine!.registerEventHandler(RtcEngineEventHandler(
      onJoinChannelSuccess: (connection, elapsed) {
        _logger.info('Joined channel: ${connection.channelId}');
        _isJoined = true;
        _isJoining = false;
        _currentChannelId = connection.channelId;
        // local uid available on connection.localUid if needed

        // Notify higher layer
        onJoinSuccess?.call();

        _eventController.add({
          'type': 'joinChannelSuccess',
          'channelId': connection.channelId,
          'uid': connection.localUid,
        });
      },
      onUserJoined: (connection, uid, elapsed) {
        _logger.info('User joined: $uid');
        _remoteUsers[uid] = true;
        onUserJoined?.call(uid.toString());

        _eventController.add({
          'type': 'userJoined',
          'uid': uid,
        });
      },
      onUserOffline: (connection, uid, reason) {
        _logger.info('User offline: $uid, reason: $reason');
        _remoteUsers.remove(uid);
        onUserLeft?.call(uid.toString());

        _eventController.add({
          'type': 'userOffline',
          'uid': uid,
          'reason': reason.toString(),
        });
      },
      onConnectionStateChanged: (connection, state, reason) {
        _logger.info('Connection state changed: $state, reason: $reason');
        onConnectionStateChanged?.call(state.toString());

        _eventController.add({
          'type': 'connectionStateChanged',
          'state': state.toString(),
          'reason': reason.toString(),
        });
      },
      onError: (err, msg) {
        _logger.error('Agora engine error: $err - $msg');
        onError?.call('$err: $msg');

        _eventController.add({
          'type': 'error',
          'errorCode': err.toString(),
          'message': msg,
        });
      },
      onLeaveChannel: (connection, stats) {
        _logger.info('Left channel: ${connection.channelId}');
        _isJoined = false;
        _isJoining = false;
        _currentChannelId = null;
        // cleared local uid (not stored)
        _remoteUsers.clear();

        _eventController.add({
          'type': 'leaveChannel',
          'channelId': connection.channelId,
        });
      },
      onRemoteVideoStateChanged: (connection, uid, state, reason, elapsed) {
        _logger.info('Remote video state changed: $uid, state: $state');

        _eventController.add({
          'type': 'remoteVideoStateChanged',
          'uid': uid,
          'state': state.toString(),
          'reason': reason.toString(),
        });
      },
      onRemoteAudioStateChanged: (connection, uid, state, reason, elapsed) {
        _logger.info('Remote audio state changed: $uid, state: $state');

        _eventController.add({
          'type': 'remoteAudioStateChanged',
          'uid': uid,
          'state': state.toString(),
          'reason': reason.toString(),
        });
      },
      // NEW: per-interval RTC stats
      onRtcStats: (RtcConnection connection, RtcStats stats) {
        _eventController.add({
          'type': 'rtcStats',
          'txKBitRate': stats.txKBitRate,
          'rxKBitRate': stats.rxKBitRate,
          'userCount': stats.userCount,
        });
      },
      // NEW: network uplink/downlink quality
      onNetworkQuality: (RtcConnection connection, int uid,
          QualityType txQuality, QualityType rxQuality) {
        _eventController.add({
          'type': 'networkQuality',
          'txQuality': txQuality.toString(),
          'rxQuality': rxQuality.toString(),
        });
      },
    ));
  }

  /// Join channel with enhanced error handling and token management
  Future<void> joinChannel({
    required String channelId,
    required CallType callType,
    String? token,
    int uid = 0,
  }) async {
    if (!_isInitialized) {
      throw CallError(
        type: CallErrorType.systemError,
        message: 'Engine not initialized',
        timestamp: DateTime.now(),
      );
    }

    if (_isJoined) {
      _logger
          .warning('Join skipped: already joined channel $_currentChannelId');
      return;
    }
    if (_isJoining) {
      _logger
          .warning('Join skipped: already joining channel $_currentChannelId');
      return;
    }

    try {
      _isJoining = true;
      _logger.info('Joining channel: $channelId, type: $callType');
      _currentCallType = callType;

      // Resolve token
      String resolvedToken = token ?? '';
      if ((token == null || token.isEmpty)) {
        try {
          resolvedToken =
              await _tokenService.fetchToken(channelId: channelId, uid: uid);
          _logger.info('Obtained Agora token from Cloud Function');
        } catch (e) {
          _logger.warning('Failed to fetch Agora token: $e');
          if (!AgoraConfig.isDevelopmentMode) {
            throw CallError(
              type: CallErrorType.channelJoinFailed,
              message: 'Failed to obtain Agora token',
              details: e.toString(),
              timestamp: DateTime.now(),
            );
          }
          resolvedToken = '';
        }
      }

      // Prepare media before join for instant local preview
      if (callType == CallType.video) {
        await _engine!.enableVideo();
        await _engine!.startPreview();
      } else {
        await _engine!.disableVideo();
      }

      // Configure media options
      final options = ChannelMediaOptions(
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        channelProfile: ChannelProfileType.channelProfileCommunication,
        publishMicrophoneTrack: true,
        publishCameraTrack: callType == CallType.video,
        autoSubscribeAudio: true,
        autoSubscribeVideo: callType == CallType.video,
      );

      await _engine!.joinChannel(
        token: resolvedToken,
        channelId: channelId,
        uid: uid,
        options: options,
      );

      _logger.info('Channel join initiated successfully');
    } catch (e, stackTrace) {
      _isJoining = false;
      _logger.error('Failed to join channel', e, stackTrace);
      throw CallError(
        type: CallErrorType.channelJoinFailed,
        message: 'Failed to join channel: $channelId',
        details: e.toString(),
        timestamp: DateTime.now(),
      );
    }
  }

  /// Leave current channel
  Future<void> leaveChannel() async {
    if (!_isJoined) return;

    try {
      _logger.info('Leaving channel: $_currentChannelId');

      await _engine!.leaveChannel();
      await _engine!.stopPreview();

      _isJoined = false;
      _isJoining = false;
      _currentChannelId = null;
      _currentCallType = null;
      // cleared local uid (not stored)
      _remoteUsers.clear();

      _logger.info('Successfully left channel');
    } catch (e, stackTrace) {
      _logger.error('Error leaving channel', e, stackTrace);
    }
  }

  /// Toggle mute state
  Future<void> toggleMute() async {
    await toggleMicrophone();
  }

  /// Toggle microphone mute
  Future<void> toggleMicrophone() async {
    if (!_isJoined) return;

    try {
      _isMuted = !_isMuted;
      await _engine!.muteLocalAudioStream(_isMuted);
      _logger.info('Microphone ${_isMuted ? 'muted' : 'unmuted'}');
    } catch (e, stackTrace) {
      _logger.error('Error toggling microphone', e, stackTrace);
    }
  }

  /// Toggle video state
  Future<void> toggleVideo() async {
    await toggleCamera();
  }

  /// Toggle camera on/off
  Future<void> toggleCamera() async {
    if (!_isJoined || _currentCallType != CallType.video) return;

    try {
      _isVideoEnabled = !_isVideoEnabled;
      await _engine!.muteLocalVideoStream(!_isVideoEnabled);

      if (_isVideoEnabled) {
        await _engine!.startPreview();
      } else {
        await _engine!.stopPreview();
      }

      _logger.info('Camera ${_isVideoEnabled ? 'enabled' : 'disabled'}');
    } catch (e, stackTrace) {
      _logger.error('Error toggling camera', e, stackTrace);
    }
  }

  /// Switch between front and rear camera
  Future<void> switchCamera() async {
    if (!_isJoined || _currentCallType != CallType.video || !_isVideoEnabled) {
      return;
    }

    try {
      await _engine!.switchCamera();
      _isFrontCamera = !_isFrontCamera;
      _logger.info('Switched to ${_isFrontCamera ? 'front' : 'rear'} camera');
    } catch (e, stackTrace) {
      _logger.error('Error switching camera', e, stackTrace);
    }
  }

  /// Enable/disable speaker
  Future<void> toggleSpeaker() async {
    if (!_isJoined) return;

    try {
      _isSpeakerEnabled = !_isSpeakerEnabled;
      await _engine!.setEnableSpeakerphone(_isSpeakerEnabled);
      _logger.info('Speaker ${_isSpeakerEnabled ? 'enabled' : 'disabled'}');
    } catch (e, stackTrace) {
      _logger.error('Error toggling speaker', e, stackTrace);
    }
  }

  /// Explicitly set speaker enabled/disabled (fallback for AudioRouter)
  Future<void> setSpeakerEnabled(bool enabled) async {
    if (!_isInitialized) return;
    try {
      _isSpeakerEnabled = enabled;
      await _engine?.setEnableSpeakerphone(enabled);
      _logger.info('Speaker set to: ${enabled ? 'enabled' : 'disabled'}');
    } catch (e, stackTrace) {
      _logger.error('Error setting speaker state', e, stackTrace);
    }
  }

  /// Get call quality statistics
  Future<Map<String, dynamic>?> getCallStats() async {
    if (!_isJoined) return null;

    try {
      // Note: getConnectionStats method may not be available in current Agora SDK version
      // This is a placeholder implementation
      return {
        'duration': 0,
        'txBytes': 0,
        'rxBytes': 0,
        'txKBitRate': 0,
        'rxKBitRate': 0,
        'users': _remoteUsers.length + 1,
        'lastmileDelay': 0,
        'txPacketLossRate': 0,
        'rxPacketLossRate': 0,
      };
    } catch (e, stackTrace) {
      _logger.error('Error getting call stats', e, stackTrace);
      return null;
    }
  }

  /// Setup video canvas for rendering
  Future<void> setupVideoCanvas({
    required int uid,
    required int viewId,
    bool isLocal = false,
  }) async {
    try {
      final canvas = VideoCanvas(
        uid: uid,
        renderMode: RenderModeType.renderModeFit,
        mirrorMode: isLocal && _isFrontCamera
            ? VideoMirrorModeType.videoMirrorModeEnabled
            : VideoMirrorModeType.videoMirrorModeDisabled,
        view: viewId,
      );

      if (isLocal) {
        await _engine!.setupLocalVideo(canvas);
      } else {
        await _engine!.setupRemoteVideo(canvas);
      }

      _logger.info(
          'Video canvas setup for ${isLocal ? 'local' : 'remote'} uid: $uid');
    } catch (e, stackTrace) {
      _logger.error('Error setting up video canvas', e, stackTrace);
    }
  }

  /// Dispose engine and cleanup resources
  void dispose() {
    _logger.info('Disposing CallEngine');

    if (_isJoined) {
      leaveChannel();
    }

    _engine?.unregisterEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) {},
        onUserJoined: (connection, uid, elapsed) {},
        onUserOffline: (connection, uid, reason) {},
        onConnectionStateChanged: (connection, state, reason) {},
        onError: (err, msg) {},
        onLeaveChannel: (connection, stats) {},
        onRemoteVideoStateChanged: (connection, uid, state, reason, elapsed) {},
        onRemoteAudioStateChanged: (connection, uid, state, reason, elapsed) {},
      ),
    );
    _engine?.release();
    _eventController.close();

    _engine = null;
    _isInitialized = false;
  }

  /// Enable audio
  Future<void> enableAudio() async {
    await _engine?.enableAudio();
  }

  /// Enable local audio
  Future<void> enableLocalAudio(bool enabled) async {
    await _engine?.muteLocalAudioStream(!enabled);
  }

  /// Enable video
  Future<void> enableVideo() async {
    await _engine?.enableVideo();
  }

  /// Enable local video
  Future<void> enableLocalVideo(bool enabled) async {
    await _engine?.muteLocalVideoStream(!enabled);
  }

  /// Renew token
  Future<void> renewToken(String token) async {
    await _engine?.renewToken(token);
  }

  /// Get RTC engine instance
  RtcEngine? get rtcEngine => _engine;
}
