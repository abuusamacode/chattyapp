import 'package:drift/drift.dart';
import '../../local_database/drift/app_drift_database.dart';

// Note: Isar part file removed - migrating to Drift
// part 'notification_model.g.dart';

enum NotificationCategory {
  all,
  rewards,
  contactRequests,
  groupInvitations,
  paymentsWithdrawals,
  systemRecommendations,
}

enum NotificationType {
  reward,
  contactRequest,
  groupInvitation,
  payment,
  withdrawal,
  systemRecommendation,
  message,
  call,
  groupMessage,
  groupCall,
}

// Drift-compatible NotificationModel (no Isar annotations)
class NotificationModel {
  int? isarId; // Changed from Id isarId = Isar.autoIncrement

  final String notificationId;
  final String title;
  final String body;
  final String? imageUrl;

  final NotificationCategory category; // Stored as string in Drift
  final NotificationType type; // Stored as string in Drift

  final DateTime timestamp;
  final bool isRead;
  final bool isDeleted;

  // Navigation payload
  final String? navigationRoute;
  final String? navigationData; // JSON string for navigation parameters

  // Sender information
  final String? senderId;
  final String? senderName;
  final String? senderImageUrl;

  // Additional data for specific notification types
  final String? actionData; // JSON string for additional data

  NotificationModel({
    this.isarId,
    required this.notificationId,
    required this.title,
    required this.body,
    this.imageUrl,
    required this.category,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.isDeleted = false,
    this.navigationRoute,
    this.navigationData,
    this.senderId,
    this.senderName,
    this.senderImageUrl,
    this.actionData,
  });

  // Factory constructor from FCM data
  factory NotificationModel.fromFCMData(Map<String, dynamic> data) {
    final typeString = (data['type'] ?? '') as String;
    final type = _getNotificationType(typeString);
    final category = _getNotificationCategory(type);

    // Prefer explicit title/body from data map; otherwise compute sensible fallbacks
    final computedTitle = _computeTitleFromData(type, data) ?? '';
    final computedBody = _computeBodyFromData(type, data) ?? '';
    final computedImageUrl = (data['imageUrl'] as String?) ??
        (data['senderImageUrl'] as String?) ??
        (data['senderProfileUrl'] as String?) ??
        (data['callerProfileUrl'] as String?) ??
        (data['inviterProfileUrl'] as String?) ??
        (data['requesterProfileUrl'] as String?);

    // Prefer stable IDs if present to avoid duplicates
    final notificationId = (data['notificationId'] as String?) ??
        (data['messageId'] as String?) ??
        (data['callId'] as String?) ??
        (data['groupId'] as String?) ??
        DateTime.now().millisecondsSinceEpoch.toString();

    return NotificationModel(
      notificationId: notificationId,
      title: ((data['title'] as String?)?.trim() ?? '').isNotEmpty
          ? (data['title'] as String).trim()
          : computedTitle,
      body: ((data['body'] as String?)?.trim() ?? '').isNotEmpty
          ? (data['body'] as String).trim()
          : computedBody,
      imageUrl: computedImageUrl,
      category: category,
      type: type,
      timestamp: DateTime.now(),
      navigationRoute: data['navigationRoute'],
      navigationData: data['navigationData'],
      senderId: data['senderId'],
      senderName: data['senderName'],
      senderImageUrl: (data['senderImageUrl'] as String?) ??
          (data['senderProfileUrl'] as String?) ??
          (data['callerProfileUrl'] as String?) ??
          (data['inviterProfileUrl'] as String?) ??
          (data['requesterProfileUrl'] as String?),
      actionData: data['actionData'],
    );
  }

  // Convert to JSON for API calls
  Map<String, dynamic> toJson() {
    return {
      'notificationId': notificationId,
      'title': title,
      'body': body,
      'imageUrl': imageUrl,
      'category': category.name,
      'type': type.name,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'isDeleted': isDeleted,
      'navigationRoute': navigationRoute,
      'navigationData': navigationData,
      'senderId': senderId,
      'senderName': senderName,
      'senderImageUrl': senderImageUrl,
      'actionData': actionData,
    };
  }

