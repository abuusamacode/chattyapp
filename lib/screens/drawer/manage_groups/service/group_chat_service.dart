import 'dart:typed_data';
import 'dart:async';

import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:chattik/app_data/service/analytics/analytics_integration_helper.dart';
import 'package:chattik/app_data/service/database_service.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_status_timestamps.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_input_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/helper/media_type_helper.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_conversation_model.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_message_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';
import 'dart:io';

import '../../../auth/service/auth_service.dart';
import '../../../auth/provider/user_provider.dart';
import '../../manage_contacts/model/contact_user_model.dart';
import '../model/group_chat_model.dart';
import '../../../../app_data/service/encryption/strings_encryption_service.dart';
import '../../../../app_data/service/encryption/media_encryption_service.dart';
import '../../../../app_data/provider/defualt_chat_room_settings_provider.dart';
import '../../../../app_data/service/notification_service.dart';
import '../local_database/service/local_group_chat_service.dart';
import '../../../../app_data/repository/messages_repository.dart';
import '../../../../app_data/service/sync/sync_service.dart';
import 'package:chattik/app_data/service/subscription/subscription_enforcer.dart';

class GroupChatService {
  final FirebaseDatabase _realTimeDb = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );
  final _authService = AuthService();
  final FirebaseStorage _storage = FirebaseStorage.instance;
  // Offline-first: repository and sync service
  final MessagesRepository _messagesRepo = MessagesRepositoryImpl();

  // Helper: check whether current user can share files in this group based on group permissions
  Future<bool> _isFileSharingAllowedForUser({
    required String groupId,
    required String userId,
  }) async {
    try {
      final groupRef = _realTimeDb.ref('groupChats/$groupId');
      final snap = await groupRef.get();
      if (!snap.exists) return false;
      final groupData = Map<String, dynamic>.from(snap.value as Map);
      final permissions = Map<String, dynamic>.from(
          (groupData['permissions'] ?? {}) as Map<dynamic, dynamic>);
      final admins = List<String>.from(groupData['groupAdmins'] ?? const []);
      final setting =
          (permissions['fileSharing']?.toString().toLowerCase()) ?? 'admin';

      switch (setting) {
        case 'admin':
        case 'admins':
          return admins.contains(userId);
        case 'members':
        case 'everyone':
        case 'all':
          return true;
        case 'none':
        case 'nobody':
        case 'disabled':
        case 'off':
          return false;
        default:
          // Default to admin-only if unknown value
          return admins.contains(userId);
      }
    } catch (_) {
      // On error, be conservative and disallow
      return false;
    }
  }

  Future<void> createGroupChat({
    required String groupName,
    required String groupDescription,
    String? groupImage,
    required List<ContactUserModel> members,
    required WidgetRef ref,
    Map<String, dynamic>? permissions,
    void Function()? onSuccess,
    void Function(String error)? onError,
  }) async {
    try {
      final defaultChatRoomSettings = ref.read(defaultChatRoomSettingsProvider);

      if (defaultChatRoomSettings == null) {
        onError?.call("Default chat settings not available");
        return;
      }

      final groupRef = _realTimeDb.ref('groupChats');
      final newGroupRef = groupRef.push();
      final groupId = newGroupRef.key!;
      final createdBy = _authService.getCurrentUser()!.uid;

      // Use provided permissions or fall back to default
      final groupPermissions = permissions ??
          {
            'allowMessages': 'Admin',
            'allowAudioCalls': 'Admin',
            'allowVideoCalls': 'Admin',
            'fileSharing': 'Admin',
            'allowLinks': 'Admin',
            'deleteSeenMessages': 'never',
            'deleteUnSendMessages': 'never',
            'messageDisappearing': 'never',
            'clearMessageOnScreenOff': false,
            'sendGroupInvitation': 'Admin',
          };

      // Shared Settings from default settings
      final sharedSettings =
          defaultChatRoomSettings.sharedChatSettings.toJson();

      // Custom Settings for each member from default settings
      final defaultCustomSettings =
          defaultChatRoomSettings.chatSettings.toJson();

      Map<String, String>? uploadResult;
      if (groupImage != null) {
        uploadResult = await uploadGroupImage(
          groupId: groupId,
          imageFile: File(groupImage),
        );
      }

      // Write general group info
      await newGroupRef.set({
        'groupId': groupId,
        'groupName': groupName,
        'groupDescription': groupDescription,
        'groupImage': uploadResult,
        'groupAdmins': [createdBy],
        'groupCreator': createdBy, // Set group creator
        'createdAt': DateTime.now().toIso8601String(),
        'shareSettings': sharedSettings,
        'permissions': groupPermissions,
      });

      // Write each member with their custom settings
      for (final member in members) {
        final memberPhone = member.phone.completePhoneNo;

        // groupChats/{groupId}/members/{userId}
        await newGroupRef.child('members').child(memberPhone).set({
          'customGroupSettings': defaultCustomSettings,
          'notifications': "invited",
        });

        // users/{userId}/groups/{groupId}
        final userGroupRef =
            _realTimeDb.ref('users/$memberPhone/groups/$groupId');
        await userGroupRef.set({
          'groupId': groupId,
          'joinedAt': DateTime.now().toIso8601String(),
        });
      }
      await newGroupRef.child('members').child(createdBy).set({
        'customGroupSettings': defaultCustomSettings,
        'notifications': "invited", // or 'joined'/'admin'
      });
      final currentUserRef =
          _realTimeDb.ref('users/$createdBy/groups/$groupId');
      await currentUserRef.set({
        'groupId': groupId,
        'joinedAt': DateTime.now().toIso8601String(),
      });

      // Track group chat creation analytics
      try {
        await AnalyticsIntegrationHelper.trackChatRoomCreated(
          roomType: 'group',
          participantCount: members.length + 1, // including creator
          hasEncryption: true,
        );
      } catch (e) {
        print('Failed to track group chat creation analytics: $e');
      }
      // Success callback
      if (onSuccess != null) onSuccess();
    } catch (e) {
      // Error callback
      if (onError != null) onError(e.toString());
    }
  }

  /// Upload group image to Firebase Storage
  Future<Map<String, String>?> uploadGroupImage({
    required String groupId,
    required File imageFile,
  }) async {
    try {
      final encryptedBytes = MediaEncryptionService.encryptMedia(
        mediaBytes: await imageFile.readAsBytes(),
        identifier: groupId,
      );
      final fileType = imageFile.path.split('.').last.toLowerCase();
      final fileName =
          "${DateTime.now().millisecondsSinceEpoch}_encrypted.$fileType";
      final ref = _storage.ref().child("group_images/$groupId/$fileName");

      final uploadTask = await ref.putData(
          Uint8List.fromList(encryptedBytes['encryptedBytes'] as List<int>));
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      return {'downloadUrl': downloadUrl, 'iv': encryptedBytes['iv'] as String};
    } catch (e) {
      print('Error uploading group image: $e');
      return null;
    }
  }

  /// Upload group cover image to Firebase Storage
  Future<Map<String, String>?> uploadGroupCoverImage({
    required String groupId,
    required File imageFile,
  }) async {
    try {
      final encryptedBytes = MediaEncryptionService.encryptMedia(
        mediaBytes: await imageFile.readAsBytes(),
        identifier: groupId,
      );
      final fileType = imageFile.path.split('.').last.toLowerCase();
      final fileName =
          "${DateTime.now().millisecondsSinceEpoch}_encrypted.$fileType";
      final ref = _storage.ref().child("group_cover_images/$groupId/$fileName");

      final uploadTask = await ref.putData(
          Uint8List.fromList(encryptedBytes['encryptedBytes'] as List<int>));
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      return {'downloadUrl': downloadUrl, 'iv': encryptedBytes['iv'] as String};
    } catch (e) {
      print('Error uploading group cover image: $e');
      return null;
    }
  }

  Stream<List<GroupChatModel>> streamUserGroups(String userId) {
    final userGroupsRef = _realTimeDb.ref('users/$userId/groups');

    return userGroupsRef.onValue.asyncMap((event) async {
      final groupsData = event.snapshot.value as Map<dynamic, dynamic>?;

      if (groupsData == null) {
        AppLogger.instance
            .i("streamUserGroups: No groups found for user=$userId");
        return [];
      }

      AppLogger.instance.i(
          "streamUserGroups: Found ${groupsData.length} groups for user=$userId -> keys=${groupsData.keys.toList()}");

      final List<GroupChatModel> groups = [];

      try {
        for (final groupId in groupsData.keys) {
          try {
            AppLogger.instance.i("streamUserGroups: Fetching groupId=$groupId");
            final groupRef = _realTimeDb.ref('groupChats/$groupId');
            final groupSnapshot = await groupRef.get();
            final groupData = groupSnapshot.value as Map<dynamic, dynamic>?;

            if (groupData == null) {
              AppLogger.instance.w(
                  "streamUserGroups: groupId=$groupId returned null groupData");
              continue;
            }

            // Raw debug of problematic fields
            AppLogger.instance.i(
                "streamUserGroups: groupId=$groupId raw keys=${groupData.keys.toList()}");
            AppLogger.instance.i(
                "streamUserGroups: groupId=$groupId groupNameType=${groupData['groupName']?.runtimeType} groupDescriptionType=${groupData['groupDescription']?.runtimeType} groupImageType=${groupData['groupImage']?.runtimeType}");

            // Fetch group info
            final groupInfo = Map<String, dynamic>.from(groupData);
            final permissions = Map<String, dynamic>.from(
                (groupData['permissions'] ?? {}) as Map<dynamic, dynamic>);
            final sharedSettings = Map<String, dynamic>.from(
                (groupData['shareSettings'] ?? {}) as Map<dynamic, dynamic>);
            final membersData = Map<String, dynamic>.from(
                (groupData['members'] ?? {}) as Map<dynamic, dynamic>);
            final customSettings = Map<String, dynamic>.from(
                (membersData[userId]?['customGroupSettings'] ?? {})
                    as Map<dynamic, dynamic>);

            AppLogger.instance.i(
                "streamUserGroups: groupId=$groupId membersCount=${membersData.length}");

            final List<ContactUserModel> members = [];

            for (final memberId in membersData.keys) {
              try {
                AppLogger.instance.i(
                    "streamUserGroups: groupId=$groupId fetching member=$memberId");
                final userDoc = await FirebaseFirestore.instance
                    .collection('Users')
                    .doc(memberId)
                    .get();

                if (userDoc.exists) {
                  final userJson = userDoc.data()!;
                  final member = ContactUserModel.fromJson(
                      json: userJson, identifier: memberId);
                  members.add(member);
                } else {
                  AppLogger.instance.w(
                      "streamUserGroups: groupId=$groupId member=$memberId does not exist in Firestore");
                }
              } catch (e, st) {
                AppLogger.instance.e(
                    'streamUserGroups: Error fetching Firestore user $memberId in groupId=$groupId',
                    e,
                    st);
              }
            }

            try {
              final groupModel = GroupChatModel.fromJson(
                groupInfo: groupInfo,
                members: members,
                permissions: permissions,
                sharedSettings: sharedSettings,
                customSettings: customSettings,
              );
              AppLogger.instance.i(
                  "streamUserGroups: Successfully built GroupChatModel groupId=${groupInfo['groupId']} name=${groupInfo['groupName']} members=${members.length}");
              groups.add(groupModel);
            } catch (e, st) {
              AppLogger.instance.e(
                  'streamUserGroups: Error constructing GroupChatModel for groupId=$groupId',
                  e,
                  st);
            }
          } catch (e, st) {
            AppLogger.instance.e(
                'streamUserGroups: Fatal error processing groupId=$groupId',
                e,
                st);
          }
        }
      } on Exception catch (e, st) {
        AppLogger.instance.e(
            "streamUserGroups: Outer try block error for user=$userId", e, st);
      }

      AppLogger.instance.i(
          "streamUserGroups: Returning ${groups.length} hydrated groups for user=$userId");
      return groups;
    });
  }

  // Get group by groupId
  /// CRITICAL FIX: Fixed bug where return was inside loop - now processes all members
  Future<GroupChatModel?> getGroupById(String groupId) async {
    final groupRef = _realTimeDb.ref('groupChats/$groupId');
    final groupSnapshot = await groupRef.get();
    if (!groupSnapshot.exists) return null;
    final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
    final permissions =
        Map<String, dynamic>.from(groupData['permissions'] ?? {});
    final sharedSettings =
        Map<String, dynamic>.from(groupData['shareSettings'] ?? {});
    final membersData = Map<String, dynamic>.from(groupData['members'] ?? {});
    final customSettings = Map<String, dynamic>.from(
        membersData[_authService.getCurrentUser()!.uid]
                ?['customGroupSettings'] ??
            {});
    final List<ContactUserModel> members = [];

    // CRITICAL FIX: Process all members before returning
    for (final memberId in membersData.keys) {
      try {
        final userDoc = await FirebaseFirestore.instance
            .collection('Users')
            .doc(memberId)
            .get();

        if (userDoc.exists) {
          final userJson = userDoc.data()!;
          final member =
              ContactUserModel.fromJson(json: userJson, identifier: memberId);
          members.add(member);
        }
      } catch (e) {
        debugPrint('Error fetching Firestore user $memberId: $e');
        // Continue processing other members even if one fails
      }
    }

    // Return group model with all members after processing all members
    return GroupChatModel.fromJson(
      groupInfo: groupData,
      members: members,
      permissions: permissions,
      sharedSettings: sharedSettings,
      customSettings: customSettings,
    );
  }

  /// Send a text message to a group chat
  Future<void> sendGroupMessage({
    required String groupId,
    required String message,
    required String type,
    required WidgetRef ref,
    Function()? onSuccess,
    required Function(String error) onFailed,
  }) async {
    final user = _authService.getCurrentUser();

    if (user == null) {
      onFailed("User not authenticated or chat settings missing");
      return;
    }

    final myId =
        user.uid; // Used for local storage and Firebase writes below
    final messageId = _realTimeDb.ref().push().key;

    if (messageId == null) {
      onFailed("Message ID could not be generated");
      return;
    }

    // Store message locally first
    await LocalGroupChatService.sendLocalGroupMessage(
      groupId: groupId,
      message: message,
      type: type,
      myId: myId,
      messageId: messageId,
    );

    final encryptedMessage = StringEncryptionService.encryptData(
      data: message,
      identifier: groupId,
    );

    final now = DateTime.now();

    // Get group members to initialize status timestamps
    final groupRef = _realTimeDb.ref('groupChats/$groupId');
    final groupSnapshot = await groupRef.get();

    final Map<String, MessageStatusTimestamps> memberTimestamps = {};

    if (groupSnapshot.exists) {
      final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
      final membersData = Map<String, dynamic>.from(groupData['members'] ?? {});

      // Initialize timestamps for all members except sender
      for (final memberPhone in membersData.keys) {
        if (memberPhone != myId) {
          memberTimestamps[memberPhone] = MessageStatusTimestamps(
            sentAt: now,
          );
        }
      }
    }

    // Create group status timestamps
    final statusTimestamps = GroupMessageStatusTimestamps(
      memberTimestamps: memberTimestamps,
    );

    final messageData = {
      "messageId": messageId,
      "senderId": myId,
      "message": encryptedMessage,
      "type": type,
      "status": "sent",
      "timestamp": now.millisecondsSinceEpoch,
      "statusTimestamps": statusTimestamps.toJson(),
      // Initialize per-member statuses to 'sent' for all recipients
      "memberStatuses": {
        for (final entry in memberTimestamps.entries) entry.key: 'sent'
      },
      "sharedSettings": ref
          .read(defaultChatRoomSettingsProvider)
          ?.sharedChatSettings
          .toJson(),
      "sharedSettingsVersion": 1,
    };

    try {
      // Offline-first: enqueue outbox for background sync instead of direct write
      await _messagesRepo.enqueueGroupMessageOutbox(
        groupId: groupId,
        messageId: messageId,
        firebasePayload: messageData,
      );
      // Trigger background sync (non-blocking)
      unawaited(SyncService().processQueue());

      await storeGroupConversation(
        groupId: groupId,
        message: encryptedMessage,
      );

      // Send FCM group notification including messageId for delivery tracking
      try {
        // Fetch sender display info
        final userDoc = await FirebaseFirestore.instance
            .collection('Users')
            .doc(myId)
            .get();
        String senderName = 'Someone';
        String? profileImageUrl;
        if (userDoc.exists) {
          final userData = userDoc.data()!;
          senderName = StringEncryptionService.decryptData(
            encryptedData: userData['name']?['name'] as String? ?? '',
            identifier: myId,
          );
          profileImageUrl = userDoc['profileImage']?['image'] as String?;
        }

        // Get group name and uid-based members from Firestore Groups collection
        String groupName = 'Group';
        List<String> memberUids = [];
        try {
          final groupDoc = await FirebaseFirestore.instance
              .collection('Groups')
              .doc(groupId)
              .get();
          if (groupDoc.exists) {
            groupName =
                groupDoc.data()?['groupName'] as String? ?? 'Group';
            final membersRaw = groupDoc.data()?['members'];
            if (membersRaw is List) {
              memberUids = membersRaw.cast<String>();
            }
          }
        } catch (_) {}
        try {
          // Record message sent
          final enforcer = ref.read(subscriptionEnforcerProvider.notifier);
          await enforcer.recordMessageSent(count: 1);
        } catch (_) {}
        FirebaseFirestore.instance.collection('Users').doc(myId).update({
          'messageCount': FieldValue.increment(1),
        });
        ref.read(userProvider.notifier).updateMessageCount((1));
        await NotificationService.instance.sendGroupMessageNotification(
          groupId: groupId,
          senderName: senderName,
          messageText: message,
          messageType: MessageTypeExtension.fromString(type),
          memberUids: memberUids,
          groupName: groupName,
          messageId: messageId,
          senderProfileUrl: profileImageUrl,
        );
      } catch (e) {
        debugPrint('Error sending group reply FCM notification: $e');
      }

      if (onSuccess != null) onSuccess();
    } catch (e) {
      // Update local message status to failed
      await LocalGroupChatService.updateGroupMessageStatus(
        groupId: groupId,
        messageId: messageId,
        status: "failed",
      );
      onFailed("Failed to send message");
      print("Error sending group message: $e");
    }
  }

  static final Set<String> _processingMessages = <String>{};

  /// Update group message status for a specific member with timestamp tracking
  Future<void> updateGroupMessageStatusForMemberWithTimestamp({
    required String groupId,
    required String messageId,
    required String memberId,
    required String status, // 'sent', 'delivered', 'seen'
  }) async {
    try {
      // Create a unique key for this update to prevent duplicate processing
      final updateKey = '$groupId:$messageId:$memberId:$status';

      // Skip if this exact update is already being processed
      if (_processingMessages.contains(updateKey)) {
        print('DEBUG: Skipping duplicate update for $updateKey');
        return;
      }

      // Add to processing set
      _processingMessages.add(updateKey);

      try {
        final messageRef =
            _realTimeDb.ref('groupChats/$groupId/messages/$messageId');
        final messageSnapshot = await messageRef.get();

        if (!messageSnapshot.exists) {
          print('Message $messageId does not exist in group $groupId');
          return;
        }

        final messageData =
            Map<String, dynamic>.from(messageSnapshot.value as Map);

        // Get current member statuses
        final memberStatuses =
            Map<String, String>.from(messageData['memberStatuses'] ?? {});

        // Get current status for this member
        final currentStatus = memberStatuses[memberId] ?? 'sent';

        // Prevent downgrading status (e.g., from 'seen' to 'delivered')
        if (_isStatusDowngrade(currentStatus, status)) {
          print(
              'DEBUG: Preventing status downgrade from $currentStatus to $status for member $memberId');
          return;
        }

        // Don't update if status is the same
        if (currentStatus == status) {
          print(
              'DEBUG: Status already $status for member $memberId, skipping update');
          return;
        }

        // Get current timestamps
        GroupMessageStatusTimestamps? currentTimestamps;
        if (messageData['statusTimestamps'] != null) {
          try {
            currentTimestamps = GroupMessageStatusTimestamps.fromJson(
              Map<String, dynamic>.from(messageData['statusTimestamps']),
            );
          } catch (e) {
            print('Error parsing current timestamps: $e');
          }
        }

        final now = DateTime.now();
        final updatedMemberTimestamps =
            Map<String, MessageStatusTimestamps>.from(
          currentTimestamps?.memberTimestamps ?? {},
        );

        // Get current member timestamps or create new ones
        final currentMemberTimestamps = updatedMemberTimestamps[memberId] ??
            MessageStatusTimestamps(
              sentAt: DateTime.fromMillisecondsSinceEpoch(
                  messageData['timestamp'] ?? 0),
            );

        // Update timestamps based on new status
        MessageStatusTimestamps updatedMemberTimestamp;
        switch (status) {
          case 'delivered':
            // Only update deliveredAt if it's null (not already set)
            if (currentMemberTimestamps.deliveredAt == null) {
              updatedMemberTimestamp = currentMemberTimestamps.copyWith(
                deliveredAt: now,
              );
            } else {
              // Already delivered, no need to update
              print('DEBUG: Message already delivered for member $memberId');
              return;
            }
            break;
          case 'seen':
            // Update both deliveredAt (if null) and seenAt
            updatedMemberTimestamp = currentMemberTimestamps.copyWith(
              deliveredAt: currentMemberTimestamps.deliveredAt ?? now,
              seenAt: now,
            );
            break;
          case 'failed':
            updatedMemberTimestamp = currentMemberTimestamps.copyWith(
              failedAt: now,
            );
            break;
          default:
            // For 'sent' status, use existing timestamps
            updatedMemberTimestamp = currentMemberTimestamps;
            break;
        }

        // Update the member timestamps map
        updatedMemberTimestamps[memberId] = updatedMemberTimestamp;

        // Update member status
        memberStatuses[memberId] = status;

        // Create updated group status timestamps
        final updatedStatusTimestamps = GroupMessageStatusTimestamps(
          memberTimestamps: updatedMemberTimestamps,
        );

        // Prepare updates for Firebase
        final updates = <String, dynamic>{
          'memberStatuses': memberStatuses,
          'statusTimestamps': updatedStatusTimestamps.toJson(),
        };

        // Update overall message status based on all member statuses
        final overallStatus =
            _calculateOverallStatus(memberStatuses, messageData['senderId']);
        if (overallStatus != messageData['status']) {
          updates['status'] = overallStatus;
        }

        // Offline-first: enqueue per-member status update instead of direct write
        await _messagesRepo.enqueueGroupMemberStatusUpdate(
          groupId: groupId,
          messageId: messageId,
          memberId: memberId,
          status: status,
        );
        unawaited(SyncService().processQueue());

        print(
            'DEBUG: Updated group message $messageId status to $status for member $memberId');
      } finally {
        // Always remove from processing set when done, with a small delay to prevent rapid re-processing
        Future.delayed(Duration(milliseconds: 500), () {
          _processingMessages.remove(updateKey);
        });
      }
    } catch (e) {
      print('Error updating group message status for member: $e');
    }
  }

  /// Helper method to check if updating status would be a downgrade
  // bool _isStatusDowngrade(String currentStatus, String newStatus) {
  //   const statusHierarchy = {
  //     'sent': 0,
  //     'delivered': 1,
  //     'seen': 2,
  //     'failed': -1, // Failed can override any status
  //   };

  //   final currentLevel = statusHierarchy[currentStatus] ?? 0;
  //   final newLevel = statusHierarchy[newStatus] ?? 0;

  //   // Allow failed status to override anything, otherwise prevent downgrades
  //   return newStatus != 'failed' && newLevel < currentLevel;
  // }

  /// Send a message with media to a group chat
  Future<void> sendGroupMessageWithMedia({
    required String groupId,
    required List<String> filePaths,
    required MessageType type,
    required Function(String error) onFailed,
    Function()? onSuccess,
    int? giftPoints,
    required WidgetRef ref,
    Function(String messageId, double progress)? onProgress,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null) {
      onFailed("User not authenticated");
      return;
    }
    final enforcer = ref.read(subscriptionEnforcerProvider.notifier);
    final myId = user.uid;

    // Enforce group file-sharing permission before any upload attempts
    final allowed = await _isFileSharingAllowedForUser(
      groupId: groupId,
      userId: myId,
    );
    if (!allowed) {
      onFailed('File sharing is restricted in this group.');
      return;
    }

    // Prepare group members for initializing statuses (handled below with group meta)

    // Prepare group meta and sender info once
    String groupName = 'Group'; // Reserved for notifications if needed
    // memberPhones: RTDB phone-keyed members for statusTimestamps/memberStatuses
    List<String> memberPhones = [];
    // memberUids: Firestore uid-keyed members for FCM notifications
    List<String> memberUids = [];
    try {
      final groupRefMeta = _realTimeDb.ref('groupChats/$groupId');
      final groupSnapMeta = await groupRefMeta.get();
      if (groupSnapMeta.exists) {
        final groupData = Map<String, dynamic>.from(groupSnapMeta.value as Map);
        groupName = groupData['groupName'] as String? ?? 'Group';
        final membersData =
            Map<String, dynamic>.from(groupData['members'] ?? {});
        memberPhones = membersData.keys.map((e) => e.toString()).toList();
      }
    } catch (_) {}
    try {
      final groupDoc = await FirebaseFirestore.instance
          .collection('Groups')
          .doc(groupId)
          .get();
      if (groupDoc.exists) {
        if (groupName == 'Group') {
          groupName = groupDoc.data()?['groupName'] as String? ?? 'Group';
        }
        final membersRaw = groupDoc.data()?['members'];
        if (membersRaw is List) {
          memberUids = membersRaw.cast<String>();
        }
      }
    } catch (_) {}

    String senderName = 'Someone';
    String? profileImageUrl;
    try {
      final userDoc =
          await FirebaseFirestore.instance.collection('Users').doc(myId).get();
      if (userDoc.exists) {
        final userData = userDoc.data()!;
        senderName = StringEncryptionService.decryptData(
          encryptedData: userData['name']?['name'] as String? ?? '',
          identifier: myId,
        );
        profileImageUrl = userData['profileImage']?['image'] as String?;
      }
    } catch (_) {}

    for (String filePath in filePaths) {
      final messageId = _realTimeDb.ref().push().key!;
      final fileName = filePath.split('/').last;

      // Store locally first
      await LocalGroupChatService.sendLocalGroupMessage(
        groupId: groupId,
        message: "",
        type: type.toShortString(),
        myId: myId,
        giftPoints: giftPoints,
        messageId: messageId,
        media: MediaModel(
          localPath: filePath,
          documentName: fileName,
        ),
      );

      try {
        final file = File(filePath);

        // Enforce max file size by plan

        final fileSizeBytes = await file.length();
        final sizeCheck = enforcer.canUploadFile(bytes: fileSizeBytes);
        if (!sizeCheck.allowed) {
          await LocalGroupChatService.updateGroupMessageStatus(
            groupId: groupId,
            messageId: messageId,
            status: "failed",
          );
          onFailed(sizeCheck.reason ?? 'File too large');
          return;
        }

        final mediaBytes = await file.readAsBytes();
        final encryptionResult = MediaEncryptionService.encryptMedia(
          mediaBytes: mediaBytes,
          identifier: groupId,
        );

        final encryptedBytes = encryptionResult['encryptedBytes'] as List<int>;
        final iv = encryptionResult['iv'] as String;
        final extension = filePath.split('.').last.toLowerCase();

        final downloadUrl = await ChatInputService().uploadEncryptedChatMedia(
          chatRoomId: groupId,
          encryptedBytes: encryptedBytes,
          fileType: extension,
          widgetRef: ref,
          onProgress: onProgress != null
              ? (progress) => onProgress(messageId, progress)
              : null,
        );

        if (downloadUrl != null) {
          final firebaseMessage = {
            "messageId": messageId,
            "senderId": myId,
            "message": "",
            "type": type.toShortString(),
            "giftPoints": giftPoints,
            "media": {
              "url": downloadUrl,
              "iv": iv,
              "documentName": fileName,
            },
            "status": "sent",
            "timestamp": DateTime.now().millisecondsSinceEpoch,
            // Initialize per-member statuses and timestamps
            "statusTimestamps": GroupMessageStatusTimestamps(
              memberTimestamps: {
                for (final phone in memberPhones)
                  if (phone != myId)
                    phone: MessageStatusTimestamps(sentAt: DateTime.now()),
              },
            ).toJson(),
            "memberStatuses": {
              for (final phone in memberPhones)
                if (phone != myId) phone: 'sent',
            },
            "sharedSettings": ref
                .read(defaultChatRoomSettingsProvider)
                ?.sharedChatSettings
                .toJson(),
            "sharedSettingsVersion": 1,
          };

          // Offline-first: enqueue outbox for background sync instead of direct write
          await _messagesRepo.enqueueGroupMessageOutbox(
            groupId: groupId,
            messageId: messageId,
            firebasePayload: firebaseMessage,
          );
          // Trigger background sync (non-blocking)
          unawaited(SyncService().processQueue());

          // Send FCM group notification including messageId for delivery tracking
          try {
            await NotificationService.instance.sendGroupMessageNotification(
              groupId: groupId,
              senderName: senderName,
              messageText: MediaTypeHelper.getConversationText(type, 1),
              messageType: type,
              memberUids: memberUids,
              groupName: groupName,
              messageId: messageId,
              senderProfileUrl: profileImageUrl,
            );
          } catch (e) {
            debugPrint('Error sending group media FCM notification: $e');
          }
          try {
            // Record message sent
            await enforcer.recordMessageSent(count: 1);
          } catch (_) {}

          FirebaseFirestore.instance.collection('Users').doc(myId).update({
            'messageCount': FieldValue.increment(1),
          });
          ref.read(userProvider.notifier).updateMessageCount((1));
        } else {
          await LocalGroupChatService.updateGroupMessageStatus(
            groupId: groupId,
            messageId: messageId,
            status: "failed",
          );
          onFailed("Failed to upload media: $filePath");
        }
      } catch (e) {
        print("Error uploading group media: $e");
        await LocalGroupChatService.updateGroupMessageStatus(
          groupId: groupId,
          messageId: messageId,
          status: "failed",
        );
        onFailed("Failed to upload media: $filePath");
      }
    }

    try {
      final conversationText =
          MediaTypeHelper.getConversationText(type, filePaths.length);
      final encryptedConvMessage = StringEncryptionService.encryptData(
        data: conversationText,
        identifier: groupId,
      );

      await storeGroupConversation(
        groupId: groupId,
        message: encryptedConvMessage,
      );
    } catch (e) {
      print("Group conversation update failed: $e");
    }

    if (onSuccess != null) onSuccess();
  }

  Future<void> sendGroupReplyMessageWithMedia({
    required String groupId,
    required List<String> filePaths,
    required MessageType type,
    required WidgetRef ref,
    required String repliedToMessageId,
    required String repliedMessageText,
    required String repliedToSenderId,
    required MessageType repliedToMessageType,
    Function()? onSuccess,
    required Function(String error) onFailed,
    int? giftPoints,
    Function(String messageId, double progress)? onProgress,
  }) async {
    // Do not allow replying with chat notifications
    if (type == MessageType.chatNotification) {
      onFailed("Cannot reply with chat notification type");
      return;
    }

    final user = _authService.getCurrentUser();
    if (user == null) {
      onFailed("User not authenticated");
      return;
    }

    final myId = user.uid;

    // Enforce group file-sharing permission before any upload attempts
    final allowed = await _isFileSharingAllowedForUser(
      groupId: groupId,
      userId: myId,
    );
    if (!allowed) {
      onFailed('File sharing is restricted in this group.');
      return;
    }
    final enforcer = ref.read(subscriptionEnforcerProvider.notifier);

    // Encrypt replied preview text once per batch
    final encryptedRepliedMessageText = StringEncryptionService.encryptData(
      data: repliedMessageText,
      identifier: groupId,
    );

    // Prepare group meta and members list for initializing statuses
    List<String> memberPhones = [];
    try {
      final groupRefMeta = _realTimeDb.ref('groupChats/$groupId');
      final groupSnapMeta = await groupRefMeta.get();
      if (groupSnapMeta.exists) {
        final groupData = Map<String, dynamic>.from(groupSnapMeta.value as Map);
        final membersData =
            Map<String, dynamic>.from(groupData['members'] ?? {});
        memberPhones = membersData.keys.map((e) => e.toString()).toList();
      }
    } catch (_) {}

    for (String filePath in filePaths) {
      final messageId = _realTimeDb.ref().push().key!;
      final fileName = filePath.split('/').last;

      // Store locally first with reply metadata
      await LocalGroupChatService.sendLocalGroupMessage(
        groupId: groupId,
        message: "",
        type: type.toShortString(),
        myId: myId,
        giftPoints: giftPoints,
        messageId: messageId,
        media: MediaModel(
          localPath: filePath,
          documentName: fileName,
        ),
        repliedToMessageId: repliedToMessageId,
        repliedMessageText: repliedMessageText,
        repliedToSenderId: repliedToSenderId,
        repliedToMessageType: repliedToMessageType,
        isReply: true,
      );

      try {
        final file = File(filePath);

        // Enforce max file size by plan
        final fileSizeBytes = await file.length();
        final sizeCheck = enforcer.canUploadFile(bytes: fileSizeBytes);
        if (!sizeCheck.allowed) {
          await LocalGroupChatService.updateGroupMessageStatus(
            groupId: groupId,
            messageId: messageId,
            status: "failed",
          );
          onFailed(sizeCheck.reason ?? 'File too large');
          continue;
        }

        final mediaBytes = await file.readAsBytes();
        final encryptionResult = MediaEncryptionService.encryptMedia(
          mediaBytes: mediaBytes,
          identifier: groupId,
        );

        final encryptedBytes = encryptionResult['encryptedBytes'] as List<int>;
        final iv = encryptionResult['iv'] as String;
        final extension = filePath.split('.').last.toLowerCase();

        final downloadUrl = await ChatInputService().uploadEncryptedChatMedia(
          chatRoomId: groupId,
          encryptedBytes: encryptedBytes,
          fileType: extension,
          widgetRef: ref,
          onProgress: onProgress != null
              ? (progress) => onProgress(messageId, progress)
              : null,
        );

        if (downloadUrl != null) {
          final firebaseMessage = {
            "messageId": messageId,
            "senderId": myId,
            "message": "",
            "type": type.toShortString(),
            "giftPoints": giftPoints,
            "media": {
              "url": downloadUrl,
              "iv": iv,
              "documentName": fileName,
            },
            "status": "sent",
            "timestamp": DateTime.now().millisecondsSinceEpoch,
            // Initialize per-member statuses and timestamps
            "statusTimestamps": GroupMessageStatusTimestamps(
              memberTimestamps: {
                for (final phone in memberPhones)
                  if (phone != myId)
                    phone: MessageStatusTimestamps(sentAt: DateTime.now()),
              },
            ).toJson(),
            "memberStatuses": {
              for (final phone in memberPhones)
                if (phone != myId) phone: 'sent',
            },
            // Reply metadata
            "repliedToMessageId": repliedToMessageId,
            "repliedMessageText": encryptedRepliedMessageText,
            "repliedToSenderId": repliedToSenderId,
            "repliedToMessageType": repliedToMessageType.toShortString(),
            "isReply": true,
            "sharedSettings": ref
                .read(defaultChatRoomSettingsProvider)
                ?.sharedChatSettings
                .toJson(),
            "sharedSettingsVersion": 1,
          };
          try {
            await enforcer.recordMessageSent(count: 1);
          } catch (_) {}
          FirebaseFirestore.instance.collection('Users').doc(myId).update({
            'messageCount': FieldValue.increment(1),
          });
          ref.read(userProvider.notifier).updateMessageCount((1));
          // Offline-first: enqueue outbox for background sync instead of direct write
          await _messagesRepo.enqueueGroupMessageOutbox(
            groupId: groupId,
            messageId: messageId,
            firebasePayload: firebaseMessage,
          );

          // Trigger background sync (non-blocking)
          unawaited(SyncService().processQueue());
        } else {
          await LocalGroupChatService.updateGroupMessageStatus(
            groupId: groupId,
            messageId: messageId,
            status: "failed",
          );
          onFailed("Failed to upload media: $filePath");
        }
      } catch (e) {
        print("Error uploading group media (reply): $e");
        await LocalGroupChatService.updateGroupMessageStatus(
          groupId: groupId,
          messageId: messageId,
          status: "failed",
        );
        onFailed("Failed to upload media: $filePath");
      }
    }

    try {
      final conversationText =
          MediaTypeHelper.getConversationText(type, filePaths.length);
      final encryptedConvMessage = StringEncryptionService.encryptData(
        data: conversationText,
        identifier: groupId,
      );

      await storeGroupConversation(
        groupId: groupId,
        message: encryptedConvMessage,
      );
    } catch (e) {
      print("Group conversation update failed: $e");
    }

    if (onSuccess != null) onSuccess();
  }

  /// Stream group messages
  Stream<List<GroupMessageModel>> streamGroupMessages(String groupId) async* {
    final messagesRef = _realTimeDb.ref('groupChats/$groupId/messages');
    final myId = _authService.getCurrentUser()?.uid;

    // Get user's joinedAt timestamp
    DateTime? userJoinedAt;
    if (myId != null) {
      try {
        final userGroupSnapshot =
            await _realTimeDb.ref('users/$myId/groups/$groupId/joinedAt').get();
        if (userGroupSnapshot.exists) {
          final joinedAtString = userGroupSnapshot.value as String?;
          if (joinedAtString != null) {
            userJoinedAt = DateTime.parse(joinedAtString);
          }
        }
      } catch (e) {
        print('Error fetching user joinedAt timestamp: $e');
      }
    }

    await for (final event in messagesRef.onValue) {
      final data = event.snapshot.value;
      if (data == null) {
        yield <GroupMessageModel>[];
        continue;
      }

      final messagesMap = Map<String, dynamic>.from(data as Map);
      final List<GroupMessageModel> messages = [];

      for (final entry in messagesMap.entries) {
        try {
          final messageData = Map<String, dynamic>.from(entry.value);

          // Skip messages sent before user joined the group
          if (userJoinedAt != null && messageData['timestamp'] != null) {
            final messageTimestamp = DateTime.fromMillisecondsSinceEpoch(
                messageData['timestamp'] as int);
            if (messageTimestamp.isBefore(userJoinedAt)) {
              continue; // Skip this message - it was sent before user joined
            }
          }

          final message = GroupMessageModel.fromJson(
            json: messageData,
            chatRoomId: groupId,
          );
          messages.add(message);
        } catch (e) {
          print('Error parsing group message: $e');
        }
      }

      // Sort messages by timestamp
      messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      yield messages;
    }
  }

  /// Stream user group conversations similar to individual conversations
  Stream<List<GroupConversationModel>> streamUserGroupConversations(
      String myId) {
    final userGroupsRef = _realTimeDb.ref().child('users/$myId/groups');

    return userGroupsRef.onValue.switchMap((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;

      if (data == null) return Stream.value([]);

      final List<Stream<Future<GroupConversationModel?>>>
          groupConversationStreams = [];

      for (var entry in data.entries) {
        final groupId = entry.key as String;
        final groupConversationData = Map<String, dynamic>.from(entry.value);

        // Stream group details
        final groupDetailsStream = _realTimeDb
            .ref('groupChats/$groupId')
            .onValue
            .map((e) => e.snapshot.value as Map<dynamic, dynamic>?);

        // Stream group messages for unread count
        final messagesStream =
            _realTimeDb.ref('groupChats/$groupId/messages').onValue;

        // Combine streams to create a reactive substream
        final combinedStream = Rx.combineLatest2(
          groupDetailsStream,
          messagesStream,
          (Map<dynamic, dynamic>? groupDetails,
              DatabaseEvent messagesEvent) async {
            try {
              if (groupDetails == null) return null;

              // Calculate unread message count
              int unreadCount = 0;
              final messagesData =
                  messagesEvent.snapshot.value as Map<dynamic, dynamic>?;

              if (messagesData != null) {
                for (var messageEntry in messagesData.entries) {
                  final messageMap =
                      Map<String, dynamic>.from(messageEntry.value);

                  final deletedBy = messageMap['deletedBy'];
                  if (deletedBy is List && deletedBy.contains(myId)) {
                    continue; // Skip deleted messages
                  }

                  final senderId = messageMap['senderId'];

                  // Skip messages sent by me
                  if (senderId == myId) {
                    continue;
                  }

                  // Get per-member status for this user (not the overall status)
                  final memberStatuses = Map<String, dynamic>.from(
                      messageMap['memberStatuses'] ?? {});
                  final memberStatus =
                      memberStatuses[myId] as String? ?? 'sent';
                  logger.d(
                      'Message ${messageMap['messageId']} status for $myId: $memberStatus');
                  // ONLY count messages that are NOT 'seen'
                  // This properly excludes messages marked as seen from unread count
                  if (memberStatus != 'seen') {
                    unreadCount++;

                    // Auto-update message status to delivered with timestamp tracking
                    // Only for 'sent' messages, to prevent infinite loops
                    if (memberStatus == 'sent') {
                      logger.d(
                          'Auto-updating message ${messageMap['messageId']} to delivered for $myId');
                      Future.microtask(() async {
                        await setLastMessageAsDelivered(
                          groupId: groupId,
                        );
                      });
                    }
                  }
                }
              }

              // Auto-update conversation status to read if no unread messages
              if (unreadCount == 0 &&
                  groupConversationData['status'] != 'read') {
                updateMyGroupConversationStatus(
                  groupId: groupId,
                  status: "read",
                );
              }

              // Fetch group members for GroupChatModel
              final groupInfo = Map<String, dynamic>.from(groupDetails);
              final permissions =
                  Map<String, dynamic>.from(groupDetails['permissions'] ?? {});
              final sharedSettings = Map<String, dynamic>.from(
                  groupDetails['shareSettings'] ?? {});
              final membersData =
                  Map<String, dynamic>.from(groupDetails['members'] ?? {});
              final customSettings = Map<String, dynamic>.from(
                  membersData[myId]?['customGroupSettings'] ?? {});

              final List<ContactUserModel> members = [];

              // Fetch member details from Firestore
              for (final memberId in membersData.keys) {
                try {
                  final userDoc = await FirebaseFirestore.instance
                      .collection('Users')
                      .doc(memberId)
                      .get();

                  if (userDoc.exists) {
                    final userJson = userDoc.data()!;
                    final member = ContactUserModel.fromJson(
                        json: userJson, identifier: memberId);
                    members.add(member);
                  }
                } catch (e) {
                  debugPrint('Error fetching Firestore user $memberId: $e');
                }
              }

              // Create GroupChatModel
              final groupChatModel = GroupChatModel.fromJson(
                groupInfo: groupInfo,
                members: members,
                permissions: permissions,
                sharedSettings: sharedSettings,
                customSettings: customSettings,
              );

              // Create GroupConversationModel
              return GroupConversationModel.fromJson(
                json: groupConversationData,
                unreadMessageCount: unreadCount,
                groupDetails: groupChatModel,
              );
            } catch (e) {
              print('Error building group conversation: $e');
              return null;
            }
          },
        );

        groupConversationStreams.add(combinedStream);
      }

      return Rx.combineLatestList(groupConversationStreams)
          .asyncMap((futures) async {
        final groupConversations = (await Future.wait(futures))
            .whereType<GroupConversationModel>()
            .toList();

        // Sort by timestamp (most recent first)
        groupConversations.sort((a, b) => b.timestamp.compareTo(a.timestamp));

        return groupConversations;
      });
    });
  }

  /// Update message reaction in group chat
  Future<void> updateGroupMessageReaction({
    required String groupId,
    required String messageId,
    required String? reaction,
    String? memberId,
  }) async {
    try {
      final user = _authService.getCurrentUser();
      if (user == null) return;

      final myId = memberId ?? user.uid;
      // Offline-first: enqueue reaction update and trigger background sync
      await _messagesRepo.enqueueGroupReactionUpdate(
        groupId: groupId,
        messageId: messageId,
        userId: myId,
        reaction: reaction,
      );
      // Kick off sync (non-blocking semantics acceptable if fails)
      unawaited(SyncService().processQueue());

      // Store conversation entry for reaction if reaction is not null
      if (reaction != null) {
        final encryptedMessage = StringEncryptionService.encryptData(
          data: "Reacted to group message $reaction",
          identifier: groupId,
        );

        await storeGroupConversation(
          groupId: groupId,
          message: encryptedMessage,
        );
      }
    } catch (e) {
      print('Failed to update group message reaction: $e');
    }
  }

  /// Mark all group messages as seen for current user
  Future<void> markAllGroupMessagesAsSeen({
    required String groupId,
  }) async {
    final myId = _authService.getCurrentUser()!.uid;
    final groupRef = _realTimeDb.ref('groupChats/$groupId');
    final groupSnapshot = await groupRef.get();
    final messagesData = groupSnapshot.child('messages').value;

    print(
        'DEBUG: Attempting to access Firebase path: groupChats/$groupId/messages');

    try {
      await _processMessagesData(
          messagesData, myId, groupRef.child('messages'));
    } catch (e) {
      print('ERROR: Exception in markAllGroupMessagesAsSeen: $e');
      print('ERROR: Stack trace: ${StackTrace.current}');
    }
  }

  /// Helper method to process messages data with timestamp tracking
  Future<void> _processMessagesData(
      dynamic messagesData, String? myId, DatabaseReference messagesRef) async {
    Map<dynamic, dynamic> messagesMap = {};

    // Convert Firebase data (Map or List) to usable message map
    if (messagesData is Map) {
      messagesMap = messagesData;
      print('DEBUG: Processing ${messagesMap.length} entries from Map');
    } else if (messagesData is List) {
      for (int i = 0; i < messagesData.length; i++) {
        final item = messagesData[i];
        if (item is Map) {
          messagesMap[i.toString()] = item;
        }
      }
      print('DEBUG: Processing ${messagesMap.length} entries from List');
    } else {
      print(
          'ERROR: Unexpected data type for messages: ${messagesData.runtimeType}');
      return;
    }

    // Prepare updates for member statuses with timestamp tracking
    final Map<String, dynamic> updates = {};
    int validMessageCount = 0;
    int invalidEntryCount = 0;

    for (final entry in messagesMap.entries) {
      final messageId = entry.key.toString();
      final messageValue = entry.value;

      if (messageValue == null || messageValue is! Map) {
        print('DEBUG: Skipping null or non-Map entry: $messageId');
        invalidEntryCount++;
        continue;
      }

      final messageData = Map<String, dynamic>.from(messageValue);

      // Validate that this is actually a message object
      if (!messageData.containsKey('messageId') ||
          !messageData.containsKey('senderId') ||
          !messageData.containsKey('timestamp')) {
        print('VALIDATION ERROR: Invalid message object with ID: $messageId');
        print('VALIDATION ERROR: Available keys: ${messageData.keys.toList()}');
        print('VALIDATION ERROR: Missing required message fields');
        invalidEntryCount++;
        continue;
      }

      validMessageCount++;
      final senderId = messageData['senderId'];

      // Only update messages that are not sent by me
      if (senderId != myId) {
        // Update member status to 'seen' for this user
        updates['$messageId/memberStatuses/$myId'] = 'seen';

        // Also update the legacy status field if it's currently 'delivered'
        final currentStatus = messageData['status'];
        if (currentStatus == 'delivered') {
          updates['$messageId/status'] = 'seen';
        }

        // Update status timestamps
        final now = DateTime.now();
        final currentTimestamps = messageData['statusTimestamps'] != null
            ? GroupMessageStatusTimestamps.fromJson(
                Map<String, dynamic>.from(messageData['statusTimestamps']))
            : null;

        if (currentTimestamps != null) {
          final updatedMemberTimestamps =
              Map<String, MessageStatusTimestamps>.from(
                  currentTimestamps.memberTimestamps);

          final currentMemberTimestamps = updatedMemberTimestamps[myId] ??
              MessageStatusTimestamps(
                  sentAt: DateTime.fromMillisecondsSinceEpoch(
                      messageData['timestamp']));

          // Update with seen timestamp
          updatedMemberTimestamps[myId!] = currentMemberTimestamps.copyWith(
            deliveredAt: currentMemberTimestamps.deliveredAt ?? now,
            seenAt: now,
          );

          final updatedStatusTimestamps = GroupMessageStatusTimestamps(
            memberTimestamps: updatedMemberTimestamps,
          );

          updates['$messageId/statusTimestamps'] =
              updatedStatusTimestamps.toJson();
        }
      }
    }

    print(
        'DEBUG: Found $validMessageCount valid messages, $invalidEntryCount invalid entries');

    if (updates.isNotEmpty) {
      print(
          'DEBUG: Updating ${updates.length} message statuses to seen with timestamps');
      await messagesRef.update(updates);
    } else {
      print('DEBUG: No messages needed updating');
    }
  }

  /// Delete group message for everyone (admin only)
  Future<void> deleteGroupMessageForEveryone({
    required String groupId,
    required String messageId,
    Function()? onSuccess,
    Function(String error)? onFailed,
    required WidgetRef ref,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null) {
      if (onFailed != null) onFailed("User not authenticated");
      return;
    }

    try {
      // Determine if deletion is allowed by shared settings (allow sender to delete their own messages)
      final groupRef = _realTimeDb.ref('groupChats/$groupId');
      final groupSnapshot = await groupRef.get();

      String? messageSender;
      bool allowSenderDeleteViaSharedSetting = false;

      // Fetch message sender
      try {
        final messageRef =
            _realTimeDb.ref('groupChats/$groupId/messages/$messageId');
        final msgSnap = await messageRef.get();
        if (msgSnap.exists) {
          final msgData = Map<String, dynamic>.from(msgSnap.value as Map);
          messageSender = msgData['senderId'] as String?;
        }
      } catch (_) {}

      if (groupSnapshot.exists) {
        final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
        // Try to read shared settings from group node - key is 'shareSettings' for groups
        final sharedSettings =
            Map<String, dynamic>.from(groupData['shareSettings'] ?? {});
        allowSenderDeleteViaSharedSetting =
            (sharedSettings['allowDeleteForEveryone'] as bool?) ?? false;

        // If shared setting allows sender to delete for everyone, and current user is message sender, allow
        if (allowSenderDeleteViaSharedSetting &&
            messageSender != null &&
            messageSender == user.uid) {
          // allowed, skip admin check
        } else {
          // Otherwise fall back to admin-only enforcement
          final groupAdmins = List<String>.from(groupData['groupAdmins'] ?? []);
          if (!groupAdmins.contains(user.uid)) {
            if (onFailed != null) {
              onFailed("Only admins can delete messages for everyone");
            }
            return;
          }
        }
      }

      // CRITICAL FIX: Remove from starred collection if message is starred
      try {
        await LocalGroupChatService.removeStarredGroupMessage(
          userId: user.uid,
          groupId: groupId,
          messageId: messageId,
        );
      } catch (e) {
        // Ignore if not starred - not an error
        print('Group message not in starred collection: $e');
      }

      // Offline-first: enqueue delete-for-everyone
      await _messagesRepo.enqueueGroupDeleteForEveryone(
        groupId: groupId,
        messageId: messageId,
      );
      unawaited(SyncService().processQueue());

      sendGroupMessage(
          groupId: groupId,
          message: "Message Deleted",
          type: MessageType.chatNotification.toShortString(),
          ref: ref,
          onFailed: (e) {
            print("Failed to send deletion notification: $e");
          });

      if (onSuccess != null) onSuccess();
    } catch (e) {
      print('Error deleting group message: $e');
      if (onFailed != null) onFailed("Failed to delete message");
    }
  }

  /// Delete group message for me only
  Future<void> deleteGroupMessageForMe({
    required String groupId,
    required String messageId,
    Function()? onSuccess,
    Function(String error)? onFailed,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null) return;

    final myId = user.uid;
    try {
      // CRITICAL FIX: Remove from starred collection if message is starred
      try {
        await LocalGroupChatService.removeStarredGroupMessage(
          userId: myId,
          groupId: groupId,
          messageId: messageId,
        );
      } catch (e) {
        // Ignore if not starred - not an error
        print('Group message not in starred collection: $e');
      }

      // Offline-first: enqueue delete-for-me and trigger background sync
      await _messagesRepo.enqueueGroupDeleteForMe(
        groupId: groupId,
        messageId: messageId,
        userId: myId,
      );
      unawaited(SyncService().processQueue());

      if (onSuccess != null) onSuccess();
    } catch (e) {
      print('Error deleting group message for $myId: $e');
      onFailed?.call('Failed to delete message for me');
    }
  }

  /// Clear all group messages for me
  Future<void> clearGroupChatForMe({
    required String groupId,
    Function()? onSuccess,
    Function(String error)? onError,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null) {
      onError?.call("User not authenticated");
      return;
    }

    final myId = user.uid;

    try {
      final messagesRef = _realTimeDb.ref('groupChats/$groupId/messages');
      final messagesSnapshot = await messagesRef.get();

      if (!messagesSnapshot.exists) {
        onSuccess?.call();
        return;
      }

      final messagesValue = messagesSnapshot.value;
      if (messagesValue is! Map) {
        debugPrint(
            'Invalid messages data format: ${messagesValue.runtimeType}');
        onError?.call("Invalid data format in messages");
        return;
      }

      final messagesData = messagesValue;
      final batch = <String, dynamic>{};

      for (final entry in messagesData.entries) {
        final messageId = entry.key.toString();
        final messageValue = entry.value;

        if (messageValue is! Map) {
          debugPrint('Skipping invalid message format at $messageId');
          continue;
        }

        final messageData = Map<String, dynamic>.from(messageValue);

        // Get existing deletedBy list or create a new one
        List<String> deletedBy = [];
        if (messageData.containsKey('deletedBy')) {
          deletedBy = List<String>.from(messageData['deletedBy'] ?? []);
        }

        // Add current user to deletedBy if not already there
        if (!deletedBy.contains(myId)) {
          deletedBy.add(myId);
          batch['$messageId/deletedBy'] = deletedBy;
        }
      }

      // Update all messages in a single batch if there are any changes
      if (batch.isNotEmpty) {
        await messagesRef.update(batch);
      }

      // Clear local storage for this group chat
      await LocalGroupChatService.clearAllGroupMessagesForMeLocally(
          groupId: groupId, userId: myId);

      onSuccess?.call();
    } catch (e) {
      debugPrint('Error clearing group chat for $myId: $e');
      onError?.call("Failed to clear chat: ${e.toString()}");
    }
  }

  /// Add member to group (admin only)
  Future<void> addMemberToGroup({
    required String groupId,
    required String memberPhone,
    required WidgetRef ref,
    Function()? onSuccess,
    Function(String error)? onFailed,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null) {
      if (onFailed != null) onFailed("User not authenticated");
      return;
    }

    try {
      final defaultChatRoomSettings = ref.read(defaultChatRoomSettingsProvider);

      if (defaultChatRoomSettings == null) {
        onFailed?.call("Default chat settings not available");
        return;
      }

      // Check if user is admin
      final groupRef = _realTimeDb.ref('groupChats/$groupId');
      final groupSnapshot = await groupRef.get();

      if (groupSnapshot.exists) {
        final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
        final groupAdmins = List<String>.from(groupData['groupAdmins'] ?? []);

        if (!groupAdmins.contains(user.uid)) {
          if (onFailed != null) onFailed("Only admins can add members");
          return;
        }
      }

      // Custom Settings for new member from default settings
      final defaultCustomSettings =
          defaultChatRoomSettings.chatSettings.toJson();

      // Add member to group
      await groupRef.child('members').child(memberPhone).set({
        'customGroupSettings': defaultCustomSettings,
        'notifications': "invited",
      });

      // Add group to user's groups
      final userGroupRef =
          _realTimeDb.ref('users/$memberPhone/groups/$groupId');
      await userGroupRef.set({
        'groupId': groupId,
        'joinedAt': DateTime.now().toIso8601String(),
      });

      // Track analytics event
      try {
        // Get updated member count
        final updatedSnapshot = await groupRef.child('members').get();
        final memberCount = updatedSnapshot.exists
            ? (updatedSnapshot.value as Map).keys.length
            : 1;

        await AnalyticsIntegrationHelper.trackGroupMemberAdded(
          groupId: groupId,
          memberId: memberPhone,
          addedBy: user.uid,
          memberRole: 'member',
          memberCount: memberCount,
        );
      } catch (e) {
        print('Error tracking group member addition analytics: $e');
      }

      if (onSuccess != null) onSuccess();
    } catch (e) {
      print('Error adding member to group: $e');
      if (onFailed != null) onFailed("Failed to add member");
    }
  }

  /// Add multiple members to group (admin only)
  Future<void> addMembersToGroup({
    required String groupId,
    required List<String> memberPhones,
    required WidgetRef ref,
    Function(int successCount, int failureCount)? onComplete,
    Function(String error)? onFailed,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null) {
      if (onFailed != null) onFailed("User not authenticated");
      return;
    }

    try {
      final defaultChatRoomSettings = ref.read(defaultChatRoomSettingsProvider);

      if (defaultChatRoomSettings == null) {
        onFailed?.call("Default chat settings not available");
        return;
      }

      // Check if user is admin
      final groupRef = _realTimeDb.ref('groupChats/$groupId');
      final groupSnapshot = await groupRef.get();

      if (groupSnapshot.exists) {
        final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
        final groupAdmins = List<String>.from(groupData['groupAdmins'] ?? []);

        if (!groupAdmins.contains(user.uid)) {
          if (onFailed != null) onFailed("Only admins can add members");
          return;
        }
      }

      // Custom Settings for new members from default settings
      final defaultCustomSettings =
          defaultChatRoomSettings.chatSettings.toJson();

      int successCount = 0;
      int failureCount = 0;

      // Add members in parallel for better performance
      final futures = memberPhones.map((memberPhone) async {
        try {
          // Add member to group
          await groupRef.child('members').child(memberPhone).set({
            'customGroupSettings': defaultCustomSettings,
            'notifications': "invited",
          });

          // Add group to user's groups
          final userGroupRef =
              _realTimeDb.ref('users/$memberPhone/groups/$groupId');
          await userGroupRef.set({
            'groupId': groupId,
            'joinedAt': DateTime.now().toIso8601String(),
          });

          // Track analytics event for this member
          try {
            final updatedSnapshot = await groupRef.child('members').get();
            final memberCount = updatedSnapshot.exists
                ? (updatedSnapshot.value as Map).keys.length
                : 1;

            await AnalyticsIntegrationHelper.trackGroupMemberAdded(
              groupId: groupId,
              memberId: memberPhone,
              addedBy: user.uid,
              memberRole: 'member',
              memberCount: memberCount,
            );
          } catch (e) {
            print('Error tracking group member addition analytics: $e');
          }

          successCount++;
        } catch (e) {
          print('Error adding member $memberPhone to group: $e');
          failureCount++;
        }
      });

      await Future.wait(futures);

      // Send FCM notifications to successfully added members
      if (successCount > 0) {
        try {
          // Get inviter's user data for notification
          final userDoc = await FirebaseFirestore.instance
              .collection('Users')
              .doc(user.uid)
              .get();

          if (userDoc.exists) {
            final userData = userDoc.data()!;
            final encryptionId = user.uid; // data was encrypted with phone
            final inviterName = StringEncryptionService.decryptData(
              encryptedData: userData['name']['name'] as String,
              identifier: encryptionId,
            );

            final inviterProfileUrl =
                userData['profileImage']?['image'] as String?;

            // Get group data for notification
            final groupRef = _realTimeDb.ref('groupChats/$groupId');
            final groupSnapshot = await groupRef.get();
            String groupName = 'Group';

            if (groupSnapshot.exists) {
              final groupData =
                  Map<String, dynamic>.from(groupSnapshot.value as Map);
              groupName = groupData['groupName'] as String? ?? 'Group';
            }

            // Send FCM notifications to each successfully added member
            for (final memberPhone in memberPhones) {
              try {
                await NotificationService.instance
                    .sendGroupInvitationNotification(
                  receiverUid: memberPhone,
                  inviterName: inviterName,
                  groupId: groupId,
                  groupName: groupName,
                  inviterProfileUrl: inviterProfileUrl,
                );
              } catch (e) {
                print('Error sending FCM notification to $memberPhone: $e');
                // Don't fail the entire operation if notification fails
              }
            }
          }
        } catch (e) {
          print('Error sending group invitation notifications: $e');
          // Don't fail the entire operation if notification fails
        }
      }

      if (onComplete != null) onComplete(successCount, failureCount);
    } catch (e) {
      print('Error adding members to group: $e');
      if (onFailed != null) onFailed("Failed to add members");
    }
  }

  /// Remove member from group (admin only)
  Future<void> removeMemberFromGroup({
    required String groupId,
    required String memberPhone,
    Function()? onSuccess,
    Function(String error)? onFailed,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null) {
      if (onFailed != null) onFailed("User not authenticated");
      return;
    }

    try {
      // Check if user is admin
      final groupRef = _realTimeDb.ref('groupChats/$groupId');
      final groupSnapshot = await groupRef.get();

      if (groupSnapshot.exists) {
        final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
        final groupAdmins = List<String>.from(groupData['groupAdmins'] ?? []);

        if (!groupAdmins.contains(user.uid)) {
          if (onFailed != null) onFailed("Only admins can remove members");
          return;
        }
      }

      // Remove member from group
      await groupRef.child('members').child(memberPhone).remove();

      // Remove group from user's groups
      await _realTimeDb.ref('users/$memberPhone/groups/$groupId').remove();

      // Track analytics event
      try {
        // Get updated member count
        final updatedSnapshot = await groupRef.child('members').get();
        final memberCount = updatedSnapshot.exists
            ? (updatedSnapshot.value as Map).keys.length
            : 0;

        await AnalyticsIntegrationHelper.trackGroupMemberRemoved(
          groupId: groupId,
          memberId: memberPhone,
          removedBy: user.uid,
          removalReason: 'kicked',
          memberCount: memberCount,
        );
      } catch (e) {
        print('Error tracking group member removal analytics: $e');
      }

      if (onSuccess != null) onSuccess();
    } catch (e) {
      print('Error removing member from group: $e');
      if (onFailed != null) onFailed("Failed to remove member");
    }
  }

  /// Make member admin (admin only)
  Future<void> makeMemberAdmin({
    required String groupId,
    required String memberPhone,
    Function()? onSuccess,
    Function(String error)? onFailed,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null) {
      if (onFailed != null) onFailed("User not authenticated");
      return;
    }

    try {
      // Check if current user is admin
      final groupRef = _realTimeDb.ref('groupChats/$groupId');
      final groupSnapshot = await groupRef.get();

      if (groupSnapshot.exists) {
        final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
        final groupAdmins = List<String>.from(groupData['groupAdmins'] ?? []);

        if (!groupAdmins.contains(user.uid)) {
          if (onFailed != null) onFailed("Only admins can make members admin");
          return;
        }

        // Check if member is already admin
        if (groupAdmins.contains(memberPhone)) {
          if (onFailed != null) onFailed("Member is already an admin");
          return;
        }

        // Add member to admins list
        groupAdmins.add(memberPhone);
        await groupRef.update({
          'groupAdmins': groupAdmins,
        });

        if (onSuccess != null) onSuccess();
      } else {
        if (onFailed != null) onFailed("Group not found");
      }
    } catch (e) {
      print('Error making member admin: $e');
      if (onFailed != null) onFailed("Failed to make member admin");
    }
  }

  /// Leave group with admin validation
  Future<void> leaveGroup({
    required String groupId,
    Function()? onSuccess,
    Function(String error)? onFailed,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null) {
      if (onFailed != null) onFailed("User not authenticated");
      return;
    }

    final myId = user.uid;

    try {
      // Get group data to check admin status
      final groupRef = _realTimeDb.ref('groupChats/$groupId');
      final groupSnapshot = await groupRef.get();

      if (!groupSnapshot.exists) {
        if (onFailed != null) onFailed("Group not found");
        return;
      }

      final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
      final groupAdmins = List<String>.from(groupData['groupAdmins'] ?? []);
      final isUserAdmin = groupAdmins.contains(myId);

      // If user is admin and is the only admin, prevent leaving
      if (isUserAdmin && groupAdmins.length == 1) {
        if (onFailed != null) {
          onFailed(
              "You are the only admin. Please make another member an admin before leaving the group.");
        }
        return;
      }

      // If user is admin but not the only one, remove from admin list
      if (isUserAdmin) {
        groupAdmins.remove(myId);
        await groupRef.update({
          'groupAdmins': groupAdmins,
        });
      }

      // Remove user from group members
      await groupRef.child('members').child(myId).remove();

      // Remove group from user's groups
      await _realTimeDb.ref('users/$myId/groups/$groupId').remove();

      // Track analytics event
      try {
        // Get updated member count
        final updatedSnapshot = await groupRef.child('members').get();
        final memberCount = updatedSnapshot.exists
            ? (updatedSnapshot.value as Map).keys.length
            : 0;

        await AnalyticsIntegrationHelper.trackGroupMemberRemoved(
          groupId: groupId,
          memberId: myId,
          removedBy: myId,
          removalReason: 'left',
          memberCount: memberCount,
        );
      } catch (e) {
        print('Error tracking group leave analytics: $e');
      }

      if (onSuccess != null) onSuccess();
    } catch (e) {
      print('Error leaving group: $e');
      if (onFailed != null) onFailed("Failed to leave group");
    }
  }

  /// Leave group with optional transfer of ownership/admins
  Future<void> leaveGroupWithTransfer({
    required String groupId,
    String? newCreator,
    List<String>? newAdmins,
    bool delete = false,
    Function()? onSuccess,
    Function(String error)? onFailed,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null) {
      if (onFailed != null) onFailed("User not authenticated");
      return;
    }
    final myId = user.uid;
    try {
      final groupRef = _realTimeDb.ref('groupChats/$groupId');
      final groupSnapshot = await groupRef.get();
      if (!groupSnapshot.exists) {
        if (onFailed != null) onFailed("Group does not exist");
        return;
      }
      final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
      final groupAdmins = List<String>.from(groupData['groupAdmins'] ?? []);
      final groupCreator = groupData['groupCreator'] as String?;
      // Remove user from admins if present
      groupAdmins.remove(myId);
      Map<String, Object?> updates = {};
      // If user is creator or admin and transfer info is provided
      if ((groupCreator == myId || groupAdmins.contains(myId)) &&
          (newCreator != null || newAdmins != null)) {
        if (newCreator != null) {
          updates['groupCreator'] = newCreator;
        }
        if (newAdmins != null) {
          updates['groupAdmins'] = newAdmins;
        } else {
          updates['groupAdmins'] = groupAdmins;
        }
      } else {
        updates['groupAdmins'] = groupAdmins;
      }
      await groupRef.update(updates);
      // Remove user from group members
      await groupRef.child('members').child(myId).remove();
      // Remove group from user's groups
      if (delete) {
        await _realTimeDb.ref('users/$myId/groups/$groupId').remove();
      } else {
        await _realTimeDb.ref('users/$myId/groups/$groupId').update({
          'leftAt': DateTime.now().toIso8601String(),
        });
      }
      if (onSuccess != null) onSuccess();
    } catch (e) {
      print('Error leaving group with transfer: $e');
      if (onFailed != null) onFailed("Failed to leave group");
    }
  }

  /// Update group settings (admin only)
  Future<void> updateGroupSettings({
    required String groupId,
    String? groupName,
    String? groupDescription,
    String? groupImage,
    Map<String, dynamic>? permissions,
    Map<String, dynamic>? sharedSettings,
    Function()? onSuccess,
    Function(String error)? onFailed,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null) {
      if (onFailed != null) onFailed("User not authenticated");
      return;
    }

    try {
      // Check if user is admin
      final groupRef = _realTimeDb.ref('groupChats/$groupId');
      final groupSnapshot = await groupRef.get();

      if (groupSnapshot.exists) {
        final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
        final groupAdmins = List<String>.from(groupData['groupAdmins'] ?? []);

        if (!groupAdmins.contains(user.uid)) {
          if (onFailed != null) {
            onFailed("Only admins can update group settings");
          }
          return;
        }
      }

      final Map<String, dynamic> updates = {};

      if (groupName != null) updates['groupName'] = groupName;
      if (groupDescription != null) {
        updates['groupDescription'] = groupDescription;
      }
      if (groupImage != null) updates['groupImage'] = groupImage;
      if (permissions != null) updates['permissions'] = permissions;
      if (sharedSettings != null) updates['shareSettings'] = sharedSettings;

      if (updates.isNotEmpty) {
        await groupRef.update(updates);
      }

      if (onSuccess != null) onSuccess();
    } catch (e) {
      print('Error updating group settings: $e');
      if (onFailed != null) onFailed("Failed to update group settings");
    }
  }

  /// Store group conversation for all group members
  Future<void> storeGroupConversation({
    required String groupId,
    required String message,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null) return;

    final myId = user.uid;
    print("Storing group conversation");

    try {
      // Get all group members
      final groupRef = _realTimeDb.ref('groupChats/$groupId');
      final groupSnapshot = await groupRef.get();

      if (!groupSnapshot.exists) return;

      final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
      final membersData = Map<String, dynamic>.from(groupData['members'] ?? {});

      // Store conversation for each member
      for (final memberPhone in membersData.keys) {
        final userGroupRef =
            _realTimeDb.ref('users/$memberPhone/groups/$groupId');

        // Check if the group conversation already exists for this member
        final memberConversationSnapshot = await userGroupRef.get();

        final isFromMe = memberPhone == myId;

        if (memberConversationSnapshot.exists) {
          // If conversation exists, update only the relevant fields
          await userGroupRef.update({
            'lastMessage': message,
            'lastMessageTime': DateTime.now().millisecondsSinceEpoch,
            'updatedAt': DateTime.now().toIso8601String(),
            'isFromMe': isFromMe,
            'status': isFromMe ? "read" : "unread",
          });
        } else {
          // If conversation does not exist, create new conversation entry
          await userGroupRef.set({
            'groupId': groupId,
            'joinedAt': DateTime.now().toIso8601String(),
            'lastMessage': message,
            'lastMessageTime': DateTime.now().millisecondsSinceEpoch,
            'updatedAt': DateTime.now().toIso8601String(),
            'isFromMe': isFromMe,
            'isPinned': false,
            'muteChat': false,
            'status': isFromMe ? "read" : "new",
          });
        }
      }
    } catch (e) {
      print('Error storing group conversation: $e');
    }
  }

  /// Returns the owner (creator) of the group by groupId
  Future<String?> getGroupOwner(String groupId) async {
    try {
      final groupRef = _realTimeDb.ref('groupChats/$groupId');
      final groupSnapshot = await groupRef.get();
      if (groupSnapshot.exists) {
        final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
        return groupData['groupCreator'] as String?;
      }
      return null;
    } catch (e) {
      print('Error fetching group owner: $e');
      return null;
    }
  }

  /// Updates the status of a group conversation for the current user
  Future<void> updateMyGroupConversationStatus({
    required String groupId,
    required String status,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null) return;

    final myId = user.uid;

    try {
      final userGroupRef = _realTimeDb.ref('users/$myId/groups/$groupId');
      final snapshot = await userGroupRef.get();

      if (snapshot.exists) {
        await userGroupRef.update({
          'status': status,
        });
      } else {
        print('Group conversation not found for groupId: $groupId');
      }
    } catch (e) {
      print('Error updating group conversation status: $e');
    }
  }

  /// Marks all group messages as seen and updates conversation status to "read"
  Future<void> markGroupConversationAsRead({
    required String groupId,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null) return;

    try {
      // Mark all group messages as seen
      await markAllGroupMessagesAsSeen(groupId: groupId);

      // Update group conversation status to read
      await updateMyGroupConversationStatus(
        groupId: groupId,
        status: 'read',
      );
    } catch (e) {
      print('Error marking group conversation as read: $e');
    }
  }

  /// Pins or unpins a group conversation for the current user
  Future<void> pinUnpinGroupConversation({
    required String groupId,
    required bool isPinned,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null) return;

    final myId = user.uid;

    try {
      final userGroupRef = _realTimeDb.ref('users/$myId/groups/$groupId');
      final snapshot = await userGroupRef.get();

      if (snapshot.exists) {
        await userGroupRef.update({
          'isPinned': isPinned,
        });
      } else {
        print('Group conversation not found for groupId: $groupId');
      }
    } catch (e) {
      print('Error updating group conversation pin status: $e');
    }
  }

  /// Mutes or unmutes a group conversation for the current user
  Future<void> muteGroupConversation({
    required String groupId,
    required bool muteChat,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null) return;

    final myId = user.uid;

    try {
      final userGroupRef = _realTimeDb.ref('users/$myId/groups/$groupId');
      final snapshot = await userGroupRef.get();

      if (snapshot.exists) {
        await userGroupRef.update({
          'muteChat': muteChat,
        });

        // Also update the group member's notification settings
        final groupRef = _realTimeDb.ref('groupChats/$groupId');
        await groupRef.child('members').child(myId).update({
          'notifications': muteChat ? 'muted' : 'invited',
        });
      } else {
        print('Group conversation not found for groupId: $groupId');
      }
    } catch (e) {
      print('Error updating group conversation mute status: $e');
    }
  }

  /// Update member notification status in group
  Future<void> updateMemberNotificationStatus({
    required String groupId,
    required String memberPhone,
    required String status,
  }) async {
    print("Changing Status of group $groupId");
    final user = _authService.getCurrentUser();
    if (user == null) return;

    try {
      // Update the member's notification status in the group
      final groupRef = _realTimeDb.ref('groupChats/$groupId');
      await groupRef.child('members').child(memberPhone).update({
        'notifications': status,
      });

      // Also update the user's group conversation entry
      final userGroupRef =
          _realTimeDb.ref('users/$memberPhone/groups/$groupId');
      await userGroupRef.update({
        'notificationStatus': status,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error updating member notification status: $e');
    }
  }

  /// Send a reply message to a group chat
  Future<void> sendGroupReplyMessage({
    required String groupId,
    required String message,
    required String type,
    required WidgetRef ref,
    required String repliedToMessageId,
    required String repliedMessageText,
    required String repliedToSenderId,
    required MessageType repliedToMessageType,
    Function()? onSuccess,
    required Function(String error) onFailed,
  }) async {
    final user = _authService.getCurrentUser();

    if (user == null) {
      onFailed("User not authenticated or chat settings missing");
      return;
    }

    final myId = user.uid;
    final messageId = _realTimeDb.ref().push().key;

    if (messageId == null) {
      onFailed("Message ID could not be generated");
      return;
    }

    // Store message locally first with reply data
    await LocalGroupChatService.sendLocalGroupMessage(
      groupId: groupId,
      message: message,
      type: type,
      myId: myId,
      messageId: messageId,
      // Reply data for local storage
      repliedToMessageId: repliedToMessageId,
      repliedMessageText: repliedMessageText,
      repliedToSenderId: repliedToSenderId,
      repliedToMessageType: repliedToMessageType,
      isReply: true,
    );

    final encryptedMessage = StringEncryptionService.encryptData(
      data: message,
      identifier: groupId,
    );

    final encryptedRepliedMessageText = StringEncryptionService.encryptData(
      data: repliedMessageText,
      identifier: groupId,
    );

    final now = DateTime.now();

    // Get group members to initialize status timestamps
    final groupRef = _realTimeDb.ref('groupChats/$groupId');
    final groupSnapshot = await groupRef.get();

    final Map<String, MessageStatusTimestamps> memberTimestamps = {};
    final Map<String, String> memberStatuses = {};

    if (groupSnapshot.exists) {
      final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
      final membersData = Map<String, dynamic>.from(groupData['members'] ?? {});

      // Initialize timestamps for all members except sender
      for (final memberPhone in membersData.keys) {
        if (memberPhone != myId) {
          memberTimestamps[memberPhone] = MessageStatusTimestamps(
            sentAt: now,
          );
          memberStatuses[memberPhone] = 'sent';
        }
      }
    }

    // Create group status timestamps
    final statusTimestamps = GroupMessageStatusTimestamps(
      memberTimestamps: memberTimestamps,
    );

    final messageData = {
      "messageId": messageId,
      "senderId": myId,
      "message": encryptedMessage,
      "type": type,
      "status": "sent",
      "timestamp": now.millisecondsSinceEpoch,
      "statusTimestamps": statusTimestamps.toJson(),
      "memberStatuses": memberStatuses,
      // Reply-related fields
      "repliedToMessageId": repliedToMessageId,
      "repliedMessageText": encryptedRepliedMessageText,
      "repliedToSenderId": repliedToSenderId,
      "repliedToMessageType": repliedToMessageType.toShortString(),
      "isReply": true,
      "sharedSettings": ref
          .read(defaultChatRoomSettingsProvider)
          ?.sharedChatSettings
          .toJson(),
      "sharedSettingsVersion": 1,
    };

    try {
      // Offline-first: enqueue outbox for background sync instead of direct write
      await _messagesRepo.enqueueGroupMessageOutbox(
        groupId: groupId,
        messageId: messageId,
        firebasePayload: messageData,
      );
      // Trigger background sync (non-blocking)
      unawaited(SyncService().processQueue());

      await storeGroupConversation(
        groupId: groupId,
        message: encryptedMessage,
      );

      // Send FCM group notification including messageId for delivery tracking
      try {
        // Fetch sender display info
        final userDoc = await FirebaseFirestore.instance
            .collection('Users')
            .doc(myId)
            .get();
        String senderName = 'Someone';
        String? profileImageUrl;
        if (userDoc.exists) {
          final userData = userDoc.data()!;
          senderName = StringEncryptionService.decryptData(
            encryptedData: userData['name']?['name'] as String? ?? '',
            identifier: myId,
          );
          profileImageUrl = userDoc['profileImage']?['image'] as String?;
        }

        // Get group name and uid-based members from Firestore Groups collection
        String groupName = 'Group';
        List<String> memberUids = [];
        try {
          final groupDoc = await FirebaseFirestore.instance
              .collection('Groups')
              .doc(groupId)
              .get();
          if (groupDoc.exists) {
            groupName =
                groupDoc.data()?['groupName'] as String? ?? 'Group';
            final membersRaw = groupDoc.data()?['members'];
            if (membersRaw is List) {
              memberUids = membersRaw.cast<String>();
            }
          }
        } catch (_) {}

        try {
          // Record message sent
          final enforcer = ref.read(subscriptionEnforcerProvider.notifier);
          await enforcer.recordMessageSent(count: 1);
        } catch (_) {}
        FirebaseFirestore.instance.collection('Users').doc(myId).update({
          'messageCount': FieldValue.increment(1),
        });
        ref.read(userProvider.notifier).updateMessageCount((1));
        await NotificationService.instance.sendGroupMessageNotification(
          groupId: groupId,
          senderName: senderName,
          messageText: message,
          messageType: MessageTypeExtension.fromString(type),
          memberUids: memberUids,
          groupName: groupName,
          messageId: messageId,
          senderProfileUrl: profileImageUrl,
        );
      } catch (e) {
        debugPrint('Error sending group reply FCM notification: $e');
      }

      if (onSuccess != null) onSuccess();
    } catch (e) {
      // Update local message status to failed
      await LocalGroupChatService.updateGroupMessageStatus(
        groupId: groupId,
        messageId: messageId,
        status: "failed",
      );
      onFailed("Failed to send reply message");
      print("Error sending group reply message: $e");
    }
  }

  /// Update group profile information (admin only)
  Future<void> updateGroupProfile({
    required String groupId,
    String? groupName,
    String? groupDescription,
    Map<String, String>? groupImage,
    Map<String, String>? groupCover,
    Function()? onSuccess,
    Function(String error)? onFailed,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null) {
      if (onFailed != null) onFailed("User not authenticated");
      return;
    }

    try {
      // Check if user is admin
      final groupRef = _realTimeDb.ref('groupChats/$groupId');
      final groupSnapshot = await groupRef.get();

      if (groupSnapshot.exists) {
        final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
        final groupAdmins = List<String>.from(groupData['groupAdmins'] ?? []);

        if (!groupAdmins.contains(user.uid)) {
          if (onFailed != null) {
            onFailed("Only admins can update group profile");
          }
          return;
        }
      } else {
        if (onFailed != null) onFailed("Group not found");
        return;
      }

      final Map<String, dynamic> updates = {};

      if (groupName != null && groupName.trim().isNotEmpty) {
        updates['groupName'] = groupName.trim();
      }

      if (groupDescription != null) {
        updates['groupDescription'] = groupDescription.trim();
      }

      if (groupImage != null) {
        updates['groupImage'] = groupImage;
      }

      if (groupCover != null) {
        updates['groupCover'] = groupCover;
      }

      if (updates.isNotEmpty) {
        await groupRef.update(updates);

        // Send notification message about profile update
        String updateMessage = "updated group profile";
        if (updates.containsKey('groupName')) {
          updateMessage = "changed group name to \"${updates['groupName']}\"";
        } else if (updates.containsKey('groupDescription')) {
          updateMessage = "updated group description";
        } else if (updates.containsKey('groupImage') ||
            updates.containsKey('groupCover')) {
          updateMessage = "updated group photo";
        }

        // Store update notification in group messages
        final messageId = _realTimeDb.ref().push().key;
        if (messageId != null) {
          final encryptedMessage = StringEncryptionService.encryptData(
            data: updateMessage,
            identifier: groupId,
          );

          await _realTimeDb.ref('groupChats/$groupId/messages/$messageId').set({
            "messageId": messageId,
            "senderId": user.uid,
            "message": encryptedMessage,
            "type": MessageType.chatNotification.toShortString(),
            "status": "sent",
            "timestamp": DateTime.now().millisecondsSinceEpoch,
          });

          // Update conversation for all members
          await storeGroupConversation(
            groupId: groupId,
            message: encryptedMessage,
          );
        }
      }

      if (onSuccess != null) onSuccess();
    } catch (e) {
      print('Error updating group profile: $e');
      if (onFailed != null) onFailed("Failed to update group profile");
    }
  }

  // Helper: prevent status downgrade for per-member updates
  bool _isStatusDowngrade(String current, String next) {
    const order = {
      'sent': 0,
      'delivered': 1,
      'seen': 2,
      'failed': 3,
    };
    final a = order[current] ?? 0;
    final b = order[next] ?? 0;
    // Downgrade if next rank is lower than current
    return b < a;
  }

  // Helper: compute overall status from member statuses excluding sender
  // Rule: overall reflects the lowest status among recipients
  String _calculateOverallStatus(
      Map<String, String> memberStatuses, String senderId) {
    final statuses = <String>[];
    memberStatuses.forEach((member, status) {
      if (member != senderId) statuses.add(status);
    });
    if (statuses.isEmpty) return 'sent';

    if (statuses.any((s) => s == 'sent')) return 'sent';
    if (statuses.any((s) => s == 'delivered')) return 'delivered';
    if (statuses.every((s) => s == 'seen')) return 'seen';
    // Fallback
    return 'sent';
  }

  /// Clear all messages for all users when screen goes off (if enabled)
  /// This deletes messages from both Firebase RTDB and local Isar DB
  static Future<void> clearAllMessagesForGroupChat({
    required String groupId,
  }) async {
    try {
      final database = DatabaseService.instance.database;

      // Delete all messages from Firebase RTDB
      await database.ref('groupChats/$groupId/messages').remove();

      // Delete all messages from local Isar DB
      await LocalGroupChatService.deleteAllGroupMessagesLocally(
        groupId: groupId,
      );

      print('Cleared all messages for group: $groupId');
    } catch (e) {
      print('Error clearing all messages for group $groupId: $e');
    }
  }

  // Mark last message as delivered for current user
  Future<void> setLastMessageAsDelivered({
    required String groupId,
  }) async {
    /*
            flutter: GroupChatService:
            {
              messageId: -OZ0SPVKEwf313r3gn6j,
              senderId: +923038455524,
              status: seen,
              message: {"data":"+5Gij56wbSnS3GgcxNg2kA==","iv":"vpYzFiNFkebEDQADNj+EFg=="},
              type: text,
              statusTimestamps:
                {memberTimestamps:
                  {+923011234567:
                    {seenAt: 1759781318166, deliveredAt: 1759781318166},
                  +923006924622:
                    {seenAt: 1757530473257, deliveredAt: 1756666112962}},
                  +923006924622:
                    {sentAt: 1756666112045}},
                memberStatuses: {+923011234567: seen, +923006924622: seen}, timestamp: 1756666112045}

            */
    final user = _authService.getCurrentUser();
    if (user == null) return;

    final myId = user.uid;

    final lastMessageRef = _realTimeDb
        .ref('groupChats/$groupId/messages')
        .orderByChild('timestamp')
        .limitToLast(1);
    final snapshot = await lastMessageRef.get();
    if (!snapshot.exists) return;

    final messagesData = Map<String, dynamic>.from(snapshot.value as Map);
    if (messagesData.isEmpty) return;

    final lastMessageData =
        Map<String, dynamic>.from(messagesData.values.first as Map);
    if (lastMessageData.isEmpty) return;

    final messageId = lastMessageData['messageId'] as String?;
    final senderId = lastMessageData['senderId'] as String?;
    final memberStatuses =
        Map<String, dynamic>.from(lastMessageData['memberStatuses'] ?? {});

    if (messageId == null || senderId == null) return;
    if (senderId == myId) return; // No need to update if I'm the sender

    final currentStatus = memberStatuses[myId] as String? ?? 'sent';
    if (currentStatus == 'seen' || currentStatus == 'delivered') return;

    memberStatuses[myId] = 'delivered';
    final overallStatus = _calculateOverallStatus(
        memberStatuses.cast<String, String>(), senderId);

    await _realTimeDb
        .ref('groupChats/$groupId/messages/$messageId')
        .update({'memberStatuses': memberStatuses, 'status': overallStatus});

    // set delivered at memberTimestamps
    await _realTimeDb
        .ref('groupChats/$groupId/messages/$messageId/statusTimestamps')
        .child(myId)
        .update({'deliveredAt': DateTime.now().millisecondsSinceEpoch});
  }
}
