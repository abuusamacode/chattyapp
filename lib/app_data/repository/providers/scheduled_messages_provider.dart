import 'package:chattik/app_data/service/scheduled_message/scheduled_message_service.dart';
import 'package:chattik/models/scheduled_message_model.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final scheduledMessageServiceProvider =
    Provider<ScheduledMessageService>((ref) {
  return ScheduledMessageService.instance;
});

/// Get all pending scheduled messages for the current user
final userScheduledMessagesProvider =
    StreamProvider.autoDispose<List<ScheduledMessageModel>>((ref) {
  final authService = AuthService();
  final user = authService.getCurrentUser();

  if (user == null || user.phoneNumber == null) {
    return Stream.value([]);
  }

  final service = ref.watch(scheduledMessageServiceProvider);
  return service.getScheduledMessages(user.phoneNumber!);
});

/// Get scheduled messages for a specific chat (individual or group)
final chatScheduledMessagesProvider =
    StreamProvider.family<List<ScheduledMessageModel>, String>(
        (ref, chatRoomId) {
  final authService = AuthService();
  final user = authService.getCurrentUser();

  if (user == null || user.phoneNumber == null) {
    return Stream.value([]);
  }

  final service = ref.watch(scheduledMessageServiceProvider);
  return service.getScheduledMessagesForChat(
    senderId: user.phoneNumber!,
    chatRoomId: chatRoomId,
  );
});

/// Get a single scheduled message by ID
final scheduledMessageByIdProvider =
    FutureProvider.family<ScheduledMessageModel?, String>((ref, messageId) {
  final service = ref.watch(scheduledMessageServiceProvider);
  return service.getScheduledMessage(messageId);
});