  // Compute reasonable default title when FCM data lacks it
  static String? _computeTitleFromData(
      NotificationType type, Map<String, dynamic> data) {
    switch (type) {
      case NotificationType.message:
        // Show sender's name for 1:1 message
        return (data['senderName'] as String?) ?? 'New Message';
      case NotificationType.groupMessage:
        // Prefer group name; fallback to sender name
        return (data['groupName'] as String?) ??
            (data['senderName'] as String?) ??
            'New Group Message';
      case NotificationType.call:
        return 'Incoming ${_capitalizeFirst((data['callType'] as String?) ?? 'call')} Call';
      case NotificationType.groupCall:
        return 'Group ${_capitalizeFirst((data['callType'] as String?) ?? 'call')} Call';
      case NotificationType.contactRequest:
        return 'Contact Request';
      case NotificationType.groupInvitation:
        return 'Group Invitation';
      case NotificationType.payment:
        return 'Payment';
      case NotificationType.withdrawal:
        return 'Withdrawal';
      case NotificationType.reward:
        return 'Reward';
      case NotificationType.systemRecommendation:
        return 'Recommendation';
    }
  }

  // Compute reasonable default body when FCM data lacks it
  static String? _computeBodyFromData(
      NotificationType type, Map<String, dynamic> data) {
    switch (type) {
      case NotificationType.message:
        final messageText = (data['messageText'] as String?);
        final messageType = (data['messageType'] as String?);
        return messageText?.isNotEmpty == true
            ? messageText
            : _getMediaMessageTextFromString(messageType);
      case NotificationType.groupMessage:
        final senderName = (data['senderName'] as String?) ?? 'Someone';
        final messageText = (data['messageText'] as String?);
        final messageType = (data['messageType'] as String?);
        final bodyText = messageText?.isNotEmpty == true
            ? messageText
            : _getMediaMessageTextFromString(messageType);
        return '$senderName: $bodyText';
      case NotificationType.call:
        final callerName = (data['callerName'] as String?) ?? 'Someone';
        return '$callerName is calling you';
      case NotificationType.groupCall:
        final groupName = (data['groupName'] as String?) ?? 'Group';
        return 'Call in $groupName';
      case NotificationType.contactRequest:
        final requesterName = (data['requesterName'] as String?) ?? 'Someone';
        return '$requesterName wants to send you a message';
      case NotificationType.groupInvitation:
        final inviterName = (data['inviterName'] as String?) ?? 'Someone';
        final groupName = (data['groupName'] as String?) ?? 'a group';
        return '$inviterName invited you to join "$groupName"';
      case NotificationType.payment:
      case NotificationType.withdrawal:
      case NotificationType.reward:
      case NotificationType.systemRecommendation:
        // If backend did not set body, provide a generic one
        return (data['message'] as String?) ?? '';
    }
  }

  static String _getMediaMessageTextFromString(String? messageType) {
    switch (messageType) {
      case 'image':
        return '📷 Photo';
      case 'video':
        return '🎥 Video';
      case 'audio':
        return '🎵 Voice message';
      case 'document':
        return '📄 Document';
      default:
        return 'Media message';
    }
  }

