import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:chattik/core/logging/app_logger.dart';
import '../../model/typing_indicator_model.dart';

/// Service for managing typing indicators in real-time using Firebase Realtime Database.
///
/// This service handles:
/// - Setting typing status with debouncing to prevent excessive writes
/// - Streaming typing status for smooth, flicker-free UI updates
/// - Auto-cleanup of stale typing indicators
/// - Lifecycle management (clearing on app background/exit)
class TypingIndicatorService {
  static final TypingIndicatorService _instance =
      TypingIndicatorService._internal();
  factory TypingIndicatorService() => _instance;
  TypingIndicatorService._internal();

  static final _logger = AppLogger.instance;

  final FirebaseDatabase _database = FirebaseDatabase.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Debounce timers for each chat
  final Map<String, Timer> _debounceTimers = {};

  // Stop typing timers (auto-clear after inactivity)
  final Map<String, Timer> _stopTypingTimers = {};

  // Stream subscriptions for cleanup
  final Map<String, StreamSubscription> _subscriptions = {};

  // Cache to prevent unnecessary UI rebuilds (flicker prevention)
  final Map<String, bool> _typingStatusCache = {};
  final Map<String, List<TypingUser>> _groupTypingCache = {};

  /// Duration before typing status auto-expires
  static const Duration _typingTimeout = Duration(seconds: 5);

  /// Debounce duration for typing events
  static const Duration _debounceDuration = Duration(milliseconds: 500);

  /// Minimum duration to show typing indicator (prevents flicker)
  static const Duration _minimumDisplayDuration = Duration(milliseconds: 800);

  String? get _currentUserId => _auth.currentUser?.phoneNumber;

  /// Set typing status for a chat room (1-on-1 or group)
  ///
  /// [chatId] - The chat room ID or group ID
  /// [isTyping] - Whether the user is currently typing
  /// [isGroup] - Whether this is a group chat
  /// [displayName] - User's display name (required for groups)
  Future<void> setTypingStatus({
    required String chatId,
    required bool isTyping,
    required bool isGroup,
    String? displayName,
  }) async {
    final userId = _currentUserId;
    if (userId == null) return;

    // Cancel existing stop timer when user starts typing again
    _stopTypingTimers[chatId]?.cancel();

    if (isTyping) {
      // Debounce the "start typing" write to prevent spam
      _debounceTimers[chatId]?.cancel();
      _debounceTimers[chatId] = Timer(_debounceDuration, () {
        _writeTypingStatus(
          chatId: chatId,
          isTyping: true,
          isGroup: isGroup,
          displayName: displayName,
        );
      });

      // Set up auto-stop timer
      _stopTypingTimers[chatId] = Timer(_typingTimeout, () {
        _writeTypingStatus(
          chatId: chatId,
          isTyping: false,
          isGroup: isGroup,
          displayName: displayName,
        );
      });
    } else {
      // Immediately clear typing status when explicitly stopped
      _debounceTimers[chatId]?.cancel();
      await _writeTypingStatus(
        chatId: chatId,
        isTyping: false,
        isGroup: isGroup,
        displayName: displayName,
      );
    }
  }

  /// Write typing status to Firebase Realtime Database
  Future<void> _writeTypingStatus({
    required String chatId,
    required bool isTyping,
    required bool isGroup,
    String? displayName,
  }) async {
    final userId = _currentUserId;
    if (userId == null) return;

    try {
      final path = isGroup
          ? 'typing_indicators/groups/$chatId/$userId'
          : 'typing_indicators/chats/$chatId/$userId';

      final ref = _database.ref(path);

      if (isTyping) {
        await ref.set({
          'isTyping': true,
          'timestamp': ServerValue.timestamp,
          if (displayName != null) 'displayName': displayName,
        });
        _logger.i('Set typing status: true for chat $chatId');
      } else {
        await ref.remove();
        _logger.i('Cleared typing status for chat $chatId');
      }
    } catch (e, stack) {
      _logger.e('Failed to update typing status', e, stack);
    }
  }

