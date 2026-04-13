import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/screens/dashboard/calls/provider/production_call_provider.dart';
import '../model/call_logs_model.dart';
import 'add_participant_dialog.dart';

class ProductionCallControls extends ConsumerWidget {
  final bool isVideoCall;
  final bool isGroupCall;
  final bool isIncoming;
  final VoidCallback? onEndCall;
  final VoidCallback? onAcceptCall;
  final VoidCallback? onDeclineCall;

  const ProductionCallControls({
    super.key,
    required this.isVideoCall,
    this.isGroupCall = false,
    this.isIncoming = false,
    this.onEndCall,
    this.onAcceptCall,
    this.onDeclineCall,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final callState = ref.watch(currentCallStateProvider);
    final callQuality = ref.watch(callQualityProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Call quality indicator
          if (callState.callStatus == CallStatus.answered) ...[
            _buildCallQualityIndicator(callQuality, colorScheme),
            SizedBox(height: 16.h),
          ],

          // Main control buttons
          if (isIncoming && callState.callStatus == CallStatus.ringing)
            _buildIncomingCallControls(context, ref, colorScheme)
          else
            _buildActiveCallControls(context, ref, callState, colorScheme),
        ],
      ),
    );
  }

  Widget _buildCallQualityIndicator(
      CallQualityState quality, ColorScheme colorScheme) {
    Color qualityColor = quality.isGoodQuality ? Colors.green : Colors.orange;
    if (quality.signalStrength <= 1) qualityColor = Colors.red;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: qualityColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: qualityColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.signal_cellular_alt,
            color: qualityColor,
            size: 16.sp,
          ),
          SizedBox(width: 4.w),
          Text(
            '${quality.networkType} • ${quality.latency}ms',
            style: TextStyle(
              color: qualityColor,
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIncomingCallControls(
      BuildContext context, WidgetRef ref, ColorScheme colorScheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Decline button
        _buildCallActionButton(
          icon: Icons.call_end,
          backgroundColor: Colors.red,
          iconColor: Colors.white,
          size: 64.w,
          onPressed: () async {
            if (isGroupCall) {
              await ref
                  .read(currentCallStateProvider.notifier)
                  .declineGroupCall();
            } else {
              await ref.read(currentCallStateProvider.notifier).declineCall();
            }
            onDeclineCall?.call();
          },
        ),

        // Accept button
        _buildCallActionButton(
          icon: Icons.call,
          backgroundColor: Colors.green,
          iconColor: Colors.white,
          size: 64.w,
          onPressed: () async {
            if (isGroupCall) {
              await ref
                  .read(currentCallStateProvider.notifier)
                  .acceptGroupCall();
            } else {
              await ref.read(currentCallStateProvider.notifier).acceptCall();
            }
            onAcceptCall?.call();
          },
        ),
      ],
    );
  }

  Widget _buildActiveCallControls(BuildContext context, WidgetRef ref,
      UnifiedCallState callState, ColorScheme colorScheme) {
    return Column(
      children: [
        // Media controls row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Mute button
            _buildCallActionButton(
              icon: callState.isMuted ? Icons.mic_off : Icons.mic,
              backgroundColor: callState.isMuted
                  ? Colors.red.withOpacity(0.2)
                  : colorScheme.surface,
              iconColor: callState.isMuted ? Colors.red : colorScheme.primary,
              isActive: callState.isMuted,
              onPressed: () async {
                await ref.read(currentCallStateProvider.notifier).toggleMute();
              },
            ),

            // Speaker button
            _buildCallActionButton(
              icon: callState.isSpeakerEnabled
                  ? Icons.volume_up
                  : Icons.volume_down,
              backgroundColor: callState.isSpeakerEnabled
                  ? colorScheme.primary.withOpacity(0.2)
                  : colorScheme.surface,
              iconColor: callState.isSpeakerEnabled
                  ? colorScheme.primary
                  : colorScheme.primary,
              isActive: callState.isSpeakerEnabled,
              onPressed: () async {
                await ref
                    .read(currentCallStateProvider.notifier)
                    .toggleSpeaker();
              },
            ),

            // Video button (only for video calls)
            if (isVideoCall) ...[
              _buildCallActionButton(
                icon: callState.isVideoEnabled
                    ? Icons.videocam
                    : Icons.videocam_off,
                backgroundColor: !callState.isVideoEnabled
                    ? Colors.red.withOpacity(0.2)
                    : colorScheme.surface,
                iconColor: !callState.isVideoEnabled
                    ? Colors.red
                    : colorScheme.primary,
                isActive: !callState.isVideoEnabled,
                onPressed: () async {
                  await ref
                      .read(currentCallStateProvider.notifier)
                      .toggleVideo();
                },
              ),

              // Switch camera button
              _buildCallActionButton(
                icon: Icons.cameraswitch,
                backgroundColor: colorScheme.surface,
                iconColor: colorScheme.primary,
                onPressed: () async {
                  await ref
                      .read(currentCallStateProvider.notifier)
                      .switchCamera();
                },
              ),
            ] else ...[
              // Add person button (always show for active calls)
              _buildCallActionButton(
                icon: Icons.person_add,
                backgroundColor: colorScheme.surface,
                iconColor: colorScheme.primary,
                onPressed: () {
                  _showAddParticipantDialog(context, ref);
                },
              ),
            ],
          ],
        ),

        SizedBox(height: 24.h),

        // End call button
        _buildCallActionButton(
          icon: Icons.call_end,
          backgroundColor: Colors.red,
          iconColor: Colors.white,
          size: 64.w,
          onPressed: () async {
            await ref.read(currentCallStateProvider.notifier).endCall();
            onEndCall?.call();
          },
        ),
      ],
    );
  }

  Widget _buildCallActionButton({
    required IconData icon,
    required Color backgroundColor,
    required Color iconColor,
    required VoidCallback onPressed,
    double size = 48,
    bool isActive = false,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: isActive ? Border.all(color: iconColor, width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(size / 2),
          onTap: onPressed,
          child: Icon(
            icon,
            color: iconColor,
            size: size * 0.4,
          ),
        ),
      ),
    );
  }

  void _showAddParticipantDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AddParticipantDialog(
        onParticipantAdded: () {
          // Refresh call state to update participant list
          ref.read(currentCallStateProvider.notifier).updateMediaState();
        },
      ),
    );
  }
}

