import 'dart:io';

import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:chattik/app_data/service/analytics/analytics_integration_helper.dart';
import 'package:chattik/app_data/service/database_service.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/service/local_chat_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_input_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/delete_seen_messages_service.dart';
import 'package:chattik/screens/dashboard/chats/conversations/service/conversation_service.dart';
import 'package:chattik/app_data/service/notification_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/app_data/repository/messages_repository.dart';
import 'package:chattik/app_data/service/sync/sync_service.dart';
import 'package:chattik/local_database/local_database_helper.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart';
import '../../../../../app_data/provider/defualt_chat_room_settings_provider.dart';
import 'package:chattik/isolate_tasks/encryption_tasks.dart';
import '../../../../auth/provider/user_provider.dart';
import '../../../../auth/service/auth_service.dart';
import '../model/message_model.dart';
import '../model/message_status_timestamps.dart';
import 'helper/media_type_helper.dart';
import 'package:chattik/app_data/service/subscription/subscription_enforcer.dart';

class ChatService {
  final _authService = AuthService();
  final _notificationService = NotificationService.instance;

  Future<void> sendMessage({
    required String contactId,
    required String message,
    required String type,
    required WidgetRef ref,
    Function()? onSuccess,
    required Function(String error) onFailed,
  }) async {
    final user = _authService.getCurrentUser();
    final defaultChatRoomSettings = ref.read(defaultChatRoomSettingsProvider);

    if (user == null ||
        user.phoneNumber == null ||
        defaultChatRoomSettings == null) {
      onFailed("User not authenticated or chat settings missing");
      return;
    }

    // Enforce message quota before sending
    final enforcer = ref.read(subscriptionEnforcerProvider.notifier);
    final allow = enforcer.canSendMessage(count: 1);
    if (!allow.allowed) {
      onFailed(allow.reason ?? 'Message quota exceeded');
      return;
    }

    final myId = user.phoneNumber!;
    final chatRoomId =
        ConversationService().getChatRoomId(contactId: contactId);
    final messageId = DatabaseService.instance.database.ref().push().key;

    if (messageId == null) {
      onFailed("Message ID could not be generated");
      return;
    }

    await LocalChatService().sendLocalMessage(
      chatRoomId: chatRoomId,
      contactId: contactId,
      message: message,
      type: type,
      myId: myId,
      messageId: messageId,
      defaultChatRoomSettings: defaultChatRoomSettings,
    );

    final encryptedMessage = await encryptStringOffMainIsolate(
      data: message,
      identifier: chatRoomId,
    );

    final now = DateTime.now();

    // Fetch user's chat settings to get messageDeletionDuration
    int? deletionTimestamp;
    try {
      // Fetch from the user's own settings path
      final settingsPath = 'chatRooms/$chatRoomId/$myId/chatSettings';
      print('🔍 [sendMessage] Fetching settings for deletion:');
      print('   Path: $settingsPath');
      print('   ChatRoomId: $chatRoomId');
      print('   MyId: $myId');

      final settingsSnapshot =
          await DatabaseService.instance.database.ref(settingsPath).get();

      print('   Settings exist: ${settingsSnapshot.exists}');

      if (settingsSnapshot.exists) {
        print('   Raw value type: ${settingsSnapshot.value.runtimeType}');

        // Firebase returns parent chatRoom node, need to navigate to myId/chatSettings
        final chatRoomData = Map<String, dynamic>.from(
            settingsSnapshot.value as Map<Object?, Object?>);

        print('   ChatRoom data keys: ${chatRoomData.keys.toList()}');

        // Navigate to myId's chatSettings within the returned data
        if (chatRoomData.containsKey(myId)) {
          final myUserData = Map<String, dynamic>.from(
              chatRoomData[myId] as Map<Object?, Object?>);

          print('   My user data keys: ${myUserData.keys.toList()}');

          if (myUserData.containsKey('chatSettings')) {
            final settingsData = Map<String, dynamic>.from(
                myUserData['chatSettings'] as Map<Object?, Object?>);

            print('   Settings data: $settingsData');

            var chatSettings = ChatSettingsModel.fromJson(settingsData);

            // Inject default message deletion duration if not already set
            if (defaultChatRoomSettings
                    .chatSettings.defaultMessageDeletionDuration !=
                null) {
              chatSettings = chatSettings.copyWith(
                defaultMessageDeletionDuration: defaultChatRoomSettings
                    .chatSettings.defaultMessageDeletionDuration,
              );
            }

            final effectiveDuration =
                chatSettings.getEffectiveMessageDeletionDuration();

            print(
                '   messageDeletionDuration value: ${chatSettings.messageDeletionDuration}');
            print(
                '   defaultMessageDeletionDuration value: ${chatSettings.defaultMessageDeletionDuration}');
            print('   effectiveDuration value: $effectiveDuration');

            // Auto-delete is always enabled with either user's custom value or the default
            deletionTimestamp = now.millisecondsSinceEpoch + effectiveDuration;
            print('   ✅ Calculated deletionTimestamp: $deletionTimestamp');
          } else {
            print('   ❌ No chatSettings key in user data');
          }
        } else {
          print('   ❌ MyId ($myId) not found in chatRoom data');
        }
      } else {
        print('   ❌ Settings NOT found at path');
      }
    } catch (e, stackTrace) {
      print('❌ [sendMessage] Error fetching settings: $e');
      print('   Stack trace: $stackTrace');
      // Continue without deletion timestamp if settings fetch fails
    }

    // Create status timestamps
    final statusTimestamps = MessageStatusTimestamps(
      sentAt: now,
    );

    print('📤 [sendMessage] Creating message payload:');
    print('   MessageId: $messageId');
    print('   ChatRoomId: $chatRoomId');
    print('   SenderId: $myId');
    print('   deletionTimestamp: $deletionTimestamp');
    if (deletionTimestamp != null) {
      print(
          '   ✅ Message WILL be auto-deleted at: ${DateTime.fromMillisecondsSinceEpoch(deletionTimestamp)}');
    } else {
      print('   ⚠️ Message will NOT be auto-deleted (no deletionTimestamp)');
    }

    final messageData = {
      "messageId": messageId,
      "senderId": myId,
      "receiverId": contactId,
      "message": encryptedMessage,
      "type": type,
      "status": "sent",
      "timestamp": now.millisecondsSinceEpoch,
      "statusTimestamps": statusTimestamps.toJson(),
      "sharedSettings": defaultChatRoomSettings.sharedChatSettings.toJson(),
      "sharedSettingsVersion": 1,
      if (deletionTimestamp != null) "deletionTimestamp": deletionTimestamp,
    };

    print('   Message data keys: ${messageData.keys.toList()}');
    print(
        '   Contains deletionTimestamp in payload: ${messageData.containsKey('deletionTimestamp')}');

    try {
      // Enqueue outbox item for background sync
      final db = LocalDatabaseHelper.database;
      final localMessageRow =
          await db.localMessagesDao.getMessageById(messageId);

      if (localMessageRow != null && localMessageRow.chatRoomId == chatRoomId) {
        final localMessage = LocalMessageModel.fromDriftRow(localMessageRow);
        await MessagesRepositoryImpl().enqueueMessageOutbox(
          localMessage: localMessage,
          firebasePayload: messageData,
        );
        // Try processing immediately (will no-op offline)
        await SyncService().processQueue();
      }
      await ConversationService().storeConversation(
        contactId: contactId,
        chatRoomId: chatRoomId,
        message: encryptedMessage,
      );

      // Send notification to the receiver
      try {
        // Get sender's user data for notification
        final userDoc = await FirebaseFirestore.instance
            .collection('Users')
            .doc(myId)
            .get();

        if (userDoc.exists) {
          final userData = userDoc.data()!;
          final senderName = await decryptStringOffMainIsolate(
            encryptedData: userData['name']['name'] as String,
            identifier: myId,
          );

          final profileImageUrl = userData['profileImage']?['image'] as String?;

          await _notificationService.sendMessageNotification(
            receiverUid: contactId,
            senderName: senderName,
            messageText: message,
            chatRoomId: chatRoomId,
            messageType: MessageTypeExtension.fromString(type),
            messageId: messageId,
            senderProfileUrl: profileImageUrl,
            isMedia: type != MessageType.text.toShortString(),
          );
        }
      } catch (e) {
        print('Error sending message notification: $e');
        // Don't fail the message sending if notification fails
      }

      FirebaseFirestore.instance.collection('Users').doc(myId).update({
        'messageCount': FieldValue.increment(1),
      });
      ref.read(userProvider.notifier).updateMessageCount((1));

      // Record message usage via enforcer (single message)
      try {
        await enforcer.recordMessageSent(count: 1);
      } catch (_) {}

      // Track message analytics
      try {
        await AnalyticsIntegrationHelper.trackMessageSent(
          roomId: chatRoomId,
          messageType: type,
          messageLength: message.length,
          hasEncryption: true, // Messages are always encrypted
        );
      } catch (e) {
        print('Failed to track message analytics: $e');
      }

      if (onSuccess != null) onSuccess();
    } catch (e) {
      // Track message send failure analytics
      try {
        await AnalyticsIntegrationHelper.trackMessageFailed(
          messageId: messageId,
          roomId: chatRoomId,
          messageType: type,
          errorCode: e.runtimeType.toString(),
          errorMessage: e.toString(),
          isGroupMessage: false,
        );
      } catch (analyticsError) {
        print('Failed to track message failure analytics: $analyticsError');
      }

      onFailed("Failed to send message");
      print("Error sending message: $e");
    }
  }

