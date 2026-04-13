import 'package:chattik/app_data/resources/resource.dart';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/calls/widgets/production_call_controls.dart';
import 'package:chattik/screens/dashboard/calls/widgets/add_participant_dialog.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:async';
import 'package:chattik/screens/dashboard/calls/provider/production_call_provider.dart';
import 'model/call_logs_model.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:chattik/app_data/service/call/core/call_coordinator.dart'
    as coordinator;

class VideoCallScreen extends ConsumerStatefulWidget {
  final ContactUserModel? contactDetail;
  final bool isIncoming;
  final String? callId;

  const VideoCallScreen({
    super.key,
    this.contactDetail,
    this.isIncoming = false,
    this.callId,
  });

  @override
  ConsumerState<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends ConsumerState<VideoCallScreen> {
  int? _remoteUid;
  RtcEngine? _engine;
  RtcEngineEventHandler? _rtcHandler;

  // Video rendering state
  final Map<int, bool> _remoteVideoStates = {};
  bool _forceVideosVisible = true; // Enforce both videos are visible

  @override
  void initState() {
    super.initState();
    // Call state is managed by CallCoordinator through unified provider
    _initCallState();
  }

  void _initCallState() {
    // Get RTC engine from CallCoordinator for video rendering
    _initializeVideoEngine();
  }

  Future<void> _initializeVideoEngine() async {
    try {
      final callCoordinator = ref.read(coordinator.callCoordinatorProvider);
      // Use the correct property name: rtcEngine instead of engine
      _engine = callCoordinator.engine.rtcEngine;

      if (_engine != null) {
        // Set up video event handlers
        _rtcHandler = RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            print(
                'Video call: Successfully joined channel ${connection.channelId}');
            // Ensure local video is enabled when channel is joined
            _ensureLocalVideoEnabled();
          },
          onUserJoined: (RtcConnection connection, int uid, int elapsed) {
            print('Video call: Remote user joined with UID $uid');
            setState(() {
              _remoteUid = uid;
              _remoteVideoStates[uid] = true;
            });
            // Ensure both videos are visible when remote user joins
            _ensureBothVideosVisible();
          },
          onUserOffline: (RtcConnection connection, int uid,
              UserOfflineReasonType reason) {
            print('Video call: Remote user $uid went offline');
            setState(() {
              _remoteVideoStates.remove(uid);
              if (_remoteUid == uid) {
                _remoteUid = null;
              }
            });
          },
          onRemoteVideoStateChanged: (RtcConnection connection,
              int uid,
              RemoteVideoState state,
              RemoteVideoStateReason reason,
              int elapsed) {
            print(
                'Video call: Remote video state changed for UID $uid - State: $state, Reason: $reason');
            // Ensure remote video stays enabled
            if (state == RemoteVideoState.remoteVideoStateStopped &&
                reason ==
                    RemoteVideoStateReason.remoteVideoStateReasonRemoteMuted) {
              // Remote user disabled video, but we still want to show placeholder
              setState(() {
                _remoteVideoStates[uid] = false;
              });
            } else if (state == RemoteVideoState.remoteVideoStateDecoding ||
                state == RemoteVideoState.remoteVideoStateStarting) {
              setState(() {
                _remoteVideoStates[uid] = true;
              });
            }
          },
        );
        _engine!.registerEventHandler(_rtcHandler!);
        print('Video call: Event handlers registered successfully');
      }
    } catch (e) {
      print('Error initializing video engine: $e');
    }
  }

  /// Ensure local video is enabled for the caller/receiver to see themselves
  Future<void> _ensureLocalVideoEnabled() async {
    try {
      final callState = ref.read(unifiedCallStateNotifierProvider);
      if (callState.callType == CallType.video && _engine != null) {
        // Only enable video if user hasn't manually turned it off
        if (callState.isVideoEnabled) {
          await _engine!.enableVideo();
          await _engine!.startPreview();
          print('Local video enabled for video call');
        }
      }
    } catch (e) {
      print('Error ensuring local video enabled: $e');
    }
  }

  /// Ensure both videos are visible when in a video call (removed auto-toggle)
  Future<void> _ensureBothVideosVisible() async {
    try {
      final callState = ref.read(unifiedCallStateNotifierProvider);
      if (callState.callType == CallType.video &&
          callState.callStatus == CallStatus.answered &&
          _engine != null) {
        // Only enable video streams if user has video enabled
        if (callState.isVideoEnabled) {
          await _engine!.enableVideo();
          await _engine!.startPreview();
          print('Both videos enforced as visible (user preference respected)');
        }
      }
    } catch (e) {
      print('Error ensuring both videos visible: $e');
    }
  }

  @override
  void dispose() {
    if (_rtcHandler != null) {
      _engine?.unregisterEventHandler(_rtcHandler!);
      _rtcHandler = null;
    }
    super.dispose();
  }

  void _endCall() async {
    // End call; usage recording is handled centrally by the call provider/enforcer
    await ref.read(unifiedCallStateNotifierProvider.notifier).endCall();
    // Navigation is handled by CallNavigator; no manual pop here.
  }

  void _showAddParticipantDialog() {
    showDialog(
      context: context,
      builder: (context) => AddParticipantDialog(
        onParticipantAdded: () {
          // Refresh the call state to show new participants
          setState(() {});
        },
      ),
    );
  }

  String _formatCallDuration(int seconds) {
    String formatDuration(int seconds) {
      final minutes = seconds ~/ 60;
      final remainingSeconds = seconds % 60;
      return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
    }

    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${formatDuration(minutes * 60 + secs)}';
    } else {
      return formatDuration(seconds);
    }
  }

  /// Build a dual video layout that always shows both local and remote videos
  Widget _buildDualVideoLayout() {
    final callState = ref.read(unifiedCallStateNotifierProvider);
    final bool hasRemote = _remoteUid != null;
    final bool isVideoCall = callState.callType == CallType.video;
    final bool isAnswered = callState.callStatus == CallStatus.answered;

    if (isVideoCall && isAnswered && hasRemote) {
      // Both participants are in video call - show split screen layout
      return Column(
        children: [
          // Remote user video (top half)
          Expanded(
            flex: 1,
            child: Container(
              width: double.infinity,
              margin: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white24, width: 1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: _buildRemoteVideoView(),
              ),
            ),
          ),

          // Local user video (bottom half)
          Expanded(
            flex: 1,
            child: Container(
              width: double.infinity,
              margin: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white24, width: 1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: _buildLocalVideoView(),
              ),
            ),
          ),
        ],
      );
    } else {
      // Fallback to single video layout when not both connected
      return _buildSingleVideoLayout(hasRemote);
    }
  }

  /// Build single video layout for when only one participant has video
  Widget _buildSingleVideoLayout(bool hasRemote) {
    return Stack(
      children: [
        // Primary video: show remote if present; otherwise show local preview full-screen
        Positioned.fill(
          child: hasRemote ? _buildRemoteVideoView() : _buildLocalVideoView(),
        ),

        // Local PIP when remote is visible
        if (hasRemote)
          Positioned(
            right: 16,
            bottom: 120,
            width: 120,
            height: 180,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(8),
                color: Colors.black54,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: _buildLocalVideoView(),
              ),
            ),
          ),
      ],
    );
  }

  /// Build remote video view with fallback for disabled video
  Widget _buildRemoteVideoView() {
    if (_engine == null || _remoteUid == null) {
      return _buildVideoPlaceholder(
          '${AppLocalizations.of(context)!.waitingFor} ${widget.contactDetail?.name.name ?? AppLocalizations.of(context)!.participants}...');
    }

    final channelId =
        ref.read(coordinator.callCoordinatorProvider).engine.currentChannelId;

    // Don't create video view if channelId is null/empty
    if (channelId == null || channelId.isEmpty) {
      return _buildVideoPlaceholder(widget.contactDetail?.name.name ??
          AppLocalizations.of(context)!.participant);
    }

    // Check if remote video is actually enabled
    final hasRemoteVideo = _remoteVideoStates[_remoteUid] ?? false;

    if (!hasRemoteVideo) {
      return _buildVideoPlaceholder(widget.contactDetail?.name.name ??
          AppLocalizations.of(context)!.participant);
    }

    return AgoraVideoView(
      controller: VideoViewController.remote(
        rtcEngine: _engine!,
        canvas: VideoCanvas(
          uid: _remoteUid!,
          renderMode: RenderModeType.renderModeFit,
        ),
        connection: RtcConnection(channelId: channelId),
      ),
    );
  }

  /// Build local video preview with fallback for disabled video
  Widget _buildLocalVideoView() {
    if (_engine == null) {
      return _buildVideoPlaceholder(AppLocalizations.of(context)!.you);
    }

    final callState = ref.read(unifiedCallStateNotifierProvider);

    // Show placeholder if video is disabled locally
    if (!callState.isVideoEnabled) {
      return _buildVideoPlaceholder(AppLocalizations.of(context)!.youVideoOff);
    }

    return AgoraVideoView(
      controller: VideoViewController(
        rtcEngine: _engine!,
        canvas: const VideoCanvas(
          uid: 0, // Local user
          renderMode: RenderModeType.renderModeFit,
        ),
      ),
    );
  }

  /// Build video placeholder when video is disabled
  Widget _buildVideoPlaceholder(String name) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 40.r,
              backgroundColor: Colors.grey[600],
              child: Icon(
                Icons.person,
                size: 40.r,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              name,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              AppLocalizations.of(context)!.videoOff,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final callState = ref.watch(unifiedCallStateNotifierProvider);

    final contactName = callState.contactName ??
        widget.contactDetail?.name.name ??
        AppLocalizations.of(context)!.unknown;

    String statusText;
    switch (callState.callStatus) {
      case CallStatus.calling:
        statusText = AppLocalizations.of(context)!.calling;
        break;
      case CallStatus.ringing:
        statusText = widget.isIncoming
            ? AppLocalizations.of(context)!.incomingVideoCall
            : AppLocalizations.of(context)!.ringing;
        break;
      case CallStatus.answered:
        statusText = _formatCallDuration(callState.callDuration);
        break;
      default:
        statusText = AppLocalizations.of(context)!.connecting;
    }

    final bool hasRemote = _remoteUid != null;
    final bool isAnswered = callState.callStatus == CallStatus.answered;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: CustomBackButton(onPressed: _endCall),
        actions: [
          IconButton(
            icon: ImageIcon(
              AssetImage(R.images.addMemberIcon),
              size: 20.sp,
              color: colorScheme.primary,
            ),
            onPressed: () {
              _showAddParticipantDialog();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                // Use dual video layout when both participants are connected
                Positioned.fill(
                  child: _forceVideosVisible && isAnswered && hasRemote
                      ? _buildDualVideoLayout()
                      : _buildSingleVideoLayout(hasRemote),
                ),

                // Status and contact overlay when not yet connected
                if (!isAnswered || !hasRemote)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 140,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: 8.h),
                        Text(
                          contactName,
                          style: textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            shadows: [
                              Shadow(blurRadius: 4, color: Colors.black54)
                            ],
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          statusText,
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                            shadows: [
                              Shadow(blurRadius: 4, color: Colors.black54)
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                // Video layout toggle button
                if (isAnswered && hasRemote)
                  Positioned(
                    top: 20.h,
                    right: 20.w,
                    child: IconButton(
                      icon: Icon(
                        _forceVideosVisible
                            ? Icons.picture_in_picture
                            : Icons.fullscreen,
                        color: Colors.white,
                        size: 24.sp,
                      ),
                      onPressed: () {
                        setState(() {
                          _forceVideosVisible = !_forceVideosVisible;
                        });
                      },
                    ),
                  ),
              ],
            ),
          ),
          ProductionCallControls(
            isVideoCall: true,
            isGroupCall: false,
            isIncoming: widget.isIncoming,
            onAcceptCall: widget.isIncoming
                ? () async {
                    await ref
                        .read(unifiedCallStateNotifierProvider.notifier)
                        .answerCall();
                    // Ensure videos are visible after answering
                    await _ensureBothVideosVisible();
                  }
                : null,
            onDeclineCall: () async {
              if (widget.isIncoming) {
                await ref
                    .read(unifiedCallStateNotifierProvider.notifier)
                    .declineCall();
              } else {
                _endCall();
              }
            },
            onEndCall: () async {
              _endCall();
            },
          ),
        ],
      ),
    );
  }
}
