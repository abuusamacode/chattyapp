import 'package:flutter/foundation.dart';
import '../../model/firestore_notification_model.dart';
import '../../provider/firestore_notification_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TestNotificationService {
  static final TestNotificationService _instance =
      TestNotificationService._internal();
  factory TestNotificationService() => _instance;
  TestNotificationService._internal();

  static TestNotificationService get instance => _instance;

  /// Add test notifications for all categories
  Future<void> addTestNotifications() async {
    try {
      final testNotifications = [
        // Rewards notification
        FirestoreNotificationModel(
          id: 'test_reward_1',
          title: 'Congratulations!',
          body: 'You earned 50 points for completing your daily tasks.',
          category: FirestoreNotificationCategory.rewards,
          type: FirestoreNotificationType.reward,
          timestamp: DateTime.now().subtract(Duration(minutes: 5)),
          navigationRoute: '/rewards',
          payload: {'points': 50, 'taskType': 'daily'},
        ),

        // Contact request notification
        FirestoreNotificationModel(
          id: 'test_contact_1',
          title: 'New Contact Request',
          body: 'John Doe wants to connect with you.',
          category: FirestoreNotificationCategory.contactRequests,
          type: FirestoreNotificationType.contactRequest,
          timestamp: DateTime.now().subtract(Duration(minutes: 15)),
          senderId: 'user123',
          senderName: 'John Doe',
          senderImageUrl: 'https://via.placeholder.com/40',
          navigationRoute: '/contacts',
          payload: {'requestId': 'req123', 'senderId': 'user123'},
        ),

        // Group invitation notification
        FirestoreNotificationModel(
          id: 'test_group_1',
          title: 'Group Invitation',
          body: 'You\'ve been invited to join "Project Team Alpha".',
          category: FirestoreNotificationCategory.groupInvitations,
          type: FirestoreNotificationType.groupInvitation,
          timestamp: DateTime.now().subtract(Duration(hours: 1)),
          senderId: 'admin456',
          senderName: 'Admin User',
          navigationRoute: '/groups',
          payload: {'groupId': 'group123', 'groupName': 'Project Team Alpha'},
        ),

        // Payment notification
        FirestoreNotificationModel(
          id: 'test_payment_1',
          title: 'Payment Successful',
          body: 'Your payment of \$9.99 has been processed successfully.',
          category: FirestoreNotificationCategory.paymentsWithdrawals,
          type: FirestoreNotificationType.payment,
          timestamp: DateTime.now().subtract(Duration(hours: 2)),
          navigationRoute: '/payments',
          payload: {
            'amount': 9.99,
            'currency': 'USD',
            'transactionId': 'txn123'
          },
        ),

        // Withdrawal notification
        FirestoreNotificationModel(
          id: 'test_withdrawal_1',
          title: 'Withdrawal Processed',
          body:
              'Your withdrawal of \$25.00 has been processed and will be in your account within 2-3 business days.',
          category: FirestoreNotificationCategory.paymentsWithdrawals,
          type: FirestoreNotificationType.withdrawal,
          timestamp: DateTime.now().subtract(Duration(hours: 3)),
          navigationRoute: '/withdrawals',
          payload: {'amount': 25.00, 'currency': 'USD', 'status': 'processed'},
        ),

        // System recommendation notification
        FirestoreNotificationModel(
          id: 'test_system_1',
          title: 'System Recommendation',
          body:
              'Based on your usage, we recommend enabling two-factor authentication for enhanced security.',
          category: FirestoreNotificationCategory.systemRecommendations,
          type: FirestoreNotificationType.systemRecommendation,
          timestamp: DateTime.now().subtract(Duration(hours: 4)),
          navigationRoute: '/security',
          payload: {'recommendationType': '2fa', 'priority': 'high'},
        ),

        // Message notification
        FirestoreNotificationModel(
          id: 'test_message_1',
          title: 'New Message',
          body: 'Hey! How are you doing?',
          category: FirestoreNotificationCategory.all,
          type: FirestoreNotificationType.message,
          timestamp: DateTime.now().subtract(Duration(minutes: 30)),
          senderId: 'friend789',
          senderName: 'Alice Smith',
          senderImageUrl: 'https://via.placeholder.com/40',
          payload: {'messageId': 'msg123', 'chatRoomId': 'chat456'},
        ),

        // Call notification
        FirestoreNotificationModel(
          id: 'test_call_1',
          title: 'Missed Call',
          body: 'You missed a call from Bob Johnson',
          category: FirestoreNotificationCategory.all,
          type: FirestoreNotificationType.call,
          timestamp: DateTime.now().subtract(Duration(minutes: 45)),
          senderId: 'bob123',
          senderName: 'Bob Johnson',
          payload: {'callId': 'call789', 'callType': 'voice', 'duration': 0},
        ),

        // Group message notification
        FirestoreNotificationModel(
          id: 'test_group_message_1',
          title: 'New Group Message',
          body: 'Meeting at 3 PM today!',
          category: FirestoreNotificationCategory.all,
          type: FirestoreNotificationType.groupMessage,
          timestamp: DateTime.now().subtract(Duration(hours: 1, minutes: 30)),
          senderId: 'team_lead',
          senderName: 'Team Lead',
          payload: {
            'messageId': 'group_msg123',
            'groupId': 'team_group',
            'groupName': 'Development Team'
          },
        ),

        // Group call notification
        FirestoreNotificationModel(
          id: 'test_group_call_1',
          title: 'Group Call',
          body: 'Weekly team standup starting now',
          category: FirestoreNotificationCategory.all,
          type: FirestoreNotificationType.groupCall,
          timestamp: DateTime.now().subtract(Duration(hours: 2)),
          senderId: 'team_lead',
          senderName: 'Team Lead',
          payload: {
            'callId': 'group_call123',
            'callType': 'video',
            'groupId': 'team_group',
            'groupName': 'Development Team'
          },
        ),
      ];

      // Add notifications using Firestore service
      final container = ProviderContainer();
      final notificationActions =
          container.read(firestoreNotificationActionsProvider);

      for (final notification in testNotifications) {
        await notificationActions.sendNotification(
          recipientUid:
              'current_user_uid', // This should be the current user's uid
          title: notification.title,
          body: notification.body,
          type: notification.type,
          category: notification.category,
          imageUrl: notification.imageUrl,
          navigationRoute: notification.navigationRoute,
          navigationData: notification.navigationData,
          senderId: notification.senderId,
          senderName: notification.senderName,
          senderImageUrl: notification.senderImageUrl,
          payload: notification.payload,
        );
      }

      container.dispose();
      debugPrint('Test notifications added successfully');
    } catch (e) {
      debugPrint('Error adding test notifications: $e');
    }
  }

  /// Clear test notifications
  Future<void> clearTestNotifications() async {
    try {
      final container = ProviderContainer();
      final notificationActions =
          container.read(firestoreNotificationActionsProvider);

      // Delete all notifications (this will clear test notifications too)
      await notificationActions.deleteAllNotifications();

      container.dispose();
      debugPrint('Test notifications cleared successfully');
    } catch (e) {
      debugPrint('Error clearing test notifications: $e');
    }
  }

  /// Add a single test notification
  Future<void> addTestNotification(
      FirestoreNotificationModel notification) async {
    try {
      final container = ProviderContainer();
      final notificationActions =
          container.read(firestoreNotificationActionsProvider);

      await notificationActions.sendNotification(
        recipientUid:
            'current_user_uid', // This should be the current user's uid
        title: notification.title,
        body: notification.body,
        type: notification.type,
        category: notification.category,
        imageUrl: notification.imageUrl,
        navigationRoute: notification.navigationRoute,
        navigationData: notification.navigationData,
        senderId: notification.senderId,
        senderName: notification.senderName,
        senderImageUrl: notification.senderImageUrl,
        payload: notification.payload,
      );

      container.dispose();
      debugPrint('Test notification added successfully');
    } catch (e) {
      debugPrint('Error adding test notification: $e');
    }
  }
}
