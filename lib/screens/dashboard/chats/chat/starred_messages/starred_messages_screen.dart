import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/chat_bubbles/helper/media_bubble.dart';
import 'package:chattik/screens/dashboard/chats/chat/chat_screen.dart';
import 'package:chattik/screens/drawer/manage_groups/screens/group_chat_screen.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../model/base_message.dart';
import '../service/message_starring_service.dart';
import '../../../../drawer/manage_groups/model/group_message_model.dart';

/// Screen to view all starred messages across all chats
class StarredMessagesScreen extends StatefulWidget {
  const StarredMessagesScreen({super.key});

  @override
  State<StarredMessagesScreen> createState() => _StarredMessagesScreenState();
}

class _StarredMessagesScreenState extends State<StarredMessagesScreen> {
  final MessageStarringService _starringService = MessageStarringService();
  List<Map<String, dynamic>> _starredMessages = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStarredMessages();
  }

  Future<void> _loadStarredMessages() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final messages = await _starringService.getAllStarredMessages();

      setState(() {
        _starredMessages = messages;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _unstarMessage(Map<String, dynamic> starredData) async {
    try {
      final message = starredData['message'] as BaseMessage;
      final chatRoomId = starredData['chatRoomId'] as String;
      final isGroup = starredData['isGroup'] as bool;

      await _starringService.starMessage(
        chatRoomId: chatRoomId,
        messageId: message.messageId,
        isStarred: false,
        isGroup: isGroup,
      );

      // CRITICAL FIX: Reload starred messages to ensure UI is in sync
      await _loadStarredMessages();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.messageUnstarred),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.errorUnstarringMessage),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// Navigate to the original message in the chat room
  Future<void> _navigateToOriginalMessage(
    BaseMessage message,
    String chatRoomId,
    bool isGroup,
  ) async {
    try {
      if (isGroup) {
        // Navigate to group chat
        final groupModel = await GroupChatService().getGroupById(chatRoomId);
        if (groupModel != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GroupChatScreen(groupModel: groupModel),
            ),
          );
          // TODO: Add scrollToMessage support for GroupChatScreen
        } else {
          CustomSnackBar(context).show(
            message: AppLocalizations.of(context)!.groupChatNotFoundLocally,
            isError: true,
          );
        }
      } else {
        // Navigate to individual chat with message ID for scrolling
        final contactId = chatRoomId.split('_').firstWhere(
              (id) => id != AuthService().getCurrentUser()?.phoneNumber,
              orElse: () => chatRoomId.split('_').first,
            );

        try {
          final contact = await AuthService().getContactDetails(contactId);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatScreen(
                contactDetail: contact,
                initialMessageId: message.messageId,
              ),
            ),
          );
        } catch (e) {
          CustomSnackBar(context).show(
            message: AppLocalizations.of(context)!.contactNotFound,
            isError: true,
          );
        }
      }
    } catch (e) {
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.errorNavigatingToChat,
        isError: true,
      );
    }
  }

  void _showUnstarDialog(Map<String, dynamic> starredData) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.unstarMessage),
        content: Text(
            AppLocalizations.of(context)!.areYouSureYouWantToUnstarThisMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _unstarMessage(starredData);
            },
            child: Text(AppLocalizations.of(context)!.unstar),
          ),
        ],
      ),
    );
  }

  // Removed unused _getChatRoomId; we now use chatRoomId provided by starred data

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          color: colorScheme.primary,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.starredMessages,
              style: textTheme.titleLarge,
            ),
            if (_starredMessages.isNotEmpty)
              Text(
                '${_starredMessages.length} message${_starredMessages.length == 1 ? '' : 's'}',
                style: textTheme.bodySmall?.copyWith(),
              ),
          ],
        ),
        actions: [
          if (_starredMessages.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'unstar_all') {
                  _showUnstarAllDialog();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'unstar_all',
                  child: Row(
                    children: [
                      Icon(Icons.star_border, color: colorScheme.primary),
                      SizedBox(width: 8),
                      Text(AppLocalizations.of(context)!.unstarAll),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64.sp,
              color: Theme.of(context).colorScheme.error,
            ),
            SizedBox(height: 16.h),
            Text(
              AppLocalizations.of(context)!.errorLoadingStarredMessages,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: 8.h),
            Text(
              _error!,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: _loadStarredMessages,
              child: Text(AppLocalizations.of(context)!.retry),
            ),
          ],
        ),
      );
    }

    if (_starredMessages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.star_border,
              size: 64.sp,
              color: Theme.of(context).colorScheme.tertiaryFixedDim,
            ),
            SizedBox(height: 16.h),
            Text(
              AppLocalizations.of(context)!.noStarredMessages,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.tertiaryFixedDim),
            ),
            SizedBox(height: 8.h),
            Text(
              AppLocalizations.of(context)!
                  .longPressOnAMessageAndSelectStarToSaveItHere,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.tertiaryFixedDim,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.all(16.w),
      itemCount: _starredMessages.length,
      separatorBuilder: (context, index) => SizedBox(height: 16.h),
      itemBuilder: (context, index) {
        final messageData = _starredMessages[index];
        final message = messageData['message'] as BaseMessage;
        return _buildStarredMessageItem(message, messageData);
      },
    );
  }

  Widget _buildStarredMessageItem(
      BaseMessage message, Map<String, dynamic> messageData) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isMyMessage = _isMyMessage(message);
    final isGroup = message is GroupMessageModel;
    final chatRoomId = messageData['chatRoomId'] as String;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(
          color: colorScheme.primary.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with star icon and timestamp
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: colorScheme.primary.withOpacity(0.05),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12.r),
                topRight: Radius.circular(12.r),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.star,
                  color: colorScheme.primary,
                  size: 16.sp,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${AppLocalizations.of(context)!.starred} ${_formatTimestamp(DateTime.fromMillisecondsSinceEpoch(messageData['starredAt']))}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (isGroup) ...[
                        SizedBox(height: 2.h),
                        Text(
                          '${AppLocalizations.of(context)!.fromGroup} ${_getGroupName(message)}',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.6),
                            fontSize: 10.sp,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _showUnstarDialog(messageData),
                  icon: Icon(
                    Icons.close,
                    color: colorScheme.onSurface.withOpacity(0.6),
                    size: 18.sp,
                  ),
                  constraints: BoxConstraints.tightFor(
                    width: 32.w,
                    height: 32.h,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),

          // Message content - make tappable to navigate to original message
          InkWell(
            onTap: () =>
                _navigateToOriginalMessage(message, chatRoomId, isGroup),
            child: Padding(
              padding: EdgeInsets.all(12.w),
              child: _buildMessageContent(
                message,
                isMyMessage,
                isGroup,
                chatRoomId,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageContent(
      BaseMessage message, bool isMyMessage, bool isGroup, String chatRoomId) {
    // For starred messages, we display them differently since they're out of context
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: isMyMessage
            ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sender info for group messages or non-self messages
          if (isGroup || !isMyMessage) ...[
            Text(
              _getSenderName(message),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.sp,
                  ),
            ),
            SizedBox(height: 4.h),
          ],

          // Message text
          Text(
            _getMessagePreview(message),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                ),
          ),

          // Media indicator if present
          if (message.media != null) ...[
            SizedBox(height: 8.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getMediaIcon(message.type),
                    size: 14.sp,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  SizedBox(width: 4.w),
                  if (message.type != MessageType.text)
                    MediaBubble(
                      message: message,
                      chatRoomId: chatRoomId,
                      name: message.senderId,
                      sender: false,
                      isGroup: isGroup,
                    ),
                ],
              ),
            ),
          ],

          // Timestamp
          SizedBox(height: 8.h),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              DateFormat('MMM dd, yyyy \'at\' HH:mm').format(message.timestamp),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5),
                    fontSize: 10.sp,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getMediaIcon(MessageType type) {
    switch (type) {
      case MessageType.image:
        return Icons.image;
      case MessageType.video:
        return Icons.videocam;
      case MessageType.audio:
        return Icons.audiotrack;
      case MessageType.document:
        return Icons.description;
      default:
        return Icons.attach_file;
    }
  }

  // Removed unused _getMediaTypeText

  bool _isMyMessage(BaseMessage message) {
    final AuthService authService = AuthService();
    return authService.getCurrentUser()?.phoneNumber == message.senderId;
  }

  String _getSenderName(BaseMessage message) {
    if (message is GroupMessageModel) {
      // You might want to get the actual display name from member data
      return message.senderId; // Placeholder - replace with actual name lookup
    }
    return message.senderId;
  }

  String _getGroupName(BaseMessage message) {
    if (message is GroupMessageModel) {
      // You might want to get the actual group name
      return 'Group Chat'; // Placeholder - replace with actual group name lookup
    }
    return '';
  }

  String _getMessagePreview(BaseMessage message) {
    if (message.media != null) {
      switch (message.type) {
        case MessageType.image:
          return message.message.isEmpty
              ? AppLocalizations.of(context)!.photo
              : message.message;
        case MessageType.video:
          return message.message.isEmpty
              ? AppLocalizations.of(context)!.video
              : message.message;
        case MessageType.audio:
          return message.message.isEmpty
              ? AppLocalizations.of(context)!.audio
              : message.message;
        case MessageType.document:
          return message.message.isEmpty
              ? AppLocalizations.of(context)!.document
              : message.message;
        default:
          return message.message;
      }
    }
    return message.message;
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      if (difference.inDays == 1) {
        return 'yesterday at ${DateFormat('HH:mm').format(timestamp)}';
      } else if (difference.inDays < 7) {
        return '${DateFormat('EEEE').format(timestamp)} at ${DateFormat('HH:mm').format(timestamp)}';
      } else {
        return DateFormat('MMM dd, yyyy \'at\' HH:mm').format(timestamp);
      }
    } else {
      return 'today at ${DateFormat('HH:mm').format(timestamp)}';
    }
  }

  void _showUnstarAllDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.unstarAllMessages),
        content: Text(AppLocalizations.of(context)!
            .areYouSureYouWantToUnstarAllMessagesThisActionCannotBeUndone),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _unstarAllMessages();
            },
            child: Text(AppLocalizations.of(context)!.unstarAll),
          ),
        ],
      ),
    );
  }

  Future<void> _unstarAllMessages() async {
    try {
      await _starringService.removeAllStarredMessages();

      setState(() {
        _starredMessages.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.allMessagesUnstarred),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.errorUnstarringMessages),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
