import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/global_widgets/popup_menu/custom_icon_popup_menu.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/global_widgets/dialogs/schedule_message_dialog.dart';
import 'package:chattik/app_data/service/scheduled_message/message_scheduling_helper.dart';
import 'package:chattik/app_data/provider/typing_indicator_provider.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_input_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/voice_recording_tile.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/reply_preview_widget.dart';
import 'package:chattik/screens/dashboard/chats/chat/provider/reply_state_provider.dart';
import 'package:chattik/screens/dashboard/chats/chat/provider/upload_progress_provider.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/file_upload_progress_widget.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:permission_handler/permission_handler.dart';
import '../../../../../global_widgets/form_field/custom_form_field.dart';
import '../../../../../app_data/resources/resource.dart';
import '../gifts/send_gift_dialog.dart';
import '../model/message_model.dart';
import '../service/helper/voice_recording_helper.dart';
import 'media_picker/custom_media_picker.dart';
import 'package:chattik/app_data/repository/draft_repository.dart';

class ChatInputBuilder extends ConsumerStatefulWidget {
  final String contactId;
  final String chatRoomId;
  final bool coverMessage;
  final ContactUserModel contactUser;
  final Function() onSend;

  const ChatInputBuilder({
    super.key,
    required this.onSend,
    required this.contactId,
    required this.coverMessage,
    required this.chatRoomId,
    required this.contactUser,
  });

  @override
  ConsumerState<ChatInputBuilder> createState() => _ChatInputBuilderState();
}

class _ChatInputBuilderState extends ConsumerState<ChatInputBuilder> {
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _showEmojiPicker = false;
  bool _isRecording = false;
  bool _showRecordPreview = false;
  late VoiceRecordingHelper _voiceRecorder;
  String? _audioFilePath;
  final bool _isKeyboardVisible = false;
  Timer? _saveDebounce;
  Timer? _typingTimer;
  bool _isCurrentlyTyping = false;
  static const Duration _draftSaveDelay = Duration(milliseconds: 400);
  static const Duration _typingTimeout = Duration(seconds: 3);

  bool get _isInputEmpty => _messageController.text.trim().isEmpty;

  int get _dynamicMaxLines {
    final text = _messageController.text;
    if (text.isEmpty) return 1;

    // Count actual newlines
    final linesByNewline = text.split('\n').length;

    // Estimate lines by character count (assuming ~35 chars per line for better accuracy)
    final linesByLength = (text.length / 35).ceil();

    // Use the maximum of newlines and estimated length, but cap at 6 lines
    final calculatedLines =
        [linesByNewline, linesByLength].reduce((a, b) => a > b ? a : b);

    return calculatedLines.clamp(1, 6);
  }

  @override
  void initState() {
    super.initState();
    _voiceRecorder = VoiceRecordingHelper();

    // Listen to text changes for dynamic height and typing indicator
    _messageController.addListener(() {
      if (mounted) {
        setState(() {});
      }

      // Debounced draft save
      _saveDebounce?.cancel();
      _saveDebounce = Timer(_draftSaveDelay, () {
        final text = _messageController.text;
        final trimmed = text.trim();
        final repo = DraftRepository.instance;
        if (trimmed.isEmpty) {
          repo.deleteDraft(widget.chatRoomId, false);
        } else {
          // ChatInputBuilder is used for individual chats (isGroup=false)
          repo.saveDraft(
              chatRoomId: widget.chatRoomId, isGroup: false, text: trimmed);
        }
      });

      // Handle typing indicator
      _handleTypingIndicator();
    });

    // Listen to focus changes to handle emoji picker state
    _focusNode.addListener(() {
      if (mounted) {
        setState(() {
          // Only close emoji picker if keyboard becomes visible
          if (_focusNode.hasFocus && _isKeyboardVisible && _showEmojiPicker) {
            _showEmojiPicker = false;
          }
        });
      }
    });

    Permission.microphone.request();

    // Load draft (if any)
    Future.microtask(() async {
      final draft =
          await DraftRepository.instance.getDraft(widget.chatRoomId, false);
      if (draft != null && mounted) {
        _messageController.text = draft.messageText;
        // Move cursor to end
        _messageController.selection =
            TextSelection.collapsed(offset: _messageController.text.length);
      }
    });
  }

