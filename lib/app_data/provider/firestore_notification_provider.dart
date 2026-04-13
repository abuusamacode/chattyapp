import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/firestore_notification_model.dart';
import '../service/firestore_notification_service.dart';

// Provider for the Firestore notification service
final firestoreNotificationServiceProvider =
    Provider<FirestoreNotificationService>((ref) {
  return FirestoreNotificationService.instance;
});

// Provider for all notifications stream
final firestoreNotificationsStreamProvider =
    StreamProvider<List<FirestoreNotificationModel>>((ref) {
  final service = ref.watch(firestoreNotificationServiceProvider);
  return service.getNotificationsStream();
});

// Provider for notifications by category
final firestoreNotificationsByCategoryProvider = StreamProvider.family<
    List<FirestoreNotificationModel>,
    FirestoreNotificationCategory>((ref, category) {
  final service = ref.watch(firestoreNotificationServiceProvider);
  return service.getNotificationsStream(category: category);
});

// Provider for notification summary stream
final firestoreNotificationSummaryStreamProvider =
    StreamProvider<NotificationSummaryModel>((ref) {
  final service = ref.watch(firestoreNotificationServiceProvider);
  return service.getNotificationSummaryStream();
});

// Provider for unread notifications count
final firestoreUnreadNotificationsCountProvider = StreamProvider<int>((ref) {
  final summaryAsync = ref.watch(firestoreNotificationSummaryStreamProvider);
  return summaryAsync.when(
    data: (summary) => Stream.value(summary.unreadCount),
    loading: () => Stream.value(0),
    error: (_, __) => Stream.value(0),
  );
});

// Provider for unseen notifications count
final firestoreUnseenNotificationsCountProvider = StreamProvider<int>((ref) {
  final summaryAsync = ref.watch(firestoreNotificationSummaryStreamProvider);
  return summaryAsync.when(
    data: (summary) => Stream.value(summary.unseenCount),
    loading: () => Stream.value(0),
    error: (_, __) => Stream.value(0),
  );
});

// Provider for selected notification category
final selectedFirestoreNotificationCategoryProvider =
    StateProvider<FirestoreNotificationCategory>((ref) {
  return FirestoreNotificationCategory.all;
});

// Provider for notification actions
final firestoreNotificationActionsProvider =
    Provider<FirestoreNotificationActions>((ref) {
  final service = ref.watch(firestoreNotificationServiceProvider);
  return FirestoreNotificationActions(service);
});

// Class to handle Firestore notification actions
class FirestoreNotificationActions {
  final FirestoreNotificationService _service;

  FirestoreNotificationActions(this._service);

  // Send notification to a single user
  Future<void> sendNotification({
    required String recipientUid,
    required String title,
    required String body,
    required FirestoreNotificationType type,
    FirestoreNotificationCategory category = FirestoreNotificationCategory.all,
    String? imageUrl,
    String? navigationRoute,
    Map<String, dynamic>? navigationData,
    String? senderId,
    String? senderName,
    String? senderImageUrl,
    Map<String, dynamic>? payload,
  }) async {
    await _service.sendNotification(
      recipientUid: recipientUid,
      title: title,
      body: body,
      type: type,
      category: category,
      imageUrl: imageUrl,
      navigationRoute: navigationRoute,
      navigationData: navigationData,
      senderId: senderId,
      senderName: senderName,
      senderImageUrl: senderImageUrl,
      payload: payload,
    );
  }

  // Send notification to multiple users
  Future<void> sendNotificationToMultiple({
    required List<String> recipientUids,
    required String title,
    required String body,
    required FirestoreNotificationType type,
    FirestoreNotificationCategory category = FirestoreNotificationCategory.all,
    String? imageUrl,
    String? navigationRoute,
    Map<String, dynamic>? navigationData,
    String? senderId,
    String? senderName,
    String? senderImageUrl,
    Map<String, dynamic>? payload,
  }) async {
    await _service.sendNotificationToMultiple(
      recipientUids: recipientUids,
      title: title,
      body: body,
      type: type,
      category: category,
      imageUrl: imageUrl,
      navigationRoute: navigationRoute,
      navigationData: navigationData,
      senderId: senderId,
      senderName: senderName,
      senderImageUrl: senderImageUrl,
      payload: payload,
    );
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    await _service.markNotificationAsRead(notificationId);
  }

  // Mark notification as seen
  Future<void> markAsSeen(String notificationId) async {
    await _service.markNotificationAsSeen(notificationId);
  }

  // Mark all notifications as read
  Future<void> markAllAsRead() async {
    await _service.markAllNotificationsAsRead();
  }

