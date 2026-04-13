import 'dart:developer';

import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart'
    show GroupSharedSettings;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';

class GroupSharedSettingsService {
  final FirebaseDatabase _realTimeDb = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );
  final _authService = AuthService();

  /// Send shared settings change request to admins (following individual chat pattern)
  Future<void> requestSharedSettingChange({
    required String groupId,
    required String settingKey,
    required bool newValue,
    required BuildContext context,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null || user.phoneNumber == null) return;

    final myId = user.phoneNumber!;
    final status = newValue ? "enabled" : "disabled";

    try {
      // Get group data to find admins
      final groupRef = _realTimeDb.ref('groupChats/$groupId');
      final groupSnapshot = await groupRef.get();

      if (!groupSnapshot.exists) return;

      final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
      final groupAdmins = List<String>.from(groupData['groupAdmins'] ?? []);

      // Check if user is admin - if yes, apply immediately
      if (groupAdmins.contains(myId)) {
        await _updateSharedSettingDirectly(
          groupId: groupId,
          settingKey: settingKey,
          value: newValue,
        );

        CustomSnackBar(context).show(
          message: "${_formatSettingName(settingKey)} $status immediately",
          isError: false,
        );
        return;
      }

      // Create request for admins
      final requestId = _realTimeDb.ref().push().key!;
      final requestRef = _realTimeDb
          .ref('groupChats/$groupId/sharedSettingsRequests/$requestId');

      await requestRef.set({
        'requestId': requestId,
        'requesterId': myId,
        'settingKey': settingKey,
        'requestedValue': newValue,
        'status': 'pending',
        'createdAt': DateTime.now().toIso8601String(),
      });

      // Send notification to all admins
      for (final adminId in groupAdmins) {
        final adminNotificationRef = _realTimeDb.ref(
            'groupChats/$groupId/members/$adminId/pendingRequests/$requestId');
        await adminNotificationRef.set({
          'requestId': requestId,
          'type': 'sharedSetting',
          'settingKey': settingKey,
          'requestedValue': newValue,
          'requesterId': myId,
          'createdAt': DateTime.now().toIso8601String(),
        });
      }

      CustomSnackBar(context).show(
        message:
            "${_formatSettingName(settingKey)} $status request sent to admins",
        isError: false,
      );
    } catch (e) {
      CustomSnackBar(context).show(
        message: "Failed to send request",
        isError: true,
      );
    }
  }

  /// Admin approves shared settings change request
  Future<void> approveSharedSettingRequest({
    required String groupId,
    required String requestId,
    required BuildContext context,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null || user.phoneNumber == null) return;

    final myId = user.phoneNumber!;

    try {
      // First try to get request from shared settings requests (main source)
      final requestRef = _realTimeDb
          .ref('groupChats/$groupId/sharedSettingsRequests/$requestId');
      final requestSnapshot = await requestRef.get();

      Map<String, dynamic>? requestData;

      if (requestSnapshot.exists) {
        // Check if we got the specific request or the whole group
        final snapshotValue = requestSnapshot.value;
        log("DEBUG: Raw snapshot value type: ${snapshotValue.runtimeType}");
        log("DEBUG: Raw snapshot value: $snapshotValue");

        if (snapshotValue is Map) {
          final snapMap = Map<String, dynamic>.from(snapshotValue);

          // Check if this looks like a single request (has required fields)
          if (snapMap.containsKey('settingKey') &&
              snapMap.containsKey('requesterId') &&
              snapMap.containsKey('requestedValue')) {
            requestData = snapMap;
            log("DEBUG: Using direct request data for approval: $requestData");
          } else {
            // This might be the whole group data, try to extract the request
            log("DEBUG: Snapshot appears to be whole group data, trying to extract request");
            final sharedSettingsRequests = snapMap['sharedSettingsRequests'];
            if (sharedSettingsRequests is Map) {
              final requestsMap =
                  Map<String, dynamic>.from(sharedSettingsRequests);
              if (requestsMap.containsKey(requestId)) {
                requestData =
                    Map<String, dynamic>.from(requestsMap[requestId] as Map);
                log("DEBUG: Extracted request from group data: $requestData");
              }
            }
          }
        }
      }

      // Fallback: try to get from pending requests (notification data)
      if (requestData == null) {
        log("DEBUG: Falling back to pending requests");
        final pendingRequestRef = _realTimeDb.ref(
            'groupChats/$groupId/members/$myId/pendingRequests/$requestId');
        final pendingSnapshot = await pendingRequestRef.get();

        if (pendingSnapshot.exists) {
          requestData = Map<String, dynamic>.from(pendingSnapshot.value as Map);
          log("DEBUG: Using pending request data for approval: $requestData");
        }
      }

      if (requestData == null) {
        CustomSnackBar(context).show(
          message: "Request not found",
          isError: true,
        );
        return;
      }

      // Safe casting with null checks
      final settingKey = requestData['settingKey']?.toString();
      final requesterId = requestData['requesterId']?.toString();
      final requestedValue = requestData['requestedValue'] as bool?;

      log("DEBUG: Extracted approval data - settingKey: $settingKey, requesterId: $requesterId, requestedValue: $requestedValue");

      if (settingKey == null || requesterId == null || requestedValue == null) {
        log("Invalid request data - missing required fields");
        CustomSnackBar(context).show(
          message: "Invalid request data - missing required fields",
          isError: true,
        );
        return;
      }

      // Verify admin permission
      final groupRef = _realTimeDb.ref('groupChats/$groupId');
      final groupSnapshot = await groupRef.get();

      if (!groupSnapshot.exists) return;

      final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
      final groupAdmins = List<String>.from(groupData['groupAdmins'] ?? []);

      if (!groupAdmins.contains(myId)) {
        CustomSnackBar(context).show(
          message: "Only admins can approve requests",
          isError: true,
        );
        return;
      }

      // Apply the requested setting change
      await _updateSharedSettingDirectly(
        groupId: groupId,
        settingKey: settingKey,
        value: requestedValue,
      );

      // Mark request as approved in sharedSettingsRequests
      await requestRef.update({
        'status': 'approved',
        'approvedBy': myId,
        'approvedAt': DateTime.now().toIso8601String(),
      });

      // Remove pending requests from all admins
      for (final adminId in groupAdmins) {
        final adminNotificationRef = _realTimeDb.ref(
            'groupChats/$groupId/members/$adminId/pendingRequests/$requestId');
        await adminNotificationRef.remove();
      }

      // Notify the requester that their request was approved
      // Following the pattern from individual chat - create a positive notification
      final requesterNotificationRef = _realTimeDb.ref(
          'groupChats/$groupId/members/$requesterId/sharedSettingsNotifications');

      // Create a success notification for the requester
      final Map<String, String> successNotification = {
        settingKey: requestedValue ? 'enabled' : 'disabled',
      };

      // Set other settings to 'none' to follow the pattern
      final allSettingKeys = [
        'screenShots',
        'messageCopy',
        'messageForwarding',
        'messageSharing',
        'messageExport',
        'messageDeliveryStatus',
        'saveMediaToGallery'
      ];

      for (final key in allSettingKeys) {
        if (key != settingKey) {
          successNotification[key] = 'none';
        }
      }

      await requesterNotificationRef.set(successNotification);

      final status = requestedValue ? "enabled" : "disabled";
      CustomSnackBar(context).show(
        message: "${_formatSettingName(settingKey)} $status successfully",
        isError: false,
      );
    } catch (e) {
      log("Error approving request: $e");
      CustomSnackBar(context).show(
        message: "Failed to approve request",
        isError: true,
      );
    }
  }

  /// Admin rejects shared settings change request
  Future<void> rejectSharedSettingRequest({
    required String groupId,
    required String requestId,
    required BuildContext context,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null || user.phoneNumber == null) return;

    final myId = user.phoneNumber!;

    try {
      // First try to get request from shared settings requests (main source)
      final requestRef = _realTimeDb
          .ref('groupChats/$groupId/sharedSettingsRequests/$requestId');
      final requestSnapshot = await requestRef.get();

      Map<String, dynamic>? requestData;

      if (requestSnapshot.exists) {
        // Check if we got the specific request or the whole group
        final snapshotValue = requestSnapshot.value;
        log("DEBUG: Raw snapshot value type for rejection: ${snapshotValue.runtimeType}");
        log("DEBUG: Raw snapshot value for rejection: $snapshotValue");

        if (snapshotValue is Map) {
          final snapMap = Map<String, dynamic>.from(snapshotValue);

          // Check if this looks like a single request (has required fields)
          if (snapMap.containsKey('settingKey') &&
              snapMap.containsKey('requesterId')) {
            requestData = snapMap;
            log("DEBUG: Using direct request data for rejection: $requestData");
          } else {
            // This might be the whole group data, try to extract the request
            log("DEBUG: Snapshot appears to be whole group data, trying to extract request for rejection");
            final sharedSettingsRequests = snapMap['sharedSettingsRequests'];
            if (sharedSettingsRequests is Map) {
              final requestsMap =
                  Map<String, dynamic>.from(sharedSettingsRequests);
              if (requestsMap.containsKey(requestId)) {
                requestData =
                    Map<String, dynamic>.from(requestsMap[requestId] as Map);
                log("DEBUG: Extracted request from group data for rejection: $requestData");
              }
            }
          }
        }
      }

      // Fallback: try to get from pending requests (notification data)
      if (requestData == null) {
        log("DEBUG: Falling back to pending requests for rejection");
        final pendingRequestRef = _realTimeDb.ref(
            'groupChats/$groupId/members/$myId/pendingRequests/$requestId');
        final pendingSnapshot = await pendingRequestRef.get();

        if (pendingSnapshot.exists) {
          requestData = Map<String, dynamic>.from(pendingSnapshot.value as Map);
          log("DEBUG: Using pending request data for rejection: $requestData");
        }
      }

      if (requestData == null) {
        CustomSnackBar(context).show(
          message: "Request not found",
          isError: true,
        );
        return;
      }

      // Safe casting with null checks
      final settingKey = requestData['settingKey']?.toString();
      final requesterId = requestData['requesterId']?.toString();

      log("DEBUG: Extracted rejection data - settingKey: $settingKey, requesterId: $requesterId");

      if (settingKey == null || requesterId == null) {
        CustomSnackBar(context).show(
          message: "Invalid request data - missing required fields",
          isError: true,
        );
        return;
      }

      // Verify admin permission
      final groupRef = _realTimeDb.ref('groupChats/$groupId');
      final groupSnapshot = await groupRef.get();

      if (!groupSnapshot.exists) return;

      final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
      final groupAdmins = List<String>.from(groupData['groupAdmins'] ?? []);

      if (!groupAdmins.contains(myId)) {
        CustomSnackBar(context).show(
          message: "Only admins can reject requests",
          isError: true,
        );
        return;
      }

      // Mark request as rejected in sharedSettingsRequests
      await requestRef.update({
        'status': 'rejected',
        'rejectedBy': myId,
        'rejectedAt': DateTime.now().toIso8601String(),
      });

      // Remove pending requests from all admins
      for (final adminId in groupAdmins) {
        final adminNotificationRef = _realTimeDb.ref(
            'groupChats/$groupId/members/$adminId/pendingRequests/$requestId');
        await adminNotificationRef.remove();
      }

      // Reset requester's notification to none (following individual chat pattern)
      final requesterNotificationRef = _realTimeDb.ref(
          'groupChats/$groupId/members/$requesterId/sharedSettingsNotifications');
      await requesterNotificationRef.remove();

      CustomSnackBar(context).show(
        message: "${_formatSettingName(settingKey)} request rejected",
        isError: false,
      );
    } catch (e) {
      log("Error rejecting request: $e");
      CustomSnackBar(context).show(
        message: "Failed to reject request",
        isError: true,
      );
    }
  }

  /// Update shared setting directly (used by admins)
  Future<void> _updateSharedSettingDirectly({
    required String groupId,
    required String settingKey,
    required bool value,
  }) async {
    final shareSettingsRef =
        _realTimeDb.ref('groupChats/$groupId/shareSettings');
    await shareSettingsRef.update({settingKey: value});
  }

  /// Get pending shared settings requests for admin
  Stream<List<Map<String, dynamic>>> getPendingSharedSettingsRequests(
      String groupId) {
    final user = _authService.getCurrentUser();
    if (user == null || user.phoneNumber == null) {
      return Stream.value([]);
    }

    final myId = user.phoneNumber!;
    final pendingRequestsRef =
        _realTimeDb.ref('groupChats/$groupId/members/$myId/pendingRequests');

    return pendingRequestsRef.onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return <Map<String, dynamic>>[];

      final requestsMap = Map<String, dynamic>.from(data as Map);
      final requests = <Map<String, dynamic>>[];

      for (final entry in requestsMap.entries) {
        final requestData = Map<String, dynamic>.from(entry.value as Map);
        if (requestData['type'] == 'sharedSetting') {
          requests.add({
            'requestId': entry.key,
            ...requestData,
          });
        }
      }

      return requests;
    });
  }

  /// Get realtime stream of shared settings for a group
  Stream<GroupSharedSettings> getSharedSettingsStream(String groupId) {
    final shareSettingsRef =
        _realTimeDb.ref('groupChats/$groupId/shareSettings');

    return shareSettingsRef.onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) {
        // Return default settings if no data exists
        return GroupSharedSettings(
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

      final settingsMap = Map<String, dynamic>.from(data as Map);
      return GroupSharedSettings.fromJson(settingsMap);
    });
  }

  /// Format setting name for display
  String _formatSettingName(String settingKey) {
    switch (settingKey) {
      case 'screenShots':
        return 'Screenshots';
      case 'messageCopy':
        return 'Message Copy';
      case 'messageForwarding':
        return 'Message Forwarding';
      case 'messageSharing':
        return 'Message Sharing';
      case 'messageExport':
        return 'Message Export';
      case 'messageDeliveryStatus':
        return 'Message Delivery Status';
      case 'saveMediaToGallery':
        return 'Save Media to Gallery';
      default:
        // Convert camelCase to Title Case
        return settingKey.replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (match) {
          return '${match.group(1)} ${match.group(2)}';
        }).replaceFirstMapped(
            RegExp(r'^[a-z]'), (match) => match.group(0)!.toUpperCase());
    }
  }

