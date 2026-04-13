import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'model/support_request_model.dart';
import 'provider/support_request_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:chattik/app_data/service/encryption/media_encryption_service.dart';
import 'widget/support_messages_widget.dart';

class SupportRequestDetailScreen extends ConsumerWidget {
  final String requestId;
  const SupportRequestDetailScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(supportRequestServiceProvider);
    return FutureBuilder<SupportRequestModel?>(
      future: service.getRequestById(requestId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final model = snapshot.data;
        if (model == null) {
          return Scaffold(
            appBar: AppBar(
                title: Text(AppLocalizations.of(context)!.supportRequest)),
            body: Center(
                child: Text(AppLocalizations.of(context)!.requestNotFound)),
          );
        }
        return _SupportDetailContent(
          requestId: model.id,
          model: model,
          ref: ref,
        );
      },
    );
  }
}

class _SupportDetailContent extends ConsumerStatefulWidget {
  final String requestId;
  final SupportRequestModel model;
  final WidgetRef ref;

  const _SupportDetailContent({
    required this.requestId,
    required this.model,
    required this.ref,
  });

  @override
  ConsumerState<_SupportDetailContent> createState() =>
      _SupportDetailContentState();
}

class _SupportDetailContentState extends ConsumerState<_SupportDetailContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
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

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(widget.model.id, style: textTheme.bodyLarge),
          leading: CustomBackButton(),
          bottom: TabBar(
            controller: _tabController,
            labelStyle: textTheme.bodyMedium,
            tabs: [
              Tab(text: AppLocalizations.of(context)!.message),
              Tab(text: AppLocalizations.of(context)!.attachments),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            // Messages Tab
            _MessagesTab(requestId: widget.model.id),
            // Attachments Tab
            _AttachmentsTab(
              requestId: widget.model.id,
              colorScheme: colorScheme,
              textTheme: textTheme,
              model: widget.model,
            ),
          ],
        ),
        // Show attachment upload button on attachments tab only
        floatingActionButton: _tabController.index == 1
            ? FloatingActionButton.extended(
                onPressed: () async {
                  final result = await FilePicker.platform
                      .pickFiles(allowMultiple: true, withData: true);
                  if (result == null) return;
                  final service = ref.read(supportRequestServiceProvider);
                  for (final f in result.files) {
                    final bytes = f.bytes;
                    if (bytes == null) {
                      continue; // skip if missing in-memory data
                    }
                    final name = f.name;
                    try {
                      await service.uploadAttachment(
                        requestId: widget.model.id,
                        bytes: bytes,
                        fileName: name,
                      );
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(
                                  AppLocalizations.of(context)!.failedToUpload),
                              backgroundColor: Colors.red),
                        );
                      }
                    }
                  }
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(
                              AppLocalizations.of(context)!.uploadComplete),
                          backgroundColor: Colors.green),
                    );
                  }
                },
                label: Text(AppLocalizations.of(context)!.addAttachment),
                icon: const Icon(Icons.attach_file),
              )
            : null,
      ),
    );
  }
}

/// Messages Tab - Shows the request details and messages
class _MessagesTab extends ConsumerStatefulWidget {
  final String requestId;

  const _MessagesTab({required this.requestId});

  @override
  ConsumerState<_MessagesTab> createState() => _MessagesTabState();
}

class _MessagesTabState extends ConsumerState<_MessagesTab> {
  late bool _isKeyboardOpen;
  late double _lastViewInsetBottom = 0;
  // Cache the future to prevent FutureBuilder from rebuilding on every keyboard state change
  late Future<SupportRequestModel?> _cachedRequestFuture;

