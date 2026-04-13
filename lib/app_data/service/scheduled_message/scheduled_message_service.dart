import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/models/scheduled_message_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ScheduledMessageService {
  static final ScheduledMessageService _instance =
      ScheduledMessageService._internal();
  factory ScheduledMessageService() => _instance;
  ScheduledMessageService._internal();

  static ScheduledMessageService get instance => _instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'scheduledMessages';

  /// Schedule a message to be sent at a future time
  ///
  /// [messageId] - Unique identifier for the message (from RTDB push key)
  /// [scheduledTime] - When to send the message (must be in future)
  /// [chatType] - Whether this is an individual or group chat
  /// [chatRoomId] - Chat room ID (for individual) or group ID (for groups)
  /// [senderId] - Phone number of sender
  /// [receiverId] - Phone number of receiver (individual chats only)
  /// [messageData] - Pre-encrypted message payload ready to be written to RTDB
  Future<bool> scheduleMessage({
    required String messageId,
    required DateTime scheduledTime,
    required ChatType chatType,
    required String chatRoomId,
    required String senderId,
    String? receiverId,
    required Map<String, dynamic> messageData,
  }) async {
    try {
      // Validation
      if (scheduledTime.isBefore(DateTime.now())) {
        AppLogger.instance.w('Cannot schedule message in the past');
        return false;
      }

      final maxScheduleTime = DateTime.now().add(const Duration(days: 7));
      if (scheduledTime.isAfter(maxScheduleTime)) {
        AppLogger.instance.w('Cannot schedule message more than 7 days ahead');
        return false;
      }

      if (chatType == ChatType.individual && receiverId == null) {
        AppLogger.instance.w('receiverId required for individual chats');
        return false;
      }

      final scheduledMessage = ScheduledMessageModel(
        messageId: messageId,
        scheduledTime: scheduledTime,
        status: ScheduledMessageStatus.pending,
        createdAt: DateTime.now(),
        chatType: chatType,
        chatRoomId: chatRoomId,
        senderId: senderId,
        receiverId: receiverId,
        messageData: messageData,
        attemptCount: 0,
      );

      await _firestore
          .collection(_collectionName)
          .doc(messageId)
          .set(scheduledMessage.toJson());

      AppLogger.instance.i('Message scheduled successfully: $messageId');
      return true;
    } catch (e, stackTrace) {
      AppLogger.instance.e('Failed to schedule message', e, stackTrace);
      return false;
    }
  }

  /// Cancel a scheduled message before it's sent
  Future<bool> cancelScheduledMessage(String messageId) async {
    try {
      final docRef = _firestore.collection(_collectionName).doc(messageId);
      final doc = await docRef.get();

      if (!doc.exists) {
        AppLogger.instance.w('Scheduled message not found: $messageId');
        return false;
      }

      final message = ScheduledMessageModel.fromJson(doc.data()!);

      if (message.status != ScheduledMessageStatus.pending) {
        AppLogger.instance
            .w('Cannot cancel message with status: ${message.status}');
        return false;
      }

      await docRef.update({
        'status': ScheduledMessageStatus.cancelled.toShortString(),
      });

      AppLogger.instance.i('Message cancelled successfully: $messageId');
      return true;
    } catch (e, stackTrace) {
      AppLogger.instance.e('Failed to cancel message', e, stackTrace);
      return false;
    }
  }

  /// Get all scheduled messages for a user
  Stream<List<ScheduledMessageModel>> getScheduledMessages(String senderId) {
    return _firestore
        .collection(_collectionName)
        .where('senderId', isEqualTo: senderId)
        .where('status',
            isEqualTo: ScheduledMessageStatus.pending.toShortString())
        .orderBy('scheduledTime', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ScheduledMessageModel.fromJson(doc.data()))
          .toList();
    });
  }

  /// Get scheduled messages for a specific chat
  Stream<List<ScheduledMessageModel>> getScheduledMessagesForChat({
    required String senderId,
    required String chatRoomId,
  }) {
    return _firestore
        .collection(_collectionName)
        .where('senderId', isEqualTo: senderId)
        .where('chatRoomId', isEqualTo: chatRoomId)
        .where('status',
            isEqualTo: ScheduledMessageStatus.pending.toShortString())
        .orderBy('scheduledTime', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ScheduledMessageModel.fromJson(doc.data()))
          .toList();
    });
  }

  /// Get a single scheduled message by ID
  Future<ScheduledMessageModel?> getScheduledMessage(String messageId) async {
    try {
      final doc =
          await _firestore.collection(_collectionName).doc(messageId).get();

      if (!doc.exists) {
        return null;
      }

      return ScheduledMessageModel.fromJson(doc.data()!);
    } catch (e, stackTrace) {
      AppLogger.instance.e('Failed to get scheduled message', e, stackTrace);
      return null;
    }
  }
}
