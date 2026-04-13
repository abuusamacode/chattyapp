import 'dart:io';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/service/local_chat_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_input_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/chat_bubbles/media_preview_screen.dart';
import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:chattik/app_data/service/encryption/media_encryption_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/base_message.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/helper/video_helper.dart';

class MediaLinksDocsScreen extends ConsumerStatefulWidget {
  final String chatId; // chatRoomId for individual, groupId for group
  final bool isGroup;
  final String? chatTitle;
  const MediaLinksDocsScreen(
      {super.key, required this.chatId, required this.isGroup, this.chatTitle});

  @override
  ConsumerState<MediaLinksDocsScreen> createState() =>
      _MediaLinksDocsScreenState();
}

class _MediaLinksDocsScreenState extends ConsumerState<MediaLinksDocsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(),
        title: Text(
          AppLocalizations.of(context)!.mediaLinksAndDocs,
          style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(48.h),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TabBar(
              controller: _tabController,
              indicatorColor: colorScheme.primary,
              labelColor: colorScheme.primary,
              unselectedLabelColor: colorScheme.tertiaryFixed,
              tabs: const [
                Tab(text: 'Media'),
                Tab(text: 'Gifts'),
                Tab(text: 'Docs'),
                Tab(text: 'Links'),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _MediaTab(chatId: widget.chatId, isGroup: widget.isGroup),
          _GiftsTab(chatId: widget.chatId, isGroup: widget.isGroup),
          _DocsTab(chatId: widget.chatId, isGroup: widget.isGroup),
          _LinksTab(chatId: widget.chatId, isGroup: widget.isGroup),
        ],
      ),
    );
  }
}

// MEDIA TAB
class _MediaTab extends ConsumerWidget {
  final String chatId;
  final bool isGroup;
  const _MediaTab({required this.chatId, required this.isGroup});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;

    final stream = isGroup
        ? LocalGroupChatService.watchMediaMessages(groupId: chatId)
        : LocalChatService.watchMediaMessages(chatRoomId: chatId);

    return StreamBuilder<List<dynamic>>(
      // dynamic -> LocalMessageModel or LocalGroupMessageModel
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data!;
        if (items.isEmpty) {
          return _EmptyStateWidget(
            icon: Icons.photo_library_outlined,
            title: AppLocalizations.of(context)!.noMedia,
            subtitle: AppLocalizations.of(context)!
                .photosVideosAndAudioWillAppearHere,
          );
        }

        return GridView.builder(
          padding: EdgeInsets.all(12.w),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8.h,
            crossAxisSpacing: 8.w,
            childAspectRatio: 1,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final local = items[index];
            final BaseMessage msg = isGroup
                ? (local as LocalGroupMessageModel).toRemote()
                : (local as LocalMessageModel).toRemote().asBaseMessage;

            final type = msg.type;
            final hasLocalPath = msg.media?.localPath != null &&
                msg.media!.localPath!.isNotEmpty;

            return _MediaTile(
              message: msg,
              chatId: chatId,
              isGroup: isGroup,
              isVideo: type == MessageType.video,
              isImage: type == MessageType.image,
              isAudio: type == MessageType.audio,
              hasLocalPath: hasLocalPath,
              background: colorScheme.secondaryContainer,
            );
          },
        );
      },
    );
  }
}

class _MediaTile extends ConsumerStatefulWidget {
  final BaseMessage message;
  final String chatId;
  final bool isGroup;
  final bool isVideo;
  final bool isImage;
  final bool isAudio;
  final bool hasLocalPath;
  final Color background;
  const _MediaTile({
    required this.message,
    required this.chatId,
    required this.isGroup,
    required this.isVideo,
    required this.isImage,
    required this.isAudio,
    required this.hasLocalPath,
    required this.background,
  });

  @override
  ConsumerState<_MediaTile> createState() => _MediaTileState();
}

