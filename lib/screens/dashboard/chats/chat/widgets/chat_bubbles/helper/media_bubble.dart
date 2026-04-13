import 'dart:async';
import 'dart:io';

import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/base_message.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart';
import '../../../../../../../app_data/resources/resource.dart';
import '../../../../../../../app_data/service/encryption/media_encryption_service.dart';
import '../../../../../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../../local_database/service/local_chat_service.dart';
import '../../../model/message_model.dart';
import '../../../provider/currently_playing_audio_provider.dart';
import '../../../provider/video_thumbnail_provider.dart';
import '../../../service/chat_input_service.dart';
import '../media_preview_screen.dart';

class MediaBubble extends ConsumerStatefulWidget {
  final BaseMessage message;
  final String chatRoomId;
  final String name;
  final bool sender;
  final double? fontSize;
  final bool isGroup;

  const MediaBubble({
    super.key,
    required this.message,
    required this.chatRoomId,
    required this.name,
    required this.sender,
    this.fontSize,
    this.isGroup = false,
  });

  @override
  ConsumerState<MediaBubble> createState() => _MediaBubbleState();
}

class _MediaBubbleState extends ConsumerState<MediaBubble> {
  bool _isLoading = false;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<PlayerState>? _playerStateSub;

  String get _messageId => widget.message.messageId;

