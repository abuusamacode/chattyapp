import 'package:flutter/foundation.dart';
import '../../../local_database/local_database_helper.dart';
import '../../../local_database/drift/app_drift_database.dart';
import '../../model/notification_model.dart';

class LocalNotificationService {
  static final LocalNotificationService _instance =
      LocalNotificationService._internal();
  factory LocalNotificationService() => _instance;
  LocalNotificationService._internal();

  static LocalNotificationService get instance => _instance;

  final AppDriftDatabase _db = LocalDatabaseHelper.database;

  /// Store a new notification locally
  Future<void> storeNotification(NotificationModel notification) async {
    try {
      final companion = notification.toDriftCompanion();
      await _db.localNotificationsDao.insertNotification(companion);
      debugPrint('Notification stored locally: ${notification.notificationId}');
    } catch (e) {
      debugPrint('Error storing notification: $e');
    }
  }

  /// Store multiple notifications locally
  Future<void> storeNotifications(List<NotificationModel> notifications) async {
    try {
      final companions =
          notifications.map((n) => n.toDriftCompanion()).toList();
      await _db.localNotificationsDao.insertNotifications(companions);
      debugPrint('${notifications.length} notifications stored locally');
    } catch (e) {
      debugPrint('Error storing notifications: $e');
    }
  }

  /// Get all notifications for a user
  Future<List<NotificationModel>> getAllNotifications() async {
    try {
      final rows = await _db.localNotificationsDao.getActiveNotifications();
      return rows.map((row) => NotificationModel.fromDriftRow(row)).toList();
    } catch (e) {
      debugPrint('Error getting notifications: $e');
      return [];
    }
  }

  /// Get notifications by category
  Future<List<NotificationModel>> getNotificationsByCategory(
      NotificationCategory category) async {
    try {
      final categoryStr = category.name;
      final rows = await _db.localNotificationsDao
          .getNotificationsByCategory(categoryStr);
      return rows.map((row) => NotificationModel.fromDriftRow(row)).toList();
    } catch (e) {
      debugPrint('Error getting notifications by category: $e');
      return [];
    }
  }

  /// Get unread notifications count
  Future<int> getUnreadCount() async {
    try {
      final unread = await _db.localNotificationsDao.getUnreadNotifications();
      return unread.length;
    } catch (e) {
      debugPrint('Error getting unread count: $e');
      return 0;
    }
  }

  /// Get unread count by category
  Future<int> getUnreadCountByCategory(NotificationCategory category) async {
    try {
      if (category == NotificationCategory.all) {
        final unread = await _db.localNotificationsDao.getUnreadNotifications();
        return unread.length;
      } else {
        final categoryStr = category.name;
        final rows = await _db.localNotificationsDao
            .getNotificationsByCategory(categoryStr);
        final unread = rows.where((n) => !n.isRead && !n.isDeleted).toList();
        return unread.length;
      }
    } catch (e) {
      debugPrint('Error getting unread count by category: $e');
      return 0;
    }
  }

