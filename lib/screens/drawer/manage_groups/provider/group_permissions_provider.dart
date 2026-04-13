import 'package:flutter_riverpod/flutter_riverpod.dart';

// Group permissions model
class GroupPermissions {
  final String allowMessages;
  final String allowAudioCalls;
  final String allowVideoCalls;
  final String fileSharing;
  final String allowLinks;
  final String deleteSeenMessages;
  final String deleteUnSendMessages;
  final String messageDisappearing;
  final bool clearMessageOnScreenOff;
  final String sendGroupInvitation;

  const GroupPermissions({
    required this.allowMessages,
    required this.allowAudioCalls,
    required this.allowVideoCalls,
    required this.fileSharing,
    required this.allowLinks,
    required this.deleteSeenMessages,
    required this.deleteUnSendMessages,
    required this.messageDisappearing,
    required this.clearMessageOnScreenOff,
    required this.sendGroupInvitation,
  });

  GroupPermissions copyWith({
    String? allowMessages,
    String? allowAudioCalls,
    String? allowVideoCalls,
    String? fileSharing,
    String? allowLinks,
    String? deleteSeenMessages,
    String? deleteUnSendMessages,
    String? messageDisappearing,
    bool? clearMessageOnScreenOff,
    String? sendGroupInvitation,
  }) {
    return GroupPermissions(
      allowMessages: allowMessages ?? this.allowMessages,
      allowAudioCalls: allowAudioCalls ?? this.allowAudioCalls,
      allowVideoCalls: allowVideoCalls ?? this.allowVideoCalls,
      fileSharing: fileSharing ?? this.fileSharing,
      allowLinks: allowLinks ?? this.allowLinks,
      deleteSeenMessages: deleteSeenMessages ?? this.deleteSeenMessages,
      deleteUnSendMessages: deleteUnSendMessages ?? this.deleteUnSendMessages,
      messageDisappearing: messageDisappearing ?? this.messageDisappearing,
      clearMessageOnScreenOff:
          clearMessageOnScreenOff ?? this.clearMessageOnScreenOff,
      sendGroupInvitation: sendGroupInvitation ?? this.sendGroupInvitation,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'allowMessages': allowMessages,
      'allowAudioCalls': allowAudioCalls,
      'allowVideoCalls': allowVideoCalls,
      'fileSharing': fileSharing,
      'allowLinks': allowLinks,
      'deleteSeenMessages': deleteSeenMessages,
      'deleteUnSendMessages': deleteUnSendMessages,
      'messageDisappearing': messageDisappearing,
      'clearMessageOnScreenOff': clearMessageOnScreenOff,
      'sendGroupInvitation': sendGroupInvitation,
    };
  }
}

// Default permissions
const defaultGroupPermissions = GroupPermissions(
  allowMessages: 'Admin',
  allowAudioCalls: 'Admin',
  allowVideoCalls: 'Admin',
  fileSharing: 'Admin',
  allowLinks: 'Admin',
  deleteSeenMessages: 'never',
  deleteUnSendMessages: 'never',
  messageDisappearing: 'never',
  clearMessageOnScreenOff: false,
  sendGroupInvitation: 'Admin',
);

// Notifier class for managing permissions state
class GroupPermissionsNotifier extends StateNotifier<GroupPermissions> {
  GroupPermissionsNotifier() : super(defaultGroupPermissions);

  void updatePermission(String key, dynamic value) {
    switch (key) {
      case 'allowMessages':
        state = state.copyWith(allowMessages: value as String);
        break;
      case 'allowAudioCalls':
        state = state.copyWith(allowAudioCalls: value as String);
        break;
      case 'allowVideoCalls':
        state = state.copyWith(allowVideoCalls: value as String);
        break;
      case 'fileSharing':
        state = state.copyWith(fileSharing: value as String);
        break;
      case 'allowLinks':
        state = state.copyWith(allowLinks: value as String);
        break;
      case 'deleteSeenMessages':
        state = state.copyWith(deleteSeenMessages: value as String);
        break;
      case 'deleteUnSendMessages':
        state = state.copyWith(deleteUnSendMessages: value as String);
        break;
      case 'messageDisappearing':
        state = state.copyWith(messageDisappearing: value as String);
        break;
      case 'clearMessageOnScreenOff':
        state = state.copyWith(clearMessageOnScreenOff: value as bool);
        break;
      case 'sendGroupInvitation':
        state = state.copyWith(sendGroupInvitation: value as String);
        break;
    }
  }

  void resetToDefault() {
    state = defaultGroupPermissions;
  }
}

// Provider for group permissions
final groupPermissionsProvider =
    StateNotifierProvider<GroupPermissionsNotifier, GroupPermissions>(
  (ref) => GroupPermissionsNotifier(),
);

// Provider for expansion state
final permissionsExpansionProvider = StateProvider<bool>((ref) => false);
