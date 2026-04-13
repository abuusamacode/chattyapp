import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'dart:async';

// State class for group custom settings
class GroupCustomSettingsState {
  final CustomGroupSettings customSettings;
  final bool isLoading;
  final String? error;

  const GroupCustomSettingsState({
    required this.customSettings,
    this.isLoading = false,
    this.error,
  });

  GroupCustomSettingsState copyWith({
    CustomGroupSettings? customSettings,
    bool? isLoading,
    String? error,
  }) {
    return GroupCustomSettingsState(
      customSettings: customSettings ?? this.customSettings,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Notifier for managing group custom settings
class GroupCustomSettingsNotifier
    extends StateNotifier<GroupCustomSettingsState> {
  final String groupId;
  final AuthService _authService = AuthService();
  final FirebaseDatabase _realTimeDb = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );

  StreamSubscription? _settingsSubscription;

  GroupCustomSettingsNotifier({
    required this.groupId,
    required CustomGroupSettings initialSettings,
  }) : super(GroupCustomSettingsState(customSettings: initialSettings)) {
    _setupRealtimeListener();
  }

  /// Setup realtime listener for custom settings changes
  void _setupRealtimeListener() {
    final user = _authService.getCurrentUser();
    if (user?.phoneNumber == null) return;

    final myPhone = user!.phoneNumber!;
    final settingsRef = _realTimeDb
        .ref('groupChats/$groupId/members/$myPhone/customGroupSettings');

    _settingsSubscription = settingsRef.onValue.listen((event) {
      if (event.snapshot.exists && mounted) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        final updatedSettings = CustomGroupSettings.fromJson(data);
        state = state.copyWith(customSettings: updatedSettings);
      }
    });
  }

  /// Update wallpaper setting
  Future<void> updateWallpaper(String wallpaper) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final user = _authService.getCurrentUser();
      if (user?.phoneNumber == null) {
        throw Exception("User not authenticated");
      }

      final myPhone = user?.phoneNumber!;
      final settingsRef = _realTimeDb
          .ref('groupChats/$groupId/members/$myPhone/customGroupSettings');

      await settingsRef.update({'wallpaper': wallpaper});

      // Update local state immediately for better UX
      final updatedSettings = CustomGroupSettings(
        wallpaper: wallpaper,
        fontSize: state.customSettings.fontSize,
        muteVoiceCalls: state.customSettings.muteVoiceCalls,
        muteVideoCalls: state.customSettings.muteVideoCalls,
        muteMessages: state.customSettings.muteMessages,
      );

      state = state.copyWith(
        customSettings: updatedSettings,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: "Failed to update wallpaper: ${e.toString()}",
      );
    }
  }

  /// Update font size setting
  Future<void> updateFontSize(int fontSize) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final user = _authService.getCurrentUser();
      if (user?.phoneNumber == null) {
        throw Exception("User not authenticated");
      }

      final myPhone = user?.phoneNumber!;
      final settingsRef = _realTimeDb
          .ref('groupChats/$groupId/members/$myPhone/customGroupSettings');

      await settingsRef.update({'fontSize': fontSize});

      // Update local state immediately for better UX
      final updatedSettings = CustomGroupSettings(
        wallpaper: state.customSettings.wallpaper,
        fontSize: fontSize,
        muteVoiceCalls: state.customSettings.muteVoiceCalls,
        muteVideoCalls: state.customSettings.muteVideoCalls,
        muteMessages: state.customSettings.muteMessages,
      );

      state = state.copyWith(
        customSettings: updatedSettings,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: "Failed to update font size: ${e.toString()}",
      );
    }
  }

  /// Update mute settings
  Future<void> updateMuteSettings({
    bool? muteVoiceCalls,
    bool? muteVideoCalls,
    bool? muteMessages,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final user = _authService.getCurrentUser();
      if (user?.phoneNumber == null) {
        throw Exception("User not authenticated");
      }

      final myPhone = user?.phoneNumber!;
      final settingsRef = _realTimeDb
          .ref('groupChats/$groupId/members/$myPhone/customGroupSettings');

      final Map<String, dynamic> updates = {};

      if (muteVoiceCalls != null) {
        updates['muteVoiceCalls'] = muteVoiceCalls;
      }
      if (muteVideoCalls != null) {
        updates['muteVideoCalls'] = muteVideoCalls;
      }
      if (muteMessages != null) {
        updates['muteMessages'] = muteMessages;
      }

      if (updates.isNotEmpty) {
        await settingsRef.update(updates);

        // Update local state immediately for better UX
        final updatedSettings = CustomGroupSettings(
          wallpaper: state.customSettings.wallpaper,
          fontSize: state.customSettings.fontSize,
          muteVoiceCalls: muteVoiceCalls ?? state.customSettings.muteVoiceCalls,
          muteVideoCalls: muteVideoCalls ?? state.customSettings.muteVideoCalls,
          muteMessages: muteMessages ?? state.customSettings.muteMessages,
        );

        state = state.copyWith(
          customSettings: updatedSettings,
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: "Failed to update mute settings: ${e.toString()}",
      );
    }
  }

  /// Clear error state
  void clearError() {
    state = state.copyWith(error: null);
  }

  @override
  void dispose() {
    _settingsSubscription?.cancel();
    super.dispose();
  }
}

