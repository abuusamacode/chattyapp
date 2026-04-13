import 'dart:developer';
import 'dart:io';

import 'package:chattik/app_data/service/database_service.dart';
import 'package:chattik/local_database/local_database_helper.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:drift/drift.dart' show Value;
import 'package:screen_protector/screen_protector.dart';

import '../../../../../app_data/model/chat_room_custom_variable.dart';
import '../../../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../../../auth/service/auth_service.dart';
import '../../../../../app_data/service/encryption/strings_encryption_service.dart';
import '../model/message_model.dart';

class ChatSettingsService {
  final _authService = AuthService();

  Future<void> disableScreenShot() async {
    try {
      // Enable screenshot prevention on both platforms
      await ScreenProtector.preventScreenshotOn();

      // Apply platform-specific data leakage protection
      if (Platform.isIOS) {
        // iOS: Use blur protection for app switcher/background
        await ScreenProtector.protectDataLeakageWithBlur();
      } else if (Platform.isAndroid) {
        // Android: Use general data leakage protection
        await ScreenProtector.protectDataLeakageOn();
      }

      log('Screenshot protection enabled for ${Platform.operatingSystem}');
    } catch (e) {
      log('Error enabling screenshot protection: $e');
    }
  }

  Future<void> enableScreenShot() async {
    try {
      // Disable screenshot prevention on both platforms
      await ScreenProtector.preventScreenshotOff();

      // Remove platform-specific data leakage protection
      if (Platform.isIOS) {
        // iOS: Remove blur protection
        await ScreenProtector.protectDataLeakageWithBlurOff();
      } else if (Platform.isAndroid) {
        // Android: Remove general data leakage protection
        await ScreenProtector.protectDataLeakageOff();
      }

      log('Screenshot protection disabled for ${Platform.operatingSystem}');
    } catch (e) {
      log('Error disabling screenshot protection: $e');
    }
  }

  Future<void> updateContactNotificationInChatRoom({
    required String chatRoomId,
    required String contactId,
    String? newConversation,
    String? wipeMessagesAfter,
    String? screenshots,
    String? messageCopy,
    String? messageForward,
    String? messageSharing,
    String? messageExport,
    String? messageDeliveryStatus,
    String? savedMediaToGallery,
    String? coverMessages,
    String? clearMessageOffscreen,
    String? allowDeleteForEveryone,
    bool? resetAllToNone,
  }) async {
    final notificationPath = 'chatRooms/$chatRoomId/$contactId/notification';
    final updateData = <String, dynamic>{};

    // If resetAllToNone is true, reset all notifications to "none"
    if (resetAllToNone == true) {
      updateData['newConversation'] = "none";
      updateData['wipeMessagesAfter'] = "none";
      updateData['screenshots'] = "none";
      updateData['messageCopy'] = "none";
      updateData['messageForward'] = "none";
      updateData['messageSharing'] = "none";
      updateData['messageExport'] = "none";
      updateData['messageDeliveryStatus'] = "none";
      updateData['savedMediaToGallery'] = "none";
      updateData['coverMessages'] = "none";
      updateData['clearMessageOffscreen'] = "none";
    } else {
      // Add the non-null parameters to the map
      if (newConversation != null) {
        updateData['newConversation'] = newConversation;
      }
      if (wipeMessagesAfter != null) {
        updateData['wipeMessagesAfter'] = wipeMessagesAfter;
      }
      if (screenshots != null) updateData['screenshots'] = screenshots;
      if (messageCopy != null) updateData['messageCopy'] = messageCopy;
      if (messageForward != null) updateData['messageForward'] = messageForward;
      if (messageSharing != null) updateData['messageSharing'] = messageSharing;
      if (messageExport != null) updateData['messageExport'] = messageExport;
      if (messageDeliveryStatus != null) {
        updateData['messageDeliveryStatus'] = messageDeliveryStatus;
      }
      if (savedMediaToGallery != null) {
        updateData['savedMediaToGallery'] = savedMediaToGallery;
      }
      if (coverMessages != null) updateData['coverMessages'] = coverMessages;
      if (clearMessageOffscreen != null) {
        updateData['clearMessageOffscreen'] = clearMessageOffscreen;
      }
      if (allowDeleteForEveryone != null) {
        updateData['allowDeleteForEveryone'] = allowDeleteForEveryone;
      }
    }

    // Update the Realtime Database with only the non-null fields
    if (updateData.isNotEmpty) {
      await DatabaseService.instance.database
          .ref(notificationPath)
          .update(updateData);
    }
  }

