import 'package:chattik/app_data/service/database_service.dart';
import 'dart:async';

import 'package:chattik/global_widgets/buttons/global_plus_button.dart';
import 'package:chattik/global_widgets/empty_flow/empty_icon_text.dart';
import 'package:chattik/global_widgets/shimmer/contact_tile_shimmer.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/service/local_chat_service.dart';
import 'package:chattik/screens/dashboard/chats/conversations/provider/filtered_conversations_provider.dart';
import 'package:chattik/screens/dashboard/chats/conversations/provider/chat_filter_provider.dart';
import 'package:chattik/screens/dashboard/chats/conversations/widgets/local_conversation_tile.dart';
import 'package:chattik/screens/dashboard/chats/conversations/widgets/conversation_tile.dart';
import 'package:chattik/screens/dashboard/chats/conversations/widgets/chat_filter_bar.dart';
import 'package:chattik/screens/dashboard/chats/conversations/service/conversation_service.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/local_database/local_database_helper.dart';
import 'package:chattik/screens/dashboard/chats/chat/provider/screenshot_protection_provider.dart';

import '../../../../app_data/resources/resource.dart';
import 'widgets/search_result_message_tile.dart';

// Define a base class for search results for better type safety
abstract class SearchResultMessageItem {
  final dynamic message;
  const SearchResultMessageItem(this.message);
}

class IndividualMessageSearchResult extends SearchResultMessageItem {
  final ContactUserModel contact;
  const IndividualMessageSearchResult(
      LocalMessageModel super.message, this.contact);
}

class GroupMessageSearchResult extends SearchResultMessageItem {
  final GroupChatModel groupModel;
  const GroupMessageSearchResult(
      LocalGroupMessageModel super.message, this.groupModel);
}

class ConversationScreen extends ConsumerStatefulWidget {
  const ConversationScreen({super.key});

  @override
  ConsumerState<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends ConsumerState<ConversationScreen> {
  StreamSubscription<void>? _syncAllChat;
  StreamSubscription<void>? _syncAllGroupChat;

  // Search state
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _chatResults = [];
  List<SearchResultMessageItem> _messageResults = [];
  bool _isLoadingSearch = false;
  Timer? _debounce;

  // Pagination state for conversations
  final ScrollController _conversationScrollController = ScrollController();
  bool _isLoadingMore = false;
  bool _hasMoreConversations = true;

  // Store reference to screenshot protection notifier for cleanup in dispose
  late ScreenshotProtectionNotifier _screenshotProtectionNotifier;

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) {
      if (mounted) {
        setState(() {
          _chatResults = [];
          _messageResults = [];
        });
      }
      return;
    }
    if (mounted) {
      setState(() {
        _isLoadingSearch = true;
      });
    }

    final myId = AuthService().getCurrentUser()?.phoneNumber;
    if (myId == null) {
      if (mounted) {
        setState(() {
          _isLoadingSearch = false;
        });
      }
      return;
    }

    final chatService = LocalChatService();
    final chats = await chatService.searchChats(query, myId);
    final messages = await chatService.searchMessages(query, myId);
    final groupMessages =
        await LocalGroupChatService.searchGroupMessages(query, myId);

    // Batch-fetch contacts for the other users in the conversation
    final contactIds = messages
        .map((msg) {
          // Get the contact ID of the other user (not the current user)
          return msg.senderId == myId ? msg.receiverId : msg.senderId;
        })
        .toSet()
        .toList();
    final contacts = await _batchGetContacts(contactIds);

    // Batch-fetch groups
    final groupIds = groupMessages.map((msg) => msg.groupId).toSet().toList();
    final groups = await _batchGetGroups(groupIds);

    final List<SearchResultMessageItem> consolidatedMessages = [];
    for (final msg in messages) {
      // Determine the other user's ID
      final otherUserId = msg.senderId == myId ? msg.receiverId : msg.senderId;
      final contact = contacts[otherUserId];
      if (contact != null) {
        consolidatedMessages.add(IndividualMessageSearchResult(msg, contact));
      }
    }
    for (final msg in groupMessages) {
      final group = groups[msg.groupId];
      if (group != null) {
        consolidatedMessages.add(GroupMessageSearchResult(msg, group));
      }
    }

