import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/typing_indicator_model.dart';
import '../service/typing/typing_indicator_service.dart';

/// Provider for the TypingIndicatorService singleton
final typingIndicatorServiceProvider = Provider<TypingIndicatorService>((ref) {
  return TypingIndicatorService();
});

/// Stream provider for typing status in individual (1-on-1) chats
///
/// Usage:
/// ```dart
/// final isTyping = ref.watch(typingStatusProvider(chatRoomId));
/// isTyping.when(
///   data: (typing) => typing ? showIndicator() : hideIndicator(),
///   loading: () => hideIndicator(),
///   error: (_, __) => hideIndicator(),
/// );
/// ```
final typingStatusProvider =
    StreamProvider.family<bool, String>((ref, chatId) {
  final service = ref.watch(typingIndicatorServiceProvider);
  return service.streamTypingStatus(chatId);
});

/// Stream provider for typing users in group chats
///
/// Returns a list of [TypingUser] objects for users currently typing.
///
/// Usage:
/// ```dart
/// final typingUsers = ref.watch(groupTypingUsersProvider(groupId));
/// typingUsers.when(
///   data: (users) {
///     if (users.isEmpty) return normalSubtitle();
///     return TypingIndicatorService.formatGroupTypingText(users);
///   },
///   ...
/// );
/// ```
final groupTypingUsersProvider =
    StreamProvider.family<List<TypingUser>, String>((ref, groupId) {
  final service = ref.watch(typingIndicatorServiceProvider);
  return service.streamGroupTypingStatus(groupId);
});

/// Provider for formatted group typing text
///
/// Converts the list of typing users into a display string like:
/// - "John is typing..."
/// - "John, Jane are typing..."
/// - "3 users are typing..."
final groupTypingTextProvider =
    Provider.family<String, List<TypingUser>>((ref, users) {
  return TypingIndicatorService.formatGroupTypingText(users);
});
