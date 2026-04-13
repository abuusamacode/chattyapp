import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_shared_settings_service.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'dart:async';

// Provider for the GroupSharedSettingsService
final groupSharedSettingsServiceProvider =
    Provider<GroupSharedSettingsService>((ref) {
  return GroupSharedSettingsService();
});

// State class for group shared settings
class GroupSharedSettingsState {
  final GroupSharedSettings sharedSettings;
  final List<Map<String, dynamic>> pendingRequests;
  final bool isLoading;
  final String? error;

  const GroupSharedSettingsState({
    required this.sharedSettings,
    this.pendingRequests = const [],
    this.isLoading = false,
    this.error,
  });

  GroupSharedSettingsState copyWith({
    GroupSharedSettings? sharedSettings,
    List<Map<String, dynamic>>? pendingRequests,
    bool? isLoading,
    String? error,
  }) {
    return GroupSharedSettingsState(
      sharedSettings: sharedSettings ?? this.sharedSettings,
      pendingRequests: pendingRequests ?? this.pendingRequests,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Notifier for managing group shared settings state
class GroupSharedSettingsNotifier
    extends StateNotifier<GroupSharedSettingsState> {
  final GroupSharedSettingsService _service;
  final String groupId;
  StreamSubscription<List<Map<String, dynamic>>>? _pendingRequestsSubscription;
  StreamSubscription<GroupSharedSettings>? _sharedSettingsSubscription;

  GroupSharedSettingsNotifier({
    required GroupSharedSettingsService service,
    required this.groupId,
    required GroupSharedSettings initialSettings,
  })  : _service = service,
        super(GroupSharedSettingsState(sharedSettings: initialSettings)) {
    _setupRealtimeListeners();
  }

  /// Setup realtime listeners for both pending requests and shared settings
  void _setupRealtimeListeners() {
    // Listen to pending shared settings requests (for admins)
    _pendingRequestsSubscription =
        _service.getPendingSharedSettingsRequests(groupId).listen(
      (requests) {
        if (mounted) {
          state = state.copyWith(pendingRequests: requests);
        }
      },
      onError: (error) {
        if (mounted) {
          state =
              state.copyWith(error: 'Failed to load pending requests: $error');
        }
      },
    );

    // Listen to shared settings changes in realtime
    _sharedSettingsSubscription =
        _service.getSharedSettingsStream(groupId).listen(
      (newSettings) {
        if (mounted) {
          state = state.copyWith(sharedSettings: newSettings);
        }
      },
      onError: (error) {
        if (mounted) {
          state =
              state.copyWith(error: 'Failed to load shared settings: $error');
        }
      },
    );
  }

  @override
  void dispose() {
    _pendingRequestsSubscription?.cancel();
    _sharedSettingsSubscription?.cancel();
    super.dispose();
  }

  /// Request shared setting change (sends to admins if not admin, applies immediately if admin)
  Future<void> requestSettingChange({
    required String settingKey,
    required bool newValue,
    required BuildContext context,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _service.requestSharedSettingChange(
        groupId: groupId,
        settingKey: settingKey,
        newValue: newValue,
        context: context,
      );

      // The actual update will come through Firebase listeners
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Approve shared setting request (admin only)
  Future<void> approveRequest({
    required String requestId,
    required BuildContext context,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _service.approveSharedSettingRequest(
        groupId: groupId,
        requestId: requestId,
        context: context,
      );

      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Reject shared setting request (admin only)
  Future<void> rejectRequest({
    required String requestId,
    required BuildContext context,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _service.rejectSharedSettingRequest(
        groupId: groupId,
        requestId: requestId,
        context: context,
      );

      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Update shared settings when they change from Firebase (now handled by stream)
  void updateSharedSettings(GroupSharedSettings newSettings) {
    state = state.copyWith(sharedSettings: newSettings);
  }

  /// Clear error state
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Provider for group shared settings notifier
final groupSharedSettingsProvider = StateNotifierProvider.family<
    GroupSharedSettingsNotifier,
    GroupSharedSettingsState,
    ({String groupId, GroupSharedSettings initialSettings})>((ref, params) {
  final service = ref.watch(groupSharedSettingsServiceProvider);
  return GroupSharedSettingsNotifier(
    service: service,
    groupId: params.groupId,
    initialSettings: params.initialSettings,
  );
});
