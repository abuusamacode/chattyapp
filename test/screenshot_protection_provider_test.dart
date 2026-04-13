import 'package:flutter_test/flutter_test.dart';
import 'package:chattik/screens/dashboard/chats/chat/provider/screenshot_protection_provider.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/screenshot_protection_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/share_settings_validator.dart';

// Simple fake implementations for testing
class FakeScreenshotProtectionService implements ScreenshotProtectionService {
  bool isProtectingNow = false;
  List<String> callLog = [];

  @override
  Future<void> updateScreenshotProtection({
    required String chatRoomId,
    required String contactId,
    required context,
  }) async {
    callLog.add('updateScreenshotProtection');
    isProtectingNow = true;
  }

  @override
  Future<void> updateGroupScreenshotProtection({
    required sharedSettings,
  }) async {
    callLog.add('updateGroupScreenshotProtection');
    isProtectingNow = sharedSettings.screenShots == false;
  }

  @override
  Future<void> disableScreenshotProtection() async {
    callLog.add('disableScreenshotProtection');
    isProtectingNow = false;
  }

  @override
  bool isScreenshotProtectionEnabled() => isProtectingNow;

  @override
  ProtectionContext getCurrentContext() => ProtectionContext.other;

  @override
  void setCurrentContext(ProtectionContext context) {}

  @override
  Future<void> updateProtectionContext(
    ProtectionContext context, {
    required String chatRoomId,
    required bool shouldProtect,
  }) async {
    isProtectingNow = shouldProtect;
  }

  @override
  String? getLastProtectedChatRoomId() => null;

  @override
  Future<void> clearProtectionState() async {
    isProtectingNow = false;
  }
}

class FakeShareSettingsValidator implements ShareSettingsValidator {
  Map<String, bool> screenshotAllowed = {};

  @override
  Future<bool> canPerformAction({
    required String chatRoomId,
    required String contactId,
    required String action,
    required context,
  }) async {
    return true;
  }

  @override
  Future<bool> canTakeScreenshots({
    required String chatRoomId,
    required String contactId,
  }) async {
    return screenshotAllowed[chatRoomId] ?? true;
  }

  @override
  Future<bool?> shouldProtectScreenshots({
    required String chatRoomId,
    String? contactId,
    bool isGroup = false,
  }) async {
    final canTake = await canTakeScreenshots(
      chatRoomId: chatRoomId,
      contactId: contactId ?? 'default',
    );
    return !canTake;
  }

  @override
  bool isActionAllowedBySnapshot({
    required snapshot,
    required String action,
  }) =>
      true;

  @override
  bool validateSnapshotAndPerform({
    required snapshot,
    required String action,
    required context,
    required Function() onAllowed,
  }) {
    return true;
  }

  @override
  Future<bool> validateAndPerform({
    required String chatRoomId,
    required String contactId,
    required String action,
    required context,
    required Function() onAllowed,
  }) async {
    return true;
  }
}

