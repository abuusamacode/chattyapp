import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/form_field/custom_form_field.dart';
import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'provider/bug_feature_request_provider.dart';
import 'provider/bug_feature_request_provider.dart' as provider;
import 'package:chattik/screens/drawer/help_and_support/bug_feature_request_detail_screen.dart';

class BugFeatureRequestScreen extends ConsumerStatefulWidget {
  const BugFeatureRequestScreen({super.key});

  @override
  ConsumerState<BugFeatureRequestScreen> createState() => _State();
}

class _State extends ConsumerState<BugFeatureRequestScreen> {
  String _type = 'bug';
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<PlatformFile> _attachments = [];
  bool _isUploading = false;
  static const int _maxFileSizeBytes = 10 * 1024 * 1024; // 10 MB per file
  static const int _maxAttachments = 5;

  bool get _meetsMinLengths =>
      _titleController.text.trim().length >= 6 &&
      _descriptionController.text.trim().length >= 20;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final desc = _descriptionController.text.trim();
    if (!_meetsMinLengths) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AppLocalizations.of(context)!.failedToSubmit)));
      return;
    }

    final notifier = ref.read(bugFeatureFormProvider.notifier);
    String requestId;
    try {
      requestId = await notifier.createRequest(
          type: _type, title: title, description: desc);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AppLocalizations.of(context)!.failedToSubmit)));
      return;
    }

    // Upload attachments if any
    if (_attachments.isNotEmpty) {
      setState(() {
        _isUploading = true;
      });
      final svc = ref.read(provider.bugFeatureServiceProvider);
      for (final f in _attachments) {
        final bytes = f.bytes;
        if (bytes == null) continue;
        try {
          await svc.uploadAttachment(
              requestId: requestId, bytes: bytes, fileName: f.name);
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(AppLocalizations.of(context)!.failedToUpload)));
          }
        }
      }
      setState(() {
        _isUploading = false;
        _attachments.clear();
      });
    }

    // on success navigate to detail view
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.ticketSubmitted)),
      );
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => BugFeatureRequestDetailScreen(requestId: requestId)));
    }
  }

  Future<void> _pickAttachments() async {
    final result = await FilePicker.platform
        .pickFiles(allowMultiple: true, withData: true);
    if (result == null) return;
    int available = _maxAttachments - _attachments.length;
    final toAdd = <PlatformFile>[];
    for (final f in result.files) {
      if (available <= 0) break;
      final bytes = f.bytes;
      if (bytes == null) continue;
      if (bytes.lengthInBytes > _maxFileSizeBytes) continue;
      toAdd.add(f);
      available--;
    }
    if (toAdd.isEmpty) return;
    setState(() => _attachments.addAll(toAdd));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isSubmitting = ref.watch(bugFeatureFormProvider).isLoading;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Bug / Feature Request',
            style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp)),
        leading: const CustomBackButton(),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 24.h),
              Text('Select type', style: textTheme.bodyLarge),
              SizedBox(height: 8.h),
              Row(
                children: [
                  ChoiceChip(
                    label: Text('Bug'),
                    selected: _type == 'bug',
                    onSelected: (s) => setState(() => _type = 'bug'),
                  ),
                  SizedBox(width: 12.w),
                  ChoiceChip(
                    label: Text('Feature'),
                    selected: _type == 'feature',
                    onSelected: (s) => setState(() => _type = 'feature'),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              CustomFormField(
                hintText: 'Title',
                controller: _titleController,
                onChanged: (_) => setState(() {}),
                validator: (v) {
                  final s = (v ?? '').trim();
                  if (s.isEmpty) return 'Title is required';
                  if (s.length < 6) return 'Minimum 6 characters';
                  return null;
                },
              ),
              SizedBox(height: 8.h),
              CustomFormField(
                hintText: 'Describe the issue or feature request',
                controller: _descriptionController,
                maxLine: 6,
                onChanged: (_) => setState(() {}),
                validator: (v) {
                  final s = (v ?? '').trim();
                  if (s.isEmpty) return 'Description is required';
                  if (s.length < 20) return 'Minimum 20 characters';
                  return null;
                },
              ),
              SizedBox(height: 16.h),
              CustomMainButton(
                buttonText: isSubmitting ? 'Submitting' : 'Submit Request',
                onPressed: (!isSubmitting && _meetsMinLengths && !_isUploading)
                    ? _submit
                    : null,
              ),
              SizedBox(height: 24.h),
              if (_attachments.isNotEmpty) ...[
                SizedBox(height: 12.h),
                Text('Attachments', style: textTheme.bodyMedium),
                SizedBox(height: 8.h),
                Column(
                  children: List.generate(_attachments.length, (i) {
                    final f = _attachments[i];
                    return ListTile(
                      leading: Icon(Icons.insert_drive_file),
                      title: Text(f.name),
                      trailing: IconButton(
                        icon: Icon(Icons.close),
                        onPressed: () =>
                            setState(() => _attachments.removeAt(i)),
                      ),
                    );
                  }),
                ),
              ],
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _attachments.length >= _maxAttachments
                      ? null
                      : _pickAttachments,
                  icon: const Icon(Icons.add),
                  label: Text('Add attachments'),
                ),
              ),
              Text('Your requests',
                  style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp)),
              SizedBox(height: 12.h),
              Consumer(builder: (context, ref2, _) {
                final listAsync = ref2.watch(bugFeatureRequestsStreamProvider);
                return listAsync.when(
                  data: (items) {
                    if (items.isEmpty) return Text('No requests yet');
                    return Column(
                      children: items.map((it) {
                        return ListTile(
                          title: Text(it.title.isEmpty ? '—' : it.title),
                          subtitle: Text('${it.type} · ${it.status}'),
                          onTap: () {},
                        );
                      }).toList(),
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Text('Failed to load'),
                );
              }),
              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }
}
