import 'dart:async';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/calls/provider/production_call_provider.dart';
import 'package:chattik/screens/dashboard/calls/model/call_logs_model.dart';
import 'package:chattik/screens/dashboard/calls/widgets/production_call_controls.dart';
import 'package:chattik/screens/dashboard/calls/widgets/add_participant_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';

import '../../../app_data/service/call/core/call_coordinator.dart'
    as coordinator;
import 'model/group_call_model.dart';

class GroupVideoCallScreen extends ConsumerStatefulWidget {
  final GroupCallModel groupCall;
  final bool isIncoming;

  const GroupVideoCallScreen({
    super.key,
    required this.groupCall,
    this.isIncoming = false,
  });

  @override
  ConsumerState<GroupVideoCallScreen> createState() =>
      _GroupVideoCallScreenState();
}

class _GroupVideoCallScreenState extends ConsumerState<GroupVideoCallScreen> {
  // Removed local timer and duration; rely on unified call state
  RtcEngine? _engine;
  RtcEngineEventHandler? _rtcHandler; // Add missing handler declaration

  // Track multiple participants
  final Map<int, bool> _remoteVideoStates = {};
  final List<int> _remoteUids = [];
  final Map<int, String> _uidToNameMap = {}; // Map UIDs to participant names
  bool _enforceAllVideosVisible = true; // Enforce all videos visible

  @override
  void initState() {
    super.initState();
    _initCallState();
  }

  Future<void> _initCallState() async {
    _initializeVideoEngine();
  }