  Future<void> updateMyNotificationInChatRoom({
    required String chatRoomId,
    String? newConversation,
    String? wipeMessagesAfter,
    String? screenshots,
    String? messageCopy,
    String? messageForward,
    String? messageSharing,
    String? messageExport,
    String? messageDeliveryStatus,
    String? savedMediaToGallery,
    String? coverMessages,
    String? clearMessageOffscreen,
    String? allowDeleteForEveryone,
    bool? resetAllToNone,
  }) async {
    final myId = _authService.getCurrentUser()!.phoneNumber;
    final notificationPath = 'chatRooms/$chatRoomId/$myId/notification';
    final updateData = <String, dynamic>{};

    if (resetAllToNone == true) {
      updateData['newConversation'] = "none";
      updateData['wipeMessagesAfter'] = "none";
      updateData['screenshots'] = "none";
      updateData['messageCopy'] = "none";
      updateData['messageForward'] = "none";
      updateData['messageSharing'] = "none";
      updateData['messageExport'] = "none";
      updateData['messageDeliveryStatus'] = "none";
      updateData['savedMediaToGallery'] = "none";
      updateData['coverMessages'] = "none";
      updateData['clearMessageOffscreen'] = "none";
    } else {
      if (newConversation != null) {
        updateData['newConversation'] = newConversation;
      }
      if (wipeMessagesAfter != null) {
        updateData['wipeMessagesAfter'] = wipeMessagesAfter;
      }
      if (screenshots != null) updateData['screenshots'] = screenshots;
      if (messageCopy != null) updateData['messageCopy'] = messageCopy;
      if (messageForward != null) updateData['messageForward'] = messageForward;
      if (messageSharing != null) updateData['messageSharing'] = messageSharing;
      if (messageExport != null) updateData['messageExport'] = messageExport;
      if (messageDeliveryStatus != null) {
        updateData['messageDeliveryStatus'] = messageDeliveryStatus;
      }
      if (savedMediaToGallery != null) {
        updateData['savedMediaToGallery'] = savedMediaToGallery;
      }
      if (coverMessages != null) updateData['coverMessages'] = coverMessages;
      if (clearMessageOffscreen != null) {
        updateData['clearMessageOffscreen'] = clearMessageOffscreen;
      }
      if (allowDeleteForEveryone != null) {
        updateData['allowDeleteForEveryone'] = allowDeleteForEveryone;
      }
    }

    // Update the Realtime Database with only the non-null fields
    if (updateData.isNotEmpty) {
      await DatabaseService.instance.database
          .ref(notificationPath)
          .update(updateData);
    }
  }

  Future<void> updateSharedChatSettings({
    required String chatRoomId,
    required SharedChatSettingsModel settings,
  }) async {
    final settingsPath = 'chatRooms/$chatRoomId/sharedChatSettings';
    await DatabaseService.instance.database
        .ref(settingsPath)
        .set(settings.toJson());
  }

  Future<void> applySharedChatSettings({
    required SharedChatSettingsModel sharedSettings,
  }) async {
    if (sharedSettings.screenshots) {
      await enableScreenShot();
    } else {
      await disableScreenShot();
    }
  }

  /// Check if contact request is accepted by examining chat notification messages
  /// CRITICAL FIX: Also check notification status in chat room to handle cases where
  /// messages were deleted (e.g., after blocking/unblocking)
  Future<bool> isContactRequestAccepted({
    required String chatRoomId,
    required String contactId,
  }) async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return false;

