import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_message_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../model/base_message.dart';
import '../service/message_pinning_service.dart';
import '../widgets/chat_bubbles/send_message_bubble.dart';
import '../widgets/chat_bubbles/received_message_bubble.dart';

/// Screen to view all pinned messages in a chat
class PinnedMessagesScreen extends StatefulWidget {
  final String chatId;
  final bool isGroup;
  final String chatTitle;

  const PinnedMessagesScreen({
    super.key,
    required this.chatId,
    required this.isGroup,
    required this.chatTitle,
  });

  @override
  State<PinnedMessagesScreen> createState() => _PinnedMessagesScreenState();
}

class _PinnedMessagesScreenState extends State<PinnedMessagesScreen> {
  final MessagePinningService _pinningService = MessagePinningService();
  List<BaseMessage> _pinnedMessages = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPinnedMessages();
  }

  Future<void> _loadPinnedMessages() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final messages = await _pinningService.getPinnedMessages(
        chatId: widget.chatId,
        isGroup: widget.isGroup,
      );

      setState(() {
        _pinnedMessages = messages;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _unpinMessage(BaseMessage message) async {
    try {
      await _pinningService.pinMessage(
        chatRoomId: widget.chatId,
        messageId: message.messageId,
        isPinned: false,
        isGroup: widget.isGroup,
      );

      // Remove from local list and refresh
      setState(() {
        _pinnedMessages.removeWhere((m) => m.messageId == message.messageId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.messageUnpinned),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.errorUnpinningMessage),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showUnpinDialog(BaseMessage message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.unpinMessage),
        content: Text(
            AppLocalizations.of(context)!.areYouSureYouWantToUnpinThisMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _unpinMessage(message);
            },
            child: Text(AppLocalizations.of(context)!.unpin),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.pinnedMessages,
              style: textTheme.titleLarge,
            ),
            Text(
              widget.chatTitle,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
        actions: [
          if (_pinnedMessages.isNotEmpty)
            TextButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(AppLocalizations.of(context)!.unpinAllMessages),
                    content: Text(AppLocalizations.of(context)!
                        .areYouSureYouWantToUnpinAllMessages),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(AppLocalizations.of(context)!.cancel),
                      ),
                      TextButton(
                        onPressed: () async {
                          Navigator.pop(context);
                          await _unpinAllMessages();
                        },
                        child: Text(AppLocalizations.of(context)!.unpinAll),
                      ),
                    ],
                  ),
                );
              },
              child: Text(
                AppLocalizations.of(context)!.unpinAll,
                style: TextStyle(color: colorScheme.primary),
              ),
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
              AppLocalizations.of(context)!.errorLoadingPinnedMessages,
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
              onPressed: _loadPinnedMessages,
              child: Text(AppLocalizations.of(context)!.retry),
            ),
          ],
        ),
      );
    }

    if (_pinnedMessages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.push_pin_outlined,
              size: 64.sp,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
            SizedBox(height: 16.h),
            Text(
              AppLocalizations.of(context)!.noPinnedMessages,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.7),
                  ),
            ),
            SizedBox(height: 8.h),
            Text(
              AppLocalizations.of(context)!
                  .longPressOnAMessageAndSelectPinToPinItHere,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5),
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.all(16.w),
      itemCount: _pinnedMessages.length,
      separatorBuilder: (context, index) => SizedBox(height: 16.h),
      itemBuilder: (context, index) {
        final message = _pinnedMessages[index];
        return _buildPinnedMessageItem(message);
      },
    );
  }

  Widget _buildPinnedMessageItem(BaseMessage message) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isMyMessage = _isMyMessage(message);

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
          // Header with pin icon and timestamp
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
                  Icons.push_pin,
                  color: colorScheme.primary,
                  size: 16.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  '${AppLocalizations.of(context)!.pinned} ${_formatTimestamp(message.timestamp)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => _showUnpinDialog(message),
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

          // Message content
          Padding(
            padding: EdgeInsets.all(12.w),
            child: _buildMessageContent(message, isMyMessage),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageContent(BaseMessage message, bool isMyMessage) {
    if (isMyMessage) {
      return SendMessageBubble(
        message: message,
        profileImage: null,
        showDeliveryStatus: false,
        chatRoomId: widget.chatId,
        isGroup: widget.isGroup,
      );
    } else {
      return ReceivedMessageBubble(
        message: message,
        profileImage: null,
        chatRoomId: widget.chatId,
        isGroup: widget.isGroup,
        name: _getSenderName(message),
        contactId: message.senderId,
      );
    }
  }

  bool _isMyMessage(BaseMessage message) {
    final myPhoneNumber = AuthService().getCurrentUser()?.phoneNumber;
    if (myPhoneNumber == null) return false;
    return message.senderId == myPhoneNumber;
  }

  String _getSenderName(BaseMessage message) {
    if (widget.isGroup && message is GroupMessageModel) {
      // You might want to get the actual display name from member data
      return message.senderId; // Placeholder - replace with actual name lookup
    }
    return message.senderId;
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

  Future<void> _unpinAllMessages() async {
    try {
      for (final message in _pinnedMessages) {
        await _pinningService.pinMessage(
          chatRoomId: widget.chatId,
          messageId: message.messageId,
          isPinned: false,
          isGroup: widget.isGroup,
        );
      }

      setState(() {
        _pinnedMessages.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.allMessagesUnpinned),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.errorUnpinningMessages),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