  Future<void> _initializeVideoEngine() async {
    try {
      final callCoordinator = ref.read(coordinator.callCoordinatorProvider);
      // Use the correct property name: rtcEngine instead of engine
      _engine = callCoordinator.engine.rtcEngine;

      if (_engine != null) {
        // Set up video event handlers for group calls
        _rtcHandler = RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            print(
                'Group video call: Successfully joined channel ${connection.channelId}');
            // Ensure local video is enabled when joining group video call
            _ensureLocalVideoEnabled();
          },
          onUserJoined: (RtcConnection connection, int uid, int elapsed) {
            print('Group video call: User joined with UID $uid');
            setState(() {
              _remoteUids.add(uid);
              _remoteVideoStates[uid] = true;
            });
            // Ensure all videos are visible when new participant joins
            _ensureAllVideosVisible();
          },
          onUserOffline: (RtcConnection connection, int uid,
              UserOfflineReasonType reason) {
            print('Group video call: User $uid went offline');
            setState(() {
              _remoteUids.remove(uid);
              _remoteVideoStates.remove(uid);
              _uidToNameMap.remove(uid); // Clean up name mapping
            });
          },
          onRemoteVideoStateChanged: (RtcConnection connection,
              int uid,
              RemoteVideoState state,
              RemoteVideoStateReason reason,
              int elapsed) {
            print(
                'Group video call: Remote video state changed for UID $uid - State: $state, Reason: $reason');
            // Track remote video states for proper placeholders
            if (state == RemoteVideoState.remoteVideoStateStopped &&
                reason ==
                    RemoteVideoStateReason.remoteVideoStateReasonRemoteMuted) {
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
        print('Group video call: Event handlers registered successfully');
      }
    } catch (e) {
      print('Error initializing video engine: $e');
    }
  }

  /// Ensure local video is enabled for group video calls
  Future<void> _ensureLocalVideoEnabled() async {
    try {
      final callState = ref.read(unifiedCallStateNotifierProvider);
      if (callState.callType == CallType.video && _engine != null) {
        // Only enable video if user hasn't manually turned it off
        if (callState.isVideoEnabled) {
          await _engine!.enableVideo();
          await _engine!.startPreview();
          print('Local video enabled for group video call');
        }
      }
    } catch (e) {
      print('Error ensuring local video enabled: $e');
    }
  }

  /// Ensure all participant videos are visible in group call (removed auto-toggle)
  Future<void> _ensureAllVideosVisible() async {
    try {
      final callState = ref.read(unifiedCallStateNotifierProvider);
      if (callState.callType == CallType.video &&
          callState.callStatus == CallStatus.answered &&
          _engine != null) {
        // Only enable video streams if user has video enabled
        if (callState.isVideoEnabled) {
          await _engine!.enableVideo();
          await _engine!.startPreview();
          print('Group videos enforced as visible (user preference respected)');
        }
      }
    } catch (e) {
      print('Error ensuring all group videos visible: $e');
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

  Future<void> _endCall() async {
    await ref.read(currentGroupCallProvider.notifier).endActiveGroupCall();
    // if (mounted) {
    //   Navigator.of(context).pop();
    // }
  }

  String _formatCallDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
  }

  /// Build video view for a specific participant by UID with fallback
  Widget _buildParticipantVideoByUid(int uid) {
    if (_engine == null) {
      return _buildVideoPlaceholder(_getParticipantName(uid));
    }

    // Check if this participant has video enabled
    final hasVideo = _remoteVideoStates[uid] ?? false;
    if (!hasVideo) {
      return _buildVideoPlaceholder(_getParticipantName(uid));
    }

    // Get the actual channelId from the call coordinator
    final channelId =
        ref.read(coordinator.callCoordinatorProvider).engine.currentChannelId;

    // Don't create video view if channelId is null/empty
    if (channelId == null || channelId.isEmpty) {
      return _buildVideoPlaceholder(_getParticipantName(uid));
    }

    return AgoraVideoView(
      controller: VideoViewController.remote(
        rtcEngine: _engine!,
        canvas: VideoCanvas(
          uid: uid,
          renderMode: RenderModeType.renderModeFit,
        ),
        connection: RtcConnection(channelId: channelId),
      ),
    );
  }

  /// Get participant name by UID, fallback to generic name
  String _getParticipantName(int uid) {
    // Check if we have a mapped name for this UID
    if (_uidToNameMap.containsKey(uid)) {
      return _uidToNameMap[uid]!;
    }

    // Try to find participant by matching with group call participants
    final groupCallState = ref.read(currentGroupCallProvider);
    final participants = groupCallState.participants;

    // For now, since we don't have a direct UID mapping in GroupCallParticipant,
    // we'll use a more generic approach
    final participantIndex = _remoteUids.indexOf(uid);
    if (participantIndex >= 0 && participantIndex < participants.length) {
      final participant = participants[participantIndex];
      _uidToNameMap[uid] = participant.userName; // Cache the mapping
      return participant.userName;
    }

    // Fallback to a more user-friendly name
    return 'Participant ${_remoteUids.indexOf(uid) + 1}';
  }

  /// Build placeholder for participant without video
  Widget _buildVideoPlaceholder(String name) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 30.r,
              backgroundColor: Colors.grey[300],
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              name,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            Text(
              AppLocalizations.of(context)!.videoOff,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 10.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build local video preview with enhanced visibility
  Widget _buildLocalVideoView() {
    if (_engine == null) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Center(
          child: Icon(
            Icons.videocam_off,
            color: Colors.white70,
            size: 24.r,
          ),
        ),
      );
    }

    final callState = ref.read(unifiedCallStateNotifierProvider);

    // Show placeholder if local video is disabled
    if (!callState.isVideoEnabled) {
      return _buildVideoPlaceholder(AppLocalizations.of(context)!.youVideoOff);
    }

    return AgoraVideoView(
      controller: VideoViewController(
        rtcEngine: _engine!,
        canvas: const VideoCanvas(
          uid: 0, // Local user always has uid 0
          renderMode: RenderModeType.renderModeFit,
        ),
      ),
    );
  }

  /// Enhanced video grid that ensures all participants are visible
  Widget _buildEnhancedVideoGrid() {
    final participantCount = _remoteUids.length;

    // Always include local video in the count
    final totalParticipants = participantCount + 1; // +1 for local user

    if (totalParticipants == 1) {
      // Only local user
      return _buildLocalVideoView();
    } else if (totalParticipants == 2) {
      // Local + 1 remote: split screen layout
      return _buildTwoParticipantLayout();
    } else if (totalParticipants <= 4) {
      // 2-4 participants: 2x2 grid
      return _buildFourParticipantGrid();
    } else if (totalParticipants <= 6) {
      // 5-6 participants: 2x3 grid
      return _buildSixParticipantGrid();
    } else {
      // More than 6: scrollable grid
      return _buildMultiParticipantGrid();
    }
  }

  /// Two participant layout (local + 1 remote)
  Widget _buildTwoParticipantLayout() {
    return Column(
      children: [
        // Remote participant (top half)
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
              child: _buildParticipantVideoByUid(_remoteUids.first),
            ),
          ),
        ),
        // Local participant (bottom half)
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
  }