  void _toggleEmojiPicker() {
    setState(() {
      _showEmojiPicker = !_showEmojiPicker;
    });

    if (_showEmojiPicker) {
      // When opening emoji picker, keep focus on text field
      // but hide keyboard to show emoji picker

      FocusScope.of(context).requestFocus(_focusNode);
      SystemChannels.textInput.invokeMethod('TextInput.hide');
      // Small delay to ensure focus is maintained
      Future.delayed(Duration(milliseconds: 100), () {
        if (mounted && _showEmojiPicker) {
          FocusScope.of(context).requestFocus(_focusNode);
          SystemChannels.textInput.invokeMethod('TextInput.hide');
        }
      });
    } else {
      // When closing emoji picker, ensure text field has focus
      FocusScope.of(context).requestFocus(_focusNode);
      SystemChannels.textInput.invokeMethod('TextInput.show');
    }
  }

  void _onEmojiSelected(Category? category, Emoji emoji) {
    // Insert emoji at cursor position
    final text = _messageController.text;
    final selection = _messageController.selection;

    if (selection.isValid) {
      final newText = text.replaceRange(
        selection.start,
        selection.end,
        emoji.emoji,
      );
      _messageController.text = newText;

      // Set cursor position after emoji
      _messageController.selection = TextSelection.collapsed(
        offset: selection.start + emoji.emoji.length,
      );
    } else {
      // If no selection, append emoji at the end
      _messageController.text = text + emoji.emoji;
      _messageController.selection = TextSelection.collapsed(
        offset: _messageController.text.length,
      );
    }

    // Ensure focus is maintained
    FocusScope.of(context).requestFocus(_focusNode);
  }

  /// Handle typing indicator emission with proper debouncing
  void _handleTypingIndicator() {
    final text = _messageController.text;
    final typingService = ref.read(typingIndicatorServiceProvider);

    if (text.isNotEmpty && !_isCurrentlyTyping) {
      // User started typing
      _isCurrentlyTyping = true;
      typingService.setTypingStatus(
        chatId: widget.chatRoomId,
        isTyping: true,
        isGroup: false,
      );
    } else if (text.isEmpty && _isCurrentlyTyping) {
      // User cleared input
      _isCurrentlyTyping = false;
      _typingTimer?.cancel();
      typingService.setTypingStatus(
        chatId: widget.chatRoomId,
        isTyping: false,
        isGroup: false,
      );
      return;
    }

    // Reset the stop-typing timer on each keystroke
    _typingTimer?.cancel();
    _typingTimer = Timer(_typingTimeout, () {
      if (_isCurrentlyTyping) {
        _isCurrentlyTyping = false;
        typingService.setTypingStatus(
          chatId: widget.chatRoomId,
          isTyping: false,
          isGroup: false,
        );
      }
    });
  }

  /// Clear typing indicator (called on send or dispose)
  void _clearTypingIndicator() {
    _typingTimer?.cancel();
    if (_isCurrentlyTyping) {
      _isCurrentlyTyping = false;
      ref.read(typingIndicatorServiceProvider).clearTypingStatus(
            widget.chatRoomId,
            isGroup: false,
          );
    }
  }