  Future<void> sendMessageWithMedia({
    required String contactId,
    required List<String> filePaths,
    required MessageType type,
    required Function(String error) onFailed,
    Function()? onSuccess,
    int? giftPoints,
    required WidgetRef ref,
    Function(String messageId, double progress)? onProgress,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null || user.phoneNumber == null) {
      onFailed("User not authenticated");
      return;
    }

    final defaultChatRoomSettings = ref.read(defaultChatRoomSettingsProvider);
    final myId = user.phoneNumber!;
    final chatRoomId =
        ConversationService().getChatRoomId(contactId: contactId);

    // Check message quota for batch size
    final enforcer = ref.read(subscriptionEnforcerProvider.notifier);
    final allowBatch = enforcer.canSendMessage(count: filePaths.length);
    if (!allowBatch.allowed) {
      onFailed(allowBatch.reason ?? 'Message quota exceeded');
      return;
    }

    for (String filePath in filePaths) {
      final messageId = DatabaseService.instance.database.ref().push().key!;
      final fileName = filePath.split('/').last;

      await LocalChatService().sendLocalMessage(
        chatRoomId: chatRoomId,
        contactId: contactId,
        message: "",
        type: type.toShortString(),
        myId: myId,
        giftPoints: giftPoints,
        messageId: messageId,
        defaultChatRoomSettings: defaultChatRoomSettings!,
        media: MediaModel(
          localPath: filePath,
          documentName: fileName,
        ),
      );

      try {
        final file = File(filePath);

        // Enforce max file size by plan
        final fileSizeBytes = await file.length();
        final sizeCheck = enforcer.canUploadFile(bytes: fileSizeBytes);
        if (!sizeCheck.allowed) {
          await LocalChatService().updateMessageStatus(
            chatRoomId: chatRoomId,
            messageId: messageId,
            status: "failed",
          );
          onFailed(sizeCheck.reason ?? 'File too large');
          continue;
        }

        final mediaBytes = await file.readAsBytes();
        final encryptionResult = await encryptMediaOffMainIsolate(
          mediaBytes: mediaBytes,
          identifier: chatRoomId,
        );

        final encryptedBytes = encryptionResult['encryptedBytes'] as List<int>;
        final iv = encryptionResult['iv'] as String;
        final extension = filePath.split('.').last.toLowerCase();

        final downloadUrl = await ChatInputService().uploadEncryptedChatMedia(
          chatRoomId: chatRoomId,
          encryptedBytes: encryptedBytes,
          fileType: extension,
          widgetRef: ref,
          onProgress: onProgress != null
              ? (progress) => onProgress(messageId, progress)
              : null,
        );

        if (downloadUrl != null) {
          final now = DateTime.now();
          final statusTimestamps = MessageStatusTimestamps(sentAt: now);

          // Fetch user's chat settings to get messageDeletionDuration
          int? deletionTimestamp;
          try {
            final settingsSnapshot = await DatabaseService.instance.database
                .ref('chatRooms/$chatRoomId/$myId/chatSettings')
                .get();

            if (settingsSnapshot.exists) {
              final settingsData = Map<String, dynamic>.from(
                  settingsSnapshot.value as Map<Object?, Object?>);
              var chatSettings = ChatSettingsModel.fromJson(settingsData);

              // Inject default message deletion duration if not already set
              if (defaultChatRoomSettings
                      .chatSettings.defaultMessageDeletionDuration !=
                  null) {
                chatSettings = chatSettings.copyWith(
                  defaultMessageDeletionDuration: defaultChatRoomSettings
                      .chatSettings.defaultMessageDeletionDuration,
                );
              }

              final effectiveDuration =
                  chatSettings.getEffectiveMessageDeletionDuration();

              // Auto-delete is always enabled with either user's custom value or the default
              deletionTimestamp =
                  now.millisecondsSinceEpoch + effectiveDuration;
            }
          } catch (e) {
            print('Error fetching chat settings for deletion duration: $e');
            // Continue without deletion timestamp if settings fetch fails
          }

          final firebaseMessage = {
            "messageId": messageId,
            "senderId": myId,
            "receiverId": contactId,
            "message": "",
            "type": type.toShortString(),
            "giftPoints": giftPoints,
            "media": {
              "url": downloadUrl,
              "iv": iv,
              "documentName": fileName,
            },
            "status": "sent",
            "timestamp": now.millisecondsSinceEpoch,
            "statusTimestamps": statusTimestamps.toJson(),
            "sharedSettings":
                defaultChatRoomSettings.sharedChatSettings.toJson(),
            "sharedSettingsVersion": 1,
            if (deletionTimestamp != null)
              "deletionTimestamp": deletionTimestamp,
          };

          // Enqueue outbox item instead of direct RTDB write
          final db = LocalDatabaseHelper.database;
          final localMessageRow =
              await db.localMessagesDao.getMessageById(messageId);
          if (localMessageRow != null &&
              localMessageRow.chatRoomId == chatRoomId) {
            final localMessage =
                LocalMessageModel.fromDriftRow(localMessageRow);
            await MessagesRepositoryImpl().enqueueMessageOutbox(
              localMessage: localMessage,
              firebasePayload: firebaseMessage,
            );
            await SyncService().processQueue();
          }

          // Send notification for media message
          try {
            final userDoc = await FirebaseFirestore.instance
                .collection('Users')
                .doc(myId)
                .get();

            if (userDoc.exists) {
              final userData = userDoc.data()!;
              final senderName = await decryptStringOffMainIsolate(
                encryptedData: userData['name']['name'] as String,
                identifier: myId,
              );

              final profileImageUrl =
                  userData['profileImage']?['image'] as String?;

              await _notificationService.sendMessageNotification(
                receiverUid: contactId,
                senderName: senderName,
                messageText: MediaTypeHelper.getConversationText(type, 1),
                chatRoomId: chatRoomId,
                messageType: type,
                messageId: messageId,
                senderProfileUrl: profileImageUrl,
                isMedia: true,
              );
            }
          } catch (e) {
            print('Error sending media notification: $e');
          }
        } else {
          await LocalChatService().updateMessageStatus(
            chatRoomId: chatRoomId,
            messageId: messageId,
            status: "failed",
          );

          // Track media upload failure analytics
          try {
            await AnalyticsIntegrationHelper.trackMessageFailed(
              messageId: messageId,
              roomId: chatRoomId,
              messageType: type.toShortString(),
              errorCode: 'upload_failed',
              errorMessage: 'Failed to upload media: $filePath',
              isGroupMessage: false,
            );
          } catch (analyticsError) {
            print('Failed to track media upload failure: $analyticsError');
          }

          onFailed("Failed to upload media: $filePath");
          continue;
        }
      } catch (e) {
        print("Error uploading media: $e");
        await LocalChatService().updateMessageStatus(
          chatRoomId: chatRoomId,
          messageId: messageId,
          status: "failed",
        );

        // Track media upload exception analytics
        try {
          await AnalyticsIntegrationHelper.trackMessageFailed(
            messageId: messageId,
            roomId: chatRoomId,
            messageType: type.toShortString(),
            errorCode: e.runtimeType.toString(),
            errorMessage: e.toString(),
            isGroupMessage: false,
          );
        } catch (analyticsError) {
          print('Failed to track media exception: $analyticsError');
        }

        onFailed("Failed to upload media: $filePath");
        continue;
      }

      FirebaseFirestore.instance.collection('Users').doc(myId).update({
        'messageCount': FieldValue.increment(1),
      });
      ref.read(userProvider.notifier).updateMessageCount((1));

      // Record usage for each successfully sent media reply message
      try {
        await enforcer.recordMessageSent(count: 1);
      } catch (_) {}

      // Track media message analytics
      try {
        await AnalyticsIntegrationHelper.trackMessageSent(
          roomId: chatRoomId,
          messageType: type.toShortString(),
          messageLength: null, // Media messages don't have text length
          hasEncryption: true, // Messages are always encrypted
        );
      } catch (e) {
        print('Failed to track media message analytics: $e');
      }
    }

    try {
      final conversationText =
          MediaTypeHelper.getConversationText(type, filePaths.length);
      final encryptedConvMessage = await encryptStringOffMainIsolate(
        data: conversationText,
        identifier: chatRoomId,
      );

      await ConversationService().storeConversation(
        contactId: contactId,
        chatRoomId: chatRoomId,
        message: encryptedConvMessage,
      );
    } catch (e) {
      print("Conversation update failed: $e");
    }

    if (onSuccess != null) onSuccess();
  }

