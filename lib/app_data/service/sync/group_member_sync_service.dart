import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../screens/auth/service/auth_service.dart';
import '../../../screens/drawer/manage_contacts/model/contact_user_model.dart';

import '../../../local_database/local_database_helper.dart';
import '../../../local_database/drift/app_drift_database.dart' as drift_db;
import 'package:drift/drift.dart' show Value;
import '../../resources/app_strings.dart';
import 'contact_sync_service.dart';
import '../../local/isar_models/local_user_profile.dart';

/// Group Member Sync Service - Handles offline-first group member synchronization
///
/// Responsibilities:
/// - Sync group members from Firebase to LocalUserProfile collection
/// - Ensure all group participants are available offline
/// - Handle group member updates and removals
/// - Integrate with ContactSyncService for unified contact management
class GroupMemberSyncService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseDatabase _realTimeDb = FirebaseDatabase.instanceFor(
    databaseURL: AppStrings().rtdbUrl,
    app: FirebaseFirestore.instance.app,
  );
  static final AuthService _authService = AuthService();

  // Sync tracking
  static final Map<String, DateTime> _lastGroupSyncAttempts = {};
  static const Duration _groupSyncCooldown = Duration(minutes: 2);

  /// Check if device is online
  static Future<bool> _isOnline() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((result) => result != ConnectivityResult.none);
    } catch (_) {
      return false;
    }
  }

  /// Sync all members of a specific group to local storage
  static Future<GroupMemberSyncResult> syncGroupMembersToLocal(
      String groupId) async {
    if (groupId.isEmpty) {
      return GroupMemberSyncResult.failure('Group ID is empty');
    }

    if (!await _isOnline()) {
      return GroupMemberSyncResult.failure('Device is offline');
    }

    // Check cooldown
    final lastSync = _lastGroupSyncAttempts[groupId];
    if (lastSync != null &&
        DateTime.now().difference(lastSync) < _groupSyncCooldown) {
      return GroupMemberSyncResult.failure('Group sync cooldown active');
    }

    try {
      _lastGroupSyncAttempts[groupId] = DateTime.now();
      debugPrint('👥 Starting group member sync for group: $groupId');

      // Fetch group data from Firebase Realtime Database
      final groupSnapshot = await _realTimeDb.ref('groupChats/$groupId').get();

      if (!groupSnapshot.exists) {
        debugPrint('👥 Group not found: $groupId');
        return GroupMemberSyncResult.failure('Group not found');
      }

      final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
      final membersData = Map<String, dynamic>.from(groupData['members'] ?? {});

      if (membersData.isEmpty) {
        debugPrint('👥 No members found in group: $groupId');
        return GroupMemberSyncResult.success(syncedCount: 0);
      }

      final memberIds = membersData.keys.toList();
      debugPrint(
          '👥 Found ${memberIds.length} members to sync for group: $groupId');

      int successCount = 0;
      int failureCount = 0;
      List<String> failedMembers = [];

      // Process members in batches of 10 to avoid Firestore limitations
      for (int i = 0; i < memberIds.length; i += 10) {
        final batch = memberIds.sublist(
          i,
          (i + 10 > memberIds.length) ? memberIds.length : i + 10,
        );

        try {
          // Fetch member data from Firestore Users collection
          final usersSnapshot = await _firestore
              .collection('Users')
              .where(FieldPath.documentId, whereIn: batch)
              .get();

          // Prepare raw data for isolate
          final rawData = usersSnapshot.docs.map((doc) {
            return {
              'id': doc.id,
              'data': doc.data(),
            };
          }).toList();

          // Offload parsing to background isolate using ContactSyncService's helper
          final profiles =
              await compute(ContactSyncService.parseContactsBatch, rawData);

          // Write to Drift on main thread
          // ContactSyncService is now migrated, using Drift DAO directly
          final db = LocalDatabaseHelper.database;
          for (final profile in profiles) {
            try {
              // Check if contact already exists
              final existingRow =
                  await db.localUserProfileDao.getProfileById(profile.userId);

              if (existingRow != null) {
                // Conflict resolution: prefer newer data
                final existing = LocalUserProfile.fromDriftRow(existingRow);
                if (profile.updatedAt.isAfter(existing.updatedAt)) {
                  profile.isarId = existing.isarId; // Preserve ID
                  final companion = profile.toDriftCompanion().copyWith(
                        isarId: Value(existingRow.isarId),
                      );
                  await db.localUserProfileDao.updateProfile(companion);
                }
              } else {
                final companion = profile.toDriftCompanion();
                await db.localUserProfileDao.insertProfile(companion);
              }
              successCount++;
              debugPrint('👥 Synced group member: ${profile.userId}');
            } catch (e) {
              failureCount++;
              failedMembers.add(profile.userId);
              debugPrint(
                  '👥 Failed to write group member ${profile.userId}: $e');
            }
          }
        } catch (e) {
          debugPrint('👥 Failed to fetch member batch: $e');
          failureCount += batch.length;
          failedMembers.addAll(batch);
        }
      }

      debugPrint(
          '👥 Group member sync completed for $groupId. Success: $successCount, Failed: $failureCount');

      return GroupMemberSyncResult.success(
        syncedCount: successCount,
        failedCount: failureCount,
        failedMembers: failedMembers,
      );
    } catch (e) {
      debugPrint('👥 Group member sync failed for $groupId: $e');
      return GroupMemberSyncResult.failure(e.toString());
    }
  }

  /// Sync members for all user's groups
  static Future<GroupMemberSyncResult> syncAllGroupMembersToLocal() async {
    final myId = _authService.getCurrentUser()?.uid;
    if (myId == null) {
      return GroupMemberSyncResult.failure('User not authenticated');
    }

    if (!await _isOnline()) {
      return GroupMemberSyncResult.failure('Device is offline');
    }

    try {
      debugPrint('👥 Starting sync for all group members');

      // Get user's groups from Firebase Realtime Database
      final userGroupsSnapshot =
          await _realTimeDb.ref('users/$myId/groups').get();

      if (!userGroupsSnapshot.exists) {
        debugPrint('👥 No groups found for user: $myId');
        return GroupMemberSyncResult.success(syncedCount: 0);
      }

      final groupsData =
          Map<String, dynamic>.from(userGroupsSnapshot.value as Map);
      final groupIds = groupsData.keys.toList();

      debugPrint('👥 Found ${groupIds.length} groups to sync members for');

      int totalSyncedCount = 0;
      int totalFailedCount = 0;
      List<String> allFailedMembers = [];

      // Sync members for each group
      for (final groupId in groupIds) {
        final result = await syncGroupMembersToLocal(groupId);

        if (result.isSuccess) {
          totalSyncedCount += result.syncedCount;
          totalFailedCount += result.failedCount;
          allFailedMembers.addAll(result.failedMembers);
        } else {
          debugPrint(
              '👥 Failed to sync members for group $groupId: ${result.error}');
        }

        // Small delay between groups to avoid overwhelming the system
        await Future.delayed(const Duration(milliseconds: 100));
      }

      debugPrint(
          '👥 All group member sync completed. Total synced: $totalSyncedCount, Total failed: $totalFailedCount');

      return GroupMemberSyncResult.success(
        syncedCount: totalSyncedCount,
        failedCount: totalFailedCount,
        failedMembers: allFailedMembers,
      );
    } catch (e) {
      debugPrint('👥 All group member sync failed: $e');
      return GroupMemberSyncResult.failure(e.toString());
    }
  }

  // TODO: Phase 4B - Re-enable when ContactSyncService is migrated
  // /// Check if a local member profile needs updating
  // static Future<bool> _memberNeedsUpdate(LocalUserProfile profile) async {
  //   // Check if profile is older than 1 hour
  //   final lastSync = profile.lastSyncedAt;
  //   if (lastSync == null) return true;
  //
  //   const updateInterval = Duration(hours: 1);
  //   return DateTime.now().difference(lastSync) > updateInterval;
  // }

  /// Sync members when a new group is created or joined
  static Future<void> onGroupJoined(String groupId) async {
    try {
      debugPrint('👥 User joined group, syncing members: $groupId');
      final result = await syncGroupMembersToLocal(groupId);

      if (result.isSuccess) {
        debugPrint(
            '👥 Successfully synced ${result.syncedCount} members for new group: $groupId');
      } else {
        debugPrint(
            '👥 Failed to sync members for new group $groupId: ${result.error}');
      }
    } catch (e) {
      debugPrint('👥 Error syncing members for new group: $e');
    }
  }

  /// Remove member from local storage when they leave a group
  static Future<void> onMemberLeft(String groupId, String memberId) async {
    try {
      debugPrint(
          '👥 Member left group, checking if they should be removed from local storage');

      // Check if this member is in any other groups or is a direct contact
      final shouldKeep = await _shouldKeepMemberInLocalStorage(memberId);

      if (!shouldKeep) {
        await ContactSyncService.deleteLocalContact(memberId);
        debugPrint('👥 Removed member from local storage: $memberId');
      } else {
        debugPrint(
            '👥 Keeping member in local storage (still relevant): $memberId');
      }
    } catch (e) {
      debugPrint('👥 Error handling member left: $e');
    }
  }

  /// Check if a member should be kept in local storage
  static Future<bool> _shouldKeepMemberInLocalStorage(String memberId) async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) return false;

    try {
      // Check if they're a direct contact
      final contactDoc = await _firestore
          .collection('Users')
          .doc(myId)
          .collection('Contacts')
          .doc(memberId)
          .get();

      if (contactDoc.exists) {
        return true; // Keep them as they're a direct contact
      }

      // Check if they're in any other groups
      final userGroupsSnapshot =
          await _realTimeDb.ref('users/$myId/groups').get();

      if (userGroupsSnapshot.exists) {
        final groupsData =
            Map<String, dynamic>.from(userGroupsSnapshot.value as Map);

        for (final groupId in groupsData.keys) {
          final groupSnapshot = await _realTimeDb
              .ref('groupChats/$groupId/members/$memberId')
              .get();

          if (groupSnapshot.exists) {
            return true; // They're in another group
          }
        }
      }

      return false; // Not a contact and not in any groups
    } catch (e) {
      debugPrint('👥 Error checking if member should be kept: $e');
      return true; // Err on the side of keeping them
    }
  }

  /// Get all locally cached group members for a specific group
  static Future<List<ContactUserModel>> getLocalGroupMembers(
      String groupId) async {
    try {
      // First get the group from local database to get member IDs
      final db = LocalDatabaseHelper.database;
      final localGroupRow =
          await db.localGroupChatRoomsDao.getGroupById(groupId);

      if (localGroupRow == null) {
        debugPrint('👥 Local group not found: $groupId');
        return [];
      }

      // Note: localGroup variable not used - memberIds are fetched from Firebase
      // This is a fallback that shows we need the member list in the local group model too
      // For now, we'll need to get member IDs from Firebase as they're not stored in local group model
      // This is a fallback that shows we need the member list in the local group model too
      return await ContactSyncService.getAllLocalContacts();
    } catch (e) {
      debugPrint('👥 Failed to get local group members: $e');
      return [];
    }
  }

  /// Clear sync tracking (useful for testing or reset)
  static void clearSyncTracking() {
    _lastGroupSyncAttempts.clear();
    debugPrint('👥 Cleared group sync tracking');
  }
}

/// Result class for group member sync operations
class GroupMemberSyncResult {
  final bool isSuccess;
  final String? error;
  final int syncedCount;
  final int failedCount;
  final List<String> failedMembers;

  GroupMemberSyncResult._({
    required this.isSuccess,
    this.error,
    this.syncedCount = 0,
    this.failedCount = 0,
    this.failedMembers = const [],
  });

  factory GroupMemberSyncResult.success({
    int syncedCount = 0,
    int failedCount = 0,
    List<String> failedMembers = const [],
  }) {
    return GroupMemberSyncResult._(
      isSuccess: true,
      syncedCount: syncedCount,
      failedCount: failedCount,
      failedMembers: failedMembers,
    );
  }

  factory GroupMemberSyncResult.failure(String error) {
    return GroupMemberSyncResult._(
      isSuccess: false,
      error: error,
    );
  }

  @override
  String toString() {
    if (isSuccess) {
      return 'GroupMemberSyncResult(success: synced=$syncedCount, failed=$failedCount)';
    } else {
      return 'GroupMemberSyncResult(failure: $error)';
    }
  }
}
