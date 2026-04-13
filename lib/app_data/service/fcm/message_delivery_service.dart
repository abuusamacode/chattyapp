import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../../../screens/auth/service/auth_service.dart';
import '../../../screens/dashboard/chats/chat/model/message_status_timestamps.dart';

/// Service to handle message delivery confirmations and status updates
class MessageDeliveryService {
  static final MessageDeliveryService _instance =
      MessageDeliveryService._internal();
  factory MessageDeliveryService() => _instance;
  MessageDeliveryService._internal();

  static MessageDeliveryService get instance => _instance;

  final FirebaseDatabase _database = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );
  final AuthService _authService = AuthService();

  /// Confirm message delivery when notification is received
  Future<void> confirmMessageDelivery({
    required String chatRoomId,
    required String messageId,
    required String senderId,
    bool isGroup = false,
    String? groupId,
  }) async {
    try {
      final currentUser = _authService.getCurrentUser();
      if (currentUser?.phoneNumber == null) return;

      final myId = currentUser!.phoneNumber!;

      // Don't confirm delivery for own messages
      if (senderId == myId) return;

      debugPrint('Confirming delivery for message: $messageId');

      if (isGroup && groupId != null) {
        await _confirmGroupMessageDelivery(
          groupId: groupId,
          messageId: messageId,
          memberId: myId,
        );
      } else {
        await _confirmIndividualMessageDelivery(
          chatRoomId: chatRoomId,
          messageId: messageId,
        );
      }
    } catch (e) {
      debugPrint('Error confirming message delivery: $e');
    }
  }

  /// Confirm delivery for individual chat message
  Future<void> _confirmIndividualMessageDelivery({
    required String chatRoomId,
    required String messageId,
  }) async {
    try {
      final messageRef =
          _database.ref('chatRooms/$chatRoomId/messages/$messageId');
      final messageSnapshot = await messageRef.get();

      if (!messageSnapshot.exists) return;

      final messageData =
          Map<String, dynamic>.from(messageSnapshot.value as Map);
      final currentStatus = messageData['status'] as String?;

      // Only update if message is currently 'sent'
      if (currentStatus != 'sent') return;

      final currentTimestamps = messageData['statusTimestamps'] != null
          ? MessageStatusTimestamps.fromJson(
              Map<String, dynamic>.from(messageData['statusTimestamps']))
          : MessageStatusTimestamps(
              sentAt: DateTime.fromMillisecondsSinceEpoch(
                  messageData['timestamp'] ?? 0));

      final now = DateTime.now();
      final updatedTimestamps = currentTimestamps.copyWith(
        deliveredAt: now,
      );

      // Update message status and timestamps
      await messageRef.update({
        'status': 'delivered',
        'statusTimestamps': updatedTimestamps.toJson(),
      });

      debugPrint('Individual message delivery confirmed: $messageId');
    } catch (e) {
      debugPrint('Error confirming individual message delivery: $e');
    }
  }

  /// Confirm delivery for group message
  Future<void> _confirmGroupMessageDelivery({
    required String groupId,
    required String messageId,
    required String memberId,
  }) async {
    try {
      final messageRef =
          _database.ref('groupChats/$groupId/messages/$messageId');
      final messageSnapshot = await messageRef.get();

      if (!messageSnapshot.exists) return;

      final messageData =
          Map<String, dynamic>.from(messageSnapshot.value as Map);

      // Get current member status
      final memberStatuses =
          Map<String, String>.from(messageData['memberStatuses'] ?? {});

      // Only update if member status is currently 'sent'
      if (memberStatuses[memberId] != 'sent') return;

      // Update member status to delivered
      memberStatuses[memberId] = 'delivered';

      // Update status timestamps
      GroupMessageStatusTimestamps? currentTimestamps;
      if (messageData['statusTimestamps'] != null) {
        currentTimestamps = GroupMessageStatusTimestamps.fromJson(
          Map<String, dynamic>.from(messageData['statusTimestamps']),
        );
      }

      final now = DateTime.now();
      final updatedMemberTimestamps = Map<String, MessageStatusTimestamps>.from(
          currentTimestamps?.memberTimestamps ?? {});

      final currentMemberTimestamps = updatedMemberTimestamps[memberId] ??
          MessageStatusTimestamps(
              sentAt: DateTime.fromMillisecondsSinceEpoch(
                  messageData['timestamp'] ?? 0));

      updatedMemberTimestamps[memberId] = currentMemberTimestamps.copyWith(
        deliveredAt: now,
      );

      final updatedStatusTimestamps = GroupMessageStatusTimestamps(
        memberTimestamps: updatedMemberTimestamps,
      );

      // Update message with new member status and timestamps
      await messageRef.update({
        'memberStatuses': memberStatuses,
        'statusTimestamps': updatedStatusTimestamps.toJson(),
      });

      debugPrint(
          'Group message delivery confirmed: $messageId for member: $memberId');
    } catch (e) {
      debugPrint('Error confirming group message delivery: $e');
    }
  }

  /// Send delivery acknowledgment back to sender
  Future<void> sendDeliveryAcknowledgment({
    required String senderId,
    required String messageId,
    required String chatRoomId,
    bool isGroup = false,
    String? groupId,
  }) async {
    try {
      final currentUser = _authService.getCurrentUser();
      if (currentUser?.phoneNumber == null) return;

      final myId = currentUser!.phoneNumber!;

      // Store delivery acknowledgment for sender to process
      final ackData = {
        'messageId': messageId,
        'chatRoomId': chatRoomId,
        'deliveredBy': myId,
        'deliveredAt': DateTime.now().millisecondsSinceEpoch,
        'isGroup': isGroup,
        if (groupId != null) 'groupId': groupId,
      };

      // Send acknowledgment to sender's delivery queue
      await _database.ref('users/$senderId/deliveryAcks').push().set(ackData);

      debugPrint('Delivery acknowledgment sent to sender: $senderId');
    } catch (e) {
      debugPrint('Error sending delivery acknowledgment: $e');
    }
  }

  /// Process delivery acknowledgments for sent messages
  Future<void> processDeliveryAcknowledgments() async {
    try {
      final currentUser = _authService.getCurrentUser();
      if (currentUser?.phoneNumber == null) return;

      final myId = currentUser!.phoneNumber!;
      final acksRef = _database.ref('users/$myId/deliveryAcks');

      final snapshot = await acksRef.get();
      if (!snapshot.exists) return;

      final acksData = Map<String, dynamic>.from(snapshot.value as Map);

      for (final entry in acksData.entries) {
        final ackId = entry.key;
        final ackData = Map<String, dynamic>.from(entry.value);

        try {
          await _processAcknowledgment(ackData);
          // Remove processed acknowledgment
          await acksRef.child(ackId).remove();
        } catch (e) {
          debugPrint('Error processing acknowledgment $ackId: $e');
        }
      }
    } catch (e) {
      debugPrint('Error processing delivery acknowledgments: $e');
    }
  }

  /// Process individual acknowledgment
  Future<void> _processAcknowledgment(Map<String, dynamic> ackData) async {
    final messageId = ackData['messageId'] as String;
    final chatRoomId = ackData['chatRoomId'] as String;
    final deliveredBy = ackData['deliveredBy'] as String;
    final deliveredAt = ackData['deliveredAt'] as int;
    final isGroup = ackData['isGroup'] as bool? ?? false;
    final groupId = ackData['groupId'] as String?;

    if (isGroup && groupId != null) {
      await _updateGroupMessageDeliveryStatus(
        groupId: groupId,
        messageId: messageId,
        memberId: deliveredBy,
        deliveredAt: DateTime.fromMillisecondsSinceEpoch(deliveredAt),
      );
    } else {
      await _updateIndividualMessageDeliveryStatus(
        chatRoomId: chatRoomId,
        messageId: messageId,
        deliveredAt: DateTime.fromMillisecondsSinceEpoch(deliveredAt),
      );
    }
  }

  /// Update individual message delivery status
  Future<void> _updateIndividualMessageDeliveryStatus({
    required String chatRoomId,
    required String messageId,
    required DateTime deliveredAt,
  }) async {
    try {
      final messageRef =
          _database.ref('chatRooms/$chatRoomId/messages/$messageId');
      final messageSnapshot = await messageRef.get();

      if (!messageSnapshot.exists) return;

      final messageData =
          Map<String, dynamic>.from(messageSnapshot.value as Map);
      final currentTimestamps = messageData['statusTimestamps'] != null
          ? MessageStatusTimestamps.fromJson(
              Map<String, dynamic>.from(messageData['statusTimestamps']))
          : MessageStatusTimestamps(
              sentAt: DateTime.fromMillisecondsSinceEpoch(
                  messageData['timestamp'] ?? 0));

      final updatedTimestamps = currentTimestamps.copyWith(
        deliveredAt: deliveredAt,
      );

      await messageRef.update({
        'status': 'delivered',
        'statusTimestamps': updatedTimestamps.toJson(),
      });

      debugPrint('Updated delivery status for message: $messageId');
    } catch (e) {
      debugPrint('Error updating individual message delivery status: $e');
    }
  }

  /// Update group message delivery status
  Future<void> _updateGroupMessageDeliveryStatus({
    required String groupId,
    required String messageId,
    required String memberId,
    required DateTime deliveredAt,
  }) async {
    try {
      final messageRef =
          _database.ref('groupChats/$groupId/messages/$messageId');
      final messageSnapshot = await messageRef.get();

      if (!messageSnapshot.exists) return;

      final messageData =
          Map<String, dynamic>.from(messageSnapshot.value as Map);

      // Get current member status to check if already delivered
      final memberStatuses =
          Map<String, String>.from(messageData['memberStatuses'] ?? {});

      // Only update if member status is not already 'delivered' or 'seen'
      if (memberStatuses[memberId] == 'delivered' ||
          memberStatuses[memberId] == 'seen') {
        debugPrint('Message already delivered for member: $memberId');
        return;
      }

      memberStatuses[memberId] = 'delivered';

      // Update timestamps
      GroupMessageStatusTimestamps? currentTimestamps;
      if (messageData['statusTimestamps'] != null) {
        currentTimestamps = GroupMessageStatusTimestamps.fromJson(
          Map<String, dynamic>.from(messageData['statusTimestamps']),
        );
      }

      final updatedMemberTimestamps = Map<String, MessageStatusTimestamps>.from(
          currentTimestamps?.memberTimestamps ?? {});

      final currentMemberTimestamps = updatedMemberTimestamps[memberId] ??
          MessageStatusTimestamps(
              sentAt: DateTime.fromMillisecondsSinceEpoch(
                  messageData['timestamp'] ?? 0));

      // Only update deliveredAt if it's null (not already set)
      if (currentMemberTimestamps.deliveredAt == null) {
        updatedMemberTimestamps[memberId] = currentMemberTimestamps.copyWith(
          deliveredAt: deliveredAt,
        );

        final updatedStatusTimestamps = GroupMessageStatusTimestamps(
          memberTimestamps: updatedMemberTimestamps,
        );

        await messageRef.update({
          'memberStatuses': memberStatuses,
          'statusTimestamps': updatedStatusTimestamps.toJson(),
        });

        debugPrint('Updated group message delivery status for: $memberId');
      } else {
        debugPrint('DeliveredAt timestamp already set for member: $memberId');
      }
    } catch (e) {
      debugPrint('Error updating group message delivery status: $e');
    }
  }

  /// Initialize delivery acknowledgment listener
  void initializeDeliveryAckListener() {
    final currentUser = _authService.getCurrentUser();
    if (currentUser?.phoneNumber == null) return;

    final myId = currentUser!.phoneNumber!;
    final acksRef = _database.ref('users/$myId/deliveryAcks');

    acksRef.onChildAdded.listen((event) {
      // Process new acknowledgments as they arrive
      processDeliveryAcknowledgments();
    });
  }
}