  /// Four participant grid layout
  Widget _buildFourParticipantGrid() {
    final allParticipants = [0, ..._remoteUids]; // 0 represents local user

    return GridView.builder(
      padding: EdgeInsets.all(4.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 4.w,
        mainAxisSpacing: 4.h,
        childAspectRatio: 1.0,
      ),
      itemCount: allParticipants.length,
      itemBuilder: (context, index) {
        final uid = allParticipants[index];
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.white24),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: uid == 0
                ? _buildLocalVideoView()
                : _buildParticipantVideoByUid(uid),
          ),
        );
      },
    );
  }

  /// Six participant grid layout
  Widget _buildSixParticipantGrid() {
    final allParticipants = [0, ..._remoteUids];

    return GridView.builder(
      padding: EdgeInsets.all(4.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 4.w,
        mainAxisSpacing: 4.h,
        childAspectRatio: 0.75,
      ),
      itemCount: allParticipants.length,
      itemBuilder: (context, index) {
        final uid = allParticipants[index];
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.white24),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: uid == 0
                ? _buildLocalVideoView()
                : _buildParticipantVideoByUid(uid),
          ),
        );
      },
    );
  }

  /// Multi-participant scrollable grid for large groups
  Widget _buildMultiParticipantGrid() {
    final allParticipants = [0, ..._remoteUids];

    return GridView.builder(
      padding: EdgeInsets.all(4.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 4.w,
        mainAxisSpacing: 4.h,
        childAspectRatio: 0.75,
      ),
      itemCount: allParticipants.length,
      itemBuilder: (context, index) {
        final uid = allParticipants[index];
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.white24),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: uid == 0
                ? _buildLocalVideoView()
                : _buildParticipantVideoByUid(uid),
          ),
        );
      },
    );
  }

  void _showAddParticipantDialog() {
    showDialog(
      context: context,
      builder: (context) => AddParticipantDialog(
        onParticipantAdded: () {
          setState(() {});
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final callState = ref.watch(unifiedCallStateNotifierProvider);
    final groupCallState = ref.watch(currentGroupCallProvider);
    final callDuration = callState.callDuration;

    final callStatus = callState.callStatus;
    final hasJoined = groupCallState.isInCall;
    final participants = groupCallState.participants;

    String statusText = '';
    switch (callStatus) {
      case CallStatus.calling:
        statusText = AppLocalizations.of(context)!.calling;
        break;
      case CallStatus.ringing:
        statusText =
            widget.isIncoming ? AppLocalizations.of(context)!.incomingGroupCall : AppLocalizations.of(context)!.ringing;
        break;
      case CallStatus.answered:
        statusText = _formatCallDuration(callDuration);
        break;
      case CallStatus.ended:
        statusText = AppLocalizations.of(context)!.callEnded;
        break;
      default:
        statusText = AppLocalizations.of(context)!.connecting;
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          // endCall
          onPressed: () => _endCall(),
        ),
        title: Text(
          widget.groupCall.groupName,
          style: textTheme.titleLarge?.copyWith(color: Colors.white),
        ),
        actions: [
          if (callStatus == CallStatus.answered)
            IconButton(
              icon: const Icon(Icons.person_add, color: Colors.white),
              onPressed: _showAddParticipantDialog,
            ),
          // Video layout toggle
          if (callStatus == CallStatus.answered && _remoteUids.isNotEmpty)
            IconButton(
              icon: Icon(
                _enforceAllVideosVisible ? Icons.view_module : Icons.fullscreen,
                color: Colors.white,
              ),
              onPressed: () {
                setState(() {
                  _enforceAllVideosVisible = !_enforceAllVideosVisible;
                });
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Video area
          Expanded(
            child: Stack(
              children: [
                // Main video grid - always show enhanced layout when videos are enforced
                if (callStatus == CallStatus.answered &&
                    hasJoined &&
                    _enforceAllVideosVisible)
                  _buildEnhancedVideoGrid()
                else if (callStatus == CallStatus.answered && hasJoined)
                  _buildVideoGrid()
                else
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 60.r,
                          backgroundColor: Colors.grey[300],
                          child: Icon(Icons.group,
                              size: 60.sp, color: Colors.grey[600]),
                        ),
                        SizedBox(height: 20.h),
                        Text(
                          widget.groupCall.groupName,
                          style: textTheme.headlineSmall
                              ?.copyWith(color: Colors.white),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          statusText,
                          style: textTheme.bodyMedium
                              ?.copyWith(color: Colors.white70),
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          '${participants.length} ${AppLocalizations.of(context)!.participants}',
                          style: textTheme.bodySmall
                              ?.copyWith(color: Colors.white60),
                        ),
                      ],
                    ),
                  ),

                // Local video preview (small overlay) - only when not using enhanced grid
                if (callStatus == CallStatus.answered &&
                    hasJoined &&
                    !_enforceAllVideosVisible)
                  Positioned(
                    top: 20.h,
                    right: 20.w,
                    child: Container(
                      width: 120.w,
                      height: 160.h,
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10.r),
                        child: _buildLocalVideoView(),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Call controls
          ProductionCallControls(
            isVideoCall: true,
            isGroupCall: true,
            isIncoming: widget.isIncoming,
            onAcceptCall: widget.isIncoming &&
                    callStatus == CallStatus.ringing &&
                    !hasJoined
                ? () async {
                    await ref
                        .read(currentGroupCallProvider.notifier)
                        .joinGroupCall();
                    // Ensure all videos are visible after joining
                    await _ensureAllVideosVisible();
                  }
                : null,
            onDeclineCall: () async {
              if (widget.isIncoming && callStatus == CallStatus.ringing) {
                await ref
                    .read(currentGroupCallProvider.notifier)
                    .declineGroupCall();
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

  Widget _buildVideoGrid() {
    final participantCount = _remoteUids.length;

    if (participantCount == 0) {
      return _buildLocalVideoView();
    } else if (participantCount == 1) {
      return _buildSingleRemoteVideo();
    } else if (participantCount == 2) {
      return _buildTwoVideoLayout();
    } else if (participantCount <= 4) {
      return _buildFourVideoGrid();
    } else {
      return _buildMultiVideoGrid();
    }
  }

  Widget _buildSingleRemoteVideo() {
    return _buildParticipantVideoByUid(_remoteUids.first);
  }

  Widget _buildTwoVideoLayout() {
    return Column(
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            margin: EdgeInsets.all(4.w),
            child: _buildParticipantVideoByUid(_remoteUids[0]),
          ),
        ),
        Expanded(
          child: Container(
            width: double.infinity,
            margin: EdgeInsets.all(4.w),
            child: _buildParticipantVideoByUid(_remoteUids[1]),
          ),
        ),
      ],
    );
  }

  Widget _buildFourVideoGrid() {
    return GridView.builder(
      padding: EdgeInsets.all(4.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 4.w,
        mainAxisSpacing: 4.h,
      ),
      itemCount: _remoteUids.length,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.white24),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: _buildParticipantVideoByUid(_remoteUids[index]),
          ),
        );
      },
    );
  }

  Widget _buildMultiVideoGrid() {
    return GridView.builder(
      padding: EdgeInsets.all(4.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 4.w,
        mainAxisSpacing: 4.h,
      ),
      itemCount: _remoteUids.length,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.white24),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: _buildParticipantVideoByUid(_remoteUids[index]),
          ),
        );
      },
    );
  }
}
