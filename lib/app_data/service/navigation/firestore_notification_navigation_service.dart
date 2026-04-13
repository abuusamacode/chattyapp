import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chattik/app_data/service/database_service.dart';

import '../../model/firestore_notification_model.dart';
import '../../routes/app_routes.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/screens/dashboard/chats/chat/chat_screen.dart';
import 'package:chattik/screens/drawer/manage_groups/screens/group_chat_screen.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/dashboard/calls/group_voice_call_screen.dart';
import 'package:chattik/screens/dashboard/calls/group_video_call_screen.dart';
import 'package:chattik/screens/dashboard/calls/model/group_call_model.dart';
import 'package:chattik/screens/dashboard/calls/model/call_logs_model.dart';

class FirestoreNotificationNavigationService {
  static final FirestoreNotificationNavigationService _instance =
      FirestoreNotificationNavigationService._internal();
  factory FirestoreNotificationNavigationService() => _instance;
  FirestoreNotificationNavigationService._internal();

  static FirestoreNotificationNavigationService get instance => _instance;

  GlobalKey<NavigatorState>? _navigatorKey;

  void setNavigatorKey(GlobalKey<NavigatorState> navigatorKey) {
    _navigatorKey = navigatorKey;
  }

  GlobalKey<NavigatorState>? getNavigatorKey() {
    return _navigatorKey;
  }

  /// Navigate based on Firestore notification data
  Future<void> navigateFromNotification(
      FirestoreNotificationModel notification) async {
    try {
      debugPrint(
          'Navigating from Firestore notification: ${notification.type}');

      // If there's a specific navigation route, use it
      if (notification.navigationRoute != null) {
        await _navigateWithCustomRoute(
            notification.navigationRoute!, notification.navigationData);
        return;
      }

      // Otherwise, use type-based navigation
      switch (notification.type) {
        case FirestoreNotificationType.reward:
          await _navigateToRewards(notification);
          break;
        case FirestoreNotificationType.contactRequest:
          await _navigateToContactRequests(notification);
          break;
        case FirestoreNotificationType.groupInvitation:
          await _navigateToGroupInvitations(notification);
          break;
        case FirestoreNotificationType.payment:
        case FirestoreNotificationType.withdrawal:
          await _navigateToPayments(notification);
          break;
        case FirestoreNotificationType.systemRecommendation:
          await _navigateToSystemRecommendations(notification);
          break;
        case FirestoreNotificationType.message:
          await _navigateToChat(notification);
          break;
        case FirestoreNotificationType.call:
          await _navigateToCall(notification);
          break;
        case FirestoreNotificationType.groupMessage:
          await _navigateToGroupChat(notification);
          break;
        case FirestoreNotificationType.groupCall:
          await _navigateToGroupCall(notification);
          break;
      }
    } catch (e) {
      debugPrint('Error navigating from Firestore notification: $e');
    }
  }

  /// Navigate to rewards screen
  Future<void> _navigateToRewards(
      FirestoreNotificationModel notification) async {
    try {
      final navigator = _navigatorKey?.currentState;
      if (navigator != null) {
        await navigator.pushNamed(AppRoutes.rearwardsAndWithdrawalsScreen);
      }
    } catch (e) {
      debugPrint('Error navigating to rewards: $e');
    }
  }

  /// Navigate to contact requests screen
  Future<void> _navigateToContactRequests(
      FirestoreNotificationModel notification) async {
    try {
      final navigator = _navigatorKey?.currentState;
      if (navigator != null) {
        await navigator.pushNamed(AppRoutes.manageContactsScreen);
      }
    } catch (e) {
      debugPrint('Error navigating to contact requests: $e');
    }
  }

  /// Navigate to group invitations screen
  Future<void> _navigateToGroupInvitations(
      FirestoreNotificationModel notification) async {
    try {
      final navigator = _navigatorKey?.currentState;
      if (navigator != null) {
        await navigator.pushNamed(AppRoutes.manageGroupScreen);
      }
    } catch (e) {
      debugPrint('Error navigating to group invitations: $e');
    }
  }

  /// Navigate to payments screen
  Future<void> _navigateToPayments(
      FirestoreNotificationModel notification) async {
    try {
      final navigator = _navigatorKey?.currentState;
      if (navigator != null) {
        await navigator.pushNamed(AppRoutes.rearwardsAndWithdrawalsScreen);
      }
    } catch (e) {
      debugPrint('Error navigating to payments: $e');
    }
  }

