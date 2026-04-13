import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:developer';
import 'provider/production_call_provider.dart';
import 'model/call_logs_model.dart';
import 'package:chattik/app_data/service/call/util/contact_cache.dart';

class IncomingCallScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> callData;

  const IncomingCallScreen({
    super.key,
    required this.callData,
  });

  @override
  ConsumerState<IncomingCallScreen> createState() => _IncomingCallScreenState();
}

class _IncomingCallScreenState extends ConsumerState<IncomingCallScreen> {
  bool _isAnswering = false; // Prevent double answer events
  bool _isCallKitActive = false;

  @override
  void initState() {
    super.initState();
    _checkCallKitStatus();
    _ensureContactInfo();

    // Listen to call state changes and auto-dismiss when call is accepted
    // This allows the call screen pushed by CallCoordinator to be visible
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.listen(unifiedCallStateNotifierProvider, (previous, next) {
          // Dismiss incoming screen when call is accepted (connecting or answered)
          if (next.callStatus == CallStatus.answered ||
              next.callStatus == CallStatus.calling) {
            if (mounted) {
              Navigator.of(context).pop();
            }
          }
        });
      }
    });
  }

  /// CRITICAL FIX: Ensure complete contact info is available before display
  /// This prevents phone numbers from being shown as names
  Future<void> _ensureContactInfo() async {
    final callData = widget.callData;
    final callerId = callData['callerId'] as String?;

    if (callerId == null) return;

    try {
      // Fetch complete contact data (ContactCache now checks local DB first, then Firebase)
      final contact = await ContactCache.instance.getContact(callerId);

      if (contact != null && mounted) {
        setState(() {
          // Update caller photo if available
          if (contact.profileImage != null) {
            widget.callData['callerPhotoUrl'] = contact.profileImage;
          }

          // CRITICAL FIX: Update caller name if current name is incomplete (phone number)
          final currentName = callData['callerName'] as String? ?? 'Unknown';
          if (currentName == callerId ||
              currentName == 'Unknown' ||
              currentName.isEmpty) {
            // Use complete name from contact
            final displayName = contact.name.privacy != PrivacyLevel.private
                ? contact.name.name
                : '@${contact.username}';
            if (displayName.isNotEmpty && displayName != callerId) {
              widget.callData['callerName'] = displayName;
            }
          }
        });
      }
    } catch (e) {
      // Log error but don't fail the call screen
      log('Error ensuring contact info: $e', name: 'IncomingCallScreen');
    }
  }

  /// Check if CallKit is handling this call
  Future<void> _checkCallKitStatus() async {
    try {
      // CallKit support is now handled by CallCoordinator
      // For now, assume CallKit is not active to show custom UI
      _isCallKitActive = false;

      // If CallKit is active, this screen should auto-dismiss as CallKit handles the UI
      if (_isCallKitActive) {
        log('CallKit is active, dismissing custom incoming call screen');
        if (mounted) {
          Navigator.of(context).pop();
        }
      }
    } catch (e) {
      log('Error checking CallKit status: $e');
      _isCallKitActive = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Don't show UI if CallKit is handling the call
    if (_isCallKitActive) {
      return SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final callIdRaw = widget.callData['callId'];
    final callId =
        callIdRaw is String && callIdRaw.isNotEmpty ? callIdRaw : null;
    final callerName = widget.callData['callerName'] ?? 'Unknown';
    final callerPhotoUrl =
        widget.callData['callerPhotoUrl'] as ProfileImageModel?;
    final callType =
        CallType.fromString(widget.callData['callType'] ?? 'voice');

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Top section with caller info
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 40.h),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Profile picture
                    Container(
                      width: 150.w,
                      height: 150.h,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorScheme.primaryContainer,
                      ),
                      child: callerPhotoUrl != null
                          ? CustomProfileAvatar(
                              size: 150,
                              image: callerPhotoUrl.image,
                              privacy: callerPhotoUrl.privacy,
                              name: callerName,
                              username: callerName,
                            )
                          : Icon(
                              Icons.person,
                              size: 80.sp,
                              color: colorScheme.onPrimaryContainer,
                            ),
                    ),

                    SizedBox(height: 20.h),

                    // Caller name
                    Text(
                      callerName,
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: 8.h),

                    // Call type
                    Text(
                      callType == CallType.video
                          ? AppLocalizations.of(context)!.videoCall
                          : AppLocalizations.of(context)!.voiceCall,
                      style: textTheme.bodyLarge?.copyWith(),
                    ),

                    SizedBox(height: 20.h),

                    // Status
                    Text(
                      AppLocalizations.of(context)!.incomingCall,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.primary,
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
                      onTap: _isAnswering
                          ? null
                          : () async {
                              if (_isAnswering) return; // Prevent double tap

                              setState(() {
                                _isAnswering = true;
                              });

                              try {
                                // Decline the call using new unified provider
                                await ref
                                    .read(unifiedCallStateNotifierProvider
                                        .notifier)
                                    .declineCall();

                                // Check for errors
                                final callState =
                                    ref.read(unifiedCallStateNotifierProvider);
                                if (callState.error != null) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(callState.error!)),
                                    );
                                  }
                                  return;
                                }
                                if (mounted) {
                                  Navigator.of(context).pop();
                                }
                              } finally {
                                if (mounted) {
                                  setState(() {
                                    _isAnswering = false;
                                  });
                                }
                              }
                            },
                      child: Container(
                        width: 70.w,
                        height: 70.h,
                        decoration: BoxDecoration(
                          color: colorScheme.error,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.error.withAlpha(77),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.call_end,
                          color: colorScheme.onError,
                          size: 32.sp,
                        ),
                      ),
                    ),

                    // Answer button
                    GestureDetector(
                      onTap: _isAnswering
                          ? null
                          : () async {
                              if (_isAnswering) return; // Prevent double tap

                              setState(() {
                                _isAnswering = true;
                              });

                              // OPTIMIZATION: Fire and forget (optimistic).
                              // The Coordinator handles the state change instantly.
                              // We don't need to await the network result to close this screen.
                              ref
                                  .read(
                                      unifiedCallStateNotifierProvider.notifier)
                                  .acceptCall(callId: callId);

                              // We rely on CallNavigator to close this screen when state changes to 'connecting'
                            },
                      child: Container(
                        width: 70.w,
                        height: 70.h,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withAlpha(77),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          callType == CallType.video
                              ? Icons.videocam
                              : Icons.call,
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
      ),
    );
  }
}