  Future<void> sendReplyMessageWithMedia({
    required String contactId,
    required List<String> filePaths,
    required MessageType type,
    required WidgetRef ref,
    required String repliedToMessageId,
    required String repliedMessageText,
    required String repliedToSenderId,
    required MessageType repliedToMessageType,
    Function()? onSuccess,
    required Function(String error) onFailed,
    int? giftPoints,
    Function(String messageId, double progress)? onProgress,
  }) async {
    // Do not allow replying with chat notifications
    if (type == MessageType.chatNotification) {
      onFailed("Cannot reply with chat notification type");
      return;
    }

    final user = _authService.getCurrentUser();
    if (user == null || user.phoneNumber == null) {
      onFailed("User not authenticated");
      return;
    }

    final defaultChatRoomSettings = ref.read(defaultChatRoomSettingsProvider);
    final myId = user.phoneNumber!;
    final chatRoomId =
        ConversationService().getChatRoomId(contactId: contactId);

    // Check message quota for batch size
    final enforcer = ref.read(subscriptionEnforcerProvider.notifier);
    final allowBatch = enforcer.canSendMessage(count: filePaths.length);
    if (!allowBatch.allowed) {
      onFailed(allowBatch.reason ?? 'Message quota exceeded');
      return;
    }

    // Encrypt replied preview text once per batch
    final encryptedRepliedMessageText = await encryptStringOffMainIsolate(
      data: repliedMessageText,
      identifier: chatRoomId,
    );

    for (String filePath in filePaths) {
      final messageId = DatabaseService.instance.database.ref().push().key!;
      final fileName = filePath.split('/').last;

      await LocalChatService().sendLocalMessage(
        chatRoomId: chatRoomId,
        contactId: contactId,
        message: "",
        type: type.toShortString(),
        myId: myId,
        giftPoints: giftPoints,
        messageId: messageId,
        defaultChatRoomSettings: defaultChatRoomSettings!,
        media: MediaModel(
          localPath: filePath,
          documentName: fileName,
        ),
        // Reply metadata for local storage
        repliedToMessageId: repliedToMessageId,
        repliedMessageText: repliedMessageText,
        repliedToSenderId: repliedToSenderId,
        repliedToMessageType: repliedToMessageType,
        isReply: true,
      );

      try {
        final file = File(filePath);

        // Enforce max file size by plan
        final fileSizeBytes = await file.length();
        final sizeCheck = enforcer.canUploadFile(bytes: fileSizeBytes);
        if (!sizeCheck.allowed) {
          await LocalChatService().updateMessageStatus(
            chatRoomId: chatRoomId,
            messageId: messageId,
            status: "failed",
          );
          onFailed(sizeCheck.reason ?? 'File too large');
          continue;
        }

        final mediaBytes = await file.readAsBytes();
        final encryptionResult = await encryptMediaOffMainIsolate(
          mediaBytes: mediaBytes,
          identifier: chatRoomId,
        );

        final encryptedBytes = encryptionResult['encryptedBytes'] as List<int>;
        final iv = encryptionResult['iv'] as String;
        final extension = filePath.split('.').last.toLowerCase();

        final downloadUrl = await ChatInputService().uploadEncryptedChatMedia(
          chatRoomId: chatRoomId,
          encryptedBytes: encryptedBytes,
          fileType: extension,
          widgetRef: ref,
          onProgress: onProgress != null
              ? (progress) => onProgress(messageId, progress)
              : null,
        );

        if (downloadUrl != null) {
          final now = DateTime.now();
          final statusTimestamps = MessageStatusTimestamps(sentAt: now);

          // Fetch user's chat settings to get messageDeletionDuration
          int? deletionTimestamp;
          try {
            final settingsSnapshot = await DatabaseService.instance.database
                .ref('chatRooms/$chatRoomId/$myId/chatSettings')
                .get();

            if (settingsSnapshot.exists) {
              final settingsData = Map<String, dynamic>.from(
                  settingsSnapshot.value as Map<Object?, Object?>);
              final messageDeletionDuration =
                  settingsData['messageDeletionDuration'] as int?;

              if (messageDeletionDuration != null &&
                  messageDeletionDuration > 0) {
                deletionTimestamp =
                    now.millisecondsSinceEpoch + messageDeletionDuration;
              }
            }
          } catch (e) {
            print('Error fetching chat settings for deletion duration: $e');
            // Continue without deletion timestamp if settings fetch fails
          }

          final firebaseMessage = {
            "messageId": messageId,
            "senderId": myId,
            "receiverId": contactId,
            "message": "",
            "type": type.toShortString(),
            "giftPoints": giftPoints,
            "media": {
              "url": downloadUrl,
              "iv": iv,
              "documentName": fileName,
            },
            "status": "sent",
            "timestamp": now.millisecondsSinceEpoch,
            "statusTimestamps": statusTimestamps.toJson(),
            // Reply metadata
            "repliedToMessageId": repliedToMessageId,
            "repliedMessageText": encryptedRepliedMessageText,
            "repliedToSenderId": repliedToSenderId,
            "repliedToMessageType": repliedToMessageType.toShortString(),
            "isReply": true,
            "sharedSettings":
                defaultChatRoomSettings.sharedChatSettings.toJson(),
            "sharedSettingsVersion": 1,
            if (deletionTimestamp != null)
              "deletionTimestamp": deletionTimestamp,
          };

          await DatabaseService.instance.database
              .ref('chatRooms/$chatRoomId/messages/$messageId')
              .set(firebaseMessage);

          // Send notification for media reply
          try {
            final userDoc = await FirebaseFirestore.instance
                .collection('Users')
                .doc(myId)
                .get();

            if (userDoc.exists) {
              final userData = userDoc.data()!;
              final senderName = await decryptStringOffMainIsolate(
                encryptedData: userData['name']['name'] as String,
                identifier: myId,
              );

              final profileImageUrl =
                  userData['profileImage']?['image'] as String?;

              await _notificationService.sendMessageNotification(
                receiverUid: contactId,
                senderName: senderName,
                messageText:
                    "Replied: ${MediaTypeHelper.getConversationText(type, 1)}",
                chatRoomId: chatRoomId,
                messageType: type,
                messageId: messageId,
                senderProfileUrl: profileImageUrl,
                isMedia: true,
              );
            }
          } catch (e) {
            print('Error sending media reply notification: $e');
          }
        } else {
          await LocalChatService().updateMessageStatus(
            chatRoomId: chatRoomId,
            messageId: messageId,
            status: "failed",
          );
          onFailed("Failed to upload media: $filePath");
          continue;
        }
      } catch (e) {
        print("Error uploading media (reply): $e");
        await LocalChatService().updateMessageStatus(
          chatRoomId: chatRoomId,
          messageId: messageId,
          status: "failed",
        );
        onFailed("Failed to upload media: $filePath");
        continue;
      }

      FirebaseFirestore.instance.collection('Users').doc(myId).update({
        'messageCount': FieldValue.increment(1),
      });
      ref.read(userProvider.notifier).updateMessageCount((1));

      // Record usage for each successfully sent media reply message
      try {
        await enforcer.recordMessageSent(count: 1);
      } catch (_) {}
    }

    try {
      final conversationText =
          MediaTypeHelper.getConversationText(type, filePaths.length);
      final encryptedConvMessage = await encryptStringOffMainIsolate(
        data: conversationText,
        identifier: chatRoomId,
      );

      await ConversationService().storeConversation(
        contactId: contactId,
        chatRoomId: chatRoomId,
        message: encryptedConvMessage,
      );
    } catch (e) {
      print("Conversation update failed: $e");
    }

    if (onSuccess != null) onSuccess();
  }

