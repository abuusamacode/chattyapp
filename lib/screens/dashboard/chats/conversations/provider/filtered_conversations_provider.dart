import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/screens/dashboard/chats/conversations/provider/conversation_stream_provider.dart';
import 'package:chattik/screens/dashboard/chats/conversations/provider/chat_filter_provider.dart';
import 'package:chattik/screens/dashboard/chats/conversations/provider/local_conversation_provider.dart';
import 'package:chattik/screens/dashboard/chats/conversations/model/chat_filter_model.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/core/logging/app_logger.dart';

// Provider that applies the selected filter to conversations with auto-refresh
final filteredConversationsProvider = Provider.family
    .autoDispose<AsyncValue<List<ConversationItem>>, String>((ref, myId) {
  final logger = AppLogger.instance;
  final conversationsAsync =
      ref.watch(combinedConversationStreamProvider(myId));
  final currentFilter = ref.watch(currentChatFilterProvider);
  final archiveFilter = ref.watch(archiveFilterProvider);

  // Watch the filter notifier to automatically refresh when filters change
  ref.watch(chatFilterNotifierProvider);

  logger.d(
      '[filteredConversationsProvider] Android Debug - myId: $myId, AsyncValue state: ${conversationsAsync.runtimeType}');

  // Log the different states
  conversationsAsync.when(
    data: (data) => logger.d(
        '[filteredConversationsProvider] Android Debug - DATA state with ${data.length} conversations'),
    loading: () => logger
        .d('[filteredConversationsProvider] Android Debug - LOADING state'),
    error: (e, s) => logger.e(
        '[filteredConversationsProvider] Android Debug - ERROR state', e, s),
  );

  // Use whenData to transform the AsyncValue without double-wrapping
  return conversationsAsync.whenData((conversations) {
    logger.d(
        '[filteredConversationsProvider] Android Debug - Processing ${conversations.length} conversations with filter: ${currentFilter.type}');

    final filteredConversations = conversations.where((conversationItem) {
      return _shouldIncludeConversation(
          conversationItem, currentFilter, archiveFilter);
    }).toList();

    // Sort the filtered list: pinned first, then by timestamp
    filteredConversations.sort((a, b) {
      final pinCmp = (b.isPinned ? 1 : 0).compareTo(a.isPinned ? 1 : 0);
      if (pinCmp != 0) return pinCmp;
      return b.timestamp.compareTo(a.timestamp);
    });

    logger.d(
        '[filteredConversationsProvider] Android Debug - Filtered result: ${filteredConversations.length} conversations');
    return filteredConversations;
  });
});

// Helper function to determine if a conversation should be included in the filter
bool _shouldIncludeConversation(ConversationItem conversationItem,
    ChatFilterModel filter, ChatFilterModel? archiveFilter) {
  // First, check if this conversation is archived
  final isArchived = _isConversationArchived(conversationItem, archiveFilter);

  switch (filter.type) {
    case ChatFilterType.all:
      // "All" filter excludes archived chats (like WhatsApp)
      return !isArchived;

    case ChatFilterType.archived:
      // "Archived" filter only shows archived chats
      return isArchived;

    case ChatFilterType.unread:
      // Unread filter excludes archived chats and shows only unread
      if (isArchived) return false;

      final isRegularConversation = conversationItem is RegularConversationItem;
      final isGroupConversation = conversationItem is GroupConversationItem;

      if (isRegularConversation) {
        final regularConv = (conversationItem).conversation;
        return regularConv.status != "read";
      } else if (isGroupConversation) {
        final groupConv = (conversationItem).groupConversation;
        return groupConv.status != "read";
      }
      return false;

    case ChatFilterType.groups:
      // Groups filter excludes archived chats and shows only groups
      if (isArchived) return false;
      return conversationItem is GroupConversationItem;

    case ChatFilterType.broadcast:
      // Broadcast filter excludes archived chats
      if (isArchived) return false;
      return false; // Placeholder for broadcast implementation

    case ChatFilterType.custom:
      // Custom filters can include archived chats if specifically added
      final isRegularConversation = conversationItem is RegularConversationItem;
      final isGroupConversation = conversationItem is GroupConversationItem;

      if (isRegularConversation) {
        final regularConv = (conversationItem).conversation;
        final chatRoomId = regularConv.chatRoomId;
        final contactId = regularConv.contactDetail.phone.completePhoneNo;

        return filter.includedChatIds.contains(chatRoomId) ||
            filter.includedContactIds.contains(contactId);
      } else if (isGroupConversation) {
        final groupConv = (conversationItem).groupConversation;
        final groupId = groupConv.groupId;

        return filter.includedChatIds.contains(groupId) ||
            filter.includedGroupIds.contains(groupId);
      }
      return false;
  }
}