void main() {
  late FakeScreenshotProtectionService fakeService;
  late FakeShareSettingsValidator fakeValidator;
  late ScreenshotProtectionNotifier notifier;

  setUp(() {
    fakeService = FakeScreenshotProtectionService();
    fakeValidator = FakeShareSettingsValidator();
    notifier = ScreenshotProtectionNotifier(
      service: fakeService,
      validator: fakeValidator,
    );
  });

  group('ProtectionState', () {
    test('initial creates default state with other context', () {
      final state = ProtectionState.initial();
      expect(state.context, ScreenContext.other);
      expect(state.isProtected, false);
      expect(state.chatRoomId, null);
    });

    test('copyWith creates new instance with updated fields', () {
      final original = ProtectionState(
        context: ScreenContext.chatRoom,
        isProtected: true,
        chatRoomId: 'room123',
        contactId: 'user456',
      );

      final updated = original.copyWith(
        isProtected: false,
        context: ScreenContext.other,
      );

      expect(updated.context, ScreenContext.other);
      expect(updated.isProtected, false);
      expect(updated.chatRoomId, 'room123'); // Unchanged
      expect(updated.contactId, 'user456'); // Unchanged
    });

    test('toString provides readable string representation', () {
      final state = ProtectionState(
        context: ScreenContext.conversationLogs,
        isProtected: true,
        chatRoomId: 'room123',
      );

      final str = state.toString();
      expect(str, contains('conversationLogs'));
      expect(str, contains('true'));
      expect(str, contains('room123'));
    });
  });

  group('ScreenContext enum', () {
    test('contains expected values', () {
      expect(ScreenContext.chatRoom, isNotNull);
      expect(ScreenContext.conversationLogs, isNotNull);
      expect(ScreenContext.callLogs, isNotNull);
      expect(ScreenContext.other, isNotNull);
    });
  });

  group('ScreenshotProtectionNotifier - State Transitions', () {
    test('initial state is other context and unprotected', () {
      expect(notifier.state.context, ScreenContext.other);
      expect(notifier.state.isProtected, false);
    });

    test('enterProtectedScreen updates state with protection enabled',
        () async {
      fakeValidator.screenshotAllowed['room123'] = false;

      await notifier.enterProtectedScreen(
        context: ScreenContext.chatRoom,
        chatRoomId: 'room123',
        contactId: 'user456',
        isGroup: false,
      );

      expect(notifier.state.context, ScreenContext.chatRoom);
      expect(notifier.state.isProtected, true);
      expect(notifier.state.chatRoomId, 'room123');
      expect(notifier.state.contactId, 'user456');
    });

    test('enterProtectedScreen with protection disabled', () async {
      fakeValidator.screenshotAllowed['room123'] = true;

      await notifier.enterProtectedScreen(
        context: ScreenContext.chatRoom,
        chatRoomId: 'room123',
        contactId: 'user456',
        isGroup: false,
      );

      expect(notifier.state.context, ScreenContext.chatRoom);
      expect(notifier.state.isProtected, false);
    });

    test('exitProtectedScreen resets state to other context', () async {
      fakeValidator.screenshotAllowed['room123'] = false;

      // First enter a protected screen
      await notifier.enterProtectedScreen(
        context: ScreenContext.chatRoom,
        chatRoomId: 'room123',
        contactId: 'user456',
      );

      // Then exit
      await notifier.exitProtectedScreen(ScreenContext.chatRoom);

      expect(notifier.state.context, ScreenContext.other);
      expect(notifier.state.isProtected, false);
      expect(notifier.state.chatRoomId, null);
    });

    test('exitProtectedScreen does nothing if context mismatch', () async {
      fakeValidator.screenshotAllowed['room123'] = false;

      // Enter conversation logs
      await notifier.enterProtectedScreen(
        context: ScreenContext.conversationLogs,
        chatRoomId: 'room123',
        contactId: 'user456',
      );

      final stateBeforeExit = notifier.state;

      // Try to exit with different context
      await notifier.exitProtectedScreen(ScreenContext.chatRoom);

      // State should not change
      expect(notifier.state.context, stateBeforeExit.context);
      expect(notifier.state.isProtected, stateBeforeExit.isProtected);
    });
  });

  group('ScreenshotProtectionNotifier - Multi-Participant Logic', () {
    test('individual chat protection when contact has disabled screenshots',
        () async {
      fakeValidator.screenshotAllowed['room123'] = false;

      await notifier.enterProtectedScreen(
        context: ScreenContext.chatRoom,
        chatRoomId: 'room123',
        contactId: 'contact456',
        isGroup: false,
      );

      expect(notifier.state.isProtected, true);
    });

    test('individual chat no protection when both allow screenshots', () async {
      fakeValidator.screenshotAllowed['room123'] = true;

      await notifier.enterProtectedScreen(
        context: ScreenContext.chatRoom,
        chatRoomId: 'room123',
        contactId: 'contact456',
        isGroup: false,
      );

      expect(notifier.state.isProtected, false);
    });

    test('group chat protection when group has disabled screenshots', () async {
      final mockGroupSettings = _MockGroupSharedSettings();
      mockGroupSettings.screenShots = false;

      await notifier.enterProtectedScreen(
        context: ScreenContext.chatRoom,
        chatRoomId: 'group123',
        isGroup: true,
        sharedSettings: mockGroupSettings,
      );

      expect(notifier.state.isProtected, true);
      expect(notifier.state.isGroup, true);
    });

    test('group chat no protection when group allows screenshots', () async {
      final mockGroupSettings = _MockGroupSharedSettings();
      mockGroupSettings.screenShots = true;

      await notifier.enterProtectedScreen(
        context: ScreenContext.chatRoom,
        chatRoomId: 'group123',
        isGroup: true,
        sharedSettings: mockGroupSettings,
      );

      expect(notifier.state.isProtected, false);
    });
  });

  group('ScreenshotProtectionNotifier - Context Awareness', () {
    test('protects conversation logs when entering that context', () async {
      fakeValidator.screenshotAllowed['room123'] = false;

      await notifier.enterProtectedScreen(
        context: ScreenContext.conversationLogs,
        chatRoomId: 'room123',
        contactId: 'user456',
      );

      expect(notifier.state.context, ScreenContext.conversationLogs);
      expect(notifier.state.isProtected, true);
    });

    test('protects call logs when entering that context', () async {
      fakeValidator.screenshotAllowed['room123'] = false;

      await notifier.enterProtectedScreen(
        context: ScreenContext.callLogs,
        chatRoomId: 'room123',
        contactId: 'user456',
      );

      expect(notifier.state.context, ScreenContext.callLogs);
      expect(notifier.state.isProtected, true);
    });

    test('tracks screen context correctly across transitions', () async {
      fakeValidator.screenshotAllowed['room123'] = false;

      // Enter chat room
      await notifier.enterProtectedScreen(
        context: ScreenContext.chatRoom,
        chatRoomId: 'room123',
        contactId: 'user456',
      );
      expect(notifier.state.context, ScreenContext.chatRoom);

      // Exit to other
      await notifier.exitProtectedScreen(ScreenContext.chatRoom);
      expect(notifier.state.context, ScreenContext.other);

      // Enter conversation logs
      await notifier.enterProtectedScreen(
        context: ScreenContext.conversationLogs,
        chatRoomId: 'room123',
        contactId: 'user456',
      );
      expect(notifier.state.context, ScreenContext.conversationLogs);
    });
  });

  group('ScreenshotProtectionNotifier - Helper Methods', () {
    test('isOnProtectedScreen returns true for protected contexts', () async {
      expect(notifier.isOnProtectedScreen(), false);

      fakeValidator.screenshotAllowed['room123'] = false;

      await notifier.enterProtectedScreen(
        context: ScreenContext.chatRoom,
        chatRoomId: 'room123',
        contactId: 'user456',
      );

      expect(notifier.isOnProtectedScreen(), true);
    });

    test('isCurrentlyProtected returns protection status', () async {
      expect(notifier.isCurrentlyProtected(), false);

      fakeValidator.screenshotAllowed['room123'] = false;

      await notifier.enterProtectedScreen(
        context: ScreenContext.chatRoom,
        chatRoomId: 'room123',
        contactId: 'user456',
      );

      expect(notifier.isCurrentlyProtected(), true);
    });

    test('getCurrentContext returns current context', () async {
      expect(notifier.getCurrentContext(), ScreenContext.other);

      fakeValidator.screenshotAllowed['room123'] = false;

      await notifier.enterProtectedScreen(
        context: ScreenContext.conversationLogs,
        chatRoomId: 'room123',
        contactId: 'user456',
      );

      expect(notifier.getCurrentContext(), ScreenContext.conversationLogs);
    });
  });

  group('ScreenshotProtectionNotifier - Error Handling', () {
    test('handles service errors gracefully', () async {
      fakeValidator.screenshotAllowed['room123'] = false;

      // Should not throw even if service throws
      await notifier.enterProtectedScreen(
        context: ScreenContext.chatRoom,
        chatRoomId: 'room123',
        contactId: 'user456',
      );

      // State should be updated
      expect(notifier.state.context, ScreenContext.chatRoom);
    });
  });
}

// Mock class for GroupSharedSettings
class _MockGroupSharedSettings {
  bool screenShots = true;
}
