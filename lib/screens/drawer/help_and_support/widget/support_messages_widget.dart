import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/l10n/app_localizations.dart';
import '../model/support_message_model.dart';
import '../provider/support_request_provider.dart';

class SupportMessagesWidget extends ConsumerStatefulWidget {
  final String requestId;

  const SupportMessagesWidget({
    super.key,
    required this.requestId,
  });

  @override
  ConsumerState<SupportMessagesWidget> createState() =>
      _SupportMessagesWidgetState();
}

class _SupportMessagesWidgetState extends ConsumerState<SupportMessagesWidget> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSending = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    setState(() => _isSending = true);

    try {
      final notifier = ref.read(supportMessageProvider.notifier);
      await notifier.sendMessage(
        requestId: widget.requestId,
        message: message,
      );
      _messageController.clear();
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.failedToUpload),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final messagesAsync =
        ref.watch(supportRequestMessagesProvider(widget.requestId));
    final viewInsets = MediaQuery.of(context).viewInsets;

    return Column(
      children: [
        Expanded(
          child: messagesAsync.when(
            data: (messages) {
              // Scroll to bottom when messages change
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _scrollToBottom();
              });

              if (messages.isEmpty) {
                return Center(
                  child: Text(
                    AppLocalizations.of(context)!.noAttachments,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                );
              }
              return ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.all(12.w),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final msg = messages[index];
                  final isUser = msg.senderType == 'user';

                  return Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: _MessageBubble(
                      message: msg,
                      isUser: isUser,
                      colorScheme: colorScheme,
                      textTheme: textTheme,
                    ),
                  );
                },
              );
            },
            loading: () => Center(
              child: CircularProgressIndicator(),
            ),
            error: (error, st) => Center(
              child: Text(
                AppLocalizations.of(context)!.failedToUpload,
                style: textTheme.bodyMedium,
              ),
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(
            12.w,
            12.w,
            12.w,
            12.w + viewInsets.bottom,
          ),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(
              top: BorderSide(
                color: colorScheme.outlineVariant,
                width: 1.h,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onTapOutside: (_) {
                    FocusScope.of(context).unfocus();
                  },
                  controller: _messageController,
                  minLines: 1,
                  maxLines: 3,
                  enabled: !_isSending,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.sendMessages,
                    hintStyle: textTheme.bodyMedium?.copyWith(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(
                        color: colorScheme.outlineVariant,
                      ),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                  ),
                  style: textTheme.bodyMedium,
                ),
              ),
              SizedBox(width: 8.w),
              FloatingActionButton(
                mini: true,
                onPressed: _isSending ? null : _sendMessage,
                child: _isSending
                    ? SizedBox(
                        width: 24.w,
                        height: 24.h,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(
                            colorScheme.onPrimary,
                          ),
                        ),
                      )
                    : Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final SupportMessageModel message;
  final bool isUser;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  const _MessageBubble({
    required this.message,
    required this.isUser,
    required this.colorScheme,
    required this.textTheme,
  });

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final dt = message.createdAt.toDate();
    final timeStr = _formatTime(dt);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(maxWidth: 280.w),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: isUser
                  ? colorScheme.primaryContainer
                  : colorScheme.secondaryContainer,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12.r),
                topRight: Radius.circular(12.r),
                bottomLeft: Radius.circular(isUser ? 12.r : 0),
                bottomRight: Radius.circular(isUser ? 0 : 12.r),
              ),
            ),
            child: Column(
              crossAxisAlignment:
                  isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (!isUser)
                  Padding(
                    padding: EdgeInsets.only(bottom: 4.h),
                    child: Text(
                      message.senderName,
                      style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600, fontSize: 8.sp),
                    ),
                  ),
                Text(
                  message.message,
                  style: textTheme.bodyMedium?.copyWith(
                      color: isUser ? colorScheme.onPrimaryContainer : null),
                ),
              ],
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            timeStr,
            style: textTheme.bodySmall?.copyWith(),
          ),
        ],
      ),
    );
  }
}