      // CRITICAL FIX: First check notification status in chat room from both perspectives
      // This persists even if messages are deleted (e.g., after blocking/unblocking)
      try {
        // Check from my perspective: chatRooms/$chatRoomId/$contactId/notification
        final myNotificationRef = DatabaseService.instance.database
            .ref('chatRooms/$chatRoomId/$contactId/notification');
        final myNotificationSnapshot = await myNotificationRef.get();

        if (myNotificationSnapshot.exists) {
          final notificationData = myNotificationSnapshot.value;
          if (notificationData is Map) {
            final newConversation =
                notificationData['newConversation'] as String?;
            if (newConversation == "accepted") {
              print(
                  'Contact request accepted (from my notification status) for $chatRoomId');
              return true;
            }
          }
        }

        // Also check from contact's perspective: chatRooms/$chatRoomId/$myId/notification
        // This handles the case where the contact accepted my request
        final contactNotificationRef = DatabaseService.instance.database
            .ref('chatRooms/$chatRoomId/$myId/notification');
        final contactNotificationSnapshot = await contactNotificationRef.get();

        if (contactNotificationSnapshot.exists) {
          final notificationData = contactNotificationSnapshot.value;
          if (notificationData is Map) {
            final newConversation =
                notificationData['newConversation'] as String?;
            if (newConversation == "accepted") {
              print(
                  'Contact request accepted (from contact notification status) for $chatRoomId');
              return true;
            }
          }
        }
      } catch (e) {
        print('Error checking notification status: $e');
        // Continue to check messages as fallback
      }

      // Fallback: Check notification messages in chat
      final messagesRef = DatabaseService.instance.database
          .ref('chatRooms/$chatRoomId/messages');
      final snapshot = await messagesRef.get();

      if (!snapshot.exists) {
        // CRITICAL FIX: If no messages exist, check if contact is in Contacts collection
        // This handles the case where contact was re-added after unblocking
        try {
          final contactDoc = await FirebaseFirestore.instance
              .collection('Users')
              .doc(myId)
              .collection('Contacts')
              .doc(contactId)
              .get();

          if (contactDoc.exists) {
            print(
                'Contact exists in Contacts collection, treating as accepted for $chatRoomId');
            return true;
          }
        } catch (e) {
          print('Error checking Contacts collection: $e');
        }

        return true; // Allow new chat if no messages exist
      }

      final messagesContainer =
          Map<String, dynamic>.from(snapshot.value as Map);
      final messagesData =
          Map<String, dynamic>.from(messagesContainer['messages'] ?? {});

      String? latestContactRequestStatus;
      int latestTimestamp = 0;

      for (final entry in messagesData.entries) {
        final messageData = Map<String, dynamic>.from(entry.value);

        final messageType = messageData['type'] as String?;
        if (messageType != MessageType.chatNotification.toShortString()) {
          continue;
        }

        final messageField = messageData['message'];

        try {
          final decryptedMessage = StringEncryptionService.decryptData(
            encryptedData: messageField as String,
            identifier: chatRoomId,
          );

          final timestamp = messageData['timestamp'] as int? ?? 0;

          if (timestamp > latestTimestamp) {
            if (decryptedMessage.contains("sent contact request")) {
              latestContactRequestStatus = "sent";
              latestTimestamp = timestamp;
            } else if (decryptedMessage.contains("accepted contact request")) {
              latestContactRequestStatus = "accepted";
              latestTimestamp = timestamp;
            } else if (decryptedMessage.contains("rejected contact request")) {
              latestContactRequestStatus = "rejected";
              latestTimestamp = timestamp;
            }
          }
        } catch (e) {
          print('Error decrypting message: $e');
          continue;
        }
      }

      print(
          'Latest contact request status from messages: $latestContactRequestStatus for $chatRoomId');

      // If we found an accepted message, return true
      if (latestContactRequestStatus == "accepted") {
        return true;
      }

