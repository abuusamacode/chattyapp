import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'model/bug_feature_request_model.dart';

import 'model/support_attachment_model.dart';
import 'provider/bug_feature_request_provider.dart' as provider;

class BugFeatureRequestDetailScreen extends ConsumerWidget {
  final String requestId;
  const BugFeatureRequestDetailScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(provider.bugFeatureServiceProvider);
    return FutureBuilder<BugFeatureRequestModel?>(
      future: service.getRequestById(requestId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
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
        return _DetailContent(requestId: model.id, model: model, ref: ref);
      },
    );
  }
}

class _DetailContent extends ConsumerStatefulWidget {
  final String requestId;
  final BugFeatureRequestModel model;
  final WidgetRef ref;

  const _DetailContent(
      {required this.requestId, required this.model, required this.ref});

  @override
  ConsumerState<_DetailContent> createState() => _DetailContentState();
}

class _DetailContentState extends ConsumerState<_DetailContent> {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(widget.model.id, style: textTheme.bodyLarge),
        leading: const CustomBackButton(),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.model.type.toUpperCase()} · ${widget.model.status}',
                style: textTheme.titleMedium),
            SizedBox(height: 8.h),
            Text('Title', style: textTheme.titleSmall),
            SizedBox(height: 4.h),
            Text(widget.model.title, style: textTheme.bodyMedium),
            SizedBox(height: 12.h),
            Text('Description', style: textTheme.titleSmall),
            SizedBox(height: 4.h),
            Text(widget.model.description, style: textTheme.bodySmall),
            SizedBox(height: 12.h),
            Text('Attachments', style: textTheme.titleSmall),
            SizedBox(height: 8.h),
            Expanded(child: _AttachmentsList(requestId: widget.requestId)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await FilePicker.platform
              .pickFiles(allowMultiple: true, withData: true);
          if (result == null) return;
          final svc = ref.read(provider.bugFeatureServiceProvider);
          for (final f in result.files) {
            final bytes = f.bytes;
            if (bytes == null) continue;
            try {
              await svc.uploadAttachment(
                  requestId: widget.requestId, bytes: bytes, fileName: f.name);
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content:
                        Text(AppLocalizations.of(context)!.failedToUpload)));
              }
            }
          }
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(AppLocalizations.of(context)!.uploadComplete)));
          }
        },
        icon: const Icon(Icons.attach_file),
        label: Text(AppLocalizations.of(context)!.addAttachment),
      ),
    );
  }
}

class _AttachmentsList extends ConsumerWidget {
  final String requestId;
  const _AttachmentsList({required this.requestId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final svc = ref.watch(provider.bugFeatureServiceProvider);
    return StreamBuilder<List<SupportAttachmentModel>>(
      stream: svc.streamAttachments(requestId),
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
              leading: const Icon(Icons.insert_drive_file),
              title: Text(a.fileName),
              subtitle: Text(
                  '${a.contentType} • ${(a.size / 1024).toStringAsFixed(1)} KB'),
              onTap: () async {
                // tapped attachment - could open with url_launcher if desired
              },
            );
          },
        );
      },
    );
  }
}