  // Mark category as read
  Future<void> markCategoryAsRead(
      FirestoreNotificationCategory category) async {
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

  // Get notification by ID
  Future<FirestoreNotificationModel?> getNotificationById(
      String notificationId) async {
    return await _service.getNotificationById(notificationId);
  }

  // Initialize notification summary for a user
  Future<void> initializeNotificationSummary(String phoneNumber) async {
    await _service.initializeNotificationSummary(phoneNumber);
  }
}

// Provider for notification categories
final firestoreNotificationCategoriesProvider =
    Provider<List<FirestoreNotificationCategoryData>>((ref) {
  return [
    FirestoreNotificationCategoryData(
      category: FirestoreNotificationCategory.all,
      title: 'All',
      icon: 'assets/icons/notification_all.png',
    ),
    FirestoreNotificationCategoryData(
      category: FirestoreNotificationCategory.rewards,
      title: 'Rewards',
      icon: 'assets/icons/notification_rewards.png',
    ),
    FirestoreNotificationCategoryData(
      category: FirestoreNotificationCategory.contactRequests,
      title: 'Contact Requests',
      icon: 'assets/icons/notification_contact.png',
    ),
    FirestoreNotificationCategoryData(
      category: FirestoreNotificationCategory.groupInvitations,
      title: 'Group Invitations',
      icon: 'assets/icons/notification_group.png',
    ),
    FirestoreNotificationCategoryData(
      category: FirestoreNotificationCategory.paymentsWithdrawals,
      title: 'Payments & Withdrawals',
      icon: 'assets/icons/notification_payment.png',
    ),
    FirestoreNotificationCategoryData(
      category: FirestoreNotificationCategory.systemRecommendations,
      title: 'System Recommendations',
      icon: 'assets/icons/notification_system.png',
    ),
  ];
});

// Data class for Firestore notification category display
class FirestoreNotificationCategoryData {
  final FirestoreNotificationCategory category;
  final String title;
  final String icon;

  FirestoreNotificationCategoryData({
    required this.category,
    required this.title,
    required this.icon,
  });
}

// Provider for notification badge count (for home screen)
final firestoreNotificationBadgeCountProvider = StreamProvider<int>((ref) {
  return ref.watch(firestoreUnreadNotificationsCountProvider.stream);
});

// Provider for paginated notifications
final firestorePaginatedNotificationsProvider = StreamProvider.family<
    List<FirestoreNotificationModel>,
    FirestoreNotificationPaginationParams>((ref, params) {
  final service = ref.watch(firestoreNotificationServiceProvider);
  return service.getNotificationsStream(
    category: params.category,
    limit: params.limit,
    lastDocument: params.lastDocument,
  );
});

// Parameters for paginated notifications
class FirestoreNotificationPaginationParams {
  final FirestoreNotificationCategory? category;
  final int limit;
  final DocumentSnapshot? lastDocument;

  FirestoreNotificationPaginationParams({
    this.category,
    this.limit = 20,
    this.lastDocument,
  });
}

// Provider for notification settings
final firestoreNotificationSettingsProvider = StateNotifierProvider<
    FirestoreNotificationSettingsNotifier,
    FirestoreNotificationSettings>((ref) {
  return FirestoreNotificationSettingsNotifier();
});

// Firestore notification settings model
class FirestoreNotificationSettings {
  final bool enablePushNotifications;
  final bool enableInAppNotifications;
  final bool enableSound;
  final bool enableVibration;
  final Map<FirestoreNotificationCategory, bool> categorySettings;

  FirestoreNotificationSettings({
    this.enablePushNotifications = true,
    this.enableInAppNotifications = true,
    this.enableSound = true,
    this.enableVibration = true,
    this.categorySettings = const {},
  });

  FirestoreNotificationSettings copyWith({
    bool? enablePushNotifications,
    bool? enableInAppNotifications,
    bool? enableSound,
    bool? enableVibration,
    Map<FirestoreNotificationCategory, bool>? categorySettings,
  }) {
    return FirestoreNotificationSettings(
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

// Firestore notification settings notifier
class FirestoreNotificationSettingsNotifier
    extends StateNotifier<FirestoreNotificationSettings> {
  FirestoreNotificationSettingsNotifier()
      : super(FirestoreNotificationSettings());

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

  void toggleCategory(FirestoreNotificationCategory category) {
    final currentSettings =
        Map<FirestoreNotificationCategory, bool>.from(state.categorySettings);
    currentSettings[category] = !(currentSettings[category] ?? true);
    state = state.copyWith(categorySettings: currentSettings);
  }

  bool isCategoryEnabled(FirestoreNotificationCategory category) {
    return state.categorySettings[category] ?? true;
  }
}