/// Call duration display widget
class CallDurationDisplay extends ConsumerWidget {
  const CallDurationDisplay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final callState = ref.watch(currentCallStateProvider);
    final textTheme = Theme.of(context).textTheme;

    if (callState.callStatus != CallStatus.answered) {
      return const SizedBox.shrink();
    }

    return Text(
      _formatDuration(callState.callDuration),
      style: textTheme.titleMedium?.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}

/// Call status display widget
class CallStatusDisplay extends ConsumerWidget {
  final String? contactName;
  final bool isGroupCall;

  const CallStatusDisplay({
    super.key,
    this.contactName,
    this.isGroupCall = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final callState = ref.watch(currentCallStateProvider);
    final textTheme = Theme.of(context).textTheme;

    String statusText = _getStatusText(callState, context);
    String displayName = contactName ?? AppLocalizations.of(context)!.unknown;

    return Column(
      children: [
        Text(
          displayName,
          style: textTheme.headlineSmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 8.h),
        if (callState.callStatus == CallStatus.answered)
          const CallDurationDisplay()
        else
          Text(
            statusText,
            style: textTheme.bodyLarge?.copyWith(
              color: Colors.white.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
        if (isGroupCall && callState.participants.isNotEmpty) ...[
          SizedBox(height: 4.h),
          Text(
            '${callState.participants.length} ${AppLocalizations.of(context)!.participants}',
            style: textTheme.bodySmall?.copyWith(
              color: Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ],
    );
  }

  String _getStatusText(UnifiedCallState callState, BuildContext context) {
    switch (callState.callStatus) {
      case CallStatus.calling:
        return AppLocalizations.of(context)!.calling;
      case CallStatus.ringing:
        return isGroupCall
            ? AppLocalizations.of(context)!.incomingGroupCall
            : AppLocalizations.of(context)!.incomingCall;
      case CallStatus.answered:
        return AppLocalizations.of(context)!.connected;
      case CallStatus.ended:
        return AppLocalizations.of(context)!.callEnded;
      case CallStatus.declined:
        return AppLocalizations.of(context)!.callDeclined;
      case CallStatus.missed:
        return AppLocalizations.of(context)!.missedCall;
      default:
        return AppLocalizations.of(context)!.connecting;
    }
  }
}
