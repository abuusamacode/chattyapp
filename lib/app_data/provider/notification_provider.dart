import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/notification_model.dart';
import '../service/notification/local_notification_service.dart';

// Provider for the local notification service
final localNotificationServiceProvider =
    Provider<LocalNotificationService>((ref) {
  return LocalNotificationService.instance;
});

// Provider for all notifications stream
final allNotificationsStreamProvider =
    StreamProvider<List<NotificationModel>>((ref) {
  final service = ref.watch(localNotificationServiceProvider);
  return service.getNotificationsStream();
});

// Provider for notifications by category
final notificationsByCategoryProvider =
    StreamProvider.family<List<NotificationModel>, NotificationCategory>(
        (ref, category) {
  final service = ref.watch(localNotificationServiceProvider);
  return service.getNotificationsStreamByCategory(category);
});

// Provider for unread notifications count
final unreadNotificationsCountProvider = StreamProvider<int>((ref) {
  final service = ref.watch(localNotificationServiceProvider);
  return service.getUnreadCountStream();
});

// Provider for unread count by category
final unreadCountByCategoryProvider =
    StreamProvider.family<int, NotificationCategory>((ref, category) {
  final service = ref.watch(localNotificationServiceProvider);
  return service.getUnreadCountStreamByCategory(category);
});

// Provider for selected notification category
final selectedNotificationCategoryProvider =
    StateProvider<NotificationCategory>((ref) {
  return NotificationCategory.all;
});

// Provider for notification actions
final notificationActionsProvider = Provider<NotificationActions>((ref) {
  final service = ref.watch(localNotificationServiceProvider);
  return NotificationActions(service);
});

// Class to handle notification actions
class NotificationActions {
  final LocalNotificationService _service;

  NotificationActions(this._service);

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    await _service.markAsRead(notificationId);
  }

  // Mark all notifications as read
  Future<void> markAllAsRead() async {
    await _service.markAllAsRead();
  }

  // Mark category as read
  Future<void> markCategoryAsRead(NotificationCategory category) async {
    await _service.markCategoryAsRead(category);
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    await _service.deleteNotification(notificationId);
  }

  // Delete all notifications
  Future<void> deleteAllNotifications() async {
    await _service.deleteAllNotifications();
  }

  // Delete notifications by category
  Future<void> deleteNotificationsByCategory(
      NotificationCategory category) async {
    await _service.deleteNotificationsByCategory(category);
  }

  // Process FCM notification
  Future<void> processFCMNotification(Map<String, dynamic> data) async {
    await _service.processFCMNotification(data);
  }

  // Clear old notifications
  Future<void> clearOldNotifications() async {
    await _service.clearOldNotifications();
  }
}

// Provider for notification categories
final notificationCategoriesProvider =
    Provider<List<NotificationCategoryData>>((ref) {
  return [
    NotificationCategoryData(
      category: NotificationCategory.all,
      title: 'All',
      icon: 'assets/icons/notification_all.png',
    ),
    NotificationCategoryData(
      category: NotificationCategory.rewards,
      title: 'Rewards',
      icon: 'assets/icons/notification_rewards.png',
    ),
    NotificationCategoryData(
      category: NotificationCategory.contactRequests,
      title: 'Contact Requests',
      icon: 'assets/icons/notification_contact.png',
    ),
    NotificationCategoryData(
      category: NotificationCategory.groupInvitations,
      title: 'Group Invitations',
      icon: 'assets/icons/notification_group.png',
    ),
    NotificationCategoryData(
      category: NotificationCategory.paymentsWithdrawals,
      title: 'Payments & Withdrawals',
      icon: 'assets/icons/notification_payment.png',
    ),
    NotificationCategoryData(
      category: NotificationCategory.systemRecommendations,
      title: 'System Recommendations',
      icon: 'assets/icons/notification_system.png',
    ),
  ];
});

// Data class for notification category display
class NotificationCategoryData {
  final NotificationCategory category;
  final String title;
  final String icon;

  NotificationCategoryData({
    required this.category,
    required this.title,
    required this.icon,
  });
}

// Provider for notification badge count (for home screen)
final notificationBadgeCountProvider = StreamProvider<int>((ref) {
  final service = ref.watch(localNotificationServiceProvider);
  return service.getUnreadCountStream();
});

// Provider for notification settings
final notificationSettingsProvider =
    StateNotifierProvider<NotificationSettingsNotifier, NotificationSettings>(
        (ref) {
  return NotificationSettingsNotifier();
});

// Notification settings model
class NotificationSettings {
  final bool enablePushNotifications;
  final bool enableInAppNotifications;
  final bool enableSound;
  final bool enableVibration;
  final Map<NotificationCategory, bool> categorySettings;

  NotificationSettings({
    this.enablePushNotifications = true,
    this.enableInAppNotifications = true,
    this.enableSound = true,
    this.enableVibration = true,
    this.categorySettings = const {},
  });

  NotificationSettings copyWith({
    bool? enablePushNotifications,
    bool? enableInAppNotifications,
    bool? enableSound,
    bool? enableVibration,
    Map<NotificationCategory, bool>? categorySettings,
  }) {
    return NotificationSettings(
      enablePushNotifications:
          enablePushNotifications ?? this.enablePushNotifications,
      enableInAppNotifications:
          enableInAppNotifications ?? this.enableInAppNotifications,
      enableSound: enableSound ?? this.enableSound,
      enableVibration: enableVibration ?? this.enableVibration,
      categorySettings: categorySettings ?? this.categorySettings,
    );
  }
}

// Notification settings notifier
class NotificationSettingsNotifier extends StateNotifier<NotificationSettings> {
  NotificationSettingsNotifier() : super(NotificationSettings());

  void togglePushNotifications() {
    state =
        state.copyWith(enablePushNotifications: !state.enablePushNotifications);
  }

  void toggleInAppNotifications() {
    state = state.copyWith(
        enableInAppNotifications: !state.enableInAppNotifications);
  }

  void toggleSound() {
    state = state.copyWith(enableSound: !state.enableSound);
  }

  void toggleVibration() {
    state = state.copyWith(enableVibration: !state.enableVibration);
  }

  void toggleCategory(NotificationCategory category) {
    final currentSettings =
        Map<NotificationCategory, bool>.from(state.categorySettings);
    currentSettings[category] = !(currentSettings[category] ?? true);
    state = state.copyWith(categorySettings: currentSettings);
  }

  bool isCategoryEnabled(NotificationCategory category) {
    return state.categorySettings[category] ?? true;
  }
}
