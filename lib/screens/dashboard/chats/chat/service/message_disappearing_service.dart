import 'dart:async';
import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import '../local_database/service/local_chat_service.dart';

/// Service to automatically delete messages after a configurable timer expires,
/// starting from the moment the message is sent (regardless of delivery or seen status).
/// This is a personal setting - each user controls their own deletion behavior.
///
/// Timer starts when message is sent (uses timestamp field).
class MessageDisappearingService {
  static final MessageDisappearingService _instance =
      MessageDisappearingService._internal();
  factory MessageDisappearingService() => _instance;
  MessageDisappearingService._internal();

  static MessageDisappearingService get instance => _instance;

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
    AppLogger.instance.i('MessageDisappearingService initialized');
  }

  /// Dispose of the service
  void dispose() {
    _periodicTimer?.cancel();
    AppLogger.instance.i('MessageDisappearingService disposed');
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

  /// Main cleanup method - checks and deletes expired messages
  Future<void> _performCleanup() async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return;

      AppLogger.instance
          .d('Starting periodic cleanup for disappearing messages');

      // Clean individual chats
      await _cleanupIndividualChats(myId);

      // Clean group chats
      await _cleanupGroupChats(myId);
    } catch (e, stackTrace) {
      AppLogger.instance.e(
          'Error during periodic disappearing messages cleanup', e, stackTrace);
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
          .e('Error cleaning individual chats (disappearing)', e, stackTrace);
    }
  }

  /// Clean up specific chat room
  Future<void> _cleanupChatRoom(String chatRoomId, String myId) async {
    try {
      // Get chat settings to check messageDisappearing preference
      final settingsRef =
          _database.ref('chatRooms/$chatRoomId/$myId/chatSettings');
      final settingsSnapshot = await settingsRef.get();

      if (!settingsSnapshot.exists) return;

      final settings = Map<String, dynamic>.from(
          settingsSnapshot.value as Map<Object?, Object?>);
      final messageDisappearing =
          settings['messageDisappearing'] as String? ?? 'never';

      if (messageDisappearing == 'never') return;

      final expiredTime = _getExpirationTime(messageDisappearing);
      if (expiredTime == null) return;

      // Get messages and check for expired messages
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

        // Get message timestamp (when it was sent)
        final timestamp = messageData['timestamp'] as int?;
        if (timestamp == null) continue;

        final sentAt = DateTime.fromMillisecondsSinceEpoch(timestamp);

        // Check if message has expired based on send time
        if (now.difference(sentAt) >= expiredTime) {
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
            'Deleted ${deletes.length} expired disappearing messages from chat $chatRoomId');
      }
    } catch (e, stackTrace) {
      AppLogger.instance.e(
          'Error cleaning chat room $chatRoomId (disappearing)', e, stackTrace);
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
          .e('Error cleaning group chats (disappearing)', e, stackTrace);
    }
  }

  /// Clean up specific group chat
  Future<void> _cleanupGroupChat(String groupId, String myId) async {
    try {
      // Get group member settings to check messageDisappearing
      final memberSettingsRef =
          _database.ref('groupChats/$groupId/members/$myId/settings');
      final memberSettingsSnapshot = await memberSettingsRef.get();

      if (!memberSettingsSnapshot.exists) return;

      final settings = Map<String, dynamic>.from(
          memberSettingsSnapshot.value as Map<Object?, Object?>);
      final messageDisappearing =
          settings['messageDisappearing'] as String? ?? 'never';

      if (messageDisappearing == 'never') return;

      final expiredTime = _getExpirationTime(messageDisappearing);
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

        // Get message timestamp (when it was sent)
        final timestamp = messageData['timestamp'] as int?;
        if (timestamp == null) continue;

        final sentAt = DateTime.fromMillisecondsSinceEpoch(timestamp);

        // Check if message has expired based on send time
        if (now.difference(sentAt) >= expiredTime) {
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
            'Deleted ${deletes.length} expired disappearing messages from group $groupId');
      }
    } catch (e, stackTrace) {
      AppLogger.instance.e(
          'Error cleaning group chat $groupId (disappearing)', e, stackTrace);
    }
  }

  /// Convert messageDisappearing setting to Duration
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
    AppLogger.instance.d('Manual disappearing messages cleanup triggered');
    await _performCleanup();
  }

  /// Check and delete disappearing messages for a specific chat
  Future<void> cleanupSpecificChat(String chatRoomId) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return;

      await _cleanupChatRoom(chatRoomId, myId);
    } catch (e, stackTrace) {
      AppLogger.instance.e(
          'Error cleaning specific chat $chatRoomId (disappearing)',
          e,
          stackTrace);
    }
  }

  /// Check and delete disappearing messages for a specific group
  Future<void> cleanupSpecificGroup(String groupId) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return;

      await _cleanupGroupChat(groupId, myId);
    } catch (e, stackTrace) {
      AppLogger.instance.e(
          'Error cleaning specific group $groupId (disappearing)',
          e,
          stackTrace);
    }
  }
}
