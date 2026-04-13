import 'package:chattik/screens/dashboard/chats/conversations/model/conversation_model.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_conversation_model.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';
import '../service/conversation_service.dart';
import 'package:chattik/core/logging/app_logger.dart';

// Firebase conversation providers (for sync)
final conversationStreamProvider =
    StreamProvider.family<List<ConversationModel>, String>((ref, userId) {
  return ConversationService().streamUserConversations(userId);
});

final groupConversationStreamProvider =
    StreamProvider.family<List<GroupConversationModel>, String>((ref, userId) {
  return GroupChatService().streamUserGroupConversations(userId);
});

// Base class for combined conversation items
abstract class ConversationItem {
  DateTime get timestamp;
  bool get isPinned;
  bool get muteChat;
  String get lastMessage;
  int get unreadMessageCount;
  bool get isFromMe;
}

// Wrapper for regular conversations
class RegularConversationItem extends ConversationItem {
  final ConversationModel conversation;

  RegularConversationItem(this.conversation);

  @override
  DateTime get timestamp => conversation.timestamp;
  @override
  bool get isPinned => conversation.isPinned;
  @override
  bool get muteChat => conversation.muteChat;
  @override
  String get lastMessage => conversation.lastMessage;
  @override
  int get unreadMessageCount => conversation.unreadMessageCount;
  @override
  bool get isFromMe => conversation.isFromMe;
}

// Wrapper for group conversations
class GroupConversationItem extends ConversationItem {
  final GroupConversationModel groupConversation;

  GroupConversationItem(this.groupConversation);

  @override
  DateTime get timestamp =>
      groupConversation.lastMessageTime ??
      DateTime.fromMillisecondsSinceEpoch(0);
  @override
  bool get isPinned => groupConversation.isPinned;
  @override
  bool get muteChat => groupConversation.muteChat;
  @override
  String get lastMessage => groupConversation.lastMessage ?? '';
  @override
  int get unreadMessageCount => groupConversation.unreadMessageCount;
  @override
  bool get isFromMe => groupConversation.isFromMe;
}

// Combined stream provider that merges both conversation types
final combinedConversationStreamProvider =
    StreamProvider.family<List<ConversationItem>, String>((ref, userId) {
  final logger = AppLogger.instance;
  final conversationStream =
      ConversationService().streamUserConversations(userId);
  final groupConversationStream =
      GroupChatService().streamUserGroupConversations(userId);

  return Rx.combineLatest2(
    conversationStream,
    groupConversationStream,
    (List<ConversationModel> conversations,
        List<GroupConversationModel> groupConversations) {
      logger.d(
          '[combinedConversationStreamProvider] Android Debug - userId: $userId, regular: ${conversations.length}, groups: ${groupConversations.length}');

      final List<ConversationItem> combinedList = [];

      // Add regular conversations
      for (final conversation in conversations) {
        combinedList.add(RegularConversationItem(conversation));
      }

      // Add group conversations
      for (final groupConversation in groupConversations) {
        combinedList.add(GroupConversationItem(groupConversation));
      }

      logger.d(
          '[combinedConversationStreamProvider] Android Debug - Combined total: ${combinedList.length}');
      return combinedList;
    },
  ).handleError((error, stackTrace) {
    logger.e(
        '[combinedConversationStreamProvider] Android Debug - Stream error for user $userId',
        error,
        stackTrace);
    throw error;
  });
});