// TODO: TEST
  Future<void> sendSharedSettingRequest({
    required String groupId,
    required String settingKey,
    required bool requestedValue,
    required String requesterId,
  }) async {
    try {
      final now = DateTime.now().toIso8601String();
      final requestId = _realTimeDb.ref().push().key;

      if (requestId == null) throw Exception("Failed to generate request ID");

      final requestData = {
        "settingKey": settingKey,
        "requestedValue": requestedValue,
        "requestId": requestId,
        "requesterId": requesterId,
        "type": "sharedSetting",
        "createdAt": now,
      };

      // Fetch all admins of the group
      final groupRef = _realTimeDb.ref("groupChats/$groupId");
      final groupSnapshot = await groupRef.get();

      if (!groupSnapshot.exists) {
        print("DEBUG: Group $groupId does not exist");
        return;
      }

      final groupData = Map<String, dynamic>.from(groupSnapshot.value as Map);
      final List<String> groupAdmins =
          List<String>.from(groupData["groupAdmins"] ?? []);

      final Map<String, dynamic> updates = {};

      // Save the request to the master location
      updates["groupChats/$groupId/sharedSettingsRequests/$requestId"] =
          requestData;

      // Notify all admins with a pending copy
      for (final adminId in groupAdmins) {
        updates["groupChats/$groupId/members/$adminId/pendingRequests/$requestId"] =
            requestData;
      }

      // Optional: also notify the requester themself for their own history
      updates["groupChats/$groupId/members/$requesterId/pendingRequests/$requestId"] =
          requestData;

      // Apply all updates atomically
      await _realTimeDb.ref().update(updates);

      print("✅ DEBUG: Shared setting request sent successfully");
      print("✅ DEBUG: Written to paths: ${updates.keys.toList()}");
      print("✅ DEBUG: Request Data: $requestData");
      print("✅ DEBUG: Admins Notified: $groupAdmins");
    } catch (e) {
      print("❌ ERROR sending shared setting request: $e");
    }
  }
}

/// Model class for group shared settings