  @override
  void initState() {
    super.initState();
    // Create the future only once
    _cachedRequestFuture = ref
        .read(supportRequestServiceProvider)
        .getRequestById(widget.requestId);
    _isKeyboardOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    // Detect keyboard state change
    final currentViewInsetBottom = MediaQuery.of(context).viewInsets.bottom;

    // Schedule rebuild if keyboard state changed
    if (currentViewInsetBottom != _lastViewInsetBottom) {
      _lastViewInsetBottom = currentViewInsetBottom;
      _isKeyboardOpen = currentViewInsetBottom > 0;

      // Schedule a rebuild if keyboard state actually changed
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {});
        }
      });
    }

    // Use the cached future - it won't change on every build
    return FutureBuilder<SupportRequestModel?>(
      future: _cachedRequestFuture,
      builder: (context, snapshot) {
        final colorScheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final model = snapshot.data;
        if (model == null) {
          return Center(
            child: Text(AppLocalizations.of(context)!.requestNotFound),
          );
        }

        return Column(
          children: [
            // Request Details Section - Hidden when keyboard is open
            if (!_isKeyboardOpen)
              SingleChildScrollView(
                child: Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    border: Border(
                      bottom: BorderSide(
                        color: colorScheme.outlineVariant,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _kv(AppLocalizations.of(context)!.status, model.status,
                          textTheme),
                      SizedBox(height: 8.h),
                      _kv(AppLocalizations.of(context)!.category,
                          model.category, textTheme),
                      SizedBox(height: 8.h),
                      _kv(AppLocalizations.of(context)!.subCategory,
                          model.subCategory, textTheme),
                      SizedBox(height: 12.h),
                      Text(AppLocalizations.of(context)!.subject,
                          style: textTheme.titleSmall),
                      SizedBox(height: 4.h),
                      Text(model.subject, style: textTheme.bodySmall),
                      SizedBox(height: 12.h),
                      Text(AppLocalizations.of(context)!.message,
                          style: textTheme.titleSmall),
                      SizedBox(height: 4.h),
                      Text(model.message, style: textTheme.bodySmall),
                      SizedBox(height: 12.h),
                      _kv(AppLocalizations.of(context)!.created,
                          _format(model.createdAt), textTheme),
                    ],
                  ),
                ),
              ),
            // Messages Section - Takes remaining space
            // Use const key to preserve widget identity across rebuilds
            Expanded(
              child: _MessagesContent(requestId: widget.requestId),
            ),
          ],
        );
      },
    );
  }

  String _format(Timestamp ts) {
    final dt = ts.toDate();
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  Widget _kv(String k, String v, TextTheme textTheme) {
    return Row(
      children: [
        Text('$k: ',
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        Expanded(child: Text(v, style: textTheme.bodyMedium)),
      ],
    );
  }
}

/// Extracted messages content widget to prevent unnecessary rebuilds
/// This widget is only rebuilt when the requestId changes, not on parent keyboard state changes
class _MessagesContent extends ConsumerWidget {
  final String requestId;

  const _MessagesContent({required this.requestId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SupportMessagesWidget(requestId: requestId);
  }
}

/// Attachments Tab - Shows all attachments
class _AttachmentsTab extends ConsumerWidget {
  final String requestId;
  final ColorScheme colorScheme;
  final TextTheme textTheme;
  final SupportRequestModel model;

  const _AttachmentsTab({
    required this.requestId,
    required this.colorScheme,
    required this.textTheme,
    required this.model,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context)!.attachments,
              style: textTheme.titleMedium),
          SizedBox(height: 8.h),
          Expanded(
            child: _AttachmentsList(requestId: requestId),
          ),
        ],
      ),
    );
  }
}

class _AttachmentsList extends ConsumerWidget {
  final String requestId;
  const _AttachmentsList({required this.requestId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(supportRequestServiceProvider);
    return StreamBuilder(
      stream: service.streamAttachments(requestId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return Text(AppLocalizations.of(context)!.noAttachments);
        }
        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final a = items[index];
            return ListTile(
              leading: CustomProfileAvatar(
                size: 60.0,
                image: MediaEncryptionService().decryptFromDownloadUrl(
                  downloadUrl: a.url,
                  identifier: requestId,
                  ivBase64: a.iv,
                  widgetRef: ref,
                ),
                name: a.fileName,
                username: a.fileName,
              ),
              title: Text(a.fileName),
              subtitle: Text(
                  '${a.contentType} • ${(a.size / 1024).toStringAsFixed(1)} KB'),
            );
          },
        );
      },
    );
  }
}