class _MediaTileState extends ConsumerState<_MediaTile> {
  bool _loading = false;
  File? _thumb;
  bool _thumbLoading = false;

  @override
  void initState() {
    super.initState();
    _prepareThumb();
  }

  @override
  void didUpdateWidget(covariant _MediaTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldPath = oldWidget.message.media?.localPath ?? '';
    final newPath = widget.message.media?.localPath ?? '';
    if (oldPath != newPath ||
        oldWidget.message.messageId != widget.message.messageId) {
      _prepareThumb();
    }
  }

  Future<void> _prepareThumb() async {
    if (!widget.isVideo) return;
    final path = widget.message.media?.localPath;
    if (path == null || path.isEmpty || !File(path).existsSync()) {
      setState(() {
        _thumb = null;
      });
      return;
    }
    _thumbLoading = true;
    final file = await VideoHelper().getOrCreateCachedThumbnail(
      videoPath: path,
      cacheKey: widget.message.messageId,
    );
    if (!mounted) return;
    setState(() {
      _thumb = file;
      _thumbLoading = false;
    });
  }

  Future<void> _ensureLocalThen(void Function(String path) action) async {
    final media = widget.message.media;
    if (media == null) return;
    if (media.localPath != null &&
        media.localPath!.isNotEmpty &&
        File(media.localPath!).existsSync()) {
      action(media.localPath!);
      return;
    }

    setState(() => _loading = true);
    await MediaEncryptionService().decryptFromDownloadUrl(
      downloadUrl: media.url!,
      ivBase64: media.iv!,
      identifier: widget.chatId,
      widgetRef: ref,
      onSuccess: (file) async {
        if (widget.isGroup) {
          await LocalGroupChatService.updateGroupMediaLocalPath(
            groupId: widget.chatId,
            messageId: widget.message.messageId,
            localPath: file.path,
          );
        } else {
          await LocalChatService().updateMediaLocalPath(
            chatRoomId: widget.chatId,
            messageId: widget.message.messageId,
            localPath: file.path,
          );
        }
        // Generate thumbnail after saving localPath
        if (widget.isVideo) {
          _thumb = await VideoHelper().getOrCreateCachedThumbnail(
            videoPath: file.path,
            cacheKey: widget.message.messageId,
          );
        }
        action(file.path);
        setState(() => _loading = false);
      },
      onFailed: (err) {
        if (mounted) {
          CustomSnackBar(context).show(message: err);
          setState(() => _loading = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    Widget inner;
    if (widget.isAudio) {
      inner = Center(
        child: Icon(Icons.audiotrack, color: colorScheme.primary),
      );
    } else if (widget.isImage && widget.hasLocalPath) {
      inner = Image.file(
        File(widget.message.media!.localPath!),
        fit: BoxFit.cover,
      );
    } else if (widget.isVideo && widget.hasLocalPath) {
      inner = Stack(
        fit: StackFit.expand,
        children: [
          if (_thumb != null)
            Image.file(_thumb!, fit: BoxFit.cover)
          else
            Container(color: widget.background),
          Center(
            child: Icon(Icons.play_circle_fill,
                color: colorScheme.primary, size: 42.sp),
          ),
          if (_thumb == null && _thumbLoading)
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.all(6.w),
                child: SizedBox(
                  width: 16.sp,
                  height: 16.sp,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      );
    } else {
      inner = Center(
        child: Icon(
          widget.isAudio
              ? Icons.headphones
              : (widget.isVideo ? Icons.videocam : Icons.image),
          color: colorScheme.primary,
        ),
      );
    }

    // get contact by id
    String? contactName;

    ContactsService()
        .getContactNameByPhone(widget.message.senderId)
        .then((name) {
      if (mounted) {
        setState(() {
          contactName = name;
        });
      }
    });

    return Material(
      color: widget.background,
      borderRadius: BorderRadius.circular(8.r),
      child: InkWell(
        onTap: _loading
            ? null
            : () async {
                if (widget.isAudio) {
                  await _ensureLocalThen(
                      (path) => ChatInputService().openLocalDocument(path));
                  return;
                }
                await _ensureLocalThen((localPath) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MediaPreviewScreen(
                        name:
                            contactName ?? widget.message.type.toShortString(),
                        timestamp: DateFormat('MMM dd, yyyy • HH:mm')
                            .format(widget.message.timestamp),
                        media: localPath,
                        type: widget.message.type.toShortString(),
                      ),
                    ),
                  );
                });
              },
        borderRadius: BorderRadius.circular(8.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(8.r), child: inner),
            if (_loading)
              Positioned.fill(
                child: Container(
                  color: Colors.black26,
                  child: Center(
                    child: SizedBox(
                      height: 24.sp,
                      width: 24.sp,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// GIFTS TAB
class _GiftsTab extends ConsumerWidget {
  final String chatId;
  final bool isGroup;
  const _GiftsTab({required this.chatId, required this.isGroup});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;

    final stream = isGroup
        ? LocalGroupChatService.watchGiftMessages(groupId: chatId)
        : LocalChatService.watchGiftMessages(chatRoomId: chatId);

    return StreamBuilder<List<dynamic>>(
      // dynamic -> LocalMessageModel or LocalGroupMessageModel
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data!;
        if (items.isEmpty) {
          return _EmptyStateWidget(
            icon: Icons.card_giftcard_outlined,
            title: AppLocalizations.of(context)!.noGifts,
            subtitle: AppLocalizations.of(context)!
                .giftsSharedInThisChatWillAppearHere,
          );
        }

        return GridView.builder(
          padding: EdgeInsets.all(12.w),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8.h,
            crossAxisSpacing: 8.w,
            childAspectRatio: 1,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final local = items[index];
            final BaseMessage msg = isGroup
                ? (local as LocalGroupMessageModel).toRemote()
                : (local as LocalMessageModel).toRemote().asBaseMessage;

            final hasLocalPath = msg.media?.localPath != null &&
                msg.media!.localPath!.isNotEmpty;

            return _MediaTile(
              message: msg,
              chatId: chatId,
              isGroup: isGroup,
              isVideo: false,
              isImage: true,
              isAudio: false,
              hasLocalPath: hasLocalPath,
              background: colorScheme.secondaryContainer,
            );
          },
        );
      },
    );
  }
}

// DOCS TAB
class _DocsTab extends ConsumerWidget {
  final String chatId;
  final bool isGroup;
  const _DocsTab({required this.chatId, required this.isGroup});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final stream = isGroup
        ? LocalGroupChatService.watchDocumentMessages(groupId: chatId)
        : LocalChatService.watchDocumentMessages(chatRoomId: chatId);

    return StreamBuilder<List<dynamic>>(
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data!;
        if (items.isEmpty) {
          return _EmptyStateWidget(
            icon: Icons.description_outlined,
            title: AppLocalizations.of(context)!.noDocuments,
            subtitle: AppLocalizations.of(context)!
                .documentsSharedInThisChatWillAppearHere,
          );
        }

        return ListView.separated(
          padding: EdgeInsets.all(12.w),
          itemCount: items.length,
          separatorBuilder: (_, __) =>
              Divider(color: colorScheme.outlineVariant),
          itemBuilder: (context, index) {
            final local = items[index];
            final BaseMessage msg = isGroup
                ? (local as LocalGroupMessageModel).toRemote()
                : (local as LocalMessageModel).toRemote().asBaseMessage;

            final name = msg.media?.documentName ??
                AppLocalizations.of(context)!.document;
            final ts = DateFormat('MMM dd, yyyy • HH:mm').format(msg.timestamp);

            return ListTile(
              leading: Icon(Icons.description, color: colorScheme.primary),
              title: Text(name,
                  style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp)),
              subtitle: Text(ts,
                  style: textTheme.bodySmall
                      ?.copyWith(color: colorScheme.tertiaryFixed)),
              trailing: Icon(Icons.open_in_new, color: colorScheme.primary),
              onTap: () async {
                final media = msg.media;
                if (media == null) return;

                if (media.localPath != null &&
                    media.localPath!.isNotEmpty &&
                    File(media.localPath!).existsSync()) {
                  ChatInputService().openLocalDocument(media.localPath!);
                  return;
                }

                await MediaEncryptionService().decryptFromDownloadUrl(
                  downloadUrl: media.url!,
                  ivBase64: media.iv!,
                  identifier: chatId,
                  widgetRef: ref,
                  onSuccess: (file) async {
                    if (isGroup) {
                      await LocalGroupChatService.updateGroupMediaLocalPath(
                        groupId: chatId,
                        messageId: msg.messageId,
                        localPath: file.path,
                      );
                    } else {
                      await LocalChatService().updateMediaLocalPath(
                        chatRoomId: chatId,
                        messageId: msg.messageId,
                        localPath: file.path,
                      );
                    }
                    ChatInputService().openLocalDocument(file.path);
                  },
                  onFailed: (err) => CustomSnackBar(context).show(message: err),
                );
              },
            );
          },
        );
      },
    );
  }
}

// LINKS TAB
class _LinksTab extends ConsumerWidget {
  final String chatId;
  final bool isGroup;
  const _LinksTab({required this.chatId, required this.isGroup});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final stream = isGroup
        ? LocalGroupChatService.watchLinkMessages(groupId: chatId)
        : LocalChatService.watchLinkMessages(chatRoomId: chatId);

    return StreamBuilder<List<dynamic>>(
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data!;
        if (items.isEmpty) {
          return _EmptyStateWidget(
            icon: Icons.link_outlined,
            title: AppLocalizations.of(context)!.noLinks,
            subtitle: AppLocalizations.of(context)!
                .linksSharedInThisChatWillAppearHere,
          );
        }

        return ListView.separated(
          padding: EdgeInsets.all(12.w),
          separatorBuilder: (_, __) =>
              Divider(color: colorScheme.outlineVariant),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final local = items[index];
            final BaseMessage msg = isGroup
                ? (local as LocalGroupMessageModel).toRemote()
                : (local as LocalMessageModel).toRemote().asBaseMessage;

            final urls = _extractUrls(msg.message);
            final ts = DateFormat('MMM dd, yyyy • HH:mm').format(msg.timestamp);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final url in urls)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.link, color: colorScheme.primary),
                    title: Text(url,
                        style: textTheme.bodyMedium
                            ?.copyWith(color: colorScheme.primary)),
                    subtitle: Text(ts,
                        style: textTheme.bodySmall
                            ?.copyWith(color: colorScheme.tertiaryFixed)),
                    onTap: () async => _openUrl(context, url),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  static final RegExp _urlRegex = RegExp(
    r'(https?:\/\/|www\.)[^\s]+',
    caseSensitive: false,
  );

  List<String> _extractUrls(String text) {
    return _urlRegex.allMatches(text).map((m) => m.group(0)!).toSet().toList();
  }

  Future<void> _openUrl(BuildContext context, String raw) async {
    var url = raw;
    if (!url.startsWith('http')) url = 'https://$url';
    final uri = Uri.parse(url);
    // if (!await canLaunchUrl(uri)) {
    //   CustomSnackBar(context).show(message: 'Cannot open link');
    //   return;
    // }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class _EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _EmptyStateWidget(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48.sp, color: colorScheme.tertiaryFixedDim),
          SizedBox(height: 12.h),
          Text(title,
              style: textTheme.bodyMedium
                  ?.copyWith(color: colorScheme.tertiaryFixedDim)),
          SizedBox(height: 8.h),
          Text(subtitle,
              style: textTheme.bodySmall
                  ?.copyWith(color: colorScheme.tertiaryFixedDim)),
        ],
      ),
    );
  }
}
