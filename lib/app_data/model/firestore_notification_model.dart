import 'package:cloud_firestore/cloud_firestore.dart';

enum FirestoreNotificationType {
  message,
  groupMessage,
  call,
  groupCall,
  contactRequest,
  groupInvitation,
  payment,
  withdrawal,
  reward,
  systemRecommendation,
}

enum FirestoreNotificationCategory {
  all,
  rewards,
  contactRequests,
  groupInvitations,
  paymentsWithdrawals,
  systemRecommendations,
}

class FirestoreNotificationModel {
  final String id;
  final String title;
  final String body;
  final String? imageUrl;
  final FirestoreNotificationCategory category;
  final FirestoreNotificationType type;
  final DateTime timestamp;
  final bool isRead;
  final bool isSeen;
  final bool isDeleted;

  // Navigation payload
  final String? navigationRoute;
  final Map<String, dynamic>? navigationData;

  // Sender information
  final String? senderId;
  final String? senderName;
  final String? senderImageUrl;

  // Additional data for specific notification types
  final Map<String, dynamic>? payload;

  FirestoreNotificationModel({
    required this.id,
    required this.title,
    required this.body,
    this.imageUrl,
    required this.category,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.isSeen = false,
    this.isDeleted = false,
    this.navigationRoute,
    this.navigationData,
    this.senderId,
    this.senderName,
    this.senderImageUrl,
    this.payload,
  });

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'imageUrl': imageUrl,
      'category': category.name,
      'type': type.name,
      'timestamp': Timestamp.fromDate(timestamp),
      'isRead': isRead,
      'isSeen': isSeen,
      'isDeleted': isDeleted,
      'navigationRoute': navigationRoute,
      'navigationData': navigationData,
      'senderId': senderId,
      'senderName': senderName,
      'senderImageUrl': senderImageUrl,
      'payload': payload,
    };
  }

  // Create from Firestore document
  factory FirestoreNotificationModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return FirestoreNotificationModel(
      id: data['id'] ?? doc.id,
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      imageUrl: data['imageUrl'],
      category: _getCategoryFromString(data['category'] ?? 'all'),
      type: _getTypeFromString(data['type'] ?? 'systemRecommendation'),
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: data['isRead'] ?? false,
      isSeen: data['isSeen'] ?? false,
      isDeleted: data['isDeleted'] ?? false,
      navigationRoute: data['navigationRoute'],
      navigationData: data['navigationData'] != null
          ? Map<String, dynamic>.from(data['navigationData'])
          : null,
      senderId: data['senderId'],
      senderName: data['senderName'],
      senderImageUrl: data['senderImageUrl'],
      payload: data['payload'] != null
          ? Map<String, dynamic>.from(data['payload'])
          : null,
    );
  }

  // Create a copy with updated fields
  FirestoreNotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    String? imageUrl,
    FirestoreNotificationCategory? category,
    FirestoreNotificationType? type,
    DateTime? timestamp,
    bool? isRead,
    bool? isSeen,
    bool? isDeleted,
    String? navigationRoute,
    Map<String, dynamic>? navigationData,
    String? senderId,
    String? senderName,
    String? senderImageUrl,
    Map<String, dynamic>? payload,
  }) {
    return FirestoreNotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      isSeen: isSeen ?? this.isSeen,
      isDeleted: isDeleted ?? this.isDeleted,
      navigationRoute: navigationRoute ?? this.navigationRoute,
      navigationData: navigationData ?? this.navigationData,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderImageUrl: senderImageUrl ?? this.senderImageUrl,
      payload: payload ?? this.payload,
    );
  }

  // Helper methods to convert from existing notification model
  factory FirestoreNotificationModel.fromNotificationModel(
    dynamic notificationModel,
  ) {
    return FirestoreNotificationModel(
      id: notificationModel.notificationId,
      title: notificationModel.title,
      body: notificationModel.body,
      imageUrl: notificationModel.imageUrl,
      category: _convertCategory(notificationModel.category),
      type: _convertType(notificationModel.type),
      timestamp: notificationModel.timestamp,
      isRead: notificationModel.isRead,
      isSeen: notificationModel.isRead, // Assume seen if read
      isDeleted: notificationModel.isDeleted,
      navigationRoute: notificationModel.navigationRoute,
      navigationData: notificationModel.navigationData != null
          ? _parseJsonString(notificationModel.navigationData)
          : null,
      senderId: notificationModel.senderId,
      senderName: notificationModel.senderName,
      senderImageUrl: notificationModel.senderImageUrl,
      payload: notificationModel.actionData != null
          ? _parseJsonString(notificationModel.actionData)
          : null,
    );
  }

  // Helper method to parse JSON string
  static Map<String, dynamic>? _parseJsonString(String? jsonString) {
    if (jsonString == null) return null;
    try {
      // Simple JSON parsing - in a real app you'd use jsonDecode
      return {'data': jsonString};
    } catch (e) {
      return null;
    }
  }

  // Convert notification category
  static FirestoreNotificationCategory _convertCategory(dynamic category) {
    switch (category.toString()) {
      case 'rewards':
        return FirestoreNotificationCategory.rewards;
      case 'contactRequests':
        return FirestoreNotificationCategory.contactRequests;
      case 'groupInvitations':
        return FirestoreNotificationCategory.groupInvitations;
      case 'paymentsWithdrawals':
        return FirestoreNotificationCategory.paymentsWithdrawals;
      case 'systemRecommendations':
        return FirestoreNotificationCategory.systemRecommendations;
      default:
        return FirestoreNotificationCategory.all;
    }
  }

  // Convert notification type
  static FirestoreNotificationType _convertType(dynamic type) {
    switch (type.toString()) {
      case 'reward':
        return FirestoreNotificationType.reward;
      case 'contactRequest':
        return FirestoreNotificationType.contactRequest;
      case 'groupInvitation':
        return FirestoreNotificationType.groupInvitation;
      case 'payment':
        return FirestoreNotificationType.payment;
      case 'withdrawal':
        return FirestoreNotificationType.withdrawal;
      case 'systemRecommendation':
        return FirestoreNotificationType.systemRecommendation;
      case 'message':
        return FirestoreNotificationType.message;
      case 'call':
        return FirestoreNotificationType.call;
      case 'groupMessage':
        return FirestoreNotificationType.groupMessage;
      case 'groupCall':
        return FirestoreNotificationType.groupCall;
      default:
        return FirestoreNotificationType.systemRecommendation;
    }
  }

  // Helper methods to get category and type from string
  static FirestoreNotificationCategory _getCategoryFromString(String category) {
    switch (category) {
      case 'rewards':
        return FirestoreNotificationCategory.rewards;
      case 'contactRequests':
        return FirestoreNotificationCategory.contactRequests;
      case 'groupInvitations':
        return FirestoreNotificationCategory.groupInvitations;
      case 'paymentsWithdrawals':
        return FirestoreNotificationCategory.paymentsWithdrawals;
      case 'systemRecommendations':
        return FirestoreNotificationCategory.systemRecommendations;
      case 'all':
      default:
        return FirestoreNotificationCategory.all;
    }
  }

  static FirestoreNotificationType _getTypeFromString(String type) {
    switch (type) {
      case 'reward':
        return FirestoreNotificationType.reward;
      case 'contactRequest':
        return FirestoreNotificationType.contactRequest;
      case 'groupInvitation':
        return FirestoreNotificationType.groupInvitation;
      case 'payment':
        return FirestoreNotificationType.payment;
      case 'withdrawal':
        return FirestoreNotificationType.withdrawal;
      case 'systemRecommendation':
        return FirestoreNotificationType.systemRecommendation;
      case 'message':
        return FirestoreNotificationType.message;
      case 'call':
        return FirestoreNotificationType.call;
      case 'groupMessage':
        return FirestoreNotificationType.groupMessage;
      case 'groupCall':
        return FirestoreNotificationType.groupCall;
      default:
        return FirestoreNotificationType.systemRecommendation;
    }
  }

  // Get display time
  String getDisplayTime() {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}

// Notification summary model for tracking unread counts
class NotificationSummaryModel {
  final int unreadCount;
  final int unseenCount;
  final DateTime lastUpdated;

  NotificationSummaryModel({
    required this.unreadCount,
    required this.unseenCount,
    required this.lastUpdated,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'unreadCount': unreadCount,
      'unseenCount': unseenCount,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }

  factory NotificationSummaryModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return NotificationSummaryModel(
      unreadCount: data['unreadCount'] ?? 0,
      unseenCount: data['unseenCount'] ?? 0,
      lastUpdated:
          (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  NotificationSummaryModel copyWith({
    int? unreadCount,
    int? unseenCount,
    DateTime? lastUpdated,
  }) {
    return NotificationSummaryModel(
      unreadCount: unreadCount ?? this.unreadCount,
      unseenCount: unseenCount ?? this.unseenCount,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
