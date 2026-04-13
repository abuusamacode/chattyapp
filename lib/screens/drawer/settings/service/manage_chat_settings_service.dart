// filepath: /Users/mac/astuteTech/Chattick/lib/screens/drawer/settings/service/manage_chat_settings_service.dart
import 'dart:async';

import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_settings_service.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_custom_settings_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../../auth/service/auth_service.dart';

/// Service to bulk-update chat appearance settings (font size, wallpaper)
/// across all individual and group chats for the current user.
class ManageChatSettingsService {
  final FirebaseDatabase _realTimeDb = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );
  final _authService = AuthService();
  final ChatSettingsService _chatSettingsService = ChatSettingsService();
  final GroupCustomSettingsService _groupCustomSettingsService =
      GroupCustomSettingsService();

  /// Updates font size for all individual chats and group chats for current user
  Future<void> updateFontSizeForAllChats(double fontSize) async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) return;

    final chatRoomIds = await _getAllIndividualChatRoomIds(myId);
    final groupIds = await _getAllGroupIds(myId);

    // Update individual chats - only update fontSize field
    final individualFutures = chatRoomIds.map((chatRoomId) async {
      final settingsPath = 'chatRooms/$chatRoomId/$myId/chatSettings';
      await _realTimeDb.ref(settingsPath).update({
        'fontSize': fontSize,
      });
    });

    // Update groups (store as int to match group schema)
    final groupFutures = groupIds.map((groupId) async {
      await _groupCustomSettingsService.updateGroupFontSize(
        groupId: groupId,
        fontSize: fontSize.round(),
      );
    });

    await Future.wait([
      ...individualFutures,
      ...groupFutures,
    ]);
  }

  /// Updates wallpaper for all individual chats and group chats for current user
  Future<void> updateWallpaperForAllChats(String wallpaperUrl) async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) return;

    final chatRoomIds = await _getAllIndividualChatRoomIds(myId);
    final groupIds = await _getAllGroupIds(myId);

    // Update individual chats - only update wallpaper field
    final individualFutures = chatRoomIds.map((chatRoomId) async {
      final settingsPath = 'chatRooms/$chatRoomId/$myId/chatSettings';
      await _realTimeDb.ref(settingsPath).update({
        'wallpaper': wallpaperUrl,
      });
    });

    // Update groups
    final groupFutures = groupIds.map((groupId) async {
      await _groupCustomSettingsService.updateGroupWallpaper(
        groupId: groupId,
        wallpaperUrl: wallpaperUrl,
      );
    });

    await Future.wait([
      ...individualFutures,
      ...groupFutures,
    ]);
  }

  // Helpers
  Future<List<String>> _getAllIndividualChatRoomIds(String myId) async {
    final snap = await _realTimeDb.ref('users/$myId/conversations').get();
    if (!snap.exists || snap.value == null) return <String>[];

    final data = Map<dynamic, dynamic>.from(snap.value as Map);
    final List<String> ids = [];
    for (final entry in data.entries) {
      try {
        final map = Map<String, dynamic>.from(entry.value);
        // Prefer chatRoomId field, fallback to key
        final id = (map['chatRoomId'] as String?) ?? entry.key.toString();
        if (id.isNotEmpty) ids.add(id);
      } catch (_) {
        final id = entry.key?.toString();
        if (id != null && id.isNotEmpty) ids.add(id);
      }
    }
    return ids.toSet().toList();
  }

  Future<List<String>> _getAllGroupIds(String myId) async {
    final snap = await _realTimeDb.ref('users/$myId/groups').get();
    if (!snap.exists || snap.value == null) return <String>[];

    final data = Map<dynamic, dynamic>.from(snap.value as Map);
    // Keys are groupIds
    return data.keys.map((e) => e.toString()).toSet().toList();
  }

  Future<ChatSettingsModel> _getMyChatSettings(
      String chatRoomId, String myId) async {
    final path = 'chatRooms/$chatRoomId/$myId/chatSettings';
    final snap = await _realTimeDb.ref(path).get();
    if (snap.exists && snap.value != null) {
      try {
        final map = Map<String, dynamic>.from(snap.value as Map);
        return ChatSettingsModel.fromJson(map);
      } catch (_) {}
    }
    // Fallback defaults
    return ChatSettingsModel(
        wallpaper: '',
        fontSize: 16,
        // deleteSeenMessages: 'never',
        // deleteUnseenMessages: 'never',
        messageDisappearing: 'never',
        muteMessages: false,
        muteVoiceCalls: false,
        muteVideoCalls: false,
        lockChat: false,
        messageDeletionDuration: null);
  }
}
