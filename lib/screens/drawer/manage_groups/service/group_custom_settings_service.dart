import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';

class GroupCustomSettingsService {
  final FirebaseDatabase _realTimeDb = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );
  final _authService = AuthService();

  /// Update user's custom settings for a specific group
  Future<void> updateMyGroupCustomSettings({
    required String groupId,
    required CustomGroupSettings customSettings,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null || user.phoneNumber == null) return;

    final myId = user.phoneNumber!;
    final settingsPath =
        'groupChats/$groupId/members/$myId/customGroupSettings';

    await _realTimeDb.ref(settingsPath).set({
      'wallpaper': customSettings.wallpaper,
      'fontSize': customSettings.fontSize,
      'muteVoiceCalls': customSettings.muteVoiceCalls,
      'muteVideoCalls': customSettings.muteVideoCalls,
      'muteMessages': customSettings.muteMessages,
    });
  }

  /// Get user's custom settings for a specific group
  Stream<CustomGroupSettings> getMyGroupCustomSettingsStream(String groupId) {
    final user = _authService.getCurrentUser();
    if (user == null || user.phoneNumber == null) {
      return Stream.value(CustomGroupSettings(
        wallpaper: '',
        fontSize: 14,
        muteVoiceCalls: false,
        muteVideoCalls: false,
        muteMessages: false,
      ));
    }

    final myId = user.phoneNumber!;
    final settingsRef = _realTimeDb
        .ref('groupChats/$groupId/members/$myId/customGroupSettings');

    return settingsRef.onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) {
        return CustomGroupSettings(
          wallpaper: '',
          fontSize: 14,
          muteVoiceCalls: false,
          muteVideoCalls: false,
          muteMessages: false,
        );
      }

      final settingsMap = Map<String, dynamic>.from(data as Map);
      return CustomGroupSettings.fromJson(settingsMap);
    });
  }

  /// Update wallpaper for group
  Future<void> updateGroupWallpaper({
    required String groupId,
    required String wallpaperUrl,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null || user.phoneNumber == null) return;

    final myId = user.phoneNumber!;
    final settingsPath =
        'groupChats/$groupId/members/$myId/customGroupSettings';

    await _realTimeDb.ref(settingsPath).update({
      'wallpaper': wallpaperUrl,
    });
  }

  /// Update font size for group
  Future<void> updateGroupFontSize({
    required String groupId,
    required int fontSize,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null || user.phoneNumber == null) return;

    final myId = user.phoneNumber!;
    final settingsPath =
        'groupChats/$groupId/members/$myId/customGroupSettings';

    await _realTimeDb.ref(settingsPath).update({
      'fontSize': fontSize,
    });
  }

  /// Update mute settings for group
  Future<void> updateGroupMuteSettings({
    required String groupId,
    CustomGroupSettings? customSettings,
    bool? muteMessages,
    bool? muteVoiceCalls,
    bool? muteVideoCalls,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null || user.phoneNumber == null) return;

    final myId = user.phoneNumber!;
    final settingsPath =
        'groupChats/$groupId/members/$myId/customGroupSettings';

    final updateData = <String, dynamic>{};

    if (muteMessages != null) updateData['muteMessages'] = muteMessages;
    if (muteVoiceCalls != null) updateData['muteVoiceCalls'] = muteVoiceCalls;
    if (muteVideoCalls != null) updateData['muteVideoCalls'] = muteVideoCalls;

    if (updateData.isNotEmpty) {
      await _realTimeDb.ref(settingsPath).update(updateData);
    }
  }
}
