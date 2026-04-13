import 'package:drift/drift.dart';
import '../tables/all_tables.dart';
import '../app_drift_database.dart';

part 'local_notifications_dao.g.dart';

@DriftAccessor(tables: [LocalNotifications])
class LocalNotificationsDao extends DatabaseAccessor<AppDriftDatabase>
    with _$LocalNotificationsDaoMixin {
  LocalNotificationsDao(super.db);

  /// Get notification by ID
  Future<LocalNotification?> getNotificationById(String notificationId) =>
      (select(localNotifications)
            ..where((tbl) => tbl.notificationId.equals(notificationId)))
          .getSingleOrNull();

  /// Get all notifications
  Future<List<LocalNotification>> getAllNotifications() =>
      select(localNotifications).get();

  /// Watch all notifications (reactive stream)
  Stream<List<LocalNotification>> watchAllNotifications() =>
      select(localNotifications).watch();

  /// Get notifications by category
  Future<List<LocalNotification>> getNotificationsByCategory(String category) =>
      (select(localNotifications)
            ..where((tbl) => tbl.category.equals(category))
            ..orderBy([(tbl) => OrderingTerm.desc(tbl.timestamp)]))
          .get();

  /// Watch notifications by category (reactive stream)
  Stream<List<LocalNotification>> watchNotificationsByCategory(
          String category) =>
      (select(localNotifications)
            ..where((tbl) => tbl.category.equals(category))
            ..orderBy([(tbl) => OrderingTerm.desc(tbl.timestamp)]))
          .watch();

  /// Get unread notifications
  Future<List<LocalNotification>> getUnreadNotifications() =>
      (select(localNotifications)
            ..where(
                (tbl) => tbl.isRead.equals(false) & tbl.isDeleted.equals(false))
            ..orderBy([(tbl) => OrderingTerm.desc(tbl.timestamp)]))
          .get();

  /// Watch unread notifications (reactive stream)
  Stream<List<LocalNotification>> watchUnreadNotifications() =>
      (select(localNotifications)
            ..where(
                (tbl) => tbl.isRead.equals(false) & tbl.isDeleted.equals(false))
            ..orderBy([(tbl) => OrderingTerm.desc(tbl.timestamp)]))
          .watch();

  /// Get notifications that are not deleted
  Future<List<LocalNotification>> getActiveNotifications() =>
      (select(localNotifications)
            ..where((tbl) => tbl.isDeleted.equals(false))
            ..orderBy([(tbl) => OrderingTerm.desc(tbl.timestamp)]))
          .get();

  /// Watch active notifications (reactive stream)
  Stream<List<LocalNotification>> watchActiveNotifications() =>
      (select(localNotifications)
            ..where((tbl) => tbl.isDeleted.equals(false))
            ..orderBy([(tbl) => OrderingTerm.desc(tbl.timestamp)]))
          .watch();

  /// Insert a new notification
  Future<int> insertNotification(LocalNotificationsCompanion notification) =>
      into(localNotifications).insert(notification);

  /// Insert multiple notifications
  Future<void> insertNotifications(
          List<LocalNotificationsCompanion> notifications) =>
      batch((batch) {
        batch.insertAll(localNotifications, notifications);
      });

  /// Update a notification
  Future<bool> updateNotification(LocalNotificationsCompanion notification) =>
      update(localNotifications).replace(notification);

  /// Delete a notification by ID
  Future<int> deleteNotification(String notificationId) =>
      (delete(localNotifications)
            ..where((tbl) => tbl.notificationId.equals(notificationId)))
          .go();

  /// Mark notification as read
  Future<int> markAsRead(String notificationId) => (update(localNotifications)
        ..where((tbl) => tbl.notificationId.equals(notificationId)))
      .write(const LocalNotificationsCompanion(isRead: Value(true)));

  /// Mark notification as deleted
  Future<int> markAsDeleted(String notificationId) =>
      (update(localNotifications)
            ..where((tbl) => tbl.notificationId.equals(notificationId)))
          .write(const LocalNotificationsCompanion(isDeleted: Value(true)));

  /// Mark all notifications as read
  Future<int> markAllAsRead() => update(localNotifications)
      .write(const LocalNotificationsCompanion(isRead: Value(true)));

  /// Delete all notifications
  Future<int> deleteAllNotifications() => delete(localNotifications).go();

  /// Delete all deleted notifications (cleanup)
  Future<int> deleteDeletedNotifications() =>
      (delete(localNotifications)..where((tbl) => tbl.isDeleted.equals(true)))
          .go();
}
