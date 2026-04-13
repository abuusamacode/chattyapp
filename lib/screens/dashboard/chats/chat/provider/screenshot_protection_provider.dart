import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_protector/screen_protector.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/screenshot_protection_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/share_settings_validator.dart';
import 'package:chattik/screens/dashboard/chats/chat/provider/screenshot_protection_route_observer.dart';

/// Enum to track which screen context requires screenshot protection
enum ScreenContext {
  chatRoom, // Main chat screen - PROTECTED
  chatProfile, // Chat profile screen - PROTECTED
  groupChat, // Group chat screen - PROTECTED
  groupChatProfile, // Group chat profile screen - PROTECTED
  conversationLogs, // Conversation history screen - PROTECTED
  callLogs, // Call history screen - PROTECTED
  other, // All other screens - UNPROTECTED
}

/// Data class to hold the current screenshot protection state
class ProtectionState {
  final ScreenContext context;
  final bool isProtected;
  final String? chatRoomId;
  final String? contactId;
  final bool isGroup;
  final DateTime lastUpdated;

  ProtectionState({
    this.context = ScreenContext.other,
    this.isProtected = false,
    this.chatRoomId,
    this.contactId,
    this.isGroup = false,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  /// Create initial state
  factory ProtectionState.initial() {
    return ProtectionState(
      context: ScreenContext.other,
      isProtected: false,
      lastUpdated: DateTime.now(),
    );
  }

  /// Copy with pattern for state updates
  ProtectionState copyWith({
    ScreenContext? context,
    bool? isProtected,
    String? chatRoomId,
    String? contactId,
    bool? isGroup,
    DateTime? lastUpdated,
  }) {
    return ProtectionState(
      context: context ?? this.context,
      isProtected: isProtected ?? this.isProtected,
      chatRoomId: chatRoomId ?? this.chatRoomId,
      contactId: contactId ?? this.contactId,
      isGroup: isGroup ?? this.isGroup,
      lastUpdated: lastUpdated ?? DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'ProtectionState(context: $context, isProtected: $isProtected, '
        'chatRoomId: $chatRoomId, contactId: $contactId, isGroup: $isGroup)';
  }
}

/// Simple mutex implementation for thread-safe state management
class _Mutex {
  bool _isLocked = false;
  final List<Completer<void>> _waiters = [];

  Future<void> lock() async {
    if (!_isLocked) {
      _isLocked = true;
      return;
    }
    final completer = Completer<void>();
    _waiters.add(completer);
    await completer.future;
  }

  void unlock() {
    if (_waiters.isEmpty) {
      _isLocked = false;
    } else {
      final next = _waiters.removeAt(0);
      next.complete();
    }
  }
}

/// StateNotifier to manage screenshot protection state across screens
class ScreenshotProtectionNotifier extends StateNotifier<ProtectionState> {
  final ScreenshotProtectionService _service;
  final ShareSettingsValidator _validator;
  final _mutex = _Mutex();

  ScreenshotProtectionNotifier({
    ScreenshotProtectionService? service,
    ShareSettingsValidator? validator,
  })  : _service = service ?? ScreenshotProtectionService(),
        _validator = validator ?? ShareSettingsValidator(),
        super(ProtectionState.initial());

  /// Enable protection when entering a protected screen
  Future<void> enterProtectedScreen({
    required ScreenContext context,
    required String chatRoomId,
    String? contactId,
    bool isGroup = false,
    dynamic sharedSettings,
  }) async {
    await _mutex.lock();
    try {
      // Always re-evaluate protection for this screen
      // (don't skip if same context - settings might have changed)

      // Check if protection is needed
      bool shouldProtect = false;
      if (isGroup && sharedSettings != null) {
        // For group chats, check if any member has disabled screenshots
        shouldProtect = !(sharedSettings.screenShots ?? true);
      } else if (!isGroup && contactId != null) {
        // For individual chats, check if any participant has disabled screenshots
        shouldProtect = await _validator
            .canTakeScreenshots(
              chatRoomId: chatRoomId,
              contactId: contactId,
            )
            .then((canTake) => !canTake);
      }

      // Update state
      state = state.copyWith(
        context: context,
        isProtected: shouldProtect,
        chatRoomId: chatRoomId,
        contactId: contactId,
        isGroup: isGroup,
      );

      // Apply protection at platform level
      if (shouldProtect) {
        if (isGroup && sharedSettings != null) {
          await _service.updateGroupScreenshotProtection(
            sharedSettings: sharedSettings,
          );
        } else if (!isGroup && contactId != null) {
          // For individual chats, apply platform-level protection directly
          await ScreenProtector.protectDataLeakageOn();
        }
      } else {
        // Screenshots are allowed - explicitly disable protection
        await _service.disableScreenshotProtection();
      }
    } catch (e) {
      print('Error entering protected screen: $e');
      // On error, disable protection to avoid blocking user
      await _service.disableScreenshotProtection();
      state = state.copyWith(isProtected: false);
    } finally {
      _mutex.unlock();
    }
  }

  /// Disable protection when leaving a protected screen
  /// This should only be called when completely exiting protected screens
  /// (not just navigating between them)
  Future<void> exitProtectedScreen(ScreenContext context) async {
    await _mutex.lock();
    try {
      // Only disable if we're actually exiting this context
      if (state.context != context) {
        return;
      }

      // Disable protection
      await _service.disableScreenshotProtection();

      // Reset state to other context
      state = ProtectionState.initial();
    } catch (e) {
      print('Error exiting protected screen: $e');
      // Still reset state even if disable fails
      state = ProtectionState.initial();
    } finally {
      _mutex.unlock();
    }
  }

  /// Check if currently on a protected screen
  bool isOnProtectedScreen() {
    return state.context != ScreenContext.other;
  }

  /// Get current protection status
  bool isCurrentlyProtected() => state.isProtected;

  /// Get current screen context
  ScreenContext getCurrentContext() => state.context;
}

/// Riverpod provider for managing screenshot protection state
final screenshotProtectionProvider =
    StateNotifierProvider<ScreenshotProtectionNotifier, ProtectionState>((ref) {
  return ScreenshotProtectionNotifier();
});

// ============================================================================
// Phase 3: Route Observer Integration
// ============================================================================

/// Riverpod provider for the screenshot protection route observer
///
/// This observer automatically manages protection state when navigating
/// to/from protected screens (ChatScreen, ConversationLogs, CallLogs).
final screenshotProtectionRouteObserverProvider = Provider(
  (ref) {
    final protectionNotifier = ref.read(screenshotProtectionProvider.notifier);

    return ScreenshotProtectionRouteObserver(
      /// Called when entering a protected screen
      onScreenEntered: (screenType, route) {
        // Map ProtectedScreenType to ScreenContext
        final context = _mapToScreenContext(screenType);

        // For now, assume individual chat (can be enhanced to extract actual chat data)
        protectionNotifier.enterProtectedScreen(
          context: context,
          chatRoomId:
              '', // Route observer doesn't have chat context; screens will update this
          contactId: null,
          isGroup: false,
        );
      },

      /// Called when exiting a protected screen
      onScreenExited: (screenType) {
        final context = _mapToScreenContext(screenType);
        protectionNotifier.exitProtectedScreen(context);
      },
    );
  },
);

/// Helper function to map ProtectedScreenType to ScreenContext
ScreenContext _mapToScreenContext(ProtectedScreenType screenType) {
  return switch (screenType) {
    ProtectedScreenType.chatRoom => ScreenContext.chatRoom,
    ProtectedScreenType.conversationLogs => ScreenContext.conversationLogs,
    ProtectedScreenType.callLogs => ScreenContext.callLogs,
    ProtectedScreenType.other => ScreenContext.other,
  };
}
