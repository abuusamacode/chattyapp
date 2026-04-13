import 'dart:async';
import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import '../local_database/service/local_chat_service.dart';

/// Service to automatically delete unseen (delivered but not read) messages
/// after a configurable timer expires. This is a personal setting.
///
/// Timer starts when message status is "delivered" and is canceled if
/// message is marked as "seen" before expiration.
class DeleteUnseenMessagesService {
  static final DeleteUnseenMessagesService _instance =
      DeleteUnseenMessagesService._internal();
  factory DeleteUnseenMessagesService() => _instance;
  DeleteUnseenMessagesService._internal();

  static DeleteUnseenMessagesService get instance => _instance;

  final FirebaseDatabase _database = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );
  final AuthService _authService = AuthService();

  Timer? _periodicTimer;
  static const Duration _checkInterval = Duration(minutes: 1);

  /// Initialize the service - start periodic cleanup
  void initialize() {
    _startPeriodicCleanup();
    AppLogger.instance.i('DeleteUnseenMessagesService initialized');
  }

  /// Dispose of the service
  void dispose() {
    _periodicTimer?.cancel();
    AppLogger.instance.i('DeleteUnseenMessagesService disposed');
  }

  /// Trigger cleanup manually (for WorkManager background tasks)
  Future<void> triggerCleanup() async {
    await _performCleanup();
  }

  /// Start periodic cleanup timer
  void _startPeriodicCleanup() {
    _periodicTimer?.cancel();
    _periodicTimer = Timer.periodic(_checkInterval, (timer) {
      _performCleanup();
    });
  }

  /// Main cleanup method - checks and deletes expired unseen messages
  Future<void> _performCleanup() async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return;

      AppLogger.instance.d('Starting periodic cleanup for unseen messages');

      // Clean individual chats
      await _cleanupIndividualChats(myId);

      // Clean group chats
      await _cleanupGroupChats(myId);
    } catch (e, stackTrace) {
      AppLogger.instance
          .e('Error during periodic unseen messages cleanup', e, stackTrace);
    }
  }

  /// Clean up individual chat messages
  Future<void> _cleanupIndividualChats(String myId) async {
    try {
      // Get user's conversations
      final conversationsRef = _database.ref('users/$myId/conversations');
      final conversationsSnapshot = await conversationsRef.get();

      if (!conversationsSnapshot.exists) return;

      final conversations = Map<String, dynamic>.from(
          conversationsSnapshot.value as Map<Object?, Object?>);

      for (final conversation in conversations.entries) {
        final chatRoomId = conversation.key;
        await _cleanupChatRoom(chatRoomId, myId);
      }
    } catch (e, stackTrace) {
      AppLogger.instance
          .e('Error cleaning individual chats (unseen)', e, stackTrace);
    }
  }

  /// Clean up specific chat room
  Future<void> _cleanupChatRoom(String chatRoomId, String myId) async {
    try {
      // Get chat settings to check deleteUnseenMessages preference
      final settingsRef =
          _database.ref('chatRooms/$chatRoomId/$myId/chatSettings');
      final settingsSnapshot = await settingsRef.get();

      if (!settingsSnapshot.exists) return;

      final settings = Map<String, dynamic>.from(
          settingsSnapshot.value as Map<Object?, Object?>);
      final deleteUnseenMessages =
          settings['deleteUnseenMessages'] as String? ?? 'never';

      if (deleteUnseenMessages == 'never') return;

      final expiredTime = _getExpirationTime(deleteUnseenMessages);
      if (expiredTime == null) return;

      // Get messages and check for expired unseen messages
      final messagesRef = _database.ref('chatRooms/$chatRoomId/messages');
      final messagesSnapshot = await messagesRef.get();

      if (!messagesSnapshot.exists) return;

      final messages = Map<String, dynamic>.from(
          messagesSnapshot.value as Map<Object?, Object?>);
      final now = DateTime.now();

      final Map<String, dynamic> deletes = {};
      for (final messageEntry in messages.entries) {
        final messageId = messageEntry.key;

        // Skip if message value is not a Map (could be a deletion marker or corrupted data)
        if (messageEntry.value is! Map) {
          continue;
        }

        final messageData = Map<String, dynamic>.from(
            messageEntry.value as Map<Object?, Object?>);

        final senderId = messageData['senderId'] as String?;
        // Only delete messages sent by this user
        if (senderId != myId) continue;

        final status = messageData['status'] as String?;
        // Only process delivered (not seen) messages
        if (status != 'delivered') continue;

        DateTime? deliveredAt;
        final statusTimestamps =
            messageData['statusTimestamps'] as Map<String, dynamic>?;
        if (statusTimestamps != null &&
            statusTimestamps['deliveredAt'] != null) {
          deliveredAt = DateTime.fromMillisecondsSinceEpoch(
              statusTimestamps['deliveredAt'] as int);
        } else {
          // Fallback to message timestamp
          final timestamp = messageData['timestamp'] as int?;
          if (timestamp != null) {
            deliveredAt = DateTime.fromMillisecondsSinceEpoch(timestamp);
          }
        }

        if (deliveredAt != null && now.difference(deliveredAt) >= expiredTime) {
          deletes[messageId] = null;
        }
      }

      if (deletes.isNotEmpty) {
        await _database.ref('chatRooms/$chatRoomId/messages').update(deletes);
        for (final id in deletes.keys) {
          await LocalChatService.deleteMessageLocally(
            chatRoomId: chatRoomId,
            messageId: id,
          );
        }
        AppLogger.instance.i(
            'Deleted ${deletes.length} expired unseen messages from chat $chatRoomId');
      }
    } catch (e, stackTrace) {
      AppLogger.instance
          .e('Error cleaning chat room $chatRoomId (unseen)', e, stackTrace);
    }
  }

  /// Clean up group chats
  Future<void> _cleanupGroupChats(String myId) async {
    try {
      // Get user's groups
      final groupsRef = _database.ref('users/$myId/groups');
      final groupsSnapshot = await groupsRef.get();

      if (!groupsSnapshot.exists) return;

      final groups = Map<String, dynamic>.from(
          groupsSnapshot.value as Map<Object?, Object?>);

      for (final group in groups.entries) {
        final groupId = group.key;
        await _cleanupGroupChat(groupId, myId);
      }
    } catch (e, stackTrace) {
      AppLogger.instance
          .e('Error cleaning group chats (unseen)', e, stackTrace);
    }
  }

  /// Clean up specific group chat
  Future<void> _cleanupGroupChat(String groupId, String myId) async {
    try {
      // Get group member settings to check deleteUnseenMessages
      final memberSettingsRef =
          _database.ref('groupChats/$groupId/members/$myId/settings');
      final memberSettingsSnapshot = await memberSettingsRef.get();

      if (!memberSettingsSnapshot.exists) return;

      final settings = Map<String, dynamic>.from(
          memberSettingsSnapshot.value as Map<Object?, Object?>);
      final deleteUnseenMessages =
          settings['deleteUnseenMessages'] as String? ?? 'never';

      if (deleteUnseenMessages == 'never') return;

      final expiredTime = _getExpirationTime(deleteUnseenMessages);
      if (expiredTime == null) return;

      // Get group messages
      final messagesRef = _database.ref('groupChats/$groupId/messages');
      final messagesSnapshot = await messagesRef.get();

      if (!messagesSnapshot.exists) return;

      final messages = Map<String, dynamic>.from(
          messagesSnapshot.value as Map<Object?, Object?>);
      final now = DateTime.now();

      final Map<String, dynamic> deletes = {};
      for (final messageEntry in messages.entries) {
        final messageId = messageEntry.key;

        // Skip if message value is not a Map (could be a deletion marker or corrupted data)
        if (messageEntry.value is! Map) {
          continue;
        }

        final messageData = Map<String, dynamic>.from(
            messageEntry.value as Map<Object?, Object?>);

        final senderId = messageData['senderId'] as String?;
        // Only delete messages sent by this user
        if (senderId != myId) continue;

        // Check if message is delivered but not seen by all members
        if (!_isMessageDeliveredButNotSeenByAll(messageData, myId)) continue;

        final latestDeliveredAt =
            _getLatestDeliveredTimestamp(messageData, myId);

        if (latestDeliveredAt != null &&
            now.difference(latestDeliveredAt) >= expiredTime) {
          deletes[messageId] = null;
        }
      }

      if (deletes.isNotEmpty) {
        await _database.ref('groupChats/$groupId/messages').update(deletes);
        for (final id in deletes.keys) {
          await LocalGroupChatService.deleteGroupMessageLocally(
            groupId: groupId,
            messageId: id,
          );
        }
        AppLogger.instance.i(
            'Deleted ${deletes.length} expired unseen messages from group $groupId');
      }
    } catch (e, stackTrace) {
      AppLogger.instance
          .e('Error cleaning group chat $groupId (unseen)', e, stackTrace);
    }
  }

  /// Check if message is delivered but not seen by all group members
  bool _isMessageDeliveredButNotSeenByAll(
      Map<String, dynamic> messageData, String senderId) {
    final memberStatuses =
        messageData['memberStatuses'] as Map<String, dynamic>?;
    if (memberStatuses == null) return false;

    // Message should be delivered to at least one member (not sender)
    bool hasDelivered = false;
    bool hasUnseenDelivered = false;

    for (final entry in memberStatuses.entries) {
      final memberId = entry.key;
      final status = entry.value as String;

      if (memberId == senderId) continue; // Skip sender

      if (status == 'delivered') {
        hasDelivered = true;
        hasUnseenDelivered = true;
      } else if (status == 'seen') {
        hasDelivered = true;
        // If anyone has seen it, it's no longer unseen
        hasUnseenDelivered = false;
        break;
      }
    }

    return hasDelivered && hasUnseenDelivered;
  }

  /// Get the latest deliveredAt timestamp from all group members
  DateTime? _getLatestDeliveredTimestamp(
      Map<String, dynamic> messageData, String senderId) {
    final statusTimestamps =
        messageData['statusTimestamps'] as Map<String, dynamic>?;
    if (statusTimestamps == null) return null;

    final memberTimestamps =
        statusTimestamps['memberTimestamps'] as Map<String, dynamic>?;
    if (memberTimestamps == null) return null;

    DateTime? latestDeliveredAt;

    for (final entry in memberTimestamps.entries) {
      final memberId = entry.key;
      if (memberId == senderId) continue; // Skip sender

      final memberData = entry.value as Map<String, dynamic>?;
      if (memberData == null) continue;

      final deliveredAtTimestamp = memberData['deliveredAt'] as int?;
      if (deliveredAtTimestamp != null) {
        final deliveredAt =
            DateTime.fromMillisecondsSinceEpoch(deliveredAtTimestamp);
        if (latestDeliveredAt == null ||
            deliveredAt.isAfter(latestDeliveredAt)) {
          latestDeliveredAt = deliveredAt;
        }
      }
    }

    return latestDeliveredAt;
  }

  /// Convert deleteUnseenMessages setting to Duration
  Duration? _getExpirationTime(String setting) {
    switch (setting.toLowerCase()) {
      case '24hr':
        return const Duration(hours: 24);
      case '7days':
        return const Duration(days: 7);
      case '90days':
        return const Duration(days: 90);
      case 'never':
      default:
        return null;
    }
  }

  /// Manual trigger for cleanup (can be called when app comes to foreground)
  Future<void> performManualCleanup() async {
    AppLogger.instance.d('Manual unseen messages cleanup triggered');
    await _performCleanup();
  }

  /// Check and delete unseen messages for a specific chat
  Future<void> cleanupSpecificChat(String chatRoomId) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return;

      await _cleanupChatRoom(chatRoomId, myId);
    } catch (e, stackTrace) {
      AppLogger.instance.e(
          'Error cleaning specific chat $chatRoomId (unseen)', e, stackTrace);
    }
  }

  /// Check and delete unseen messages for a specific group
  Future<void> cleanupSpecificGroup(String groupId) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return;

      await _cleanupGroupChat(groupId, myId);
    } catch (e, stackTrace) {
      AppLogger.instance
          .e('Error cleaning specific group $groupId (unseen)', e, stackTrace);
    }
  }
}
