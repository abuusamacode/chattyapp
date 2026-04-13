import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:chattik/app_data/service/database_service.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart';
import 'package:chattik/core/logging/app_logger.dart';
import '../local_database/service/local_chat_service.dart';

/// Service to automatically delete messages after a set period based on
/// wipeMessagesAfter setting (shared setting - affects all users).
/// This runs every 1 minute on the client to reduce the 1-hour delay from
/// the Cloud Function backup cleanup.
class WipeMessagesAfterService {
  static final WipeMessagesAfterService _instance =
      WipeMessagesAfterService._internal();
  static WipeMessagesAfterService get instance => _instance;

  WipeMessagesAfterService._internal();

  FirebaseDatabase get _database => DatabaseService.instance.database;
  final AuthService _authService = AuthService();
  Timer? _cleanupTimer;
  bool _isInitialized = false;

  /// Initialize the service and start periodic cleanup
  Future<void> initialize() async {
    if (_isInitialized) {
      AppLogger.instance.w('WipeMessagesAfterService already initialized');
      return;
    }

    try {
      AppLogger.instance.i('Initializing WipeMessagesAfterService');

      // Start periodic cleanup every 1 minute
      _cleanupTimer = Timer.periodic(
        const Duration(minutes: 1),
        (_) => _performCleanup(),
      );

      // Run initial cleanup
      await _performCleanup();

      _isInitialized = true;
      AppLogger.instance.i('WipeMessagesAfterService initialized successfully');
    } catch (e, stackTrace) {
      AppLogger.instance.e(
        'Error initializing WipeMessagesAfterService',
        e,
        stackTrace,
      );
    }
  }

  /// Dispose the service and cancel timers
  void dispose() {
    _cleanupTimer?.cancel();
    _cleanupTimer = null;
    _isInitialized = false;
    AppLogger.instance.i('WipeMessagesAfterService disposed');
  }

  /// Trigger cleanup manually (for WorkManager background tasks)
  Future<void> triggerCleanup() async {
    await _performCleanup();
  }

  /// Perform cleanup of expired messages
  Future<void> _performCleanup() async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return;

      // Clean individual chats
      await _cleanupIndividualChats(myId);