  @override
  void dispose() {
    // Clear typing indicator on dispose
    _clearTypingIndicator();

    // Save final draft state or delete if empty
    final trimmed = _messageController.text.trim();
    if (trimmed.isEmpty) {
      DraftRepository.instance.deleteDraft(widget.chatRoomId, false);
    } else {
      DraftRepository.instance.saveDraft(
          chatRoomId: widget.chatRoomId, isGroup: false, text: trimmed);
    }

    _saveDebounce?.cancel();
    _typingTimer?.cancel();
    _messageController.dispose();
    _voiceRecorder.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _sendReplyMessage(ReplyState replyState) {
    final originalMessage = replyState.repliedMessage!;

    ChatService().sendReplyMessage(
      ref: ref,
      contactId: widget.contactId,
      message: _messageController.text.trim(),
      type: MessageType.text.toShortString(),
      repliedToMessageId: originalMessage.messageId,
      repliedMessageText: originalMessage.type == MessageType.text
          ? originalMessage.message
          : originalMessage.type.toShortString(),
      repliedToSenderId: originalMessage.senderId,
      repliedToMessageType: originalMessage.type,
      onFailed: (error) {
        CustomSnackBar(context).show(message: error);
      },
    );

    // Clear the reply state
    ref.read(replyStateProvider.notifier).clearReply();
  }

  void _handleScheduleMessage() {
    if (_messageController.text.trim().isEmpty) {
      CustomSnackBar(context).show(
        message: 'Please type a message first',
        isError: true,
      );
      return;
    }

    final replyState = ref.read(replyStateProvider);

    showDialog<void>(
      context: context,
      builder: (context) => ScheduleMessageDialog(
        onSchedule: (scheduledTime) async {
          final helper = MessageSchedulingHelper();
          final message = _messageController.text.trim();

          bool success;
          if (replyState.isReplying) {
            final originalMessage = replyState.repliedMessage!;
            success = await helper.scheduleTextMessage(
              contactId: widget.contactId,
              message: message,
              scheduledTime: scheduledTime,
              ref: ref,
              repliedToMessageId: originalMessage.messageId,
              repliedMessageText: originalMessage.type == MessageType.text
                  ? originalMessage.message
                  : originalMessage.type.toShortString(),
              repliedToSenderId: originalMessage.senderId,
              repliedToMessageType: originalMessage.type,
            );
          } else {
            success = await helper.scheduleTextMessage(
              contactId: widget.contactId,
              message: message,
              scheduledTime: scheduledTime,
              ref: ref,
            );
          }

          if (success) {
            _messageController.clear();
            if (replyState.isReplying) {
              ref.read(replyStateProvider.notifier).clearReply();
            }
            if (mounted) {
              CustomSnackBar(context).show(
                message: 'Message scheduled successfully',
              );
            }
          } else {
            if (mounted) {
              CustomSnackBar(context).show(
                message: 'Failed to schedule message',
                isError: true,
              );
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final replyState = ref.watch(replyStateProvider);
    final uploadProgress = ref.watch(uploadProgressProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Show reply preview if replying to a message
        if (replyState.isReplying)
          ReplyPreviewWidget(
            repliedMessage: replyState.repliedMessage!,
            repliedToUserName: replyState.repliedToUserName!,
            isGroup: replyState.isGroup,
            onCancel: () {
              ref.read(replyStateProvider.notifier).clearReply();
            },
          ),

        // Show upload progress for all active uploads
        if (uploadProgress.isNotEmpty)
          Container(
            color: colorScheme.surfaceContainerLowest,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: uploadProgress.entries.map((entry) {
                final progress = entry.value;
                return FileUploadProgressWidget(
                  fileName: progress.fileName,
                  progress: progress.progress,
                  isError: progress.error != null,
                  errorMessage: progress.error,
                );
              }).toList(),
            ),
          ),

        Padding(
          padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 10.h),
          child: Column(
            children: [
              if (_isRecording) ...[
                Container(
                  padding: EdgeInsets.all(10.h),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ImageIcon(
                        AssetImage(R.images.micIcon),
                        color: colorScheme.primary,
                        size: 20.sp,
                      ),
                      SizedBox(width: 8.w),
                      Text(AppLocalizations.of(context)!.recording,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 16.sp,
                          )),
                    ],
                  ),
                ),
                SizedBox(
                  height: 10.h,
                )
              ] else if (_showRecordPreview && _audioFilePath != null) ...[
                VoiceRecordingTile(
                  audioPath: _audioFilePath!,
                  onTapDelete: () {
                    setState(() {
                      _showRecordPreview = false;
                      _audioFilePath = null;
                    });
                  },
                  onTapSend: () {
                    if (replyState.isReplying) {
                      final originalMessage = replyState.repliedMessage!;
                      final repliedPreview =
                          originalMessage.type == MessageType.text
                              ? originalMessage.message
                              : originalMessage.type.toShortString();
                      ChatService().sendReplyMessageWithMedia(
                        contactId: widget.contactId,
                        filePaths: [_audioFilePath!],
                        type: MessageType.audio,
                        ref: ref,
                        repliedToMessageId: originalMessage.messageId,
                        repliedMessageText: repliedPreview,
                        repliedToSenderId: originalMessage.senderId,
                        repliedToMessageType: originalMessage.type,
                        onFailed: (error) {
                          CustomSnackBar(context).show(message: error);
                        },
                        onProgress: (messageId, progress) {
                          ref
                              .read(uploadProgressProvider.notifier)
                              .updateProgress(messageId, progress);
                        },
                      );
                      // Clear the reply state
                      ref.read(replyStateProvider.notifier).clearReply();
                    } else {
                      ChatService().sendMessageWithMedia(
                        contactId: widget.contactId,
                        filePaths: [_audioFilePath!],
                        type: MessageType.audio,
                        onFailed: (e) {
                          CustomSnackBar(context).show(message: e);
                        },
                        ref: ref,
                        onProgress: (messageId, progress) {
                          ref
                              .read(uploadProgressProvider.notifier)
                              .updateProgress(messageId, progress);
                        },
                      );
                    }
                    setState(() {
                      _showRecordPreview = false;
                    });
                    widget.onSend();
                  },
                ),
              ],
              Row(
                children: [
                  Expanded(
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      child: CustomFormField(
                        maxLine: _dynamicMaxLines,
                        keyboardType: TextInputType.multiline,
                        controller: _messageController,
                        focusNode: _focusNode,
                        hintText: AppLocalizations.of(context)!.typeHere,
                        disableOnTapOutside: true,
                        prefixIcon: GestureDetector(
                          onTap: _toggleEmojiPicker,
                          child: Icon(
                            _showEmojiPicker
                                ? Icons.keyboard_alt_outlined
                                : Icons.emoji_emotions_outlined,
                            color: _showEmojiPicker
                                ? colorScheme.primary
                                : colorScheme.tertiaryFixed,
                          ),
                        ),
                        showSuffixIcon: true,
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: () {
                                final renderBox =
                                    context.findRenderObject() as RenderBox;
                                final position =
                                    renderBox.localToGlobal(Offset.zero);
                                CustomIconPopupMenu(context).show(
                                    position: Offset(
                                        position.dx + 100, position.dy - 50),
                                    // Adjust as needed
                                    optionIcons: R.lists.attachmentIcons,
                                    optionText: R.lists.attachmentOptionText,
                                    onChanged: (selected) async {
                                      switch (selected) {
                                        case "Send Gift":
                                          SendGiftDialog(context).show(
                                              contactUser: widget.contactUser,
                                              ref: ref);
                                          break;

                                        case "Camera":
                                          CustomMediaPicker(context)
                                              .showMediaOptions(
                                            fromGallery: false,
                                            ref: ref,
                                            contactId: widget.contactId,
                                            message:
                                                _messageController.text.trim(),
                                            onFailed: (error) {
                                              CustomSnackBar(context)
                                                  .show(message: error);
                                            },
                                            onMediaSelected: replyState
                                                    .isReplying
                                                ? (filePaths, messageType) {
                                                    final originalMessage =
                                                        replyState
                                                            .repliedMessage!;
                                                    final repliedPreview =
                                                        originalMessage.type ==
                                                                MessageType.text
                                                            ? originalMessage
                                                                .message
                                                            : originalMessage
                                                                .type
                                                                .toShortString();
                                                    ChatService()
                                                        .sendReplyMessageWithMedia(
                                                      contactId:
                                                          widget.contactId,
                                                      filePaths: filePaths,
                                                      type: messageType,
                                                      ref: ref,
                                                      repliedToMessageId:
                                                          originalMessage
                                                              .messageId,
                                                      repliedMessageText:
                                                          repliedPreview,
                                                      repliedToSenderId:
                                                          originalMessage
                                                              .senderId,
                                                      repliedToMessageType:
                                                          originalMessage.type,
                                                      onFailed: (e) {
                                                        CustomSnackBar(context)
                                                            .show(message: e);
                                                      },
                                                    );
                                                    // Clear reply state after sending
                                                    ref
                                                        .read(replyStateProvider
                                                            .notifier)
                                                        .clearReply();
                                                  }
                                                : null,
                                          );
                                          break;

                                        case "Document":
                                          final filePaths =
                                              await ChatInputService()
                                                  .pickMultipleDocuments();
                                          if (filePaths.isNotEmpty) {
                                            if (replyState.isReplying) {
                                              final originalMessage =
                                                  replyState.repliedMessage!;
                                              final repliedPreview =
                                                  originalMessage.type ==
                                                          MessageType.text
                                                      ? originalMessage.message
                                                      : originalMessage.type
                                                          .toShortString();
                                              ChatService()
                                                  .sendReplyMessageWithMedia(
                                                type: MessageType.document,
                                                ref: ref,
                                                contactId: widget.contactId,
                                                filePaths: filePaths,
                                                repliedToMessageId:
                                                    originalMessage.messageId,
                                                repliedMessageText:
                                                    repliedPreview,
                                                repliedToSenderId:
                                                    originalMessage.senderId,
                                                repliedToMessageType:
                                                    originalMessage.type,
                                                onFailed: (error) {
                                                  CustomSnackBar(context)
                                                      .show(message: error);
                                                },
                                              );
                                              // Clear the reply state
                                              ref
                                                  .read(replyStateProvider
                                                      .notifier)
                                                  .clearReply();
                                            } else {
                                              ChatService()
                                                  .sendMessageWithMedia(
                                                type: MessageType.document,
                                                ref: ref,
                                                contactId: widget.contactId,
                                                filePaths: filePaths,
                                                onFailed: (error) {
                                                  CustomSnackBar(context)
                                                      .show(message: error);
                                                },
                                              );
                                            }
                                          }
                                          break;

                                        case "Gallery":
                                          CustomMediaPicker(context)
                                              .showMediaOptions(
                                            fromGallery: true,
                                            ref: ref,
                                            contactId: widget.contactId,
                                            message:
                                                _messageController.text.trim(),
                                            onFailed: (error) {
                                              CustomSnackBar(context)
                                                  .show(message: error);
                                            },
                                            onMediaSelected: replyState
                                                    .isReplying
                                                ? (filePaths, messageType) {
                                                    final originalMessage =
                                                        replyState
                                                            .repliedMessage!;
                                                    final repliedPreview =
                                                        originalMessage.type ==
                                                                MessageType.text
                                                            ? originalMessage
                                                                .message
                                                            : originalMessage
                                                                .type
                                                                .toShortString();
                                                    ChatService()
                                                        .sendReplyMessageWithMedia(
                                                      contactId:
                                                          widget.contactId,
                                                      filePaths: filePaths,
                                                      type: messageType,
                                                      ref: ref,
                                                      repliedToMessageId:
                                                          originalMessage
                                                              .messageId,
                                                      repliedMessageText:
                                                          repliedPreview,
                                                      repliedToSenderId:
                                                          originalMessage
                                                              .senderId,
                                                      repliedToMessageType:
                                                          originalMessage.type,
                                                      onFailed: (e) {
                                                        CustomSnackBar(context)
                                                            .show(message: e);
                                                      },
                                                    );
                                                    // Clear reply state after sending
                                                    ref
                                                        .read(replyStateProvider
                                                            .notifier)
                                                        .clearReply();
                                                  }
                                                : null,
                                          );
                                          break;

                                        case "Schedule Message":
                                          // Handle Schedule Message
                                          _handleScheduleMessage();
                                          break;
                                      }
                                    });
                              },
                              child: Icon(Icons.add,
                                  color: colorScheme.tertiaryFixed),
                            ),
                            SizedBox(width: 10.w),
                            if (_isInputEmpty) ...[
                              InkWell(
                                onTap: () {
                                  CustomMediaPicker(context).showMediaOptions(
                                    ref: ref,
                                    contactId: widget.contactId,
                                    message: _messageController.text.trim(),
                                    onFailed: (error) {
                                      CustomSnackBar(context)
                                          .show(message: error);
                                    },
                                    fromGallery: false,
                                    onMediaSelected: replyState.isReplying
                                        ? (filePaths, messageType) {
                                            final originalMessage =
                                                replyState.repliedMessage!;
                                            final repliedPreview =
                                                originalMessage.type ==
                                                        MessageType.text
                                                    ? originalMessage.message
                                                    : originalMessage.type
                                                        .toShortString();
                                            ChatService()
                                                .sendReplyMessageWithMedia(
                                              contactId: widget.contactId,
                                              filePaths: filePaths,
                                              type: messageType,
                                              ref: ref,
                                              repliedToMessageId:
                                                  originalMessage.messageId,
                                              repliedMessageText:
                                                  repliedPreview,
                                              repliedToSenderId:
                                                  originalMessage.senderId,
                                              repliedToMessageType:
                                                  originalMessage.type,
                                              onFailed: (e) {
                                                CustomSnackBar(context)
                                                    .show(message: e);
                                              },
                                            );
                                            // Clear reply state after sending
                                            ref
                                                .read(
                                                    replyStateProvider.notifier)
                                                .clearReply();
                                          }
                                        : null,
                                  );
                                },
                                child: Icon(Icons.camera_alt_outlined,
                                    color: colorScheme.tertiaryFixed),
                              ),
                              SizedBox(width: 10.w),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  GestureDetector(
                    onLongPressStart: (_) async {
                      if (!_isInputEmpty) return;
                      setState(() {
                        _audioFilePath = null;
                        _showRecordPreview = false;
                        _isRecording = true;
                      });
                      await _voiceRecorder.startRecording(
                        onSuccess: (path) {},
                        onFailed: (error) {
                          setState(() {
                            _isRecording = false;
                          });
                          CustomSnackBar(context).show(message: error);
                        },
                        onProgress: (duration) {
                          AppLogger.instance
                              .d("Recording Progress: ${duration.inSeconds}s");
                        },
                      );
                    },
                    onLongPressEnd: (_) async {
                      setState(() {
                        _isRecording = false;
                      });

                      await _voiceRecorder.stopRecording(
                        onSuccess: (filePath) {
                          setState(() {
                            _audioFilePath = filePath;
                            _showRecordPreview = true;
                          });
                        },
                        onFailed: (error) {
                          CustomSnackBar(context).show(message: error);
                        },
                      );
                    },
                    onTap: () {
                      if (_isInputEmpty) {
                        CustomSnackBar(context).show(
                            message: AppLocalizations.of(context)!
                                .pleaseLongPressToRecordVoiceNote);
                        return;
                      }

                      // Handle reply message sending
                      if (replyState.isReplying) {
                        _sendReplyMessage(replyState);
                      } else {
                        ChatService().sendMessage(
                          ref: ref,
                          contactId: widget.contactId,
                          message: _messageController.text.trim(),
                          type: "text",
                          onFailed: (error) {
                            CustomSnackBar(context).show(message: error);
                          },
                        );
                      }

                      widget.onSend();
                      // Clear typing indicator on send
                      _clearTypingIndicator();
                      _messageController.clear();
                      // Clear draft for this chat after send
                      DraftRepository.instance
                          .deleteDraft(widget.chatRoomId, false);
                    },
                    child: Container(
                      padding: EdgeInsets.all(10.h),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: AnimatedSwitcher(
                        duration: Duration(milliseconds: 200),
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(scale: animation, child: child),
                        child: _isInputEmpty
                            ? ImageIcon(
                                key: ValueKey('mic'),
                                AssetImage(R.images.micIcon),
                                color: colorScheme.onSurface,
                                size: 30.sp,
                              )
                            : ImageIcon(
                                key: ValueKey('send'),
                                AssetImage(R.images.send),
                                color: colorScheme.onSurface,
                                size: 30.sp,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_showEmojiPicker)
          EmojiPicker(
            textEditingController: _messageController,
            onEmojiSelected: _onEmojiSelected,
            config: Config(
              checkPlatformCompatibility: true,
              height: 400.h,
              bottomActionBarConfig: BottomActionBarConfig(enabled: false),
              categoryViewConfig: CategoryViewConfig(
                iconColor: colorScheme.tertiaryFixed,
                indicatorColor: colorScheme.primary,
                iconColorSelected: colorScheme.primary,
                dividerColor: Colors.transparent,
                backgroundColor: colorScheme.surface,
              ),
              viewOrderConfig: const ViewOrderConfig(
                top: EmojiPickerItem.searchBar,
                middle: EmojiPickerItem.categoryBar,
                bottom: EmojiPickerItem.emojiView,
              ),
              skinToneConfig: SkinToneConfig(enabled: false),
              emojiViewConfig: EmojiViewConfig(
                backgroundColor: colorScheme.surface,
                emojiSizeMax: 25 *
                    (foundation.defaultTargetPlatform == TargetPlatform.iOS
                        ? 1.20
                        : 1.0),
              ),
            ),
          ),
      ],
    );
  }
}
