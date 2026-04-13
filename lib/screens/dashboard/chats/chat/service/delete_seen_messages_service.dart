import 'dart:async';
import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../local_database/service/local_chat_service.dart';

class DeleteSeenMessagesService {
  static final DeleteSeenMessagesService _instance =
      DeleteSeenMessagesService._internal();
  factory DeleteSeenMessagesService() => _instance;
  DeleteSeenMessagesService._internal();

  final FirebaseDatabase _database = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );
  final AuthService _authService = AuthService();

  Timer? _periodicTimer;
  static const Duration _checkInterval =
      Duration(minutes: 1); // Check every 5 minutes

  /// Initialize the service - start periodic cleanup
  void initialize() {
    _startPeriodicCleanup();
    debugPrint('DeleteSeenMessagesService initialized');
  }

  /// Dispose of the service
  void dispose() {
    _periodicTimer?.cancel();
    debugPrint('DeleteSeenMessagesService disposed');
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

  /// Main cleanup method - checks and deletes expired seen messages
  Future<void> _performCleanup() async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return;

      debugPrint('Starting periodic cleanup for seen messages');

      // Clean individual chats
      await _cleanupIndividualChats(myId);

      // Clean group chats
      await _cleanupGroupChats(myId);
    } catch (e) {
      debugPrint('Error during periodic cleanup: $e');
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
    } catch (e) {
      debugPrint('Error cleaning individual chats: $e');
    }
  }

  /// Clean up specific chat room
  Future<void> _cleanupChatRoom(String chatRoomId, String myId) async {
    try {
      // Get chat settings to check deleteSeenMessages preference (fallback)
      final settingsRef =
          _database.ref('chatRooms/$chatRoomId/$myId/chatSettings');
      final settingsSnapshot = await settingsRef.get();

      if (!settingsSnapshot.exists) return;

      final settings = Map<String, dynamic>.from(
          settingsSnapshot.value as Map<Object?, Object?>);
      final chatLevelDeleteSeenMessages =
          settings['deleteSeenMessages'] as String? ?? 'never';

      // Get messages and check for expired seen messages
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
        if (senderId != myId) continue;

        final status = messageData['status'] as String?;
        if (status != 'seen') continue;

        // PRIORITY 1: Use per-message snapshot if available (for new messages)
        // PRIORITY 2: Fall back to chat-level setting (for old messages)
        String deleteSeenMessages = chatLevelDeleteSeenMessages;

        // Check if message has per-message shared settings snapshot
        final sharedSettings =
            messageData['sharedSettings'] as Map<String, dynamic>?;
        if (sharedSettings != null) {
          // Note: deleteSeenMessages is a personal setting, not in sharedSettings
          // This is kept for future compatibility if personal settings are added to snapshots
          // For now, we use chat-level settings
          deleteSeenMessages = chatLevelDeleteSeenMessages;
        }

        if (deleteSeenMessages == 'never') continue;

        final expiredTime = _getExpirationTime(deleteSeenMessages);
        if (expiredTime == null) continue;

        DateTime? seenAt;
        final statusTimestamps =
            messageData['statusTimestamps'] as Map<String, dynamic>?;
        if (statusTimestamps != null && statusTimestamps['seenAt'] != null) {
          seenAt = DateTime.fromMillisecondsSinceEpoch(
              statusTimestamps['seenAt'] as int);
        } else {
          final timestamp = messageData['timestamp'] as int?;
          if (timestamp != null) {
            seenAt = DateTime.fromMillisecondsSinceEpoch(timestamp);
          }
        }

        if (seenAt != null && now.difference(seenAt) >= expiredTime) {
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
      }
    } catch (e) {
      debugPrint('Error cleaning chat room $chatRoomId: $e');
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
    } catch (e) {
      debugPrint('Error cleaning group chats: $e');
    }
  }

  /// Clean up specific group chat
  Future<void> _cleanupGroupChat(String groupId, String myId) async {
    try {
      // Get group permissions to check deleteSeenMessages setting (fallback)
      final permissionsRef = _database.ref('groupChats/$groupId/permissions');
      final permissionsSnapshot = await permissionsRef.get();

      if (!permissionsSnapshot.exists) return;

      final permissions = Map<String, dynamic>.from(
          permissionsSnapshot.value as Map<Object?, Object?>);
      final groupLevelDeleteSeenMessages =
          permissions['deleteSeenMessages'] as String? ?? 'never';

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
        if (senderId != myId) continue;

        if (!await _isMessageSeenByAllActiveMembers(groupId, messageData, myId)) {
          continue;
        }

        // PRIORITY 1: Use per-message snapshot if available (for new messages)
        // PRIORITY 2: Fall back to group-level setting (for old messages)
        String deleteSeenMessages = groupLevelDeleteSeenMessages;

        // Check if message has per-message shared settings snapshot
        final sharedSettings =
            messageData['sharedSettings'] as Map<String, dynamic>?;
        if (sharedSettings != null) {
          // Note: deleteSeenMessages is a personal setting, not in sharedSettings
          // This is kept for future compatibility if personal settings are added to snapshots
          // For now, we use group-level settings
          deleteSeenMessages = groupLevelDeleteSeenMessages;
        }

        if (deleteSeenMessages == 'never') continue;

        final expiredTime = _getExpirationTime(deleteSeenMessages);
        if (expiredTime == null) continue;

        final latestSeenAt = _getLatestSeenTimestamp(messageData, myId);

        if (latestSeenAt != null &&
            now.difference(latestSeenAt) >= expiredTime) {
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
      }
    } catch (e) {
      debugPrint('Error cleaning group chat $groupId: $e');
    }
  }

  /// Check if message has been seen by all ACTIVE group members (excludes left members)
  Future<bool> _isMessageSeenByAllActiveMembers(
      String groupId, Map<String, dynamic> messageData, String senderId) async {
    try {
      // Get current group members
      final membersRef = _database.ref('groupChats/$groupId/members');
      final membersSnapshot = await membersRef.get();

      if (!membersSnapshot.exists) return false;

      final members = Map<String, dynamic>.from(
          membersSnapshot.value as Map<Object?, Object?>);

      // Get member statuses from message
      final memberStatuses =
          messageData['memberStatuses'] as Map<String, dynamic>?;
      if (memberStatuses == null) return false;

      // Check that all ACTIVE members (except sender) have "seen" status
      for (final memberEntry in members.entries) {
        final memberId = memberEntry.key;
        if (memberId == senderId) continue; // Skip sender

        // Check if this member has seen the message
        final status = memberStatuses[memberId] as String?;
        if (status != 'seen') {
          return false; // Active member hasn't seen message yet
        }
      }

      return true;
    } catch (e) {
      debugPrint(
          'Error checking active member statuses for group $groupId: $e');
      return false;
    }
  }

  /// Get the latest seenAt timestamp from all group members
  DateTime? _getLatestSeenTimestamp(
      Map<String, dynamic> messageData, String senderId) {
    final statusTimestamps =
        messageData['statusTimestamps'] as Map<String, dynamic>?;
    if (statusTimestamps == null) return null;

    final memberTimestamps =
        statusTimestamps['memberTimestamps'] as Map<String, dynamic>?;
    if (memberTimestamps == null) return null;

    DateTime? latestSeenAt;

    for (final entry in memberTimestamps.entries) {
      final memberId = entry.key;
      if (memberId == senderId) continue; // Skip sender

      final memberData = entry.value as Map<String, dynamic>?;
      if (memberData == null) continue;

      final seenAtTimestamp = memberData['seenAt'] as int?;
      if (seenAtTimestamp != null) {
        final seenAt = DateTime.fromMillisecondsSinceEpoch(seenAtTimestamp);
        if (latestSeenAt == null || seenAt.isAfter(latestSeenAt)) {
          latestSeenAt = seenAt;
        }
      }
    }

    return latestSeenAt;
  }

  /// Convert deleteSeenMessages setting to Duration
  Duration? _getExpirationTime(String setting) {
    switch (setting.toLowerCase()) {
      case 'instant':
        return Duration.zero;
      case '1hr':
        return const Duration(hours: 1);
      case '24hr':
        return const Duration(hours: 24);
      case '7days':
        return const Duration(days: 7);
      case '1month':
        return const Duration(days: 30);
      case 'never':
      default:
        return null;
    }
  }

  /// Manual trigger for cleanup (can be called when app comes to foreground)
  Future<void> performManualCleanup() async {
    debugPrint('Manual cleanup triggered');
    await _performCleanup();
  }

  /// Check and delete seen messages for a specific chat
  Future<void> cleanupSpecificChat(String chatRoomId) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return;

      await _cleanupChatRoom(chatRoomId, myId);
    } catch (e) {
      debugPrint('Error cleaning specific chat $chatRoomId: $e');
    }
  }

  /// Check and delete seen messages for a specific group
  Future<void> cleanupSpecificGroup(String groupId) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return;

      await _cleanupGroupChat(groupId, myId);
    } catch (e) {
      debugPrint('Error cleaning specific group $groupId: $e');
    }
  }
}
