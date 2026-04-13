import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../provider/user_visibility_provider.dart';
import '../service/user_visibility_service.dart';
import '../model/user_visibility_status.dart';

/// Manages user activity lifecycle and automatic status updates
class UserActivityLifecycleManager extends ConsumerStatefulWidget {
  final Widget child;

  const UserActivityLifecycleManager({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<UserActivityLifecycleManager> createState() =>
      _UserActivityLifecycleManagerState();
}

class _UserActivityLifecycleManagerState
    extends ConsumerState<UserActivityLifecycleManager>
    with WidgetsBindingObserver {
  final UserVisibilityService _visibilityService = UserVisibilityService();
  UserVisibilityModel? _previousSettings;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Initialize and update activity when app starts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _visibilityService.updateActivity();
      _visibilityService.updateLastSeen();
      _initializeVisibilitySettings();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Initialize and store current visibility settings
  Future<void> _initializeVisibilitySettings() async {
    try {
      _previousSettings = await _visibilityService.getUserVisibilitySettings();
    } catch (e) {
      print('Error initializing visibility settings: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    log('App lifecycle state changed: $state');

    switch (state) {
      case AppLifecycleState.resumed:
        // App is back in foreground - restore previous status
        _handleAppResumed();
        break;

      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        // App is in background or inactive - set to away
        _handleAppBackgrounded();
        break;

      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        // App is being terminated - set to offline
        _handleAppTerminated();
        break;
    }
  }

  /// Handle app coming back to foreground
  Future<void> _handleAppResumed() async {
    try {
      // Update activity timestamps
      await _visibilityService.updateActivity();
      await _visibilityService.updateLastSeen();

      // Get current visibility settings
      final currentSettings =
          await _visibilityService.getUserVisibilitySettings();

      // If user has system-generated status, restore it to online
      if (currentSettings.currentStatus == VisibilityStatus.systemGenerated) {
        await _updateRealtimeStatus(VisibilityStatus.online);
      } else {
        // For manual statuses, restore the user's chosen status
        await _updateRealtimeStatus(currentSettings.currentStatus);
      }

      // Check and update auto status
      ref.read(userVisibilityProvider.notifier).checkAutoStatus();
    } catch (e) {
      print('Error handling app resumed: $e');
    }
  }

  /// Handle app going to background or becoming inactive
  Future<void> _handleAppBackgrounded() async {
    try {
      // Update last seen timestamp
      await _visibilityService.updateLastSeen();

      // Get current visibility settings
      final currentSettings =
          await _visibilityService.getUserVisibilitySettings();

      // Only change status for system-generated or online users
      if (currentSettings.currentStatus == VisibilityStatus.systemGenerated ||
          currentSettings.currentStatus == VisibilityStatus.online) {
        await _updateRealtimeStatus(VisibilityStatus.away);
      }
      // For other statuses (do not disturb, invisible), maintain them
    } catch (e) {
      print('Error handling app backgrounded: $e');
    }
  }

  /// Handle app being terminated
  Future<void> _handleAppTerminated() async {
    try {
      // Update last seen timestamp
      await _visibilityService.updateLastSeen();

      // Get current visibility settings
      final currentSettings =
          await _visibilityService.getUserVisibilitySettings();

      // Only change status for system-generated, online, or away users
      if (currentSettings.currentStatus == VisibilityStatus.systemGenerated ||
          currentSettings.currentStatus == VisibilityStatus.online ||
          currentSettings.currentStatus == VisibilityStatus.away) {
        await _updateRealtimeStatus(VisibilityStatus.offline);
      }
      // For other statuses (do not disturb, invisible), maintain them
    } catch (e) {
      print('Error handling app terminated: $e');
    }
  }

  /// Update only the real-time status without changing user's stored preferences
  Future<void> _updateRealtimeStatus(VisibilityStatus status) async {
    try {
      final currentSettings =
          await _visibilityService.getUserVisibilitySettings();

      // Create a temporary settings object with the new status for real-time update
      final tempSettings = currentSettings.copyWith(
        currentStatus: status,
        lastUpdated: DateTime.now(),
      );

      // Update only the real-time database, not the user's stored preferences
      await _visibilityService.updateRealtimeStatus(tempSettings);
    } catch (e) {
      print('Error updating real-time status: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Update activity on any user interaction
        _visibilityService.updateActivity();
        _handleUserActivity();
      },
      onPanUpdate: (_) {
        // Update activity on scrolling or dragging
        _visibilityService.updateActivity();
        _handleUserActivity();
      },
      child: widget.child,
    );
  }

  /// Handle user activity to potentially update status back to online
  Future<void> _handleUserActivity() async {
    try {
      final currentSettings =
          await _visibilityService.getUserVisibilitySettings();

      // If user has system-generated status and is currently away, set back to online
      if (currentSettings.currentStatus == VisibilityStatus.systemGenerated) {
        await _updateRealtimeStatus(VisibilityStatus.online);
      }
    } catch (e) {
      print('Error handling user activity: $e');
    }
  }
}
