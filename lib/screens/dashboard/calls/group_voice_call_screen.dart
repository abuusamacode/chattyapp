import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chattik/app_data/service/call/core/call_coordinator.dart';
import 'package:chattik/core/cache/custom_cache_manager.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/calls/model/call_logs_model.dart';
import 'package:chattik/screens/dashboard/calls/provider/production_call_provider.dart';
import 'package:chattik/screens/dashboard/calls/widgets/production_call_controls.dart';
import 'package:chattik/screens/dashboard/calls/widgets/add_participant_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../app_data/resources/resource.dart';
import 'model/group_call_model.dart';

class GroupVoiceCallScreen extends ConsumerStatefulWidget {
  final GroupCallModel groupCall;
  final bool isIncoming;

  const GroupVoiceCallScreen({
    super.key,
    required this.groupCall,
    this.isIncoming = false,
  });

  @override
  ConsumerState<GroupVoiceCallScreen> createState() =>
      _GroupVoiceCallScreenState();
}

class _GroupVoiceCallScreenState extends ConsumerState<GroupVoiceCallScreen> {
  final _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _initCallState();
  }

  Future<void> _initCallState() async {
    // Initialize call state - the CallCoordinator manages state internally
    // Listen to state changes through Riverpod provider
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _endCall() async {
    await CallCoordinator.instance.endCall();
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

  void _showAddParticipantDialog() {
    showDialog(
      context: context,
      builder: (context) => AddParticipantDialog(
        onParticipantAdded: () {
          // Refresh the group call state to show new participants
          setState(() {});
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final unifiedState = ref.watch(unifiedCallStateNotifierProvider);

    final callStatus = unifiedState.callStatus;
    final participants = widget.groupCall.participants;
    final joinedParticipants = participants
        .where((p) => p.status == GroupCallParticipantStatus.joined)
        .toList();

    // Check if current user has joined the call
    final myId = _authService.getCurrentUser()?.phoneNumber;
    final myParticipant = participants.firstWhere(
      (p) => p.userId == myId,
      orElse: () => GroupCallParticipant(
        userId: myId ?? '',
        userName: '',
        status: GroupCallParticipantStatus.invited,
      ),
    );
    final hasJoined = myParticipant.status == GroupCallParticipantStatus.joined;

    String statusText;
    switch (callStatus) {
      case CallStatus.calling:
        statusText = AppLocalizations.of(context)!.calling;
        break;
      case CallStatus.ringing:
        statusText = AppLocalizations.of(context)!.incomingCall;
        break;
      case CallStatus.answered:
        statusText = _formatCallDuration(unifiedState.callDuration);
        break;
      case CallStatus.ended:
        statusText = AppLocalizations.of(context)!.callEnded;
        break;
      default:
        statusText = AppLocalizations.of(context)!.connecting;
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.onSurface),
          onPressed: _endCall,
        ),
        title: Column(
          children: [
            Text(
              widget.groupCall.groupName,
              style: textTheme.titleMedium,
            ),
            Text(
              '${joinedParticipants.length} ${AppLocalizations.of(context)!.participants}',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
        centerTitle: true,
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
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colorScheme.surface,
                    colorScheme.surfaceContainer,
                  ],
                ),
              ),
              child: Column(
                children: [
                  // Call status
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 20.h),
                    child: Text(
                      statusText,
                      style: textTheme.bodyLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  // Participants grid
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16.w,
                          mainAxisSpacing: 16.h,
                          childAspectRatio: 1.2,
                        ),
                        itemCount: joinedParticipants.length,
                        itemBuilder: (context, index) {
                          final participant = joinedParticipants[index];
                          return _buildParticipantCard(
                              participant, colorScheme, textTheme);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom controls
          ProductionCallControls(
            isIncoming: widget.isIncoming,
            isVideoCall: false,
            isGroupCall: true,
            onAcceptCall: widget.isIncoming &&
                    callStatus == CallStatus.ringing &&
                    !hasJoined
                ? () async {
                    await CallCoordinator.instance
                        .answerCall(widget.groupCall.callId);
                  }
                : null,
            onDeclineCall: () async {
              if (widget.isIncoming && callStatus == CallStatus.ringing) {
                await CallCoordinator.instance
                    .declineCall(widget.groupCall.callId);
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

  Widget _buildParticipantCard(
    GroupCallParticipant participant,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Avatar
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 30.r,
                backgroundImage: participant.userProfileUrl != null
                    ? CachedNetworkImageProvider(
                        cacheManager: CustomCacheManager.instance,
                        participant.userProfileUrl!)
                    : AssetImage(R.images.profilePic) as ImageProvider,
              ),
              // Mute indicator
              if (participant.isMuted)
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: colorScheme.error,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.mic_off,
                    size: 12.sp,
                    color: Colors.white,
                  ),
                ),
            ],
          ),
          SizedBox(height: 8.h),

          // Name
          Text(
            participant.userName,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

          // Status
          Text(
            participant.status.toString().toUpperCase(),
            style: textTheme.bodySmall?.copyWith(
              color: _getStatusColor(participant.status, colorScheme),
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(
      GroupCallParticipantStatus status, ColorScheme colorScheme) {
    switch (status) {
      case GroupCallParticipantStatus.joined:
        return Colors.green;
      case GroupCallParticipantStatus.invited:
      case GroupCallParticipantStatus.ringing:
        return colorScheme.primary;
      case GroupCallParticipantStatus.declined:
      case GroupCallParticipantStatus.left:
        return colorScheme.error;
      default:
        return colorScheme.onSurface.withValues(alpha: 0.6);
    }
  }
}