  Future<void> sendReplyMessage({
    required String contactId,
    required String message,
    required String type,
    required WidgetRef ref,
    required String repliedToMessageId,
    required String repliedMessageText,
    required String repliedToSenderId,
    required MessageType repliedToMessageType,
    Function()? onSuccess,
    required Function(String error) onFailed,
  }) async {
    final user = _authService.getCurrentUser();
    final defaultChatRoomSettings = ref.read(defaultChatRoomSettingsProvider);

    if (user == null ||
        user.phoneNumber == null ||
        defaultChatRoomSettings == null) {
      onFailed("User not authenticated or chat settings missing");
      return;
    }

    // Enforce message quota before sending
    final enforcer = ref.read(subscriptionEnforcerProvider.notifier);
    final allow = enforcer.canSendMessage(count: 1);
    if (!allow.allowed) {
      onFailed(allow.reason ?? 'Message quota exceeded');
      return;
    }

    final myId = user.phoneNumber!;
    final chatRoomId =
        ConversationService().getChatRoomId(contactId: contactId);
    final messageId = DatabaseService.instance.database.ref().push().key;

    if (messageId == null) {
      onFailed("Message ID could not be generated");
      return;
    }

    await LocalChatService().sendLocalMessage(
      chatRoomId: chatRoomId,
      contactId: contactId,
      message: message,
      type: type,
      myId: myId,
      messageId: messageId,
      defaultChatRoomSettings: defaultChatRoomSettings,
      // Reply data for local storage
      repliedToMessageId: repliedToMessageId,
      repliedMessageText: repliedMessageText,
      repliedToSenderId: repliedToSenderId,
      repliedToMessageType: repliedToMessageType,
      isReply: true,
    );

    final encryptedMessage = await encryptStringOffMainIsolate(
      data: message,
      identifier: chatRoomId,
    );

    final encryptedRepliedMessageText = await encryptStringOffMainIsolate(
      data: repliedMessageText,
      identifier: chatRoomId,
    );

    final now = DateTime.now();

    // Fetch user's chat settings to get messageDeletionDuration
    int? deletionTimestamp;
    try {
      final settingsSnapshot = await DatabaseService.instance.database
          .ref('chatRooms/$chatRoomId/$myId/chatSettings')
          .get();

      if (settingsSnapshot.exists) {
        final settingsData = Map<String, dynamic>.from(
            settingsSnapshot.value as Map<Object?, Object?>);
        var chatSettings = ChatSettingsModel.fromJson(settingsData);

        // Inject default message deletion duration if not already set
        if (defaultChatRoomSettings
                .chatSettings.defaultMessageDeletionDuration !=
            null) {
          chatSettings = chatSettings.copyWith(
            defaultMessageDeletionDuration: defaultChatRoomSettings
                .chatSettings.defaultMessageDeletionDuration,
          );
        }

        final effectiveDuration =
            chatSettings.getEffectiveMessageDeletionDuration();

        if (effectiveDuration > 0) {
          deletionTimestamp = now.millisecondsSinceEpoch + effectiveDuration;
        }
      }
    } catch (e) {
      print('Error fetching chat settings for deletion duration: $e');
      // Continue without deletion timestamp if settings fetch fails
    }

    // Create status timestamps
    final statusTimestamps = MessageStatusTimestamps(
      sentAt: now,
    );

    final messageData = {
      "messageId": messageId,
      "senderId": myId,
      "receiverId": contactId,
      "message": encryptedMessage,
      "type": type,
      "status": "sent",
      "timestamp": now.millisecondsSinceEpoch,
      "statusTimestamps": statusTimestamps.toJson(),
      // Reply-related fields
      "repliedToMessageId": repliedToMessageId,
      "repliedMessageText": encryptedRepliedMessageText,
      "repliedToSenderId": repliedToSenderId,
      "repliedToMessageType": repliedToMessageType.toShortString(),
      "isReply": true,
      "sharedSettings": defaultChatRoomSettings.sharedChatSettings.toJson(),
      "sharedSettingsVersion": 1,
      if (deletionTimestamp != null) "deletionTimestamp": deletionTimestamp,
    };

    final chatRoomRef =
        DatabaseService.instance.database.ref('chatRooms/$chatRoomId');

    try {
      final chatRoomSnapshot = await chatRoomRef.get();

      if (!chatRoomSnapshot.exists) {
        await chatRoomRef
            .child('$myId/chatSettings')
            .set(defaultChatRoomSettings.chatSettings.toJson());
        await chatRoomRef
            .child('$contactId/chatSettings')
            .set(defaultChatRoomSettings.chatSettings.toJson());
        await chatRoomRef
            .child('sharedChatSettings')
            .set(defaultChatRoomSettings.sharedChatSettings.toJson());
      }
      await chatRoomRef.child('messages/$messageId').set(messageData);
      await ConversationService().storeConversation(
        contactId: contactId,
        chatRoomId: chatRoomId,
        message: encryptedMessage,
      );

      // Send notification to the receiver
      try {
        // Get sender's user data for notification
        final userDoc = await FirebaseFirestore.instance
            .collection('Users')
            .doc(myId)
            .get();

        if (userDoc.exists) {
          final userData = userDoc.data()!;
          final senderName = await decryptStringOffMainIsolate(
            encryptedData: userData['name']['name'] as String,
            identifier: myId,
          );

          final profileImageUrl = userDoc['profileImage']?['image'] as String?;

          await _notificationService.sendMessageNotification(
            receiverUid: contactId,
            senderName: senderName,
            messageText: "Replied: $message",
            chatRoomId: chatRoomId,
            messageType: MessageTypeExtension.fromString(type),
            messageId: messageId,
            senderProfileUrl: profileImageUrl,
            isMedia: false,
          );
        }
      } catch (e) {
        print('Error sending reply notification: $e');
        // Don't fail the message sending if notification fails
      }

      FirebaseFirestore.instance.collection('Users').doc(myId).update({
        'messageCount': FieldValue.increment(1),
      });
      ref.read(userProvider.notifier).updateMessageCount((1));

      // Record message usage via enforcer (single message)
      try {
        await enforcer.recordMessageSent(count: 1);
      } catch (_) {}

      // Track message analytics
      try {
        await AnalyticsIntegrationHelper.trackMessageSent(
          roomId: chatRoomId,
          messageType: type,
          messageLength: message.length,
          hasEncryption: true, // Messages are always encrypted
        );
      } catch (e) {
        print('Failed to track message analytics: $e');
      }

      if (onSuccess != null) onSuccess();
    } catch (e) {
      // Track reply message failure analytics
      try {
        await AnalyticsIntegrationHelper.trackMessageFailed(
          messageId: messageId,
          roomId: chatRoomId,
          messageType: type,
          errorCode: e.runtimeType.toString(),
          errorMessage: e.toString(),
          isGroupMessage: false,
        );
      } catch (analyticsError) {
        print('Failed to track reply message failure: $analyticsError');
      }

      onFailed("Failed to send reply message");
      print("Error sending reply message: $e");
    }
  }