      // Clean group chats
      await _cleanupGroupChats(myId);
    } catch (e, stackTrace) {
      AppLogger.instance.e('Error performing wipe cleanup', e, stackTrace);
    }
  }

  /// Clean up individual chats
  Future<void> _cleanupIndividualChats(String myId) async {
    try {
      // Get user's chats
      final chatsRef = _database.ref('users/$myId/chats');
      final chatsSnapshot = await chatsRef.get();

      if (!chatsSnapshot.exists) return;

      final chats = Map<String, dynamic>.from(
          chatsSnapshot.value as Map<Object?, Object?>);

      for (final chat in chats.entries) {
        final chatRoomId = chat.key;
        await _cleanupChatRoom(chatRoomId);
      }
    } catch (e, stackTrace) {
      AppLogger.instance.e('Error cleaning individual chats', e, stackTrace);
    }
  }

  /// Clean up specific chat room
  Future<void> _cleanupChatRoom(String chatRoomId) async {
    try {
      // Get shared chat settings for wipeMessagesAfter (fallback)
      final settingsRef =
          _database.ref('chatRooms/$chatRoomId/sharedChatSettings');
      final settingsSnapshot = await settingsRef.get();

      String chatLevelWipeAfter = 'never';
      if (settingsSnapshot.exists) {
        final settings = Map<String, dynamic>.from(
            settingsSnapshot.value as Map<Object?, Object?>);
        chatLevelWipeAfter =
            settings['wipeMessagesAfter'] as String? ?? 'never';
      }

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

        final timestamp = messageData['timestamp'] as int?;
        if (timestamp == null) continue;

        final messageTime = DateTime.fromMillisecondsSinceEpoch(timestamp);

        // PRIORITY 1: Use per-message snapshot if available (for new messages)
        // PRIORITY 2: Fall back to chat-level setting (for old messages)
        String wipeMessagesAfter = chatLevelWipeAfter;

        // Check if message has per-message shared settings snapshot
        final sharedSettings =
            messageData['sharedSettings'] as Map<String, dynamic>?;
        if (sharedSettings != null &&
            sharedSettings['wipeMessagesAfter'] != null) {
          wipeMessagesAfter = sharedSettings['wipeMessagesAfter'] as String;
        }

        if (wipeMessagesAfter == 'never') continue;

        final expiredTime = _getExpirationTime(wipeMessagesAfter);
        if (expiredTime == null) continue;

        if (now.difference(messageTime) >= expiredTime) {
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
          'Wiped ${deletes.length} expired messages from chat $chatRoomId',
        );
      }
    } catch (e, stackTrace) {
      AppLogger.instance.e(
        'Error cleaning chat room $chatRoomId',
        e,
        stackTrace,
      );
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
        await _cleanupGroupChat(groupId);
      }
    } catch (e, stackTrace) {
      AppLogger.instance.e('Error cleaning group chats', e, stackTrace);
    }
  }

  /// Clean up specific group chat
  Future<void> _cleanupGroupChat(String groupId) async {
    try {
      // Get shared chat settings for wipeMessagesAfter (fallback)
      final settingsRef =
          _database.ref('groupChats/$groupId/sharedChatSettings');
      final settingsSnapshot = await settingsRef.get();

      String groupLevelWipeAfter = 'never';
      if (settingsSnapshot.exists) {
        final settings = Map<String, dynamic>.from(
            settingsSnapshot.value as Map<Object?, Object?>);
        groupLevelWipeAfter =
            settings['wipeMessagesAfter'] as String? ?? 'never';
      }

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

        final timestamp = messageData['timestamp'] as int?;
        if (timestamp == null) continue;

        final messageTime = DateTime.fromMillisecondsSinceEpoch(timestamp);

        // PRIORITY 1: Use per-message snapshot if available (for new messages)
        // PRIORITY 2: Fall back to group-level setting (for old messages)
        String wipeMessagesAfter = groupLevelWipeAfter;

        // Check if message has per-message shared settings snapshot
        final sharedSettings =
            messageData['sharedSettings'] as Map<String, dynamic>?;
        if (sharedSettings != null &&
            sharedSettings['wipeMessagesAfter'] != null) {
          wipeMessagesAfter = sharedSettings['wipeMessagesAfter'] as String;
        }

        if (wipeMessagesAfter == 'never') continue;

        final expiredTime = _getExpirationTime(wipeMessagesAfter);
        if (expiredTime == null) continue;

        if (now.difference(messageTime) >= expiredTime) {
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
          'Wiped ${deletes.length} expired messages from group $groupId',
        );
      }
    } catch (e, stackTrace) {
      AppLogger.instance.e(
        'Error cleaning group chat $groupId',
        e,
        stackTrace,
      );
    }
  }

  /// Convert wipeMessagesAfter setting to Duration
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
    AppLogger.instance.i('Manual wipe cleanup triggered');
    await _performCleanup();
  }

  /// Check and delete expired messages for a specific chat
  Future<void> cleanupSpecificChat(String chatRoomId) async {
    try {
      await _cleanupChatRoom(chatRoomId);
    } catch (e, stackTrace) {
      AppLogger.instance.e(
        'Error cleaning specific chat $chatRoomId',
        e,
        stackTrace,
      );
    }
  }

  /// Check and delete expired messages for a specific group
  Future<void> cleanupSpecificGroup(String groupId) async {
    try {
      await _cleanupGroupChat(groupId);
    } catch (e, stackTrace) {
      AppLogger.instance.e(
        'Error cleaning specific group $groupId',
        e,
        stackTrace,
      );
    }
  }
}
