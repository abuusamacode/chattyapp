import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../model/firestore_notification_model.dart';
import '../../screens/auth/service/auth_service.dart';

class FirestoreNotificationService {
  static final FirestoreNotificationService _instance =
      FirestoreNotificationService._internal();
  factory FirestoreNotificationService() => _instance;
  FirestoreNotificationService._internal();

  static FirestoreNotificationService get instance => _instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();
  final Uuid _uuid = Uuid();

  /// Send a notification to a specific user
  /// This is the client-driven approach where the sender writes to the recipient's collection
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
    try {
      final currentUser = _authService.getCurrentUser();
      if (currentUser == null) {
        debugPrint('No authenticated user found');
        return;
      }

      debugPrint('Sending notification to $recipientUid');

      final notificationId = _uuid.v4();
      final timestamp = DateTime.now();

      final notification = FirestoreNotificationModel(
        id: notificationId,
        title: title,
        body: body,
        imageUrl: imageUrl,
        category: category,
        type: type,
        timestamp: timestamp,
        navigationRoute: navigationRoute,
        navigationData: navigationData,
        senderId: senderId ?? currentUser!.uid,
        senderName: senderName,
        senderImageUrl: senderImageUrl,
        payload: payload,
      );

      // Use a batch write to atomically create the notification and update the summary
      final batch = _firestore.batch();

      // Add notification to recipient's notifications subcollection
      final notificationRef = _firestore
          .collection('Users')
          .doc(recipientUid)
          .collection('notifications')
          .doc(notificationId);

      batch.set(notificationRef, notification.toFirestore());

      // Atomically update the notification summary
      final summaryRef = _firestore
          .collection('Users')
          .doc(recipientUid)
          .collection('notification_summary')
          .doc('summary');

      batch.set(
          summaryRef,
          {
            'unreadCount': FieldValue.increment(1),
            'unseenCount': FieldValue.increment(1),
            'lastUpdated': Timestamp.fromDate(timestamp),
          },
          SetOptions(merge: true));

      await batch.commit();

      debugPrint(
          'FirestoreNotificationService: Notification sent to $recipientUid: $notificationId');
    } catch (e) {
      debugPrint(
          'FirestoreNotificationService: Error sending notification: $e');
      rethrow;
    }
  }

  /// Send notification to multiple recipients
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
    try {
      final currentUser = _authService.getCurrentUser();
      if (currentUser == null && senderId == null) {
        debugPrint(
            'FirestoreNotificationService: No authenticated user and no senderId provided');
        return;
      }

      // Remove sender from recipients if present
      final recipients = recipientUids
          .where((phone) => phone != currentUser!.uid)
          .toList();

      if (recipients.isEmpty) {
        debugPrint('No valid recipients found');
        return;
      }

      final timestamp = DateTime.now();
      final batch = _firestore.batch();

      for (final recipientUid in recipients) {
        final notificationId = _uuid.v4();

        final notification = FirestoreNotificationModel(
          id: notificationId,
          title: title,
          body: body,
          imageUrl: imageUrl,
          category: category,
          type: type,
          timestamp: timestamp,
          navigationRoute: navigationRoute,
          navigationData: navigationData,
          senderId: senderId ?? currentUser!.uid,
          senderName: senderName,
          senderImageUrl: senderImageUrl,
          payload: payload,
        );

        // Add notification to recipient's notifications subcollection
        final notificationRef = _firestore
            .collection('Users')
            .doc(recipientUid)
            .collection('notifications')
            .doc(notificationId);

        batch.set(notificationRef, notification.toFirestore());

        // Atomically update the notification summary
        final summaryRef = _firestore
            .collection('Users')
            .doc(recipientUid)
            .collection('notification_summary')
            .doc('summary');

        batch.set(
            summaryRef,
            {
              'unreadCount': FieldValue.increment(1),
              'unseenCount': FieldValue.increment(1),
              'lastUpdated': Timestamp.fromDate(timestamp),
            },
            SetOptions(merge: true));
      }

      await batch.commit();

      debugPrint(
          'FirestoreNotificationService: Notifications sent to ${recipients.length} recipients');
    } catch (e) {
      debugPrint(
          'FirestoreNotificationService: Error sending notifications to multiple recipients: $e');
      rethrow;
    }
  }

  /// Get realtime stream of notifications for current user with pagination
  Stream<List<FirestoreNotificationModel>> getNotificationsStream({
    FirestoreNotificationCategory? category,
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) {
    final currentUser = _authService.getCurrentUser();
    if (currentUser == null) {
      return Stream.value([]);
    }
    try {
      Query query = _firestore
          .collection('Users')
          .doc(currentUser!.uid)
          .collection('notifications')
          .where('isDeleted', isEqualTo: false)
          .orderBy('timestamp', descending: true)
          .limit(limit);

      if (category != null && category != FirestoreNotificationCategory.all) {
        query = query.where('category', isEqualTo: category.name);
      }

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      return query.snapshots().map((snapshot) {
        return snapshot.docs
            .map((doc) => FirestoreNotificationModel.fromFirestore(
                doc as DocumentSnapshot<Map<String, dynamic>>))
            .toList();
      });
    } catch (e) {
      debugPrint('Error getting notifications stream: $e');
      return Stream.value([]);
    }
  }

  /// Get notification summary stream for current user
  Stream<NotificationSummaryModel> getNotificationSummaryStream() {
    final currentUser = _authService.getCurrentUser();
    if (currentUser == null) {
      return Stream.value(NotificationSummaryModel(
        unreadCount: 0,
        unseenCount: 0,
        lastUpdated: DateTime.now(),
      ));
    }

    return _firestore
        .collection('Users')
        .doc(currentUser!.uid)
        .collection('notification_summary')
        .doc('summary')
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return NotificationSummaryModel.fromFirestore(snapshot);
      }
      return NotificationSummaryModel(
        unreadCount: 0,
        unseenCount: 0,
        lastUpdated: DateTime.now(),
      );
    });
  }

  /// Mark notification as read using atomic transaction
  Future<void> markNotificationAsRead(String notificationId) async {
    final currentUser = _authService.getCurrentUser();
    if (currentUser == null) {
      debugPrint('No authenticated user found');
      return;
    }

    try {
      await _firestore.runTransaction((transaction) async {
        final notificationRef = _firestore
            .collection('Users')
            .doc(currentUser!.uid)
            .collection('notifications')
            .doc(notificationId);

        final summaryRef = _firestore
            .collection('Users')
            .doc(currentUser.uid)
            .collection('notification_summary')
            .doc('summary');

        // Get current notification and summary
        final notificationDoc = await transaction.get(notificationRef);
        final summaryDoc = await transaction.get(summaryRef);

        if (!notificationDoc.exists) {
          throw Exception('Notification not found');
        }

        final notification =
            FirestoreNotificationModel.fromFirestore(notificationDoc);

        if (!notification.isRead) {
          // Update notification
          transaction.update(notificationRef, {
            'isRead': true,
            'isSeen': true,
          });

          // Update summary atomically
          final currentUnreadCount = summaryDoc.exists
              ? ((summaryDoc.data())?['unreadCount'] ?? 0)
              : 0;
          final currentUnseenCount = summaryDoc.exists
              ? ((summaryDoc.data())?['unseenCount'] ?? 0)
              : 0;

          transaction.set(
              summaryRef,
              {
                'unreadCount':
                    currentUnreadCount > 0 ? currentUnreadCount - 1 : 0,
                'unseenCount':
                    currentUnseenCount > 0 ? currentUnseenCount - 1 : 0,
                'lastUpdated': Timestamp.fromDate(DateTime.now()),
              },
              SetOptions(merge: true));
        }
      });

      debugPrint('Notification marked as read: $notificationId');
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
      rethrow;
    }
  }

  /// Mark notification as seen (but not necessarily read)
  Future<void> markNotificationAsSeen(String notificationId) async {
    final currentUser = _authService.getCurrentUser();
    if (currentUser == null) {
      debugPrint('No authenticated user found');
      return;
    }

    try {
      await _firestore.runTransaction((transaction) async {
        final notificationRef = _firestore
            .collection('Users')
            .doc(currentUser!.uid)
            .collection('notifications')
            .doc(notificationId);

        final summaryRef = _firestore
            .collection('Users')
            .doc(currentUser.uid)
            .collection('notification_summary')
            .doc('summary');

        // Get current notification and summary
        final notificationDoc = await transaction.get(notificationRef);
        final summaryDoc = await transaction.get(summaryRef);

        if (!notificationDoc.exists) {
          throw Exception('Notification not found');
        }

        final notification =
            FirestoreNotificationModel.fromFirestore(notificationDoc);

        if (!notification.isSeen) {
          // Update notification
          transaction.update(notificationRef, {
            'isSeen': true,
          });

          // Update summary atomically
          final currentUnseenCount = summaryDoc.exists
              ? ((summaryDoc.data())?['unseenCount'] ?? 0)
              : 0;

          transaction.set(
              summaryRef,
              {
                'unseenCount':
                    currentUnseenCount > 0 ? currentUnseenCount - 1 : 0,
                'lastUpdated': Timestamp.fromDate(DateTime.now()),
              },
              SetOptions(merge: true));
        }
      });

      debugPrint('Notification marked as seen: $notificationId');
    } catch (e) {
      debugPrint('Error marking notification as seen: $e');
      rethrow;
    }
  }

  /// Mark all notifications as read
  Future<void> markAllNotificationsAsRead() async {
    final currentUser = _authService.getCurrentUser();
    if (currentUser == null) {
      debugPrint('No authenticated user found');
      return;
    }

    try {
      await _firestore.runTransaction((transaction) async {
        final notificationsRef = _firestore
            .collection('Users')
            .doc(currentUser!.uid)
            .collection('notifications');

        final summaryRef = _firestore
            .collection('Users')
            .doc(currentUser.uid)
            .collection('notification_summary')
            .doc('summary');

        // Get all unread notifications
        final unreadNotifications = await notificationsRef
            .where('isRead', isEqualTo: false)
            .where('isDeleted', isEqualTo: false)
            .get();

        // Get current summary
        final summaryDoc = await transaction.get(summaryRef);

        // Mark all notifications as read
        for (final doc in unreadNotifications.docs) {
          transaction.update(doc.reference, {
            'isRead': true,
            'isSeen': true,
          });
        }

        // Update summary
        final currentUnreadCount =
            summaryDoc.exists ? ((summaryDoc.data())?['unreadCount'] ?? 0) : 0;
        final currentUnseenCount =
            summaryDoc.exists ? ((summaryDoc.data())?['unseenCount'] ?? 0) : 0;

        transaction.set(
            summaryRef,
            {
              'unreadCount': 0,
              'unseenCount': 0,
              'lastUpdated': Timestamp.fromDate(DateTime.now()),
            },
            SetOptions(merge: true));
      });

      debugPrint('All notifications marked as read');
    } catch (e) {
      debugPrint('Error marking all notifications as read: $e');
      rethrow;
    }
  }

  /// Mark notifications by category as read
  Future<void> markCategoryAsRead(
      FirestoreNotificationCategory category) async {
    final currentUser = _authService.getCurrentUser();
    if (currentUser == null) {
      debugPrint('No authenticated user found');
      return;
    }

    try {
      await _firestore.runTransaction((transaction) async {
        final notificationsRef = _firestore
            .collection('Users')
            .doc(currentUser!.uid)
            .collection('notifications');

        final summaryRef = _firestore
            .collection('Users')
            .doc(currentUser.uid)
            .collection('notification_summary')
            .doc('summary');

        // Get unread notifications for the category
        final unreadNotifications = await notificationsRef
            .where('category', isEqualTo: category.name)
            .where('isRead', isEqualTo: false)
            .where('isDeleted', isEqualTo: false)
            .get();

        // Get current summary
        final summaryDoc = await transaction.get(summaryRef);

        // Mark notifications as read
        for (final doc in unreadNotifications.docs) {
          transaction.update(doc.reference, {
            'isRead': true,
            'isSeen': true,
          });
        }

        // Update summary
        final currentUnreadCount =
            summaryDoc.exists ? ((summaryDoc.data())?['unreadCount'] ?? 0) : 0;
        final currentUnseenCount =
            summaryDoc.exists ? ((summaryDoc.data())?['unseenCount'] ?? 0) : 0;

        final readCount = unreadNotifications.docs.length;

        transaction.set(
            summaryRef,
            {
              'unreadCount': currentUnreadCount > readCount
                  ? currentUnreadCount - readCount
                  : 0,
              'unseenCount': currentUnseenCount > readCount
                  ? currentUnseenCount - readCount
                  : 0,
              'lastUpdated': Timestamp.fromDate(DateTime.now()),
            },
            SetOptions(merge: true));
      });

      debugPrint('Category notifications marked as read: ${category.name}');
    } catch (e) {
      debugPrint('Error marking category as read: $e');
      rethrow;
    }
  }

  /// Delete a notification
  Future<void> deleteNotification(String notificationId) async {
    final currentUser = _authService.getCurrentUser();
    if (currentUser == null) {
      debugPrint('No authenticated user found');
      return;
    }

    try {
      await _firestore.runTransaction((transaction) async {
        final notificationRef = _firestore
            .collection('Users')
            .doc(currentUser!.uid)
            .collection('notifications')
            .doc(notificationId);

        final summaryRef = _firestore
            .collection('Users')
            .doc(currentUser.uid)
            .collection('notification_summary')
            .doc('summary');

        // Get current notification and summary
        final notificationDoc = await transaction.get(notificationRef);
        final summaryDoc = await transaction.get(summaryRef);

        if (!notificationDoc.exists) {
          throw Exception('Notification not found');
        }

        final notification =
            FirestoreNotificationModel.fromFirestore(notificationDoc);

        // Mark as deleted
        transaction.update(notificationRef, {
          'isDeleted': true,
        });

        // Update summary if notification was unread/unseen
        if (!notification.isRead || !notification.isSeen) {
          final currentUnreadCount = summaryDoc.exists
              ? ((summaryDoc.data())?['unreadCount'] ?? 0)
              : 0;
          final currentUnseenCount = summaryDoc.exists
              ? ((summaryDoc.data())?['unseenCount'] ?? 0)
              : 0;

          transaction.set(
              summaryRef,
              {
                'unreadCount': !notification.isRead && currentUnreadCount > 0
                    ? currentUnreadCount - 1
                    : currentUnreadCount,
                'unseenCount': !notification.isSeen && currentUnseenCount > 0
                    ? currentUnseenCount - 1
                    : currentUnseenCount,
                'lastUpdated': Timestamp.fromDate(DateTime.now()),
              },
              SetOptions(merge: true));
        }
      });

      debugPrint('Notification deleted: $notificationId');
    } catch (e) {
      debugPrint('Error deleting notification: $e');
      rethrow;
    }
  }

  /// Delete all notifications
  Future<void> deleteAllNotifications() async {
    final currentUser = _authService.getCurrentUser();
    if (currentUser == null) {
      debugPrint('No authenticated user found');
      return;
    }

    try {
      await _firestore.runTransaction((transaction) async {
        final notificationsRef = _firestore
            .collection('Users')
            .doc(currentUser!.uid)
            .collection('notifications');

        final summaryRef = _firestore
            .collection('Users')
            .doc(currentUser.uid)
            .collection('notification_summary')
            .doc('summary');

        // Get all non-deleted notifications
        final notifications =
            await notificationsRef.where('isDeleted', isEqualTo: false).get();

        // Mark all as deleted
        for (final doc in notifications.docs) {
          transaction.update(doc.reference, {
            'isDeleted': true,
          });
        }

        // Reset summary
        transaction.set(
            summaryRef,
            {
              'unreadCount': 0,
              'unseenCount': 0,
              'lastUpdated': Timestamp.fromDate(DateTime.now()),
            },
            SetOptions(merge: true));
      });

      debugPrint('All notifications deleted');
    } catch (e) {
      debugPrint('Error deleting all notifications: $e');
      rethrow;
    }
  }

  /// Get notification by ID
  Future<FirestoreNotificationModel?> getNotificationById(
      String notificationId) async {
    final currentUser = _authService.getCurrentUser();
    if (currentUser == null) {
      return null;
    }

    try {
      final doc = await _firestore
          .collection('Users')
          .doc(currentUser!.uid)
          .collection('notifications')
          .doc(notificationId)
          .get();

      if (doc.exists && !(doc.data()?['isDeleted'] ?? false)) {
        return FirestoreNotificationModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting notification by ID: $e');
      return null;
    }
  }

  /// Initialize notification summary for a user
  Future<void> initializeNotificationSummary(String uid) async {
    try {
      await _firestore
          .collection('Users')
          .doc(uid)
          .collection('notification_summary')
          .doc('summary')
          .set({
        'unreadCount': 0,
        'unseenCount': 0,
        'lastUpdated': Timestamp.fromDate(DateTime.now()),
      }, SetOptions(merge: true));

      debugPrint('Notification summary initialized for: $uid');
    } catch (e) {
      debugPrint('Error initializing notification summary: $e');
      rethrow;
    }
  }
}
