import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/user_visibility_status.dart';
import '../service/user_visibility_service.dart';

/// State class for user visibility
class UserVisibilityState {
  final UserVisibilityModel visibilityModel;
  final List<ContactListModel> availableContactLists;
  final bool isLoading;
  final String? error;

  const UserVisibilityState({
    required this.visibilityModel,
    required this.availableContactLists,
    this.isLoading = false,
    this.error,
  });

  UserVisibilityState copyWith({
    UserVisibilityModel? visibilityModel,
    List<ContactListModel>? availableContactLists,
    bool? isLoading,
    String? error,
  }) {
    return UserVisibilityState(
      visibilityModel: visibilityModel ?? this.visibilityModel,
      availableContactLists:
          availableContactLists ?? this.availableContactLists,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notifier for managing user visibility state
class UserVisibilityNotifier extends StateNotifier<UserVisibilityState> {
  final UserVisibilityService _service = UserVisibilityService();

  UserVisibilityNotifier()
      : super(UserVisibilityState(
          visibilityModel: UserVisibilityModel.initial(),
          availableContactLists: [],
          isLoading: false,
        )) {
    _initialize();
  }

  /// Initialize visibility settings
  Future<void> _initialize() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final visibilityModel = await _service.getUserVisibilitySettings();
      final contactLists = await _service.getAvailableContactLists();

      state = state.copyWith(
        visibilityModel: visibilityModel,
        availableContactLists: contactLists,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Update visibility status
  Future<void> updateVisibilityStatus({
    required VisibilityStatus status,
    required List<String> selectedContactLists,
    required context,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _service.updateVisibilityStatus(
        status: status,
        selectedContactLists: selectedContactLists,
        context: context,
      );

      // Refresh the current settings
      final updatedSettings = await _service.getUserVisibilitySettings();
      state = state.copyWith(
        visibilityModel: updatedSettings,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Create a new contact list
  Future<void> createContactList({
    required String name,
    required List<String> contactIds,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final newList = await _service.createContactList(
        name: name,
        contactIds: contactIds,
      );

      final updatedLists = [...state.availableContactLists, newList];
      state = state.copyWith(
        availableContactLists: updatedLists,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Refresh contact lists
  Future<void> refreshContactLists() async {
    try {
      final contactLists = await _service.getAvailableContactLists();
      state = state.copyWith(availableContactLists: contactLists);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Clear error state
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Update activity (call when user is active)
  Future<void> updateActivity() async {
    await _service.updateActivity();
  }

  /// Check and update auto status
  Future<void> checkAutoStatus() async {
    await _service.checkAndUpdateAutoStatus();
  }

  /// Update visibility status for a specific contact list
  Future<void> updateContactListVisibility({
    required String listName,
    required VisibilityStatus status,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedSettings = await _service.updateContactListVisibility(
        listName: listName,
        status: status,
      );

      state = state.copyWith(
        visibilityModel: updatedSettings,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Update visibility status for multiple contact lists at once
  Future<void> updateMultipleContactListVisibility({
    required Map<String, VisibilityStatus> listStatusMap,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedSettings =
          await _service.updateMultipleContactListVisibility(
        listStatusMap: listStatusMap,
      );

      state = state.copyWith(
        visibilityModel: updatedSettings,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Reset to global visibility mode
  Future<void> resetToGlobalVisibility({
    required VisibilityStatus status,
    required List<String> selectedContactLists,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedSettings = await _service.resetToGlobalVisibility(
        status: status,
        selectedContactLists: selectedContactLists,
      );

      state = state.copyWith(
        visibilityModel: updatedSettings,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }
}

/// Provider for user visibility state
final userVisibilityProvider =
    StateNotifierProvider<UserVisibilityNotifier, UserVisibilityState>((ref) {
  return UserVisibilityNotifier();
});

/// Provider for streaming user visibility settings
final userVisibilityStreamProvider = StreamProvider<UserVisibilityModel>((ref) {
  return UserVisibilityService().streamUserVisibilitySettings();
});

/// Provider for streaming real-time status of a specific user
final userRealtimeStatusProvider =
    StreamProvider.family<Map<String, dynamic>, String>((ref, userId) {
  return UserVisibilityService().streamUserRealtimeStatus(userId);
});

/// Provider for getting available contact lists
final availableContactListsProvider =
    FutureProvider<List<ContactListModel>>((ref) {
  return UserVisibilityService().getAvailableContactLists();
});

/// Provider for checking visibility from perspective
final userVisibilityFromPerspectiveProvider = FutureProvider.family<
    VisibilityStatus,
    ({String targetUserId, String viewerUserId})>((ref, params) {
  return UserVisibilityService().getUserVisibilityFromPerspective(
    targetUserId: params.targetUserId,
    viewerUserId: params.viewerUserId,
  );
});

/// Simple provider for the visibility service
final userVisibilityServiceProvider = Provider<UserVisibilityService>((ref) {
  return UserVisibilityService();
});
