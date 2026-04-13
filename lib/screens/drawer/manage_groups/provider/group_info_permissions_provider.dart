import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/group_chat_model.dart';
import '../service/group_chat_service.dart';

// State class for group permissions with loading state
class GroupPermissionsState {
  final GroupPermissionsSettings permissions;
  final bool isLoading;
  final String? error;

  const GroupPermissionsState({
    required this.permissions,
    this.isLoading = false,
    this.error,
  });

  GroupPermissionsState copyWith({
    GroupPermissionsSettings? permissions,
    bool? isLoading,
    String? error,
  }) {
    return GroupPermissionsState(
      permissions: permissions ?? this.permissions,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Notifier class for managing group permissions with immediate updates
class GroupInfoPermissionsNotifier
    extends StateNotifier<GroupPermissionsState> {
  final String groupId;
  final GroupChatService _groupChatService = GroupChatService();

  GroupInfoPermissionsNotifier({
    required this.groupId,
    required GroupPermissionsSettings initialPermissions,
  }) : super(GroupPermissionsState(permissions: initialPermissions));

  // Update a specific permission immediately
  Future<void> updatePermission(String permissionKey, String value) async {
    // Optimistically update the UI
    final updatedPermissions = _updatePermissionLocally(permissionKey, value);
    state = state.copyWith(
      permissions: updatedPermissions,
      isLoading: true,
      error: null,
    );

    try {
      // Update on server
      await _groupChatService.updateGroupSettings(
        groupId: groupId,
        permissions: _permissionsToJson(updatedPermissions),
        onSuccess: () {
          state = state.copyWith(isLoading: false);
        },
        onFailed: (error) {
          // Revert the optimistic update on failure
          final revertedPermissions = _revertPermission(permissionKey);
          state = state.copyWith(
            permissions: revertedPermissions,
            isLoading: false,
            error: error,
          );
        },
      );
    } catch (e) {
      // Revert the optimistic update on exception
      final revertedPermissions = _revertPermission(permissionKey);
      state = state.copyWith(
        permissions: revertedPermissions,
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // Update a boolean permission (like clearMessageOnScreenOff)
  Future<void> updateBooleanPermission(String permissionKey, bool value) async {
    // Optimistically update the UI
    final updatedPermissions =
        _updateBooleanPermissionLocally(permissionKey, value);
    state = state.copyWith(
      permissions: updatedPermissions,
      isLoading: true,
      error: null,
    );

    try {
      // Update on server
      await _groupChatService.updateGroupSettings(
        groupId: groupId,
        permissions: _permissionsToJson(updatedPermissions),
        onSuccess: () {
          state = state.copyWith(isLoading: false);
        },
        onFailed: (error) {
          // Revert the optimistic update on failure
          final revertedPermissions = _revertBooleanPermission(permissionKey);
          state = state.copyWith(
            permissions: revertedPermissions,
            isLoading: false,
            error: error,
          );
        },
      );
    } catch (e) {
      // Revert the optimistic update on exception
      final revertedPermissions = _revertBooleanPermission(permissionKey);
      state = state.copyWith(
        permissions: revertedPermissions,
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // Helper method to update permissions locally
  GroupPermissionsSettings _updatePermissionLocally(String key, String value) {
    switch (key) {
      case 'allowMessages':
        return GroupPermissionsSettings(
          allowMessages: value,
          allowAudioCalls: state.permissions.allowAudioCalls,
          allowVideoCalls: state.permissions.allowVideoCalls,
          fileSharing: state.permissions.fileSharing,
          allowLinks: state.permissions.allowLinks,
          deleteSeenMessages: state.permissions.deleteSeenMessages,
          deleteUnSendMessages: state.permissions.deleteUnSendMessages,
          messageDisappearing: state.permissions.messageDisappearing,
          clearMessageOnScreenOff: state.permissions.clearMessageOnScreenOff,
          sendGroupInvitation: state.permissions.sendGroupInvitation,
        );
      case 'allowAudioCalls':
        return GroupPermissionsSettings(
          allowMessages: state.permissions.allowMessages,
          allowAudioCalls: value,
          allowVideoCalls: state.permissions.allowVideoCalls,
          fileSharing: state.permissions.fileSharing,
          allowLinks: state.permissions.allowLinks,
          deleteSeenMessages: state.permissions.deleteSeenMessages,
          deleteUnSendMessages: state.permissions.deleteUnSendMessages,
          messageDisappearing: state.permissions.messageDisappearing,
          clearMessageOnScreenOff: state.permissions.clearMessageOnScreenOff,
          sendGroupInvitation: state.permissions.sendGroupInvitation,
        );
      case 'allowVideoCalls':
        return GroupPermissionsSettings(
          allowMessages: state.permissions.allowMessages,
          allowAudioCalls: state.permissions.allowAudioCalls,
          allowVideoCalls: value,
          fileSharing: state.permissions.fileSharing,
          allowLinks: state.permissions.allowLinks,
          deleteSeenMessages: state.permissions.deleteSeenMessages,
          deleteUnSendMessages: state.permissions.deleteUnSendMessages,
          messageDisappearing: state.permissions.messageDisappearing,
          clearMessageOnScreenOff: state.permissions.clearMessageOnScreenOff,
          sendGroupInvitation: state.permissions.sendGroupInvitation,
        );
      case 'fileSharing':
        return GroupPermissionsSettings(
          allowMessages: state.permissions.allowMessages,
          allowAudioCalls: state.permissions.allowAudioCalls,
          allowVideoCalls: state.permissions.allowVideoCalls,
          fileSharing: value,
          allowLinks: state.permissions.allowLinks,
          deleteSeenMessages: state.permissions.deleteSeenMessages,
          deleteUnSendMessages: state.permissions.deleteUnSendMessages,
          messageDisappearing: state.permissions.messageDisappearing,
          clearMessageOnScreenOff: state.permissions.clearMessageOnScreenOff,
          sendGroupInvitation: state.permissions.sendGroupInvitation,
        );
      case 'allowLinks':
        return GroupPermissionsSettings(
          allowMessages: state.permissions.allowMessages,
          allowAudioCalls: state.permissions.allowAudioCalls,
          allowVideoCalls: state.permissions.allowVideoCalls,
          fileSharing: state.permissions.fileSharing,
          allowLinks: value,
          deleteSeenMessages: state.permissions.deleteSeenMessages,
          deleteUnSendMessages: state.permissions.deleteUnSendMessages,
          messageDisappearing: state.permissions.messageDisappearing,
          clearMessageOnScreenOff: state.permissions.clearMessageOnScreenOff,
          sendGroupInvitation: state.permissions.sendGroupInvitation,
        );
      case 'deleteSeenMessages':
        return GroupPermissionsSettings(
          allowMessages: state.permissions.allowMessages,
          allowAudioCalls: state.permissions.allowAudioCalls,
          allowVideoCalls: state.permissions.allowVideoCalls,
          fileSharing: state.permissions.fileSharing,
          allowLinks: state.permissions.allowLinks,
          deleteSeenMessages: value,
          deleteUnSendMessages: state.permissions.deleteUnSendMessages,
          messageDisappearing: state.permissions.messageDisappearing,
          clearMessageOnScreenOff: state.permissions.clearMessageOnScreenOff,
          sendGroupInvitation: state.permissions.sendGroupInvitation,
        );
      case 'deleteUnSendMessages':
        return GroupPermissionsSettings(
          allowMessages: state.permissions.allowMessages,
          allowAudioCalls: state.permissions.allowAudioCalls,
          allowVideoCalls: state.permissions.allowVideoCalls,
          fileSharing: state.permissions.fileSharing,
          allowLinks: state.permissions.allowLinks,
          deleteSeenMessages: state.permissions.deleteSeenMessages,
          deleteUnSendMessages: value,
          messageDisappearing: state.permissions.messageDisappearing,
          clearMessageOnScreenOff: state.permissions.clearMessageOnScreenOff,
          sendGroupInvitation: state.permissions.sendGroupInvitation,
        );
      case 'messageDisappearing':
        return GroupPermissionsSettings(
          allowMessages: state.permissions.allowMessages,
          allowAudioCalls: state.permissions.allowAudioCalls,
          allowVideoCalls: state.permissions.allowVideoCalls,
          fileSharing: state.permissions.fileSharing,
          allowLinks: state.permissions.allowLinks,
          deleteSeenMessages: state.permissions.deleteSeenMessages,
          deleteUnSendMessages: state.permissions.deleteUnSendMessages,
          messageDisappearing: value,
          clearMessageOnScreenOff: state.permissions.clearMessageOnScreenOff,
          sendGroupInvitation: state.permissions.sendGroupInvitation,
        );
      case 'sendGroupInvitation':
        return GroupPermissionsSettings(
          allowMessages: state.permissions.allowMessages,
          allowAudioCalls: state.permissions.allowAudioCalls,
          allowVideoCalls: state.permissions.allowVideoCalls,
          fileSharing: state.permissions.fileSharing,
          allowLinks: state.permissions.allowLinks,
          deleteSeenMessages: state.permissions.deleteSeenMessages,
          deleteUnSendMessages: state.permissions.deleteUnSendMessages,
          messageDisappearing: state.permissions.messageDisappearing,
          clearMessageOnScreenOff: state.permissions.clearMessageOnScreenOff,
          sendGroupInvitation: value,
        );
      default:
        return state.permissions;
    }
  }

  // Helper method to update boolean permissions locally
  GroupPermissionsSettings _updateBooleanPermissionLocally(
      String key, bool value) {
    switch (key) {
      case 'clearMessageOnScreenOff':
        return GroupPermissionsSettings(
          allowMessages: state.permissions.allowMessages,
          allowAudioCalls: state.permissions.allowAudioCalls,
          allowVideoCalls: state.permissions.allowVideoCalls,
          fileSharing: state.permissions.fileSharing,
          allowLinks: state.permissions.allowLinks,
          deleteSeenMessages: state.permissions.deleteSeenMessages,
          deleteUnSendMessages: state.permissions.deleteUnSendMessages,
          messageDisappearing: state.permissions.messageDisappearing,
          clearMessageOnScreenOff: value,
          sendGroupInvitation: state.permissions.sendGroupInvitation,
        );
      default:
        return state.permissions;
    }
  }

  // Helper method to revert string permission changes
  GroupPermissionsSettings _revertPermission(String key) {
    // This would typically retrieve the original value from a backup or server
    // For now, we'll return the current state (in a real app, you'd store the original)
    return state.permissions;
  }

  // Helper method to revert boolean permission changes
  GroupPermissionsSettings _revertBooleanPermission(String key) {
    // This would typically retrieve the original value from a backup or server
    // For now, we'll return the current state (in a real app, you'd store the original)
    return state.permissions;
  }

  // Convert permissions to JSON for API calls
  Map<String, dynamic> _permissionsToJson(
      GroupPermissionsSettings permissions) {
    return {
      'allowMessages': permissions.allowMessages,
      'allowAudioCalls': permissions.allowAudioCalls,
      'allowVideoCalls': permissions.allowVideoCalls,
      'fileSharing': permissions.fileSharing,
      'allowLinks': permissions.allowLinks,
      'deleteSeenMessages': permissions.deleteSeenMessages,
      'deleteUnSendMessages': permissions.deleteUnSendMessages,
      'messageDisappearing': permissions.messageDisappearing,
      'clearMessageOnScreenOff': permissions.clearMessageOnScreenOff,
      'sendGroupInvitation': permissions.sendGroupInvitation,
    };
  }

  // Clear any error state
  void clearError() {
    if (state.error != null) {
      state = state.copyWith(error: null);
    }
  }
}

// Provider for group info permissions
final groupInfoPermissionsProvider = StateNotifierProvider.family<
    GroupInfoPermissionsNotifier,
    GroupPermissionsState,
    ({
      String groupId,
      GroupPermissionsSettings initialPermissions
    })>((ref, params) {
  return GroupInfoPermissionsNotifier(
    groupId: params.groupId,
    initialPermissions: params.initialPermissions,
  );
});