  /// Stream typing status for a 1-on-1 chat
  ///
  /// Returns a stream of boolean indicating if the other user is typing.
  /// Implements flicker prevention by maintaining minimum display duration.
  Stream<bool> streamTypingStatus(String chatId) {
    final userId = _currentUserId;
    if (userId == null) {
      return Stream.value(false);
    }

    final path = 'typing_indicators/chats/$chatId';
    final ref = _database.ref(path);

    // Use a StreamController for flicker prevention
    final controller = StreamController<bool>.broadcast();
    Timer? minimumDisplayTimer;
    bool lastEmittedValue = false;
    DateTime? typingStartTime;

    final subscription = ref.onValue.listen((event) {
      bool isAnyoneTyping = false;

      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data != null) {
          // Check all users in this chat (excluding current user)
          for (final entry in data.entries) {
            if (entry.key != userId) {
              final userData = entry.value as Map<dynamic, dynamic>?;
              if (userData != null) {
                final isTyping = userData['isTyping'] as bool? ?? false;
                final timestamp = userData['timestamp'] as int? ?? 0;
                final now = DateTime.now().millisecondsSinceEpoch;

                // Check if typing status is valid (not expired)
                if (isTyping &&
                    (now - timestamp) < _typingTimeout.inMilliseconds) {
                  isAnyoneTyping = true;
                  break;
                }
              }
            }
          }
        }
      }

      // Flicker prevention logic
      if (isAnyoneTyping && !lastEmittedValue) {
        // Starting to type - emit immediately and record start time
        typingStartTime = DateTime.now();
        lastEmittedValue = true;
        controller.add(true);
        _typingStatusCache[chatId] = true;
      } else if (!isAnyoneTyping && lastEmittedValue) {
        // Stopping typing - ensure minimum display duration
        final elapsed = typingStartTime != null
            ? DateTime.now().difference(typingStartTime!)
            : _minimumDisplayDuration;

        if (elapsed >= _minimumDisplayDuration) {
          // Enough time has passed, clear immediately
          lastEmittedValue = false;
          controller.add(false);
          _typingStatusCache[chatId] = false;
        } else {
          // Wait for remaining time to prevent flicker
          final remaining = _minimumDisplayDuration - elapsed;
          minimumDisplayTimer?.cancel();
          minimumDisplayTimer = Timer(remaining, () {
            if (!controller.isClosed) {
              lastEmittedValue = false;
              controller.add(false);
              _typingStatusCache[chatId] = false;
            }
          });
        }
      }
    });

    // Store subscription for cleanup
    _subscriptions[chatId] = subscription;

    controller.onCancel = () {
      minimumDisplayTimer?.cancel();
      subscription.cancel();
      _subscriptions.remove(chatId);
    };

    return controller.stream;
  }

  /// Stream typing users for a group chat
  ///
  /// Returns a stream of TypingUser list (excluding current user).
  /// Implements flicker prevention with smooth transitions.
  Stream<List<TypingUser>> streamGroupTypingStatus(String groupId) {
    final userId = _currentUserId;
    if (userId == null) {
      return Stream.value([]);
    }

    final path = 'typing_indicators/groups/$groupId';
    final ref = _database.ref(path);

    // Use a StreamController for flicker prevention
    final controller = StreamController<List<TypingUser>>.broadcast();
    Timer? minimumDisplayTimer;
    List<TypingUser> lastEmittedValue = [];
    DateTime? typingStartTime;

    final subscription = ref.onValue.listen((event) {
      final List<TypingUser> typingUsers = [];

      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data != null) {
          final now = DateTime.now().millisecondsSinceEpoch;

          for (final entry in data.entries) {
            final oderId = entry.key as String;
            // Exclude current user
            if (oderId == userId) continue;

            final userData = entry.value as Map<dynamic, dynamic>?;
            if (userData != null) {
              final isTyping = userData['isTyping'] as bool? ?? false;
              final timestamp = userData['timestamp'] as int? ?? 0;

              // Check if typing status is valid (not expired)
              if (isTyping &&
                  (now - timestamp) < _typingTimeout.inMilliseconds) {
                typingUsers.add(TypingUser.fromJson(userData, oderId: oderId));
              }
            }
          }
        }
      }

      // Sort by timestamp (most recent first)
      typingUsers.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      // Flicker prevention logic
      final hasTypingUsers = typingUsers.isNotEmpty;
      final hadTypingUsers = lastEmittedValue.isNotEmpty;

      if (hasTypingUsers && !hadTypingUsers) {
        // Users started typing - emit immediately
        typingStartTime = DateTime.now();
        lastEmittedValue = typingUsers;
        controller.add(typingUsers);
        _groupTypingCache[groupId] = typingUsers;
      } else if (!hasTypingUsers && hadTypingUsers) {
        // All users stopped typing - ensure minimum display duration
        final elapsed = typingStartTime != null
            ? DateTime.now().difference(typingStartTime!)
            : _minimumDisplayDuration;

        if (elapsed >= _minimumDisplayDuration) {
          lastEmittedValue = [];
          controller.add([]);
          _groupTypingCache[groupId] = [];
        } else {
          final remaining = _minimumDisplayDuration - elapsed;
          minimumDisplayTimer?.cancel();
          minimumDisplayTimer = Timer(remaining, () {
            if (!controller.isClosed) {
              lastEmittedValue = [];
              controller.add([]);
              _groupTypingCache[groupId] = [];
            }
          });
        }
      } else if (hasTypingUsers) {
        // Update with new typing users (smooth update)
        lastEmittedValue = typingUsers;
        controller.add(typingUsers);
        _groupTypingCache[groupId] = typingUsers;
      }
    });

    // Store subscription for cleanup
    _subscriptions['group_$groupId'] = subscription;

    controller.onCancel = () {
      minimumDisplayTimer?.cancel();
      subscription.cancel();
      _subscriptions.remove('group_$groupId');
    };

    return controller.stream;
  }

  /// Clear typing status for a chat (called on exit, send, or app background)
  Future<void> clearTypingStatus(String chatId, {bool isGroup = false}) async {
    final userId = _currentUserId;
    if (userId == null) return;

    // Cancel any pending timers
    _debounceTimers[chatId]?.cancel();
    _debounceTimers.remove(chatId);
    _stopTypingTimers[chatId]?.cancel();
    _stopTypingTimers.remove(chatId);

    try {
      final path = isGroup
          ? 'typing_indicators/groups/$chatId/$userId'
          : 'typing_indicators/chats/$chatId/$userId';

      await _database.ref(path).remove();
      _logger.i('Cleared typing status on exit for $chatId');
    } catch (e, stack) {
      _logger.e('Failed to clear typing status', e, stack);
    }
  }

  /// Clear all typing statuses (called on app termination)
  Future<void> clearAllTypingStatuses() async {
    // Cancel all timers
    for (final timer in _debounceTimers.values) {
      timer.cancel();
    }
    _debounceTimers.clear();

    for (final timer in _stopTypingTimers.values) {
      timer.cancel();
    }
    _stopTypingTimers.clear();

    // Clear caches
    _typingStatusCache.clear();
    _groupTypingCache.clear();

    _logger.i('Cleared all typing statuses');
  }

  /// Dispose all subscriptions and timers
  void dispose() {
    for (final subscription in _subscriptions.values) {
      subscription.cancel();
    }
    _subscriptions.clear();

    for (final timer in _debounceTimers.values) {
      timer.cancel();
    }
    _debounceTimers.clear();

    for (final timer in _stopTypingTimers.values) {
      timer.cancel();
    }
    _stopTypingTimers.clear();

    _typingStatusCache.clear();
    _groupTypingCache.clear();
  }

  /// Format typing users for display in group chats
  ///
  /// Returns formatted string like:
  /// - "John is typing..."
  /// - "John, Jane are typing..."
  /// - "3 users are typing..."
  static String formatGroupTypingText(List<TypingUser> users) {
    if (users.isEmpty) return '';

    if (users.length == 1) {
      return '${users.first.displayName} is typing...';
    } else if (users.length == 2) {
      return '${users[0].displayName}, ${users[1].displayName} are typing...';
    } else {
      return '${users.length} users are typing...';
    }
  }
}