  /// Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _db.localNotificationsDao.markAsRead(notificationId);
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      await _db.localNotificationsDao.markAllAsRead();
    } catch (e) {
      debugPrint('Error marking all notifications as read: $e');
    }
  }

  /// Mark notifications by category as read
  Future<void> markCategoryAsRead(NotificationCategory category) async {
    try {
      if (category == NotificationCategory.all) {
        await _db.localNotificationsDao.markAllAsRead();
      } else {
        final categoryStr = category.name;
        final notifications = await _db.localNotificationsDao
            .getNotificationsByCategory(categoryStr);
        final unread =
            notifications.where((n) => !n.isRead && !n.isDeleted).toList();
        for (final notification in unread) {
          await _db.localNotificationsDao
              .markAsRead(notification.notificationId);
        }
      }
    } catch (e) {
      debugPrint('Error marking category as read: $e');
    }
  }

  /// Delete a notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _db.localNotificationsDao.markAsDeleted(notificationId);
    } catch (e) {
      debugPrint('Error deleting notification: $e');
    }
  }

  /// Delete all notifications
  Future<void> deleteAllNotifications() async {
    try {
      await _db.localNotificationsDao.deleteAllNotifications();
    } catch (e) {
      debugPrint('Error deleting all notifications: $e');
    }
  }

  /// Delete notifications by category
  Future<void> deleteNotificationsByCategory(
      NotificationCategory category) async {
    try {
      if (category == NotificationCategory.all) {
        await _db.localNotificationsDao.deleteAllNotifications();
      } else {
        final categoryStr = category.name;
        final notifications = await _db.localNotificationsDao
            .getNotificationsByCategory(categoryStr);
        final active = notifications.where((n) => !n.isDeleted).toList();
        for (final notification in active) {
          await _db.localNotificationsDao
              .markAsDeleted(notification.notificationId);
        }
      }
    } catch (e) {
      debugPrint('Error deleting notifications by category: $e');
    }
  }

  /// Get notification by ID
  Future<NotificationModel?> getNotificationById(String notificationId) async {
    try {
      final row =
          await _db.localNotificationsDao.getNotificationById(notificationId);
      if (row == null || row.isDeleted) return null;
      return NotificationModel.fromDriftRow(row);
    } catch (e) {
      debugPrint('Error getting notification by ID: $e');
      return null;
    }
  }

  /// Check if notification exists
  Future<bool> notificationExists(String notificationId) async {
    try {
      final row =
          await _db.localNotificationsDao.getNotificationById(notificationId);
      return row != null && !row.isDeleted;
    } catch (e) {
      debugPrint('Error checking notification existence: $e');
      return false;
    }
  }

  /// Get notifications stream for real-time updates
  Stream<List<NotificationModel>> getNotificationsStream() {
    return _db.localNotificationsDao.watchActiveNotifications().map((rows) =>
        rows.map((row) => NotificationModel.fromDriftRow(row)).toList());
  }

  /// Get notifications stream by category
  Stream<List<NotificationModel>> getNotificationsStreamByCategory(
      NotificationCategory category) {
    if (category == NotificationCategory.all) {
      return _db.localNotificationsDao.watchActiveNotifications().map((rows) =>
          rows.map((row) => NotificationModel.fromDriftRow(row)).toList());
    } else {
      final categoryStr = category.name;
      return _db.localNotificationsDao
          .watchNotificationsByCategory(categoryStr)
          .map((rows) =>
              rows.map((row) => NotificationModel.fromDriftRow(row)).toList());
    }
  }

  /// Get unread count stream
  Stream<int> getUnreadCountStream() {
    return _db.localNotificationsDao
        .watchUnreadNotifications()
        .map((notifications) => notifications.length);
  }

  /// Get unread count stream by category
  Stream<int> getUnreadCountStreamByCategory(NotificationCategory category) {
    if (category == NotificationCategory.all) {
      return _db.localNotificationsDao
          .watchUnreadNotifications()
          .map((notifications) => notifications.length);
    } else {
      final categoryStr = category.name;
      return _db.localNotificationsDao
          .watchNotificationsByCategory(categoryStr)
          .map((rows) => rows.where((n) => !n.isRead && !n.isDeleted).length);
    }
  }

  /// Process FCM notification data and store locally
  Future<void> processFCMNotification(Map<String, dynamic> data) async {
    try {
      final notification = NotificationModel.fromFCMData(data);

      // Check if notification already exists
      final exists = await notificationExists(notification.notificationId);
      if (!exists) {
        await storeNotification(notification);
      }
    } catch (e) {
      debugPrint('Error processing FCM notification: $e');
    }
  }

  /// Clear old notifications (older than 30 days)
  Future<void> clearOldNotifications() async {
    try {
      final thirtyDaysAgo = DateTime.now().subtract(Duration(days: 30));
      final allNotifications =
          await _db.localNotificationsDao.getActiveNotifications();
      final oldNotifications = allNotifications
          .where((n) => n.timestamp.isBefore(thirtyDaysAgo))
          .toList();

      for (final notification in oldNotifications) {
        await _db.localNotificationsDao
            .markAsDeleted(notification.notificationId);
      }

      debugPrint('Cleared ${oldNotifications.length} old notifications');
    } catch (e) {
      debugPrint('Error clearing old notifications: $e');
    }
  }
}