    if (mounted) {
      setState(() {
        _chatResults = chats;
        _messageResults = consolidatedMessages;
        _isLoadingSearch = false;
      });
    }
  }

  // Batch get contacts
  Future<Map<String, ContactUserModel>> _batchGetContacts(
      List<String> userIds) async {
    if (userIds.isEmpty) return {};
    final Map<String, ContactUserModel> contacts = {};
    final userDocs = await FirebaseFirestore.instance
        .collection('Users')
        .where(FieldPath.documentId, whereIn: userIds)
        .get();
    for (final doc in userDocs.docs) {
      contacts[doc.id] =
          ContactUserModel.fromJson(json: doc.data(), identifier: doc.id);
    }
    return contacts;
  }

  // Scroll listener for conversation pagination
  void _onConversationScroll() {
    if (_conversationScrollController.position.pixels >=
            _conversationScrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        _hasMoreConversations &&
        !_isSearching) {
      _loadMoreConversations();
    }
  }

  // Load more conversations when scrolling to bottom
  Future<void> _loadMoreConversations() async {
    if (_isLoadingMore || !_hasMoreConversations) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final myId = AuthService().getCurrentUser()?.phoneNumber;
      if (myId == null) return;

      // Get current conversations to find the oldest timestamp
      final currentConversations =
          ref.read(filteredConversationsProvider(myId)).value;

      if (currentConversations == null || currentConversations.isEmpty) {
        setState(() {
          _hasMoreConversations = false;
          _isLoadingMore = false;
        });
        return;
      }

      // Get the oldest (last) conversation's timestamp
      final oldestTimestamp = currentConversations.last.timestamp;

      // Load more conversations from ConversationService
      final moreConversations =
          await ConversationService().loadMoreConversations(
        myId,
        beforeTimestamp: oldestTimestamp.millisecondsSinceEpoch,
        limit: 20,
      );

      if (moreConversations.isEmpty) {
        setState(() {
          _hasMoreConversations = false;
        });
      }

      // Note: The provider will automatically update with new data
      // through Firebase listeners, so we don't need to manually merge
    } catch (e) {
      AppLogger.instance.e('Error loading more conversations: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    }
  }

  // Batch get groups
  Future<Map<String, GroupChatModel>> _batchGetGroups(
      List<String> groupIds) async {
    if (groupIds.isEmpty) return {};
    final Map<String, GroupChatModel> groups = {};
    for (final groupId in groupIds) {
      final group = await _getGroupForMessage(groupId);
      groups[groupId] = group;
    }
    return groups;
  }

  // Helper to get group, containing the logic from the old FutureBuilder
  Future<GroupChatModel> _getGroupForMessage(String groupId) async {
    try {
      final groupSnap = await DatabaseService.instance.database
          .ref('groupChats/$groupId')
          .get();
      if (groupSnap.exists) {
        final groupData = Map<String, dynamic>.from(groupSnap.value as Map);
        final permissions =
            Map<String, dynamic>.from(groupData['permissions'] ?? {});
        final sharedSettings =
            Map<String, dynamic>.from(groupData['shareSettings'] ?? {});
        final membersData =
            Map<String, dynamic>.from(groupData['members'] ?? {});
        final customSettings = Map<String, dynamic>.from(
            membersData[AuthService().getCurrentUser()?.phoneNumber ?? '']
                    ?['customGroupSettings'] ??
                {});
        final List<ContactUserModel> members = [];
        final memberIds = membersData.keys.toList();
        final memberContacts = await _batchGetContacts(memberIds);
        members.addAll(memberContacts.values);

        return GroupChatModel(
          groupId: groupId,
          groupName: groupData['groupName'] ?? groupId,
          members: members,
          groupImage: null,
          groupAdmins: List<String>.from(groupData['groupAdmins'] ?? []),
          createdAt: Timestamp.fromDate(
              DateTime.tryParse(groupData['createdAt'] ?? '') ??
                  DateTime.now()),
          groupCover: null,
          groupDescription: groupData['groupDescription'],
          permissions: GroupPermissionsSettings.fromJson(permissions),
          sharedSettings: GroupSharedSettings.fromJson(sharedSettings),
          customSettings: CustomGroupSettings.fromJson(customSettings),
          notification: groupData['notification'] ?? '',
          groupCreator: groupData['groupCreator'],
        );
      }
    } catch (_) {}
    // Fallback to local DB (Drift)
    final db = LocalDatabaseHelper.database;
    final groupRow = await db.localGroupChatRoomsDao.getGroupById(groupId);
    if (groupRow != null) {
      final localGroup = LocalGroupChatRoomModel.fromDriftRow(groupRow);
      return localGroup.toRemote();
    }
    // Fallback minimal
    return GroupChatModel(
      groupId: groupId,
      groupName: groupId,
      members: [],
      groupImage: null,
      groupAdmins: [],
      createdAt: Timestamp.now(),
      groupCover: null,
      groupDescription: null,
      permissions: GroupPermissionsSettings(
        allowMessages: '',
        allowAudioCalls: '',
        allowVideoCalls: '',
        fileSharing: '',
        allowLinks: '',
        deleteSeenMessages: '',
        deleteUnSendMessages: '',
        messageDisappearing: '',
        clearMessageOnScreenOff: false,
        sendGroupInvitation: '',
      ),
      sharedSettings: GroupSharedSettings(
        screenShots: false,
        messageCopy: false,
        messageForwarding: false,
        messageSharing: false,
        messageExport: false,
        messageDeliveryStatus: false,
        saveMediaToGallery: false,
        clearMessageOffscreen: false,
      ),
      customSettings: CustomGroupSettings(
        wallpaper: '',
        fontSize: 14,
        muteVoiceCalls: false,
        muteVideoCalls: false,
        muteMessages: false,
      ),
      notification: '',
      groupCreator: null,
    );
  }

  @override
  void initState() {
    super.initState();

    // Add scroll listener for pagination
    _conversationScrollController.addListener(_onConversationScroll);

    // Capture screenshot protection notifier for use in dispose
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _screenshotProtectionNotifier =
            ref.read(screenshotProtectionProvider.notifier);
      }
    });

    // Enable scoped screenshot protection for the conversation logs screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(screenshotProtectionProvider.notifier).enterProtectedScreen(
              context: ScreenContext.conversationLogs,
              chatRoomId: '',
              isGroup: false,
            );
      }
    });

    final myId = AuthService().getCurrentUser()?.phoneNumber;
    if (myId != null) {
      // Initialize default filters with proper error handling
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          await ref.read(filtersInitializedProvider.future);
          print('Filters initialized successfully');
        } catch (e) {
          print('Error initializing filters: $e');
          // Even if initialization fails, default filters will be used
        }
      });

      // Sync individual chats
      _syncAllChat = LocalChatService().syncAllChatRooms(
        myId: myId,
        ref: ref,
      );

      // Sync group chats
      _syncAllGroupChat = LocalGroupChatService.syncAllGroupChats(
        myId: myId,
        ref: ref,
      );
    }
  }

  @override
  void dispose() {
    _syncAllChat?.cancel();
    _syncAllGroupChat?.cancel();
    _conversationScrollController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    // Disable screenshot protection when leaving the conversation logs screen
    // Use stored notifier instead of ref to avoid "Cannot use ref after disposed" error
    _screenshotProtectionNotifier.exitProtectedScreen(
      ScreenContext.conversationLogs,
    );
    super.dispose();
  }

  Widget _buildSearchResultsList(TextTheme textTheme) {
    final List<Widget> items = [];

    if (_chatResults.isNotEmpty) {
      items.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text(AppLocalizations.of(context)!.chats,
            style: textTheme.titleMedium),
      ));
      items.addAll(_chatResults.map((chat) => ListTile(
            leading: Icon(Icons.chat),
            title: Text(
                chat.contactNickname ?? AppLocalizations.of(context)!.unknown),
            subtitle: chat.messages.isNotEmpty
                ? Text(chat.messages.last.message)
                : null,
            onTap: () {
              // TODO: Navigate to chat
            },
          )));
    }

    if (_messageResults.isNotEmpty) {
      items.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text(AppLocalizations.of(context)!.messages,
            style: textTheme.titleMedium),
      ));
      items.addAll(_messageResults.map((msg) {
        if (msg is IndividualMessageSearchResult) {
          return SearchResultIndividualMessageTile(
            message: msg.message as LocalMessageModel,
            contact: msg.contact,
          );
        } else if (msg is GroupMessageSearchResult) {
          return SearchResultGroupMessageTile(
            message: msg.message as LocalGroupMessageModel,
            groupModel: msg.groupModel,
          );
        } else {
          return SizedBox.shrink();
        }
      }));
    }

    if (_chatResults.isEmpty && _messageResults.isEmpty) {
      items.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 32.0),
        child:
            Center(child: Text(AppLocalizations.of(context)!.noResultsFound)),
      ));
    }
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) => items[index],
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final myId = AuthService().getCurrentUser()!.phoneNumber!;

    // Use filtered conversations instead of the original provider
    final filteredConversationsAsync =
        ref.watch(filteredConversationsProvider(myId));

    // Also watch filtered local conversations as fallback (with filters applied)
    final filteredLocalConversationsAsync =
        ref.watch(filteredLocalConversationsProvider(myId));

    // Log conversation screen state for debugging
    AppLogger.instance.d(
        '[ConversationScreen] Android Debug - filteredConversationsAsync state: ${filteredConversationsAsync.runtimeType}');
    filteredConversationsAsync.when(
      data: (data) => AppLogger.instance.d(
          '[ConversationScreen] Android Debug - Received ${data.length} filtered conversations'),
      loading: () => AppLogger.instance
          .d('[ConversationScreen] Android Debug - Loading conversations'),
      error: (e, s) => AppLogger.instance.e(
          '[ConversationScreen] Android Debug - Error loading conversations',
          e,
          s),
    );

    return Scaffold(
        appBar: AppBar(
          title: _isSearching
              ? TextField(
                  controller: _searchController,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.searchChatsMessages,
                    border: InputBorder.none,
                  ),
                  style: textTheme.bodyMedium?.copyWith(fontSize: 18.sp),
                  onChanged: (value) {
                    if (_debounce?.isActive ?? false) _debounce!.cancel();
                    _debounce = Timer(const Duration(milliseconds: 300), () {
                      _performSearch(value);
                    });
                  },
                )
              : Text(
                  AppLocalizations.of(context)!.chats,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 20.sp,
                  ),
                ),
          actions: [
            IconButton(
              icon: Icon(_isSearching ? Icons.close : Icons.search),
              onPressed: () {
                setState(() {
                  if (_isSearching) {
                    _isSearching = false;
                    _searchController.clear();
                    _chatResults = [];
                    _messageResults = [];
                  } else {
                    _isSearching = true;
                  }
                });
              },
            ),
          ],
        ),
        body: Stack(children: [
          Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: _isSearching
                  ? _isLoadingSearch
                      ? Center(child: CircularProgressIndicator())
                      : (_searchController.text.isEmpty
                          ? Center(
                              child: Text(AppLocalizations.of(context)!
                                  .typeToSearchChatsOrMessages))
                          : _buildSearchResultsList(textTheme))
                  : Column(
                      children: [
                        SizedBox(
                          height: 10.h,
                        ),

                        // Chat Filter Bar - Replace the old filter buttons
                        const ChatFilterBar(),

                        filteredConversationsAsync.when(
                          data: (conversationsList) {
                            // If Firebase data is available and not empty, use it
                            if (conversationsList.isNotEmpty) {
                              return Expanded(
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: ListView.builder(
                                        controller:
                                            _conversationScrollController,
                                        padding: EdgeInsets.symmetric(
                                            vertical: 30.h),
                                        itemCount: conversationsList.length +
                                            (_isLoadingMore ? 1 : 0),
                                        itemBuilder: (context, index) {
                                          if (index ==
                                              conversationsList.length) {
                                            // Loading indicator at the end
                                            return Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 16.h),
                                              child: Center(
                                                child:
                                                    CircularProgressIndicator(),
                                              ),
                                            );
                                          }
                                          return ConversationTile(
                                              conversation:
                                                  conversationsList[index]);
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            // If Firebase data is empty, treat it as an intentional empty
                            // result for the selected filter and show the empty-state UI.
                            // We only use local DB as a fallback when the Firebase stream
                            // itself is loading or errored while offline (handled below).
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(height: 200.h),
                                EmptyIconText(
                                  icon: R.images.emptyConversationIcon,
                                  text: AppLocalizations.of(context)!
                                      .noChatsFound,
                                ),
                              ],
                            );
                          },
                          loading: () {
                            // Local-first approach: ALWAYS show local data while Firebase loads
                            // This provides instant feedback to users regardless of network status
                            // Now with filters applied!
                            return filteredLocalConversationsAsync.when(
                              data: (localConversations) {
                                if (localConversations.isEmpty) {
                                  // Show shimmer only if no local data available
                                  return Padding(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 30.h),
                                    child: ContactTileShimmer(),
                                  );
                                }
                                // Show local conversations immediately with subtle refresh indicator
                                return Expanded(
                                  child: Column(
                                    children: [
                                      // Subtle loading indicator at top
                                      SizedBox(
                                        height: 2.h,
                                        child: LinearProgressIndicator(
                                          backgroundColor: Colors.transparent,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            Theme.of(context)
                                                .colorScheme
                                                .primary
                                                .withOpacity(0.5),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: ListView.builder(
                                          controller:
                                              _conversationScrollController,
                                          padding: EdgeInsets.symmetric(
                                              vertical: 30.h),
                                          itemCount: localConversations.length,
                                          itemBuilder: (context, index) =>
                                              LocalConversationTile(
                                                  conversation:
                                                      localConversations[
                                                          index]),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              loading: () => Padding(
                                padding: EdgeInsets.symmetric(vertical: 30.h),
                                child: ContactTileShimmer(),
                              ),
                              error: (e, _) => Padding(
                                padding: EdgeInsets.symmetric(vertical: 30.h),
                                child: ContactTileShimmer(),
                              ),
                            );
                          },
                          error: (e, _) {
                            // Local-first approach: Show local data on error too
                            // Now with filters applied!
                            return filteredLocalConversationsAsync.when(
                              data: (localConversations) {
                                if (localConversations.isEmpty) {
                                  return Center(
                                      child: Text(
                                          AppLocalizations.of(context)!
                                              .errorLoadingConversations,
                                          style: textTheme.bodyMedium
                                              ?.copyWith(fontSize: 16.sp)));
                                }
                                return Expanded(
                                  child: ListView.builder(
                                    controller: _conversationScrollController,
                                    padding:
                                        EdgeInsets.symmetric(vertical: 30.h),
                                    itemCount: localConversations.length,
                                    itemBuilder: (context, index) =>
                                        LocalConversationTile(
                                            conversation:
                                                localConversations[index]),
                                  ),
                                );
                              },
                              loading: () => Padding(
                                padding: EdgeInsets.symmetric(vertical: 30.h),
                                child: ContactTileShimmer(),
                              ),
                              error: (e, _) => Center(
                                  child: Text(
                                      AppLocalizations.of(context)!
                                          .errorLoadingConversations,
                                      style: textTheme.bodyMedium
                                          ?.copyWith(fontSize: 16.sp))),
                            );
                          },
                        )
                      ],
                    )),
          GlobalPlusButton(),
        ]));
  }
}