  Future<void> updateMessageReaction({
    required String chatRoomId,
    required String messageId,
    required String contactId,
    required String? reaction,
  }) async {
    try {
      await MessagesRepositoryImpl().enqueueReactionUpdate(
        chatRoomId: chatRoomId,
        messageId: messageId,
        reaction: reaction,
      );
      await SyncService().processQueue();
    } catch (e) {
      print('Failed to enqueue reaction: $e');
    }
    if (reaction != null) {
      final encryptedMessage = await encryptStringOffMainIsolate(
        data: "Reacted to message $reaction",
        identifier: chatRoomId,
      );
      ConversationService().storeConversation(
          chatRoomId: chatRoomId,
          contactId: contactId,
          message: encryptedMessage);
    }
  }

  /// Update message status with timestamp tracking
  Future<void> updateMessageStatus({
    required String chatRoomId,
    required String messageId,
    required String newStatus,
  }) async {
    try {
      await MessagesRepositoryImpl().enqueueStatusUpdate(
        chatRoomId: chatRoomId,
        messageId: messageId,
        newStatus: newStatus,
      );
      await SyncService().processQueue();

      // Track message lifecycle analytics
      try {
        if (newStatus == 'delivered') {
          await AnalyticsIntegrationHelper.trackMessageDelivered(
            messageId: messageId,
            roomId: chatRoomId,
            messageType: 'text', // Type will be refined if needed
            isGroupMessage: false,
          );
        } else if (newStatus == 'seen') {
          await AnalyticsIntegrationHelper.trackMessageRead(
            messageId: messageId,
            roomId: chatRoomId,
            messageType: 'text', // Type will be refined if needed
            isGroupMessage: false,
          );
        }
      } catch (e) {
        print('Failed to track message status analytics: $e');
      }

      if (newStatus == 'seen') {
        Future.microtask(() async {
          try {
            await DeleteSeenMessagesService().cleanupSpecificChat(chatRoomId);
          } catch (e) {
            print('Error triggering cleanup for chat $chatRoomId: $e');
          }
        });
      }
    } catch (e) {
      print('Error queueing message status: $e');
    }
  }

