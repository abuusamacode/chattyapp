import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/chat_screen.dart';
import 'package:chattik/screens/drawer/manage_groups/screens/group_chat_screen.dart'
    show GroupChatScreen;
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:flutter/material.dart';
import '../model/firestore_notification_model.dart';
import '../routes/app_routes.dart';

class NotificationNavigationService {
  static final NotificationNavigationService _instance =
      NotificationNavigationService._internal();
  factory NotificationNavigationService() => _instance;
  NotificationNavigationService._internal();

  static NotificationNavigationService get instance => _instance;

  /// Navigate based on notification type and payload
  void navigateFromNotification(
    BuildContext context,
    FirestoreNotificationModel notification,
  ) {
    try {
      // Mark notification as read first
      // This would typically be done through a provider

      // Navigate based on notification type
      switch (notification.type) {
        case FirestoreNotificationType.message:
          _navigateToChat(context, notification);
          break;
        case FirestoreNotificationType.groupMessage:
          _navigateToGroupChat(context, notification);
          break;
        case FirestoreNotificationType.call:
          _navigateToCall(context, notification);
          break;
        case FirestoreNotificationType.groupCall:
          _navigateToGroupCall(context, notification);
          break;
        case FirestoreNotificationType.contactRequest:
          _navigateToContactRequest(context, notification);
          break;
        case FirestoreNotificationType.groupInvitation:
          _navigateToGroupInvitation(context, notification);
          break;
        case FirestoreNotificationType.payment:
        case FirestoreNotificationType.withdrawal:
          _navigateToPayments(context, notification);
          break;
        case FirestoreNotificationType.reward:
          _navigateToRewards(context, notification);
          break;
        case FirestoreNotificationType.systemRecommendation:
          _navigateToSystemRecommendation(context, notification);
          break;
      }
    } catch (e) {
      debugPrint('Error navigating from notification: $e');
      // Fallback to main screen
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.mainScreensHandler,
        (route) => false,
      );
    }
  }

  /// Navigate to chat screen
  void _navigateToChat(
      BuildContext context, FirestoreNotificationModel notification) async {
    final senderId = notification.senderId;

    final contactDetail = await AuthService().getContactDetails(senderId ?? '');

    if (senderId != null) {
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => ChatScreen(contactDetail: contactDetail)));
    } else {
      _navigateToMainScreen(context);
    }
  }

  /// Navigate to group chat screen
  void _navigateToGroupChat(
      BuildContext context, FirestoreNotificationModel notification) async {
    final groupId = notification.payload?['groupId'] as String?;
    if (groupId == null) {
      _navigateToMainScreen(context);
      return;
    }
    final groupModel = await GroupChatService().getGroupById(groupId);
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => GroupChatScreen(
              groupModel:
                  groupModel!)), // Replace with actual group chat screen
    );
  }

  /// Navigate to call screen
  void _navigateToCall(
      BuildContext context, FirestoreNotificationModel notification) {
    final callId = notification.payload?['callId'] as String?;
    final callType = notification.payload?['callType'] as String?;
    if (callId != null && callType != null) {
      final route = callType == 'video'
          ? AppRoutes.videoCallScreen
          : AppRoutes.voiceCallScreen;
      Navigator.pushNamed(
        context,
        route,
        arguments: {'callId': callId, 'callType': callType},
      );
    } else {
      _navigateToMainScreen(context);
    }
  }

  /// Navigate to group call screen
  void _navigateToGroupCall(
      BuildContext context, FirestoreNotificationModel notification) {
    final callId = notification.payload?['callId'] as String?;
    final groupId = notification.payload?['groupId'] as String?;
    final callType = notification.payload?['callType'] as String?;
    if (callId != null && groupId != null && callType != null) {
      final route = callType == 'video'
          ? AppRoutes.videoCallScreen
          : AppRoutes.voiceCallScreen;
      Navigator.pushNamed(
        context,
        route,
        arguments: {
          'callId': callId,
          'groupId': groupId,
          'callType': callType,
        },
      );
    } else {
      _navigateToMainScreen(context);
    }
  }

  /// Navigate to contact request screen
  void _navigateToContactRequest(
      BuildContext context, FirestoreNotificationModel notification) {
    final chatRoomId = notification.payload?['chatRoomId'] as String?;
    if (chatRoomId != null) {
      Navigator.pushNamed(
        context,
        '/contact-request', // Replace with actual contact request route
        arguments: {'chatRoomId': chatRoomId},
      );
    } else {
      _navigateToMainScreen(context);
    }
  }

  /// Navigate to group invitation screen
  void _navigateToGroupInvitation(
      BuildContext context, FirestoreNotificationModel notification) {
    final groupId = notification.payload?['groupId'] as String?;
    final groupName = notification.payload?['groupName'] as String?;
    if (groupId != null) {
      Navigator.pushNamed(
        context,
        '/group-invitation', // Replace with actual group invitation route
        arguments: {'groupId': groupId, 'groupName': groupName},
      );
    } else {
      _navigateToMainScreen(context);
    }
  }

  /// Navigate to payments screen
  void _navigateToPayments(
      BuildContext context, FirestoreNotificationModel notification) {
    Navigator.pushNamed(
      context,
      AppRoutes.rearwardsAndWithdrawalsScreen,
    );
  }

  /// Navigate to rewards screen
  void _navigateToRewards(
      BuildContext context, FirestoreNotificationModel notification) {
    Navigator.pushNamed(
      context,
      AppRoutes.rearwardsAndWithdrawalsScreen,
    );
  }

  /// Navigate to system recommendation screen
  void _navigateToSystemRecommendation(
      BuildContext context, FirestoreNotificationModel notification) {
    // Navigate based on custom navigation route if provided
    if (notification.navigationRoute != null) {
      Navigator.pushNamed(
        context,
        notification.navigationRoute!,
        arguments: notification.navigationData,
      );
    } else {
      _navigateToMainScreen(context);
    }
  }

  /// Navigate to main screen
  void _navigateToMainScreen(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.mainScreensHandler,
      (route) => false,
    );
  }

  /// Get notification icon based on type
  IconData getNotificationIcon(FirestoreNotificationType type) {
    switch (type) {
      case FirestoreNotificationType.message:
        return Icons.message;
      case FirestoreNotificationType.groupMessage:
        return Icons.group;
      case FirestoreNotificationType.call:
        return Icons.call;
      case FirestoreNotificationType.groupCall:
        return Icons.group;
      case FirestoreNotificationType.contactRequest:
        return Icons.person_add;
      case FirestoreNotificationType.groupInvitation:
        return Icons.group_add;
      case FirestoreNotificationType.payment:
        return Icons.payment;
      case FirestoreNotificationType.withdrawal:
        return Icons.account_balance_wallet;
      case FirestoreNotificationType.reward:
        return Icons.card_giftcard;
      case FirestoreNotificationType.systemRecommendation:
        return Icons.notifications;
    }
  }

  /// Get notification color based on type
  Color getNotificationColor(FirestoreNotificationType type) {
    switch (type) {
      case FirestoreNotificationType.message:
      case FirestoreNotificationType.groupMessage:
        return Colors.blue;
      case FirestoreNotificationType.call:
      case FirestoreNotificationType.groupCall:
        return Colors.green;
      case FirestoreNotificationType.contactRequest:
      case FirestoreNotificationType.groupInvitation:
        return Colors.orange;
      case FirestoreNotificationType.payment:
      case FirestoreNotificationType.withdrawal:
        return Colors.purple;
      case FirestoreNotificationType.reward:
        return Colors.amber;
      case FirestoreNotificationType.systemRecommendation:
        return Colors.grey;
    }
  }
}