// Helper function to check if a conversation is archived
bool _isConversationArchived(
    ConversationItem conversationItem, ChatFilterModel? archiveFilter) {
  if (archiveFilter == null) return false;

  final isRegularConversation = conversationItem is RegularConversationItem;
  final isGroupConversation = conversationItem is GroupConversationItem;

  if (isRegularConversation) {
    final regularConv = (conversationItem).conversation;
    final chatRoomId = regularConv.chatRoomId;
    return archiveFilter.includedChatIds.contains(chatRoomId);
  } else if (isGroupConversation) {
    final groupConv = (conversationItem).groupConversation;
    final groupId = groupConv.groupId;
    return archiveFilter.includedChatIds.contains(groupId);
  }

  return false;
}

// Provider for getting conversation count for each filter
final filterConversationCountProvider =
    Provider.family<int, ChatFilterModel>((ref, filter) {
  final myId = ref.watch(authServiceProvider).getCurrentUser()?.phoneNumber;
  if (myId == null) return 0;

  final conversationsAsync =
      ref.watch(combinedConversationStreamProvider(myId));
  final archiveFilter = ref.watch(archiveFilterProvider);

  return conversationsAsync.when(
    data: (conversations) {
      return conversations.where((conversationItem) {
        return _shouldIncludeConversation(
            conversationItem, filter, archiveFilter);
      }).length;
    },
    loading: () => 0,
    error: (_, __) => 0,
  );
});

// Provider for auth service
final authServiceProvider = Provider((ref) {
  return AuthService();
});

// Helper function to check if a local conversation should be included in filter
bool _shouldIncludeLocalConversation(LocalConversationItem item,
    ChatFilterModel filter, ChatFilterModel? archiveFilter) {
  // First, check if this conversation is archived
  // For local conversations, we need to check against archive filter's included chat IDs
  final isArchived =
      archiveFilter?.includedChatIds.contains(item.chatRoomId) ?? false;

  switch (filter.type) {
    case ChatFilterType.all:
      // "All" filter excludes archived chats (like WhatsApp)
      return !isArchived;

    case ChatFilterType.archived:
      // "Archived" filter only shows archived chats
      return isArchived;

    case ChatFilterType.unread:
      // Unread filter excludes archived chats and shows only unread
      if (isArchived) return false;
      return item.status == 'unread';

    case ChatFilterType.groups:
      // Groups filter excludes archived chats and shows only groups
      if (isArchived) return false;
      return item.isGroup;

    case ChatFilterType.broadcast:
      // Broadcast filter excludes archived chats
      if (isArchived) return false;
      return false; // Placeholder for broadcast implementation

    case ChatFilterType.custom:
      // Custom filters can include archived chats if specifically added
      return filter.includedChatIds.contains(item.chatRoomId) ||
          filter.includedContactIds.contains(item.contactId) ||
          filter.includedGroupIds.contains(item.contactId);
  }
}

// Provider to get the archive filter
final archiveFilterProvider = Provider<ChatFilterModel?>((ref) {
  final filtersAsync = ref.watch(chatFiltersStreamProvider);

  return filtersAsync.when(
    data: (filters) {
      return filters.firstWhere(
        (filter) =>
            filter.id == 'archive_filter' ||
            filter.type == ChatFilterType.archived,
        orElse: () => ChatFilterModel(
          id: 'archive_filter',
          name: 'Archived',
          type: ChatFilterType.archived,
          createdAt: DateTime.now(),
          isDefault: true,
          orderIndex: 3,
        ),
      );
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

// Provider that applies the selected filter to local conversations (offline fallback)
final filteredLocalConversationsProvider = Provider.family
    .autoDispose<AsyncValue<List<LocalConversationItem>>, String>((ref, myId) {
  final localConversationsAsync =
      ref.watch(localCombinedConversationListProvider(myId));
  final currentFilter = ref.watch(currentChatFilterProvider);
  final archiveFilter = ref.watch(archiveFilterProvider);

  // Watch the filter notifier to automatically refresh when filters change
  ref.watch(chatFilterNotifierProvider);

  // Use whenData to transform the AsyncValue without double-wrapping
  return localConversationsAsync.whenData((conversations) {
    final filteredConversations = conversations.where((item) {
      return _shouldIncludeLocalConversation(
          item, currentFilter, archiveFilter);
    }).toList();

    // Sort the filtered list: pinned first, then by timestamp
    filteredConversations.sort((a, b) {
      final pinCmp = (b.isPinned ? 1 : 0).compareTo(a.isPinned ? 1 : 0);
      if (pinCmp != 0) return pinCmp;
      return b.timestamp.compareTo(a.timestamp);
    });

    return filteredConversations;
  });
});