  Future<void> clearChatForMe({
    required String chatRoomId,
    Function()? onSuccess,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null || user.phoneNumber == null) return;

    final myId = user.phoneNumber!;

    try {
      // Iterate local messages for the chat and enqueue delete-for-me for each
      final db = LocalDatabaseHelper.database;
      final localMessageRows =
          await db.localMessagesDao.getMessagesByChatRoom(chatRoomId);

      for (final row in localMessageRows) {
        final m = LocalMessageModel.fromDriftRow(row);
        await MessagesRepositoryImpl().enqueueDeleteForMe(
          chatRoomId: chatRoomId,
          messageId: m.messageId,
          userId: myId,
        );
      }
      await SyncService().processQueue();

      if (onSuccess != null) {
        onSuccess();
      }
    } catch (e) {
      print('Error deleting messages for $myId: $e');
    }
  }

  Future<void> deleteChatForEveryone({
    required String chatRoomId,
    required String contactId,
    required WidgetRef ref,
    Function()? onSuccess,
    Function(dynamic error)? onFailed,
  }) async {
    try {
      // Remove locally first for UX
      final db = LocalDatabaseHelper.database;
      final messageRows =
          await db.localMessagesDao.getMessagesByChatRoom(chatRoomId);
      for (final row in messageRows) {
        final m = LocalMessageModel.fromDriftRow(row);
        await LocalChatService.deleteMessageLocally(
          chatRoomId: chatRoomId,
          messageId: m.messageId,
        );
        await MessagesRepositoryImpl().enqueueDeleteForEveryone(
          chatRoomId: chatRoomId,
          messageId: m.messageId,
        );
      }
      await SyncService().processQueue();
      // Send a chat notification about deletion
      await sendMessage(
          contactId: contactId,
          message: "Message Deleted",
          type: MessageType.chatNotification.toShortString(),
          ref: ref,
          onFailed: (e) {
            print("Failed to send delete notification: $e");
          });

      // Delete user's conversation metadata
      await ConversationService().deleteMyConversation(chatRoomId: chatRoomId);

      if (onSuccess != null) {
        onSuccess();
      }
    } catch (e) {
      print('Error deleting all messages in $chatRoomId: $e');
      if (onFailed != null) {
        onFailed("Failed to delete chat");
      }
    }
  }

  Future<void> markAllMessagesAsSeen({
    required String chatRoomId,
  }) async {
    final myId = _authService.getCurrentUser()!.phoneNumber;
    AppLogger.instance.d(
        "✅ [MARK_ALL_SEEN] Starting markAllMessagesAsSeen for chatRoomId: $chatRoomId, myId: $myId");
    final messagesRef =
        DatabaseService.instance.database.ref('chatRooms/$chatRoomId/messages');
    try {
      final snapshot = await messagesRef.get();
      if (!snapshot.exists) {
        AppLogger.instance.d("✅ [MARK_ALL_SEEN] No messages found in snapshot");
        return;
      }

      // Handle nested structure: snapshot.value might be the messages map directly
      // or it might be wrapped in a 'messages' key
      dynamic rawValue = snapshot.value;
      AppLogger.instance.d(
          "✅ [MARK_ALL_SEEN] Raw snapshot value type: ${rawValue.runtimeType}, keys: ${rawValue is Map ? rawValue.keys.toList() : 'N/A'}");

      Map<String, dynamic> messagesMap;

      if (rawValue is Map) {
        final rawMap = rawValue;
        // Check if it's wrapped in a 'messages' key (from chatRooms/$chatRoomId structure)
        if (rawMap.containsKey('messages') && rawMap['messages'] is Map) {
          messagesMap = Map<String, dynamic>.from(rawMap['messages']);
          AppLogger.instance
              .d("✅ [MARK_ALL_SEEN] Found messages wrapped in 'messages' key");
        } else {
          // Direct messages map (from chatRooms/$chatRoomId/messages structure)
          // But filter out non-message keys (like phone numbers, 'messages' key itself)
          messagesMap = {};
          rawMap.forEach((key, value) {
            // Skip keys that look like phone numbers or metadata
            if (key == 'messages' ||
                (key is String && key.startsWith('+') && key.length > 10)) {
              AppLogger.instance
                  .d("✅ [MARK_ALL_SEEN] Skipping non-message key: $key");
              return;
            }
            // Only include if value looks like a message (has senderId, status, etc.)
            if (value is Map) {
              final valueMap = value;
              if (valueMap.containsKey('senderId') ||
                  valueMap.containsKey('status') ||
                  valueMap.containsKey('message')) {
                messagesMap[key.toString()] = value;
              } else {
                AppLogger.instance.d(
                    "✅ [MARK_ALL_SEEN] Skipping key $key - doesn't look like a message");
              }
            }
          });
          AppLogger.instance.d(
              "✅ [MARK_ALL_SEEN] Filtered to ${messagesMap.length} actual messages from ${rawMap.length} total keys");
        }
      } else {
        AppLogger.instance.d(
            "✅ [MARK_ALL_SEEN] Unexpected snapshot value type: ${rawValue.runtimeType}");
        return;
      }

      AppLogger.instance
          .d("✅ [MARK_ALL_SEEN] Found ${messagesMap.length} messages to check");
      final List<String> toUpdate = [];
      int alreadySeenCount = 0;
      int myMessagesCount = 0;

      messagesMap.forEach((key, value) {
        // Skip if key is 'messages' itself (shouldn't happen but safety check)
        if (key == 'messages') {
          AppLogger.instance.d("✅ [MARK_ALL_SEEN] Skipping 'messages' key");
          return;
        }

        // Value should be a Map with message data
        if (value is! Map) {
          AppLogger.instance.d(
              "✅ [MARK_ALL_SEEN] Message $key has non-map value: ${value.runtimeType}");
          return;
        }

        final messageData = Map<String, dynamic>.from(value);
        final senderId = messageData['senderId'] as String?;
        final status = messageData['status'] as String?;

        if (senderId == null) {
          AppLogger.instance
              .d("✅ [MARK_ALL_SEEN] Message $key has null senderId, skipping");
          return;
        }

        if (senderId == myId) {
          myMessagesCount++;
          AppLogger.instance
              .d("✅ [MARK_ALL_SEEN] Message $key is from me, skipping");
        } else if (status == 'seen') {
          alreadySeenCount++;
          AppLogger.instance.d("✅ [MARK_ALL_SEEN] Message $key already seen");
        } else if (status != 'seen') {
          toUpdate.add(key);
          AppLogger.instance.d(
              "✅ [MARK_ALL_SEEN] Message $key needs update - senderId: $senderId, currentStatus: $status");
        }
      });

      AppLogger.instance.d(
          "✅ [MARK_ALL_SEEN] Summary - total: ${messagesMap.length}, toUpdate: ${toUpdate.length}, alreadySeen: $alreadySeenCount, myMessages: $myMessagesCount");

      if (toUpdate.isEmpty) {
        AppLogger.instance
            .d("✅ [MARK_ALL_SEEN] No messages to update, all already seen");
        return;
      }

      AppLogger.instance.d(
          "✅ [MARK_ALL_SEEN] Enqueueing ${toUpdate.length} messages for status update to 'seen'");
      await MessagesRepositoryImpl().enqueueStatusBatchUpdate(
        chatRoomId: chatRoomId,
        messageIds: toUpdate,
        newStatus: 'seen',
      );
      AppLogger.instance.d("✅ [MARK_ALL_SEEN] Processing sync queue");
      await SyncService().processQueue();
      AppLogger.instance.d(
          "✅ [MARK_ALL_SEEN] Successfully marked ${toUpdate.length} messages as seen");

      // Track batch message read analytics
      try {
        for (final messageId in toUpdate) {
          await AnalyticsIntegrationHelper.trackMessageRead(
            messageId: messageId,
            roomId: chatRoomId,
            messageType:
                'text', // Type will be refined from message data if needed
            isGroupMessage: false,
          );
        }
      } catch (e) {
        print('Failed to track batch message read analytics: $e');
      }
    } catch (e) {
      print('Error updating message statuses to seen: $e');
    }
  }