  static String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  // Factory constructor from JSON
  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      notificationId: json['notificationId'],
      title: json['title'],
      body: json['body'],
      imageUrl: json['imageUrl'],
      category: _getNotificationCategoryFromString(json['category']),
      type: _getNotificationTypeFromString(json['type']),
      timestamp: DateTime.parse(json['timestamp']),
      isRead: json['isRead'] ?? false,
      isDeleted: json['isDeleted'] ?? false,
      navigationRoute: json['navigationRoute'],
      navigationData: json['navigationData'],
      senderId: json['senderId'],
      senderName: json['senderName'],
      senderImageUrl: json['senderImageUrl'],
      actionData: json['actionData'],
    );
  }

  // Helper methods to determine notification type and category
  static NotificationType _getNotificationType(String type) {
    switch (type) {
      case 'reward':
        return NotificationType.reward;
      case 'contact_request':
        return NotificationType.contactRequest;
      case 'group_invitation':
        return NotificationType.groupInvitation;
      case 'payment':
        return NotificationType.payment;
      case 'withdrawal':
        return NotificationType.withdrawal;
      case 'system_recommendation':
        return NotificationType.systemRecommendation;
      case 'message':
        return NotificationType.message;
      case 'call':
        return NotificationType.call;
      case 'group_message':
        return NotificationType.groupMessage;
      case 'group_call':
        return NotificationType.groupCall;
      default:
        return NotificationType.systemRecommendation;
    }
  }

  static NotificationType _getNotificationTypeFromString(String type) {
    return _getNotificationType(type);
  }

  static NotificationCategory _getNotificationCategory(NotificationType type) {
    switch (type) {
      case NotificationType.reward:
        return NotificationCategory.rewards;
      case NotificationType.contactRequest:
        return NotificationCategory.contactRequests;
      case NotificationType.groupInvitation:
        return NotificationCategory.groupInvitations;
      case NotificationType.payment:
      case NotificationType.withdrawal:
        return NotificationCategory.paymentsWithdrawals;
      case NotificationType.systemRecommendation:
        return NotificationCategory.systemRecommendations;
      case NotificationType.message:
      case NotificationType.call:
      case NotificationType.groupMessage:
      case NotificationType.groupCall:
        return NotificationCategory.all;
    }
  }

  static NotificationCategory _getNotificationCategoryFromString(
      String category) {
    switch (category) {
      case 'rewards':
        return NotificationCategory.rewards;
      case 'contactRequests':
        return NotificationCategory.contactRequests;
      case 'groupInvitations':
        return NotificationCategory.groupInvitations;
      case 'paymentsWithdrawals':
        return NotificationCategory.paymentsWithdrawals;
      case 'systemRecommendations':
        return NotificationCategory.systemRecommendations;
      case 'all':
      default:
        return NotificationCategory.all;
    }
  }

  /// Mapper: Create NotificationModel from Drift LocalNotification row
  factory NotificationModel.fromDriftRow(LocalNotification row) {
    // Convert category string to enum
    NotificationCategory categoryEnum;
    try {
      categoryEnum = _getNotificationCategoryFromString(row.category);
    } catch (e) {
      categoryEnum = NotificationCategory.all;
    }

    // Convert type string to enum
    NotificationType typeEnum;
    try {
      typeEnum = _getNotificationTypeFromString(row.type);
    } catch (e) {
      typeEnum = NotificationType.systemRecommendation;
    }

    return NotificationModel(
      isarId: row.isarId,
      notificationId: row.notificationId,
      title: row.title,
      body: row.body,
      imageUrl: row.imageUrl,
      category: categoryEnum,
      type: typeEnum,
      timestamp: row.timestamp,
      isRead: row.isRead,
      isDeleted: row.isDeleted,
      navigationRoute: row.navigationRoute,
      navigationData: row.navigationData,
      senderId: row.senderId,
      senderName: row.senderName,
      senderImageUrl: row.senderImageUrl,
      actionData: row.actionData,
    );
  }

  /// Converter: Create LocalNotificationsCompanion for Drift insert/update
  LocalNotificationsCompanion toDriftCompanion() {
    return LocalNotificationsCompanion.insert(
      notificationId: notificationId,
      title: title,
      body: body,
      imageUrl: imageUrl != null ? Value(imageUrl) : const Value.absent(),
      category: category.name, // Store enum as string
      type: type.name, // Store enum as string
      timestamp: timestamp,
      isRead: Value(isRead),
      isDeleted: Value(isDeleted),
      navigationRoute: navigationRoute != null
          ? Value(navigationRoute)
          : const Value.absent(),
      navigationData:
          navigationData != null ? Value(navigationData) : const Value.absent(),
      senderId: senderId != null ? Value(senderId) : const Value.absent(),
      senderName: senderName != null ? Value(senderName) : const Value.absent(),
      senderImageUrl:
          senderImageUrl != null ? Value(senderImageUrl) : const Value.absent(),
      actionData: actionData != null ? Value(actionData) : const Value.absent(),
    );
  }

  // Mark as read (returns new instance since fields are final)
  NotificationModel markAsRead() {
    return NotificationModel(
      isarId: isarId,
      notificationId: notificationId,
      title: title,
      body: body,
      imageUrl: imageUrl,
      category: category,
      type: type,
      timestamp: timestamp,
      isRead: true,
      isDeleted: isDeleted,
      navigationRoute: navigationRoute,
      navigationData: navigationData,
      senderId: senderId,
      senderName: senderName,
      senderImageUrl: senderImageUrl,
      actionData: actionData,
    );
  }

  // Mark as deleted (returns new instance since fields are final)
  NotificationModel markAsDeleted() {
    return NotificationModel(
      isarId: isarId,
      notificationId: notificationId,
      title: title,
      body: body,
      imageUrl: imageUrl,
      category: category,
      type: type,
      timestamp: timestamp,
      isRead: isRead,
      isDeleted: true,
      navigationRoute: navigationRoute,
      navigationData: navigationData,
      senderId: senderId,
      senderName: senderName,
      senderImageUrl: senderImageUrl,
      actionData: actionData,
    );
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