      // CRITICAL FIX: If no accepted message found but contact is in Contacts collection,
      // treat as accepted (handles re-added contacts after unblocking)
      if (latestContactRequestStatus == null ||
          latestContactRequestStatus == "sent") {
        try {
          final contactDoc = await FirebaseFirestore.instance
              .collection('Users')
              .doc(myId)
              .collection('Contacts')
              .doc(contactId)
              .get();

          if (contactDoc.exists) {
            print(
                'Contact exists in Contacts collection, treating as accepted for $chatRoomId');
            // Also update notification status to "accepted" for consistency
            await updateContactNotificationInChatRoom(
              chatRoomId: chatRoomId,
              contactId: contactId,
              newConversation: "accepted",
            );
            return true;
          }
        } catch (e) {
          print('Error checking Contacts collection: $e');
        }
      }

      return latestContactRequestStatus == null ||
          latestContactRequestStatus == "accepted";
    } catch (e) {
      print('Error checking contact request status: $e');
      return false;
    }
  }

  void onSettingToggle({
    required BuildContext context,
    required String settingKey,
    required String chatRoomId,
    required String contactId,
    required bool currentValue,
  }) async {
    // Check if contact request is accepted before allowing settings changes
    final isAccepted = await isContactRequestAccepted(
      chatRoomId: chatRoomId,
      contactId: contactId,
    );

    if (!isAccepted) {
      CustomSnackBar(context).show(
        message:
            "Contact request must be accepted before changing shared settings",
        isError: true,
      );
      return;
    }

    final status = !currentValue ? "enabled" : "disabled";
    final notification = SharedNotificationModel.create();
    final updatedNotification = () {
      switch (settingKey) {
        case 'screenshots':
          return notification.copyWith(screenshots: status);
        case 'messageForward':
          return notification.copyWith(messageForward: status);
        case 'messageSharing':
          return notification.copyWith(messageSharing: status);
        case 'messageExport':
          return notification.copyWith(messageExport: status);
        case 'messageDeliveryStatus':
          return notification.copyWith(messageDeliveryStatus: status);
        case 'savedMediaToGallery':
          return notification.copyWith(savedMediaToGallery: status);
        case 'coverMessages':
          return notification.copyWith(coverMessages: status);
        case 'clearMessageOffscreen':
          return notification.copyWith(clearMessageOffscreen: status);
        default:
          return notification;
      }
    }();
    updateContactNotificationInChatRoom(
        chatRoomId: chatRoomId,
        contactId: contactId,
        screenshots: updatedNotification.screenshots,
        messageForward: updatedNotification.messageForward,
        messageSharing: updatedNotification.messageSharing,
        messageExport: updatedNotification.messageExport,
        messageDeliveryStatus: updatedNotification.messageDeliveryStatus,
        savedMediaToGallery: updatedNotification.savedMediaToGallery,
        coverMessages: updatedNotification.coverMessages,
        clearMessageOffscreen: updatedNotification.clearMessageOffscreen);
    CustomSnackBar(context).show(
      message: "$settingKey $status request sent",
      isError: false,
    );
  }

  Future<void> updateMyChatSettings({
    required String chatRoomId,
    required ChatSettingsModel chatSettings,
  }) async {
    final myId = _authService.getCurrentUser()?.phoneNumber;

    if (myId == null) {
      throw Exception("User not authenticated.");
    }
    final settingsPath = 'chatRooms/$chatRoomId/$myId/chatSettings';

    print('💾 [ChatSettingsService] Saving settings to: $settingsPath');
    print('   Settings JSON: ${chatSettings.toJson()}');

    await DatabaseService.instance.database
        .ref(settingsPath)
        .set(chatSettings.toJson());

    print('✅ [ChatSettingsService] Settings saved successfully');

    // If auto-delete is disabled (messageDeletionDuration is null), clear deletion timestamps from all messages
    if (chatSettings.messageDeletionDuration == null) {
      print(
          '🗑️ [ChatSettingsService] Auto-delete disabled, clearing deletion timestamps from existing messages');
      await _clearDeletionTimestampsFromMessages(chatRoomId);
    }

    // Update local Drift database to reflect changes immediately
    try {
      final db = LocalDatabaseHelper.database;
      final localChatRoomRow =
          await db.localChatRoomsDao.getChatRoomById(chatRoomId);

      if (localChatRoomRow != null) {
        final localChatRoom = LocalChatRoomModel.fromDriftRow(localChatRoomRow);
        final updatedChatRoom = localChatRoom.copyWith(
          chatSettings: LocalChatSettings.fromModel(chatSettings),
        );
        final companion = updatedChatRoom.toDriftCompanion().copyWith(
              isarId: Value(localChatRoomRow.isarId),
            );
        await db.localChatRoomsDao.updateChatRoom(companion);
        print('✅ [ChatSettingsService] Local database updated');
      }
    } catch (e) {
      print('⚠️ [ChatSettingsService] Error updating local database: $e');
      // Don't fail the operation if local update fails - Firebase sync will catch it
    }
  }

  /// Clear deletion timestamps from all messages in a chat room to prevent auto-deletion
  Future<void> _clearDeletionTimestampsFromMessages(String chatRoomId) async {
    try {
      final messagesRef = DatabaseService.instance.database
          .ref('chatRooms/$chatRoomId/messages');
      final snapshot = await messagesRef.get();

      if (!snapshot.exists) {
        print('⚠️ [ChatSettingsService] No messages found in chat room');
        return;
      }

      final messages = snapshot.value as Map<dynamic, dynamic>?;
      if (messages == null || messages.isEmpty) {
        print('⚠️ [ChatSettingsService] Messages map is empty');
        return;
      }

      // Build update map to remove deletionTimestamp from all messages
      final updates = <String, dynamic>{};
      messages.forEach((messageId, messageData) {
        if (messageData is Map &&
            messageData.containsKey('deletionTimestamp')) {
          updates['$messageId/deletionTimestamp'] = null;
        }
      });

      if (updates.isNotEmpty) {
        await messagesRef.update(updates);
        print(
            '✅ [ChatSettingsService] Cleared deletion timestamps from ${updates.length} messages');
      } else {
        print(
            'ℹ️ [ChatSettingsService] No messages with deletion timestamps found');
      }
    } catch (e) {
      print('❌ [ChatSettingsService] Error clearing deletion timestamps: $e');
      // Don't fail the operation - this is a cleanup task
    }
  }

  Future<void> updateMuteChat({
    required String chatRoomId,
    required bool muteChat,
  }) async {
    final myId = _authService.getCurrentUser()?.phoneNumber;

    if (myId == null) {
      throw Exception("User not authenticated.");
    }

    final settingsPath = 'chatRooms/$chatRoomId/$myId/chatSettings';

    try {
      await DatabaseService.instance.database.ref(settingsPath).update({
        'muteMessages': muteChat,
        'muteVideoCalls': muteChat,
        'muteVoiceCalls': muteChat,
      });
    } catch (e) {
      print('Failed to update mute chat settings: $e');
    }
  }

  /// Stream-based check for contact acceptance status.
  /// More reliable than message history check as it directly checks Firestore Contacts collection.
  /// Falls back to message history check if contact relationship is unclear.
  Stream<bool> isContactRequestAcceptedStream({
    required String chatRoomId,
    required String contactId,
  }) async* {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) {
        yield false;
        return;
      }

      // Listen to the contact in Firestore Contacts collection for real-time updates
      yield* FirebaseFirestore.instance
          .collection('Users')
          .doc(myId)
          .collection('Contacts')
          .doc(contactId)
          .snapshots()
          .asyncMap((contactSnapshot) async {
        // If contact exists in Contacts collection, it's accepted
        if (contactSnapshot.exists) {
          return true;
        }

        // If contact doesn't exist, fall back to message history check
        return await isContactRequestAccepted(
          chatRoomId: chatRoomId,
          contactId: contactId,
        );
      });
    } catch (e) {
      print('Error in isContactRequestAcceptedStream: $e');
      yield false;
    }
  }

  /// Clear shared chat settings (used when blocking user or resetting chat)
  Future<void> clearSharedChatSettings(String chatRoomId) async {
    try {
      await DatabaseService.instance.database
          .ref('chatRooms/$chatRoomId/sharedChatSettings')
          .remove();
      print('Cleared shared chat settings for chat room: $chatRoomId');
    } catch (e) {
      print('Error clearing shared chat settings: $e');
      rethrow;
    }
  }
}