// Provider for group custom settings notifier
final groupCustomSettingsProvider = StateNotifierProvider.family<
    GroupCustomSettingsNotifier,
    GroupCustomSettingsState,
    ({String groupId, CustomGroupSettings initialSettings})>((ref, params) {
  return GroupCustomSettingsNotifier(
    groupId: params.groupId,
    initialSettings: params.initialSettings,
  );
});

// Provider for group chat font size (for immediate UI updates)
class GroupChatFontSizeNotifier extends StateNotifier<Map<String, int>> {
  GroupChatFontSizeNotifier() : super({});

  void updateFontSize(String groupId, int fontSize) {
    state = {...state, groupId: fontSize};
  }

  int? getFontSize(String groupId) {
    return state[groupId];
  }

  void removeGroup(String groupId) {
    final newState = Map<String, int>.from(state);
    newState.remove(groupId);
    state = newState;
  }
}

// Provider for group chat font size management
final groupChatFontSizeProvider =
    StateNotifierProvider<GroupChatFontSizeNotifier, Map<String, int>>((ref) {
  return GroupChatFontSizeNotifier();
});

// Family provider to get font size for a specific group
final groupChatFontSizePerGroupProvider =
    Provider.family<int?, String>((ref, groupId) {
  final fontSizeMap = ref.watch(groupChatFontSizeProvider);
  return fontSizeMap[groupId];
});

// Provider for group chat wallpaper (for immediate UI updates)
class GroupChatWallpaperNotifier extends StateNotifier<Map<String, String>> {
  GroupChatWallpaperNotifier() : super({});

  void updateWallpaper(String groupId, String wallpaper) {
    state = {...state, groupId: wallpaper};
  }

  String? getWallpaper(String groupId) {
    return state[groupId];
  }

  void removeGroup(String groupId) {
    final newState = Map<String, String>.from(state);
    newState.remove(groupId);
    state = newState;
  }
}

// Provider for group chat wallpaper management
final groupChatWallpaperProvider =
    StateNotifierProvider<GroupChatWallpaperNotifier, Map<String, String>>(
        (ref) {
  return GroupChatWallpaperNotifier();
});

// Family provider to get wallpaper for a specific group
final groupChatWallpaperPerGroupProvider =
    Provider.family<String?, String>((ref, groupId) {
  final wallpaperMap = ref.watch(groupChatWallpaperProvider);
  return wallpaperMap[groupId];
});

// Provider for group chat mute settings (for immediate UI updates)
class GroupMuteSettings {
  final bool muteMessages;
  final bool muteVoiceCalls;
  final bool muteVideoCalls;

  GroupMuteSettings({
    required this.muteMessages,
    required this.muteVoiceCalls,
    required this.muteVideoCalls,
  });
}

class GroupChatMuteNotifier
    extends StateNotifier<Map<String, GroupMuteSettings>> {
  GroupChatMuteNotifier() : super({});

  void updateMuteSettings(String groupId, GroupMuteSettings muteSettings) {
    state = {...state, groupId: muteSettings};
  }

  GroupMuteSettings? getMuteSettings(String groupId) {
    return state[groupId];
  }

  void removeGroup(String groupId) {
    final newState = Map<String, GroupMuteSettings>.from(state);
    newState.remove(groupId);
    state = newState;
  }
}

// Provider for group chat mute management
final groupChatMuteProvider = StateNotifierProvider<GroupChatMuteNotifier,
    Map<String, GroupMuteSettings>>((ref) {
  return GroupChatMuteNotifier();
});

// Family provider to get mute settings for a specific group
final groupChatMutePerGroupProvider =
    Provider.family<GroupMuteSettings?, String>((ref, groupId) {
  final muteMap = ref.watch(groupChatMuteProvider);
  return muteMap[groupId];
});