  Future<void> unreadRecentMessage({
    required String chatRoomId,
  }) async {
    final myId = _authService.getCurrentUser()!.phoneNumber;
    final messagesRef =
        DatabaseService.instance.database.ref('chatRooms/$chatRoomId/messages');
    try {
      // Fetch only last few entries by key to avoid full scan
      final snapshot = await messagesRef.limitToLast(2).get();
      if (!snapshot.exists) return;
      final messagesMap = Map<String, dynamic>.from(snapshot.value as Map);
      String? targetId;
      for (final entry in (messagesMap.entries.toList()
        ..sort((a, b) => b.key.compareTo(a.key)))) {
        final data = Map<String, dynamic>.from(entry.value);
        if ((data['senderId'] as String?) != myId) {
          targetId = entry.key.toString();
          break;
        }
      }
      if (targetId == null) return;
      await MessagesRepositoryImpl().enqueueStatusBatchUpdate(
        chatRoomId: chatRoomId,
        messageIds: [targetId],
        newStatus: 'delivered',
      );
      await SyncService().processQueue();
    } catch (e) {
      print('Error updating recent message to delivered: $e');
    }
  }

  /// Send message to multiple contacts in a custom list
  Future<void> sendMessageToCustomList({
    required List<String> contactIds,
    required String message,
    required String type,
    required WidgetRef ref,
    Function()? onSuccess,
    required Function(String error) onFailed,
    Function(int sent, int total)? onProgress,
  }) async {
    if (contactIds.isEmpty) {
      onFailed("No contacts selected");
      return;
    }

    int successCount = 0;
    int failureCount = 0;
    final totalCount = contactIds.length;

    print(
        '📤 [sendMessageToCustomList] Starting batch send to $totalCount contacts');
    print('   Message type: $type');
    print(
        '   Each message will use its contact-specific deletion timer setting');

    for (int i = 0; i < contactIds.length; i++) {
      final contactId = contactIds[i];

      try {
        // sendMessage automatically fetches deletion timestamp for each contact's chat room
        await sendMessage(
          contactId: contactId,
          message: message,
          type: type,
          ref: ref,
          onSuccess: () {
            successCount++;
            print(
                '✅ [sendMessageToCustomList] Message sent to $contactId with its deletion timer ($successCount/$totalCount)');
            if (onProgress != null) {
              onProgress(successCount + failureCount, totalCount);
            }
          },
          onFailed: (error) {
            failureCount++;
            print(
                "❌ [sendMessageToCustomList] Failed to send message to $contactId: $error");
            if (onProgress != null) {
              onProgress(successCount + failureCount, totalCount);
            }
          },
        );

        // Small delay to avoid overwhelming the server
        await Future.delayed(Duration(milliseconds: 100));
      } catch (e) {
        failureCount++;
        print(
            "❌ [sendMessageToCustomList] Error sending message to $contactId: $e");
        if (onProgress != null) {
          onProgress(successCount + failureCount, totalCount);
        }
      }
    }

    // Final callback
    if (successCount > 0) {
      print(
          '✅ [sendMessageToCustomList] Batch completed: $successCount sent successfully, $failureCount failed');
      if (onSuccess != null) onSuccess();
    } else {
      onFailed("Failed to send message to any contact");
    }
  }

