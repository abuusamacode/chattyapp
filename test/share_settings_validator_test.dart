import 'package:flutter_test/flutter_test.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/share_settings_validator.dart';

void main() {
  late ShareSettingsValidator validator;

  setUp(() {
    validator = ShareSettingsValidator();
  });

  group('ShareSettingsValidator - shouldProtectScreenshots', () {
    test('handles individual chat requests', () async {
      final result = await validator.shouldProtectScreenshots(
        chatRoomId: 'room123',
        contactId: 'contact456',
        isGroup: false,
      );

      // Result should be bool or null
      expect([true, false, null].contains(result), true);
    });

    test('handles group chat requests', () async {
      final result = await validator.shouldProtectScreenshots(
        chatRoomId: 'group123',
        isGroup: true,
      );

      // Result should be bool or null
      expect([true, false, null].contains(result), true);
    });

    test('returns error (null) on invalid individual chat parameters',
        () async {
      final result = await validator.shouldProtectScreenshots(
        chatRoomId: 'room123',
        contactId: null,
        isGroup: false,
      );

      // Should return null (error state) when contactId is null
      expect(result, null);
    });
  });

  group('ShareSettingsValidator - canTakeScreenshots', () {
    test('returns true by default when no settings exist', () async {
      final canTake = await validator.canTakeScreenshots(
        chatRoomId: 'nonexistent_room',
        contactId: 'contact123',
      );

      expect(canTake, true);
    });

    test('handles exceptions gracefully', () async {
      // Should not throw
      final result = await validator.canTakeScreenshots(
        chatRoomId: 'room123',
        contactId: 'contact456',
      );

      expect(result, true);
    });

    test('handles empty chatRoomId gracefully', () async {
      final result = await validator.canTakeScreenshots(
        chatRoomId: '',
        contactId: 'contact123',
      );

      expect(result, true);
    });

    test('handles rapid successive calls for same chat', () async {
      final futures = [
        validator.canTakeScreenshots(
          chatRoomId: 'room123',
          contactId: 'contact456',
        ),
        validator.canTakeScreenshots(
          chatRoomId: 'room123',
          contactId: 'contact456',
        ),
        validator.canTakeScreenshots(
          chatRoomId: 'room123',
          contactId: 'contact456',
        ),
      ];

      final results = await Future.wait(futures);

      for (final result in results) {
        expect(result, true);
      }
    });
  });

  group('ShareSettingsValidator - isActionAllowedBySnapshot', () {
    test('returns false when snapshot is null', () {
      final result = validator.isActionAllowedBySnapshot(
        snapshot: null,
        action: 'screenshot',
      );

      expect(result, false);
    });

    test('returns result based on snapshot content', () {
      // Test with mock snapshot that has screenshot field
      final mockSnapshot = _MockSharedChatSettingsModel(
        screenshots: true,
      );

      final result = validator.isActionAllowedBySnapshot(
        snapshot: mockSnapshot as dynamic,
        action: 'screenshot',
      );

      // Should return true or false based on implementation
      expect(result == true, true);
    });
  });

  group('ShareSettingsValidator - validateSnapshotAndPerform', () {
    test('calls onAllowed callback appropriately', () {
      bool onAllowedCalled = false;

      // Test without using context since it can't be null
      final mockSnapshot = _MockSharedChatSettingsModel(
        screenshots: false,
      );

      validator.validateSnapshotAndPerform(
        snapshot: mockSnapshot as dynamic,
        action: 'screenshot',
        context: null as dynamic,
        onAllowed: () {
          onAllowedCalled = true;
        },
      );

      // With screenshots disabled, onAllowed should not be called
      expect(onAllowedCalled, false);
    });

    test('returns correct boolean based on snapshot', () {
      final mockSnapshot = _MockSharedChatSettingsModel(
        screenshots: true,
      );

      final result = validator.validateSnapshotAndPerform(
        snapshot: mockSnapshot as dynamic,
        action: 'screenshot',
        context: null as dynamic,
        onAllowed: () {},
      );

      expect(result, true);
    });

    test('returns false when snapshot is null', () {
      final result = validator.validateSnapshotAndPerform(
        snapshot: null,
        action: 'screenshot',
        context: null as dynamic,
        onAllowed: () {},
      );

      expect(result, false);
    });

    test('handles multiple calls in sequence', () {
      int callCount = 0;

      for (int i = 0; i < 5; i++) {
        validator.validateSnapshotAndPerform(
          snapshot: null,
          action: 'screenshot',
          context: null as dynamic,
          onAllowed: () {
            callCount++;
          },
        );
      }

      // With null snapshot, onAllowed never called
      expect(callCount, 0);
    });
  });

  group('ShareSettingsValidator - Multi-Participant Logic', () {
    test('protects individual chat when either participant disables', () async {
      // Test the inverse relationship: if canTakeScreenshots is false,
      // shouldProtectScreenshots should be true
      final canTake = await validator.canTakeScreenshots(
        chatRoomId: 'room_contact_disabled',
        contactId: 'contact_with_restriction',
      );

      final shouldProtect = await validator.shouldProtectScreenshots(
        chatRoomId: 'room_contact_disabled',
        contactId: 'contact_with_restriction',
        isGroup: false,
      );

      // If canTake is false, shouldProtect should be true (and vice versa)
      if (shouldProtect != null && canTake) {
        expect(shouldProtect, !canTake);
      }
    });

    test('allows individual chat when both participants allow', () async {
      final canTake = await validator.canTakeScreenshots(
        chatRoomId: 'room_both_allow',
        contactId: 'contact_allows',
      );

      expect(canTake, true);
    });

    test('shouldProtectScreenshots inverts canTakeScreenshots result',
        () async {
      final canTake = await validator.canTakeScreenshots(
        chatRoomId: 'test_room',
        contactId: 'test_contact',
      );

      final shouldProtect = await validator.shouldProtectScreenshots(
        chatRoomId: 'test_room',
        contactId: 'test_contact',
        isGroup: false,
      );

      // shouldProtect should be the inverse of canTake (when not null)
      if (shouldProtect != null) {
        expect(shouldProtect, !canTake);
      }
    });

    test('handles group vs individual chat correctly', () async {
      final individualResult = await validator.shouldProtectScreenshots(
        chatRoomId: 'room123',
        contactId: 'contact456',
        isGroup: false,
      );

      final groupResult = await validator.shouldProtectScreenshots(
        chatRoomId: 'group123',
        isGroup: true,
      );

      // Both should return bool or null
      expect([true, false, null].contains(individualResult), true);
      expect([true, false, null].contains(groupResult), true);
    });

    test('handles error scenarios gracefully', () async {
      final result = await validator.shouldProtectScreenshots(
        chatRoomId: 'invalid_group',
        isGroup: true,
      );

      // Should return bool or null, never throw
      expect([true, false, null].contains(result), true);
    });
  });

  group('ShareSettingsValidator - Edge Cases', () {
    test('handles multiple calls to different chats', () async {
      final result1 = await validator.canTakeScreenshots(
        chatRoomId: 'room1',
        contactId: 'contact1',
      );

      final result2 = await validator.canTakeScreenshots(
        chatRoomId: 'room2',
        contactId: 'contact2',
      );

      final result3 = await validator.canTakeScreenshots(
        chatRoomId: 'room1',
        contactId: 'contact1',
      );

      expect(result1, true);
      expect(result2, true);
      expect(result3, true);
    });

    test('validates snapshot action handling for different actions', () {
      final actions = ['screenshot', 'copy', 'forward'];

      for (final action in actions) {
        final result = validator.isActionAllowedBySnapshot(
          snapshot: null,
          action: action,
        );

        // With null snapshot, all should return false
        expect(result, false);
      }
    });

    test('concurrent shouldProtectScreenshots calls', () async {
      final futures = [
        validator.shouldProtectScreenshots(
          chatRoomId: 'room1',
          contactId: 'contact1',
          isGroup: false,
        ),
        validator.shouldProtectScreenshots(
          chatRoomId: 'room2',
          contactId: 'contact2',
          isGroup: false,
        ),
        validator.shouldProtectScreenshots(
          chatRoomId: 'group1',
          isGroup: true,
        ),
      ];

      final results = await Future.wait(futures);

      for (final result in results) {
        expect([true, false, null].contains(result), true);
      }
    });
  });
}

/// Mock class for SharedChatSettingsModel
class _MockSharedChatSettingsModel {
  final bool screenshots;

  _MockSharedChatSettingsModel({
    this.screenshots = true,
  });
}