  @override
  void initState() {
    super.initState();

    _positionSub = _audioPlayer.positionStream.listen((pos) {
      setState(() => _position = pos);
    });

    _playerStateSub = _audioPlayer.playerStateStream.listen((state) {
      setState(() => _isPlaying = state.playing);
      if (state.processingState == ProcessingState.completed) {
        _audioPlayer.seek(Duration.zero);
        _audioPlayer.pause();
        setState(() => _isPlaying = false);
        ref.read(currentPlayingAudioProvider.notifier).state = null;
      }
    });

    _audioPlayer.durationStream.listen((dur) {
      if (dur != null) {
        setState(() => _duration = dur);
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _positionSub?.cancel();
    _playerStateSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print("chatRoomId: ${widget.chatRoomId}");
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final generateThumbnail = widget.message.type == MessageType.video &&
            widget.message.media?.localPath != null
        ? ref.watch(videoThumbnailProvider(widget.message.media!.localPath!))
        : null;
    final currentPlayingId = ref.watch(currentPlayingAudioProvider);
    return Padding(
      padding: EdgeInsets.only(
          bottom: widget.message.type == MessageType.document ? 0 : 5.h),
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          if (widget.message.type == MessageType.audio) ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    _isLoading
                        ? SizedBox(
                            height: 30.sp,
                            width: 30.sp,
                            child: CircularProgressIndicator(
                              color: widget.sender
                                  ? colorScheme.primary
                                  : colorScheme.onSurface,
                              strokeWidth: 2,
                            ),
                          )
                        : Padding(
                            padding: EdgeInsets.only(bottom: 12.0.h),
                            child: InkWell(
                              child: Icon(
                                widget.message.media?.localPath == null
                                    ? Icons.downloading
                                    : (currentPlayingId == _messageId &&
                                            _isPlaying)
                                        ? Icons.pause_circle
                                        : Icons.play_circle_outline,
                                color: widget.sender
                                    ? colorScheme.primary
                                    : colorScheme.onSurface,
                                size: 30.sp,
                              ),
                              onTap: () async {
                                final path = widget.message.media?.localPath;
                                final current =
                                    ref.read(currentPlayingAudioProvider);

                                if (path != null) {
                                  if (current == _messageId) {
                                    if (_isPlaying) {
                                      await _audioPlayer.pause();
                                    } else {
                                      await _audioPlayer.play();
                                    }
                                  } else {
                                    // Stop the currently playing audio if another MediaBubble is playing
                                    ref
                                        .read(currentPlayingAudioProvider
                                            .notifier)
                                        .state = _messageId;

                                    // Ensure previous audio player stops
                                    _audioPlayer
                                        .stop(); // Optional: if audio continues from earlier position

                                    await _audioPlayer.setFilePath(path);
                                    await _audioPlayer.play();
                                  }
                                } else {
                                  if (widget.message.media?.localPath == null) {
                                    setState(() {
                                      _isLoading = true;
                                    });
                                    await MediaEncryptionService()
                                        .decryptFromDownloadUrl(
                                      downloadUrl: widget.message.media!.url!,
                                      ivBase64: widget.message.media!.iv!,
                                      identifier: widget.chatRoomId,
                                      widgetRef: ref,
                                      onSuccess: (file) {
                                        print(
                                            "chatRoomId: ${widget.chatRoomId}");
                                        widget.isGroup
                                            ? LocalGroupChatService
                                                .updateGroupMediaLocalPath(
                                                    groupId: widget.chatRoomId,
                                                    messageId: widget
                                                        .message.messageId,
                                                    localPath: file.path)
                                            : LocalChatService()
                                                .updateMediaLocalPath(
                                                chatRoomId: widget.chatRoomId,
                                                messageId:
                                                    widget.message.messageId,
                                                localPath: file.path,
                                              );
                                        setState(() {
                                          _isLoading = false;
                                        });
                                      },
                                      onFailed: (error) {
                                        print(error);
                                        CustomSnackBar(context)
                                            .show(message: error);
                                        setState(() {
                                          _isLoading = false;
                                        });
                                      },
                                    );
                                  }
                                }
                              },
                            ),
                          ),
                    Padding(
                      padding: EdgeInsets.only(left: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Slider(
                            padding: EdgeInsets.only(
                              right: 11.w,
                            ),
                            value: _position.inMilliseconds
                                .clamp(0, _duration.inMilliseconds)
                                .toDouble(),
                            min: 0,
                            max: _duration.inMilliseconds > 0
                                ? _duration.inMilliseconds.toDouble()
                                : 1,
                            onChanged: (value) {
                              _audioPlayer
                                  .seek(Duration(milliseconds: value.toInt()));
                            },
                            activeColor: widget.sender
                                ? colorScheme.primary
                                : colorScheme.surface,
                            inactiveColor: colorScheme.secondaryFixed,
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 5.w),
                            child: Text(
                              _formatDuration(_position),
                              style: TextStyle(
                                  fontSize: 10.sp,
                                  color: widget.sender
                                      ? colorScheme.primary
                                      : colorScheme.onSurface),
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (widget.message.isStarred) ...[
                      Icon(
                        Icons.star,
                        size: 10.sp,
                        color: widget.sender
                            ? colorScheme.primary
                            : colorScheme.onSurface,
                      ),
                      SizedBox(width: 4.w),
                    ],
                    Text(
                      formatTimestamp(widget.message.timestamp),
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 10.sp,
                        color: widget.sender
                            ? colorScheme.primary
                            : colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ],
            )
          ] else if (widget.message.type == MessageType.document) ...[
            InkWell(
              onTap: () async {
                if (widget.message.media?.localPath != null) {
                  ChatInputService()
                      .openLocalDocument(widget.message.media!.localPath!);
                } else {
                  setState(() {
                    _isLoading = true;
                  });
                  await MediaEncryptionService().decryptFromDownloadUrl(
                    downloadUrl: widget.message.media!.url!,
                    ivBase64: widget.message.media!.iv!,
                    identifier: widget.chatRoomId,
                    widgetRef: ref,
                    onSuccess: (file) {
                      widget.isGroup
                          ? LocalGroupChatService.updateGroupMediaLocalPath(
                              groupId: widget.chatRoomId,
                              messageId: widget.message.messageId,
                              localPath: file.path)
                          : LocalChatService().updateMediaLocalPath(
                              chatRoomId: widget.chatRoomId,
                              messageId: widget.message.messageId,
                              localPath: file.path,
                            );
                      ChatInputService().openLocalDocument(file.path);
                      setState(() {
                        _isLoading = false;
                      });
                    },
                    onFailed: (error) {
                      CustomSnackBar(context).show(message: error);
                      setState(() {
                        _isLoading = false;
                      });
                    },
                  );
                }
              },
              child: Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _isLoading
                        ? SizedBox(
                            height: 30.sp,
                            width: 30.sp,
                            child: CircularProgressIndicator(
                              color: widget.sender
                                  ? colorScheme.primary
                                  : colorScheme.onSurface,
                              strokeWidth: 2,
                            ),
                          )
                        : Icon(
                            Icons.description,
                            color: widget.sender
                                ? colorScheme.primary
                                : colorScheme.onSurface,
                            size: 30.sp,
                          ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.message.media?.documentName ??
                                AppLocalizations.of(context)!.document,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: widget.fontSize?.sp ?? 14.sp,
                              color: widget.sender
                                  ? colorScheme.primary
                                  : colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          ] else ...[
            SizedBox(
              width: 190.w,
              height: 161.h,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5.r),
                child: widget.message.media?.localPath != null
                    ? InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MediaPreviewScreen(
                                name: widget.name,
                                media: widget.message.media!.localPath!,
                                type: widget.message.type.toShortString(),
                                timestamp:
                                    formatTimestamp(widget.message.timestamp),
                              ),
                            ),
                          );
                        },
                        child: widget.message.type == MessageType.image ||
                                widget.message.type == MessageType.gift
                            ? Image.file(
                                File(widget.message.media!.localPath!),
                                fit: BoxFit.cover,
                              )
                            : generateThumbnail != null
                                ? generateThumbnail.when(
                                    data: (thumbnailFile) {
                                      if (thumbnailFile != null) {
                                        return Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            Image.file(
                                              thumbnailFile,
                                              fit: BoxFit.cover,
                                              width: 190.w,
                                              height: 161.h,
                                            ),
                                            Icon(
                                              Icons.play_circle_fill,
                                              size: 50.sp,
                                              color: widget.sender
                                                  ? colorScheme.primary
                                                  : colorScheme.onSurface,
                                            ),
                                          ],
                                        );
                                      } else {
                                        return Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            Icon(
                                              Icons.play_circle_fill,
                                              size: 50.sp,
                                              color: widget.sender
                                                  ? colorScheme.primary
                                                  : colorScheme.onSurface,
                                            ),
                                          ],
                                        );
                                      }
                                    },
                                    error:
                                        (Object error, StackTrace stackTrace) {
                                      return Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Icon(
                                            Icons.play_circle_fill,
                                            size: 50.sp,
                                            color: widget.sender
                                                ? colorScheme.primary
                                                : colorScheme.onSurface,
                                          ),
                                        ],
                                      );
                                    },
                                    loading: () {
                                      return Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Icon(
                                            Icons.play_circle_fill,
                                            size: 50.sp,
                                            color: colorScheme.onSurface,
                                          ),
                                        ],
                                      );
                                    },
                                  )
                                : Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Icon(
                                        Icons.play_circle_fill,
                                        size: 50.sp,
                                        color: colorScheme.onSurface,
                                      ),
                                    ],
                                  ))
                    : _isLoading
                        ? Center(
                            child: CircularProgressIndicator(
                              color: widget.sender
                                  ? colorScheme.primary
                                  : colorScheme.onSurface,
                              strokeWidth: 2,
                            ),
                          )
                        : InkWell(
                            onTap: () async {
                              setState(() {
                                _isLoading = true;
                              });
                              await MediaEncryptionService()
                                  .decryptFromDownloadUrl(
                                downloadUrl: widget.message.media!.url!,
                                ivBase64: widget.message.media!.iv!,
                                identifier: widget.chatRoomId,
                                widgetRef: ref,
                                onSuccess: (file) {
                                  widget.isGroup
                                      ? LocalGroupChatService
                                          .updateGroupMediaLocalPath(
                                              groupId: widget.chatRoomId,
                                              messageId:
                                                  widget.message.messageId,
                                              localPath: file.path)
                                      : LocalChatService().updateMediaLocalPath(
                                          chatRoomId: widget.chatRoomId,
                                          messageId: widget.message.messageId,
                                          localPath: file.path,
                                        );
                                  setState(() {
                                    _isLoading = false;
                                  });
                                },
                                onFailed: (error) {
                                  CustomSnackBar(context).show(message: error);
                                  setState(() {
                                    _isLoading = false;
                                  });
                                },
                              );
                            },
                            child: Icon(
                              Icons.downloading,
                              color: widget.sender
                                  ? colorScheme.primary
                                  : colorScheme.onSurface,
                              size: 50.sp,
                            ),
                          ),
              ),
            ),
          ],
          if (widget.message.type == MessageType.gift)
            Positioned(
                top: 10.h,
                right: 10.w,
                child: Container(
                  decoration: BoxDecoration(boxShadow: [
                    BoxShadow(
                      color: colorScheme.shadow.withValues(alpha: 0.2),
                      blurRadius: 4,
                      spreadRadius: 1,
                      offset: const Offset(0, 2),
                    ),
                  ]),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        R.images.points,
                        height: 20.h,
                        width: 20.h,
                      ),
                      SizedBox(
                        width: 5.w,
                      ),
                      Text(
                        "${widget.message.giftPoints}",
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: widget.fontSize?.sp ?? 16.sp,
                          color: colorScheme.onSurface,
                        ),
                      )
                    ],
                  ),
                )),
          if (widget.message.type != MessageType.document &&
              widget.message.type != MessageType.audio)
            Positioned(
              bottom: 3.h,
              right: 5.w,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.message.isStarred) ...[
                    Icon(
                      Icons.star,
                      size: 10.sp,
                      color: widget.sender
                          ? colorScheme.primary
                          : colorScheme.onSurface,
                    ),
                    SizedBox(width: 4.w),
                  ],
                  Text(
                    formatTimestamp(widget.message.timestamp),
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 10.sp,
                      color: widget.sender
                          ? colorScheme.primary
                          : colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  String formatTimestamp(DateTime dateTime) {
    return DateFormat('hh:mm a').format(dateTime);
  }
}
