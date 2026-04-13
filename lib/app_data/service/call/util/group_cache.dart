// GroupCache: lightweight in‑memory helper for resolving group name & avatar
// without altering existing LocalCallLogModel schema. Falls back to locally
// persisted group conversation (LocalGroupChatRoomModel) so cold start works
// offline if the group was already synced.

import 'dart:convert';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/app_data/service/call/monitoring/call_logger.dart';
import 'package:chattik/local_database/local_database_helper.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/app_data/local/mappers/user_profile_mapper.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GroupCache {
  GroupCache._();
  static GroupCache? _instance;
  static GroupCache get instance => _instance ??= GroupCache._();

  final _logger = CallLogger.instance;

  // groupId -> GroupChatModel (from local persistence)
  final Map<String, GroupChatModel?> _groupCache = {};

  // callId -> groupName (captured during bridge import)
  final Map<String, String> _callGroupName = {};

  // groupId -> groupName override (if captured separately)
  final Map<String, String> _groupNameOverride = {};

  /// Fetch a group model from local Drift database. Caches result.
  /// Returns a fully populated GroupChatModel with all settings and members.
  Future<GroupChatModel?> getGroup(String? groupId) async {
    if (groupId == null || groupId.isEmpty) return null;
    if (_groupCache.containsKey(groupId)) return _groupCache[groupId];

    try {
      final db = LocalDatabaseHelper.database;
      final local = await db.localGroupChatRoomsDao.getGroupById(groupId);
      if (local == null) {
        _groupCache[groupId] = null;
        return null;
      }

      // Parse settings from JSON
      GroupPermissionsSettings permissions;
      try {
        final permissionsJson =
            jsonDecode(local.chatSettingsJson) as Map<String, dynamic>;
        permissions = GroupPermissionsSettings.fromJson(permissionsJson);
      } catch (e) {
        _logger.warning('Failed to parse permissions for $groupId: $e');
        permissions = GroupPermissionsSettings(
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
      }

      GroupSharedSettings sharedSettings;
      try {
        final sharedJson =
            jsonDecode(local.sharedChatSettingsJson) as Map<String, dynamic>;
        sharedSettings = GroupSharedSettings.fromJson(sharedJson);
      } catch (e) {
        _logger.warning('Failed to parse shared settings for $groupId: $e');
        sharedSettings = GroupSharedSettings(
          screenShots: true,
          messageCopy: true,
          messageForwarding: true,
          messageSharing: true,
          messageExport: true,
          messageDeliveryStatus: true,
          saveMediaToGallery: true,
          clearMessageOffscreen: false,
        );
      }

      CustomGroupSettings customSettings;
      try {
        final customJson =
            jsonDecode(local.sharedNotificationJson) as Map<String, dynamic>;
        customSettings = CustomGroupSettings.fromJson(customJson);
      } catch (e) {
        _logger.warning('Failed to parse custom settings for $groupId: $e');
        customSettings = CustomGroupSettings(
          wallpaper: '',
          fontSize: 14,
          muteVoiceCalls: false,
          muteVideoCalls: false,
          muteMessages: false,
        );
      }

      // Fetch group members from participants table and their full profiles
      List<ContactUserModel> members = [];
      List<String> groupAdmins = [];
      try {
        final participants = await db.localChatParticipantsDao
            .getParticipantsByChatRoom(groupId);
        for (final participant in participants) {
          try {
            // Fetch full user profile from LocalUserProfiles
            final userProfileRow =
                await db.localUserProfileDao.getProfileById(participant.userId);
            if (userProfileRow != null) {
              // Use Drift-native mapper (no Isar dependency)
              final contact = toContactUserModelFromDrift(userProfileRow,
                  identifier: participant.userId);
              members.add(contact);
            } else {
              // Fallback: create minimal contact if profile not found
              members.add(ContactUserModel(
                username: participant.userId,
                email: EmailModel(
                  email: '',
                  privacy: PrivacyLevel.private,
                  isVerified: false,
                  canFind: false,
                ),
                phone: PhoneNoModel(
                  number: participant.userId,
                  dialCode: '',
                  canFind: false,
                ),
                name: NameModel(
                  name: participant.customNickname ?? participant.userId,
                  privacy: PrivacyLevel.public,
                ),
                address: null,
                bio: null,
                dob: null,
                profileImage: null,
                gender: null,
                points: 0,
              ));
            }

            if (participant.role == 'admin' || participant.role == 'owner') {
              groupAdmins.add(participant.userId);
            }
          } catch (e) {
            _logger.warning(
                'Failed to fetch profile for ${participant.userId}: $e');
          }
        }
      } catch (e) {
        _logger.warning('Failed to fetch members for $groupId: $e');
      }

      // Create GroupImageModel if image URL exists
      GroupImageModel? groupImage;
      if (local.groupImageUrl != null && local.groupImageUrl!.isNotEmpty) {
        groupImage = GroupImageModel(
          image: Future.value(
              null), // Image file will be loaded separately if needed
          privacy: null,
        );
      }

      final groupModel = GroupChatModel(
        groupId: local.groupId,
        groupName: local.groupName,
        members: members,
        groupImage: groupImage,
        groupCover: null, // Cover image not stored in Drift schema
        groupAdmins: groupAdmins,
        groupDescription: local.groupDescription,
        groupCreator: local.ownerId,
        permissions: permissions,
        sharedSettings: sharedSettings,
        customSettings: customSettings,
        createdAt: Timestamp.fromDate(local.createdAt),
        notification:
            '', // Notification preference parsed from settings if needed
      );

      _groupCache[groupId] = groupModel;
      _logger.info(
          'GroupCache resolved locally groupId=$groupId name=${local.groupName}');
      return groupModel;
    } catch (e) {
      _logger.warning('GroupCache local fetch failed for $groupId: $e');
      _groupCache[groupId] = null;
      return null;
    }
  }

  /// Return best-effort group name using (1) callId stash, (2) override, (3) model.
  Future<String?> getGroupName({String? callId, String? groupId}) async {
    if (callId != null && _callGroupName.containsKey(callId)) {
      return _callGroupName[callId];
    }
    if (groupId != null && _groupNameOverride.containsKey(groupId)) {
      return _groupNameOverride[groupId];
    }
    if (groupId != null) {
      final g = await getGroup(groupId);
      return g?.groupName;
    }
    return null;
  }

  /// Stash group name for a specific call (bridge import scenario).
  void stashCallGroupName(String callId, String groupName) {
    _callGroupName[callId] = groupName;
  }

  /// Stash/override group name globally for a groupId.
  void stashGroupName(String groupId, String groupName) {
    _groupNameOverride[groupId] = groupName;
  }

  /// Optional: expose group image path once available (currently local model stores placeholder info).
  Future<GroupImageModel?> getGroupImage(String? groupId) async {
    final g = await getGroup(groupId);
    return g?.groupImage;
  }

  void clear() {
    _groupCache.clear();
    _callGroupName.clear();
    _groupNameOverride.clear();
  }
}
