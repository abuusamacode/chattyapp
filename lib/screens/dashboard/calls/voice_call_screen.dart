import 'dart:developer';
import 'dart:io';

import 'package:chattik/app_data/resources/resource.dart';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/calls/widgets/production_call_controls.dart';
import 'package:chattik/screens/dashboard/calls/widgets/add_participant_dialog.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/screens/dashboard/calls/provider/production_call_provider.dart';
import 'model/call_logs_model.dart';

class VoiceCallScreen extends ConsumerStatefulWidget {
  final ContactUserModel? contactDetail;
  final bool isIncoming;
  final String? callId;

  const VoiceCallScreen({
    super.key,
    this.contactDetail,
    this.isIncoming = false,
    this.callId,
  });

  @override
  ConsumerState<VoiceCallScreen> createState() => _VoiceCallScreenState();
}

class _VoiceCallScreenState extends ConsumerState<VoiceCallScreen> {
  @override
  void initState() {
    super.initState();
    // Call state is managed by CallCoordinator through unified provider
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _endCall() async {
    await ref.read(unifiedCallStateNotifierProvider.notifier).endCall();
    // Navigation is handled by CallNavigator; no manual pop here.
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
          // Refresh the call state to show new participants
          setState(() {});
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final callState = ref.watch(unifiedCallStateNotifierProvider);

    final contactName = callState.contactName ??
        (widget.contactDetail == null
            ? AppLocalizations.of(context)!.unknown
            : (widget.contactDetail!.name.privacy != PrivacyLevel.private
                ? widget.contactDetail!.name.name
                : '@${widget.contactDetail!.username}'));
    log('Building VoiceCallScreen for $contactName');

    String statusText;
    switch (callState.callStatus) {
      case CallStatus.calling:
        statusText = AppLocalizations.of(context)!.calling;
        break;
      case CallStatus.ringing:
        statusText = AppLocalizations.of(context)!.incomingCall;
        break;
      case CallStatus.answered:
        statusText = _formatCallDuration(callState.callDuration);
        break;
      case CallStatus.declined:
        statusText = AppLocalizations.of(context)!.callDeclined;
        break;
      case CallStatus.failed:
        statusText = AppLocalizations.of(context)!.callFailed;
        break;
      default:
        statusText = AppLocalizations.of(context)!.connecting;
    }

    final profileImage = widget.contactDetail?.profileImage?.image;
    final profilePrivacy = widget.contactDetail?.profileImage?.privacy;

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
            child: SizedBox(
              width: double.infinity,
              child: Stack(
                children: [
                  (profilePrivacy == PrivacyLevel.private)
                      ? Container(
                          width: double.infinity,
                          height: double.infinity,
                          color: colorScheme.surface.withValues(alpha: 0.7),
                        )
                      : Container(
                          width: double.infinity,
                          height: double.infinity,
                          decoration: BoxDecoration(
                            color: colorScheme.surface.withValues(alpha: 0.7),
                          ),
                          child: FutureBuilder<File?>(
                              future: profileImage,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: ImageIcon(
                                      AssetImage(
                                        R.images.profileIcon,
                                      ),
                                      color: colorScheme.onSurface,
                                    ),
                                  );
                                }
                                if (snapshot.hasError) {
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: ImageIcon(
                                      AssetImage(
                                        R.images.profileIcon,
                                      ),
                                      color: colorScheme.onSurface,
                                    ),
                                  );
                                }
                                return snapshot.data != null
                                    ? Image.file(
                                        snapshot.data!,
                                        fit: BoxFit.cover,
                                        opacity: const AlwaysStoppedAnimation<
                                            double>(0.4),
                                        colorBlendMode: BlendMode.darken,
                                      )
                                    : Container(
                                        decoration: BoxDecoration(
                                          color: colorScheme.primary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: ImageIcon(
                                          AssetImage(
                                            R.images.profileIcon,
                                          ),
                                          color: colorScheme.onSurface,
                                        ),
                                      );
                              }),
                        ),
                  Align(
                    alignment: Alignment.center,
                    child: CustomProfileAvatar(
                        size: 150.r,
                        image: profileImage,
                        privacy: profilePrivacy,
                        name: widget.contactDetail?.name.name,
                        username: widget.contactDetail?.username,
                        namePrivacy: widget.contactDetail?.name.privacy),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 98.h,
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                              vertical: 8.h, horizontal: 20.w),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(50.r),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    colorScheme.shadow.withValues(alpha: 0.2),
                                offset: Offset(0, 0),
                                blurRadius: 6,
                                spreadRadius: -4,
                              )
                            ],
                          ),
                          child: Text(
                            contactName,
                            style: textTheme.bodyLarge?.copyWith(
                              fontSize: 14.sp,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                        SizedBox(height: 13.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                              vertical: 8.h, horizontal: 20.w),
                          decoration: BoxDecoration(
                            color: colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(50.r),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    colorScheme.shadow.withValues(alpha: 0.2),
                                offset: Offset(0, 0),
                                blurRadius: 6,
                                spreadRadius: -4,
                              )
                            ],
                          ),
                          child: Text(
                            statusText,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 14.sp,
                              color: colorScheme.primary,
                            ),
                          ),
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          ProductionCallControls(
            isIncoming: widget.isIncoming,
            isVideoCall: false,
            isGroupCall: false,
            onAcceptCall: widget.isIncoming
                ? () async {
                    await ref
                        .read(unifiedCallStateNotifierProvider.notifier)
                        .answerCall();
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
          )
        ],
      ),
    );
  }
}