  /// Check if user can delete message for everyone.
  /// If the chat's shared setting `allowDeleteForEveryone` is enabled,
  /// the sender may delete their own messages for everyone without time restriction.
  Future<bool> canDeleteMessageForEveryone({
    String? chatRoomId,
    required String messageId,
    required String senderId,
    required DateTime messageTimestamp,
  }) async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) return false;

    // Only sender can delete for everyone
    if (senderId != myId) return false;

    // If chatRoomId provided, attempt to read shared setting and allow deletion
    // without time restriction when enabled.
    if (chatRoomId != null) {
      try {
        // First, check individual chat shared settings path
        final db = DatabaseService.instance.database;
        final sharedRef = db.ref('chatRooms/$chatRoomId/sharedChatSettings');
        final snap = await sharedRef.get();
        if (snap.exists) {
          final data = Map<String, dynamic>.from(snap.value as Map);
          final allow = data['allowDeleteForEveryone'] as bool? ?? false;
          if (allow) {
            AppLogger.instance.i(
                'canDeleteMessageForEveryone: allowed via shared setting (chat=$chatRoomId message=$messageId)');
            return true;
          }
        }

        // Fallbacks: some group chats use different keys
        final altRef = db.ref('chatRooms/$chatRoomId/shareSettings');
        final altSnap = await altRef.get();
        if (altSnap.exists) {
          final data = Map<String, dynamic>.from(altSnap.value as Map);
          final allow = data['allowDeleteForEveryone'] as bool? ?? false;
          if (allow) {
            AppLogger.instance.i(
                'canDeleteMessageForEveryone: allowed via shared setting (chat=$chatRoomId message=$messageId) [altRef]');
            return true;
          }
        }

        // Also check groupChats path (for group-level settings)
        final groupRef = db.ref('groupChats/$chatRoomId/shareSettings');
        final groupSnap = await groupRef.get();
        if (groupSnap.exists) {
          final data = Map<String, dynamic>.from(groupSnap.value as Map);
          final allow = data['allowDeleteForEveryone'] as bool? ?? false;
          if (allow) {
            AppLogger.instance.i(
                'canDeleteMessageForEveryone: allowed via group shareSettings (chat=$chatRoomId message=$messageId)');
            return true;
          }
        }
      } catch (e) {
        // Ignore errors and fall back to time-limited rule
      }
    }

    // Default behavior: enforce 7-minute time limit (like WhatsApp)
    final now = DateTime.now();
    final timeDifference = now.difference(messageTimestamp);
    return timeDifference.inMinutes <= 7;
  }

  /// Delete individual message for everyone (sender only, within time limit)
  Future<void> deleteMessageForEveryone({
    required String chatRoomId,
    required String messageId,
    required String contactId,
    Function()? onSuccess,
    Function(String error)? onFailed,
    required WidgetRef ref,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null || user.phoneNumber == null) {
      if (onFailed != null) onFailed("User not authenticated");
      return;
    }

    final myId = user.phoneNumber!;

    try {
      // CRITICAL FIX: Remove from starred collection if message is starred
      try {
        await LocalChatService.removeStarredMessage(
          userId: myId,
          chatRoomId: chatRoomId,
          messageId: messageId,
        );
      } catch (e) {
        // Ignore if not starred - not an error
        print('Message not in starred collection: $e');
      }

      await MessagesRepositoryImpl().enqueueDeleteForEveryone(
        chatRoomId: chatRoomId,
        messageId: messageId,
      );
      // Remove locally immediately for better UX
      await LocalChatService.deleteMessageLocally(
        chatRoomId: chatRoomId,
        messageId: messageId,
      );
      await SyncService().processQueue();

      await sendMessage(
          contactId: contactId,
          message: "Message Deleted",
          type: MessageType.chatNotification.toShortString(),
          ref: ref,
          onFailed: (e) {
            print("Failed to send delete notification: $e");
          });

      // Update conversation preview to "Message deleted"
      try {
        final encryptedConvMessage = await encryptStringOffMainIsolate(
          data: "Message deleted",
          identifier: chatRoomId,
        );
        await ConversationService().storeConversation(
          contactId: contactId,
          chatRoomId: chatRoomId,
          message: encryptedConvMessage,
        );
      } catch (e) {
        print("Conversation update failed after delete for everyone: $e");
      }

      if (onSuccess != null) onSuccess();
    } catch (e) {
      print('Error deleting message for everyone: $e');
      if (onFailed != null) onFailed("Failed to delete message");
    }
  }

  /// Delete individual message for current user only
  Future<void> deleteMessageForMe({
    required String chatRoomId,
    required String messageId,
    Function()? onSuccess,
    Function(String error)? onFailed,
  }) async {
    final user = _authService.getCurrentUser();
    if (user == null || user.phoneNumber == null) {
      if (onFailed != null) onFailed("User not authenticated");
      return;
    }

    final myId = user.phoneNumber!;

    try {
      // CRITICAL FIX: Remove from starred collection if message is starred
      try {
        await LocalChatService.removeStarredMessage(
          userId: myId,
          chatRoomId: chatRoomId,
          messageId: messageId,
        );
      } catch (e) {
        // Ignore if not starred - not an error
        print('Message not in starred collection: $e');
      }

      // Delete locally first for immediate UI feedback
      await LocalChatService.deleteMessageForMeLocally(
        chatRoomId: chatRoomId,
        messageId: messageId,
        userId: myId,
      );

      // Enqueue for remote deletion
      await MessagesRepositoryImpl().enqueueDeleteForMe(
        chatRoomId: chatRoomId,
        messageId: messageId,
        userId: myId,
      );
      await SyncService().processQueue();

      // Update conversation preview to "Message deleted"
      try {
        final encryptedConvMessage = await encryptStringOffMainIsolate(
          data: "Message deleted",
          identifier: chatRoomId,
        );

        // Extract contact ID from chatRoomId (format: userId1_userId2)
        final parts = chatRoomId.split('_');
        final contactId =
            parts.firstWhere((id) => id != myId, orElse: () => '');

        if (contactId.isNotEmpty) {
          await ConversationService().storeConversation(
            contactId: contactId,
            chatRoomId: chatRoomId,
            message: encryptedConvMessage,
          );
        }
      } catch (e) {
        print("Conversation update failed after delete for me: $e");
      }

      if (onSuccess != null) onSuccess();
    } catch (e) {
      print('Error deleting message for me: $e');
      if (onFailed != null) onFailed("Failed to delete message");
    }
  }

  /// Clear all messages for all users when screen goes off (if enabled)
  /// This deletes messages from both Firebase RTDB and local Isar DB
  static Future<void> clearAllMessagesForChat({
    required String chatRoomId,
  }) async {
    try {
      final database = DatabaseService.instance.database;

      // Delete all messages from Firebase RTDB
      await database.ref('chatRooms/$chatRoomId/messages').remove();

      // Delete all messages from local Drift DB
      final db = LocalDatabaseHelper.database;
      await db.localMessagesDao.deleteMessagesByChatRoom(chatRoomId);

      print('Cleared all messages for chat: $chatRoomId');
    } catch (e) {
      print('Error clearing all messages for chat $chatRoomId: $e');
    }
  }

  // set last sent message to delivered
  Future<void> setLastMessageToDelivered({
    required String chatRoomId,
  }) async {
    final myId = _authService.getCurrentUser()!.phoneNumber;
    final messagesRef =
        DatabaseService.instance.database.ref('chatRooms/$chatRoomId/messages');
    try {
      // Fetch only last few entries by key to avoid full scan
      final snapshot = await messagesRef.limitToLast(2).get();
      if (!snapshot.exists) return;
      final messagesMap = Map<String, dynamic>.from(snapshot.value as Map);
      String? targetId;
      for (final entry in (messagesMap.entries.toList()
        ..sort((a, b) => b.key.compareTo(a.key)))) {
        final data = Map<String, dynamic>.from(entry.value);
        if ((data['senderId'] as String?) != myId) {
          targetId = entry.key.toString();
          break;
        }
      }
      print('Target message ID for delivery update: $targetId');
      if (targetId == null) return;
      await MessagesRepositoryImpl().enqueueStatusBatchUpdate(
        chatRoomId: chatRoomId,
        messageIds: [targetId],
        newStatus: 'delivered',
      );
      await SyncService().processQueue();
    } catch (e) {
      print('Error updating recent message to delivered: $e');
    }
  }
}