  /// Navigate to system recommendations screen
  Future<void> _navigateToSystemRecommendations(
      FirestoreNotificationModel notification) async {
    try {
      final navigator = _navigatorKey?.currentState;
      if (navigator != null) {
        // Navigate to notifications screen with system recommendations filter
        await navigator.pushNamed(AppRoutes.notificationScreen);
      }
    } catch (e) {
      debugPrint('Error navigating to system recommendations: $e');
    }
  }

  /// Navigate to chat screen
  Future<void> _navigateToChat(FirestoreNotificationModel notification) async {
    try {
      final navigator = _navigatorKey?.currentState;
      if (navigator != null) {
        final contactId = notification.senderId;
        if (contactId == null || contactId.isEmpty) {
          // Fallback to Chats tab
          await navigator.pushNamed(AppRoutes.mainScreensHandler);
          return;
        }

        // Fetch contact from Firestore; if not found, build minimal model
        ContactUserModel contactDetail;
        try {
          final userDoc = await FirebaseFirestore.instance
              .collection('Users')
              .doc(contactId)
              .get();
          if (userDoc.exists) {
            contactDetail = ContactUserModel.fromJson(
              json: userDoc.data()!,
              identifier: contactId,
            );
          } else {
            contactDetail = _buildMinimalContact(contactId);
          }
        } catch (_) {
          contactDetail = _buildMinimalContact(contactId);
        }

        await navigator.push(
          MaterialPageRoute(
            builder: (_) => ChatScreen(contactDetail: contactDetail),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error navigating to chat: $e');
    }
  }

  /// Navigate to call screen
  Future<void> _navigateToCall(FirestoreNotificationModel notification) async {
    try {
      final navigator = _navigatorKey?.currentState;
      if (navigator != null) {
        // Parse navigation data for call details
        final callId = notification.payload?['callId'];
        final callType = notification.payload?['callType'] ?? 'voice';
        final callerId = notification.senderId;
        final callerName = notification.senderName;

        if (callId != null) {
          if (callType == 'video') {
            await navigator.pushNamed(
              AppRoutes.videoCallScreen,
              arguments: {
                'callId': callId,
                'callerId': callerId,
                'callerName': callerName,
                'isIncoming': true,
              },
            );
          } else {
            await navigator.pushNamed(
              AppRoutes.voiceCallScreen,
              arguments: {
                'callId': callId,
                'callerId': callerId,
                'callerName': callerName,
                'isIncoming': true,
              },
            );
          }
        } else {
          // Fallback to basic navigation if no call ID is available
          if (callType == 'video') {
            await navigator.pushNamed(AppRoutes.videoCallScreen);
          } else {
            await navigator.pushNamed(AppRoutes.voiceCallScreen);
          }
        }
      }
    } catch (e) {
      debugPrint('Error navigating to call: $e');
    }
  }

  /// Navigate to group chat screen
  Future<void> _navigateToGroupChat(
      FirestoreNotificationModel notification) async {
    try {
      final navigator = _navigatorKey?.currentState;
      if (navigator != null) {
        final groupId = notification.senderId;
        if (groupId == null || groupId.isEmpty) {
          await navigator.pushNamed(AppRoutes.mainScreensHandler);
          return;
        }

        // Fetch group summary from Realtime DB, then members from Firestore
        try {
          final groupSnap =
              await DatabaseService.instance.database.ref('groupChats/$groupId').get();

          if (!groupSnap.exists) {
            // Fallback to main chat tab
            await navigator.pushNamed(AppRoutes.mainScreensHandler);
            return;
          }

          final groupData = Map<String, dynamic>.from(groupSnap.value as Map);
          final permissions =
              Map<String, dynamic>.from(groupData['permissions'] ?? {});
          final sharedSettings =
              Map<String, dynamic>.from(groupData['shareSettings'] ?? {});
          final membersData =
              Map<String, dynamic>.from(groupData['members'] ?? {});

          final List<ContactUserModel> members = [];
          for (final memberId in membersData.keys) {
            try {
              final userDoc = await FirebaseFirestore.instance
                  .collection('Users')
                  .doc(memberId)
                  .get();
              if (userDoc.exists) {
                members.add(ContactUserModel.fromJson(
                    json: userDoc.data()!, identifier: memberId));
              }
            } catch (_) {}
          }

          final groupModel = GroupChatModel(
            groupId: groupId,
            groupName: groupData['groupName'] ?? groupId,
            members: members,
            groupImage: null,
            groupCover: null,
            groupAdmins: List<String>.from(groupData['groupAdmins'] ?? []),
            groupDescription: groupData['groupDescription'],
            permissions: GroupPermissionsSettings.fromJson(permissions),
            sharedSettings: GroupSharedSettings.fromJson(sharedSettings),
            customSettings: CustomGroupSettings.fromJson(
              Map<String, dynamic>.from(groupData['customSettings'] ??
                  {
                    'fontSize': 14,
                    'wallpaper': '',
                    'muteVoiceCalls': false,
                    'muteVideoCalls': false,
                    'muteMessages': false
                  }),
            ),
            createdAt: Timestamp.now(),
            notification: groupData['notification'] ?? '',
            groupCreator: groupData['groupCreator'],
          );

          await navigator.push(
            MaterialPageRoute(
              builder: (_) => GroupChatScreen(groupModel: groupModel),
            ),
          );
        } catch (e) {
          debugPrint('Error fetching group for navigation: $e');
          await navigator.pushNamed(AppRoutes.mainScreensHandler);
        }
      }
    } catch (e) {
      debugPrint('Error navigating to group chat: $e');
    }
  }

  /// Navigate to group call screen
  Future<void> _navigateToGroupCall(
      FirestoreNotificationModel notification) async {
    try {
      final navigator = _navigatorKey?.currentState;
      if (navigator != null) {
        // Parse navigation data for group call details
        final callId = notification.payload?['callId'];
        final callType =
            (notification.payload?['callType'] ?? 'voice') as String;
        final groupId = notification.senderId;
        final groupName = notification.senderName ?? 'Group';

        if (callId == null || callId.isEmpty) {
          // No call ID; open generic
          await navigator.pushNamed(callType == 'video'
              ? AppRoutes.videoCallScreen
              : AppRoutes.voiceCallScreen);
          return;
        }

        // Build minimal group call model and open dedicated screens
        final groupCall = GroupCallModel(
          callId: callId,
          groupId: groupId ?? '',
          groupName: groupName,
          callType: callType == 'video' ? CallType.video : CallType.voice,
          callStatus: CallStatus.ringing,
          initiatorId: notification.senderId ?? '',
          participants: const [],
          startTime: DateTime.now(),
          agoraChannelName: 'group_${groupId}_$callId',
        );

        await navigator.push(
          MaterialPageRoute(
            builder: (_) => callType == 'video'
                ? GroupVideoCallScreen(
                    groupCall: groupCall,
                    isIncoming: true,
                  )
                : GroupVoiceCallScreen(
                    groupCall: groupCall,
                    isIncoming: true,
                  ),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error navigating to group call: $e');
    }
  }

  // Helper: build minimal contact when Firestore fetch fails
  ContactUserModel _buildMinimalContact(String contactId) {
    return ContactUserModel(
      username: contactId,
      email: EmailModel(
        email: '',
        privacy: PrivacyLevel.private,
        isVerified: false,
        canFind: false,
      ),
      phone: PhoneNoModel(number: contactId, dialCode: '', canFind: false),
      name: NameModel(name: contactId, privacy: PrivacyLevel.public),
      address: null,
      bio: null,
      dob: null,
      profileImage: null,
      gender: null,
      points: 0,
    );
  }

  /// Navigate using custom route and data
  Future<void> _navigateWithCustomRoute(
      String route, Map<String, dynamic>? arguments) async {
    try {
      final navigator = _navigatorKey?.currentState;
      if (navigator != null) {
        await navigator.pushNamed(route, arguments: arguments);
      }
    } catch (e) {
      debugPrint('Error navigating with custom route: $e');
    }
  }

  /// Navigate to notifications screen with specific category
  Future<void> navigateToNotificationsWithCategory(
      FirestoreNotificationCategory category) async {
    try {
      final navigator = _navigatorKey?.currentState;
      if (navigator != null) {
        await navigator.pushNamed(
          AppRoutes.notificationScreen,
          arguments: {'selectedCategory': category},
        );
      }
    } catch (e) {
      debugPrint('Error navigating to notifications with category: $e');
    }
  }

  /// Handle notification tap from FCM data
  Future<void> handleNotificationTap(Map<String, dynamic> data) async {
    try {
      // Convert FCM data to Firestore notification model
      final notification = _createFirestoreNotificationFromFCM(data);
      await navigateFromNotification(notification);
    } catch (e) {
      debugPrint('Error handling notification tap: $e');
    }
  }

  /// Create Firestore notification model from FCM data
  FirestoreNotificationModel _createFirestoreNotificationFromFCM(
      Map<String, dynamic> data) {
    final typeString = (data['type'] ?? '') as String;
    final type = _getFirestoreNotificationType(typeString);
    final category = _getFirestoreNotificationCategory(type);

    final title = (data['title'] as String?) ?? '';
    final body = (data['body'] as String?) ?? '';
    final imageUrl = data['imageUrl'] as String?;
    // For group-related notifications, prefer groupId/name when present
    final rawSenderId = data['senderId'] as String?;
    final rawSenderName = data['senderName'] as String?;
    final groupId = data['groupId'] as String?;
    final groupName = data['groupName'] as String?;
    final senderId = (type == FirestoreNotificationType.groupMessage ||
            type == FirestoreNotificationType.groupCall)
        ? (groupId ?? rawSenderId)
        : rawSenderId;
    final senderName = (type == FirestoreNotificationType.groupMessage ||
            type == FirestoreNotificationType.groupCall)
        ? (groupName ?? rawSenderName)
        : rawSenderName;
    final senderImageUrl = data['senderImageUrl'] as String?;
    final navigationRoute = data['navigationRoute'] as String?;
    final navigationData = data['navigationData'] != null
        ? Map<String, dynamic>.from(data['navigationData'])
        : null;
    final payload = data['payload'] != null
        ? Map<String, dynamic>.from(data['payload'])
        : null;

    return FirestoreNotificationModel(
      id: data['notificationId'] ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      body: body,
      imageUrl: imageUrl,
      category: category,
      type: type,
      timestamp: DateTime.now(),
      navigationRoute: navigationRoute,
      navigationData: navigationData,
      senderId: senderId,
      senderName: senderName,
      senderImageUrl: senderImageUrl,
      payload: payload,
    );
  }

  // Helper methods to convert FCM data to Firestore notification types
  FirestoreNotificationType _getFirestoreNotificationType(String type) {
    switch (type) {
      case 'reward':
        return FirestoreNotificationType.reward;
      case 'contact_request':
        return FirestoreNotificationType.contactRequest;
      case 'group_invitation':
        return FirestoreNotificationType.groupInvitation;
      case 'payment':
        return FirestoreNotificationType.payment;
      case 'withdrawal':
        return FirestoreNotificationType.withdrawal;
      case 'system_recommendation':
        return FirestoreNotificationType.systemRecommendation;
      case 'message':
        return FirestoreNotificationType.message;
      case 'call':
        return FirestoreNotificationType.call;
      case 'group_message':
        return FirestoreNotificationType.groupMessage;
      case 'group_call':
        return FirestoreNotificationType.groupCall;
      default:
        return FirestoreNotificationType.systemRecommendation;
    }
  }

  FirestoreNotificationCategory _getFirestoreNotificationCategory(
      FirestoreNotificationType type) {
    switch (type) {
      case FirestoreNotificationType.reward:
        return FirestoreNotificationCategory.rewards;
      case FirestoreNotificationType.contactRequest:
        return FirestoreNotificationCategory.contactRequests;
      case FirestoreNotificationType.groupInvitation:
        return FirestoreNotificationCategory.groupInvitations;
      case FirestoreNotificationType.payment:
      case FirestoreNotificationType.withdrawal:
        return FirestoreNotificationCategory.paymentsWithdrawals;
      case FirestoreNotificationType.systemRecommendation:
        return FirestoreNotificationCategory.systemRecommendations;
      case FirestoreNotificationType.message:
      case FirestoreNotificationType.call:
      case FirestoreNotificationType.groupMessage:
      case FirestoreNotificationType.groupCall:
        return FirestoreNotificationCategory.all;
    }
  }
}
