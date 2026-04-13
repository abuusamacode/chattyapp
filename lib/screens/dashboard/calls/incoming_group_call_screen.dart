import 'package:chattik/l10n/app_localizations.dart' show AppLocalizations;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'provider/production_call_provider.dart';
import 'model/call_logs_model.dart';
import 'model/group_call_model.dart';

class IncomingGroupCallScreen extends ConsumerWidget {
  final GroupCallModel groupCall;

  const IncomingGroupCallScreen({
    super.key,
    required this.groupCall,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final isVideo = groupCall.callType == CallType.video;
    final participantCount = groupCall.participants.length;
    final participantNames =
        groupCall.participants.take(3).map((p) => p.userName).join(', ');
    final additionalCount = participantCount > 3 ? participantCount - 3 : 0;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Column(
        children: [
          // Top section with gradient background
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colorScheme.primary.withValues(alpha: 0.8),
                    colorScheme.primaryContainer.withValues(alpha: 0.6),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  // Close button
                  Positioned(
                    top: 50.h,
                    right: 20.w,
                    child: IconButton(
                      icon: Icon(Icons.close, color: Colors.white),
                      onPressed: () async {
                        await ref
                            .read(unifiedCallStateNotifierProvider.notifier)
                            .declineGroupCall();
                        Navigator.of(context).pop();
                      },
                    ),
                  ),

                  // Call info
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Group icon
                        Container(
                          width: 120.w,
                          height: 120.h,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.group,
                            size: 60.sp,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 24.h),

                        // Group name
                        Text(
                          groupCall.groupName,
                          style: textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8.h),

                        // Call type and participants info
                        Text(
                          isVideo
                              ? AppLocalizations.of(context)!.incomingGroupVideoCall
                              : AppLocalizations.of(context)!.incomingGroupCall,
                          style: textTheme.bodyLarge?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        SizedBox(height: 4.h),

                        // Participants preview
                        Text(
                          additionalCount > 0
                              ? '$participantNames ${AppLocalizations.of(context)!.and} $additionalCount ${AppLocalizations.of(context)!.others}'
                              : participantNames,
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom section with action buttons
          Expanded(
            flex: 1,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 20.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Decline button
                  GestureDetector(
                    onTap: () async {
                      await ref
                          .read(unifiedCallStateNotifierProvider.notifier)
                          .declineGroupCall();
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      width: 70.w,
                      height: 70.h,
                      decoration: BoxDecoration(
                        color: colorScheme.error,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.error.withValues(alpha: 0.3),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.call_end,
                        color: Colors.white,
                        size: 32.sp,
                      ),
                    ),
                  ),

                  // Accept button
                  GestureDetector(
                    onTap: () async {
                      try {
                        // Join the group call using unified provider (routes to coordinator)
                        await ref
                            .read(unifiedCallStateNotifierProvider.notifier)
                            .acceptGroupCall(callId: groupCall.callId);

                        // Do not navigate here. CallNavigator will present the active call screen.
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(AppLocalizations.of(context)!.errorJoiningCall)),
                        );
                      }
                    },
                    child: Container(
                      width: 70.w,
                      height: 70.h,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withValues(alpha: 0.3),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Icon(
                        isVideo ? Icons.videocam : Icons.call,
                        color: Colors.white,
                        size: 32.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
