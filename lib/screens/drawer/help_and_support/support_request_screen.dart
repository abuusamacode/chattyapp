import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/popup_menu/custom_popup_menu.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/drawer/help_and_support/model/support_category_model.dart';
import 'package:chattik/screens/drawer/help_and_support/provider/support_categories_provider.dart';
import 'package:chattik/screens/drawer/help_and_support/widget/ticket_request_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../../global_widgets/buttons/custom_main_button.dart';
import '../../../global_widgets/form_field/custom_form_field.dart';
import '../../../app_data/resources/resource.dart';
import 'provider/support_request_provider.dart';
import 'support_request_detail_screen.dart';

class SupportRequestScreen extends ConsumerStatefulWidget {
  const SupportRequestScreen({super.key});

  @override
  ConsumerState<SupportRequestScreen> createState() =>
      _SupportRequestScreenState();
}

class _SupportRequestScreenState extends ConsumerState<SupportRequestScreen> {
  String? _selectedCategory;
  String? _selectedSubCategory;
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  final List<PlatformFile> _attachments = [];
  bool _isUploading = false;
  List<SupportCategoryModel> _categories = [];
  final Set<String> _allowedExtensions = {
    'png',
    'jpg',
    'jpeg',
    'gif',
    'pdf',
    'txt',
    'csv',
    'mp4',
    'mov',
    'zip',
    'doc',
    'docx',
    'xls',
    'xlsx'
  };
  static const int _maxFileSizeBytes = 10 * 1024 * 1024; // 10 MB per file
  static const int _maxAttachments = 5; // max files per ticket
  List<double> _uploadProgress = []; // per-file progress 0..1

  bool get _meetsMinLengths =>
      _subjectController.text.trim().length >= 10 &&
      _messageController.text.trim().length >= 30;

  @override
  void initState() {
    _fetchCategories();
    super.initState();
  }

  Future<void> _fetchCategories() async {
    final categories = await ref.read(supportCategoriesProvider.future);
    if (mounted) {
      setState(() {
        _categories = categories;
      });
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _pickAttachments() async {
    final result = await FilePicker.platform
        .pickFiles(allowMultiple: true, withData: true);
    if (result == null) return;
    int availableSlots = _maxAttachments - _attachments.length;
    if (availableSlots <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                '${AppLocalizations.of(context)!.youCanAttachUpTo} $_maxAttachments '
                'files')),
      );
      return;
    }

    final toAdd = <PlatformFile>[];
    for (final f in result.files) {
      if (availableSlots <= 0) break;
      final bytes = f.bytes;
      if (bytes == null) continue;
      final ext = f.extension?.toLowerCase() ?? '';
      if (!_allowedExtensions.contains(ext)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Unsupported file type: .${ext.isEmpty ? 'unknown' : ext}')),
        );
        continue;
      }
      if (bytes.lengthInBytes > _maxFileSizeBytes) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  '${f.name} exceeds ${(_maxFileSizeBytes / (1024 * 1024)).toStringAsFixed(0)} MB limit')),
        );
        continue;
      }
      toAdd.add(f);
      availableSlots--;
    }
    if (toAdd.isEmpty) return;
    setState(() {
      _attachments.addAll(toAdd);
    });
  }

  void _removeAttachment(int index) {
    setState(() {
      _attachments.removeAt(index);
    });
  }

  String _guessContentType(String fileName) {
    final name = fileName.toLowerCase();
    if (name.endsWith('.png')) return 'image/png';
    if (name.endsWith('.jpg') || name.endsWith('.jpeg')) return 'image/jpeg';
    if (name.endsWith('.gif')) return 'image/gif';
    if (name.endsWith('.pdf')) return 'application/pdf';
    if (name.endsWith('.txt')) return 'text/plain';
    if (name.endsWith('.csv')) return 'text/csv';
    if (name.endsWith('.mp4')) return 'video/mp4';
    if (name.endsWith('.mov')) return 'video/quicktime';
    if (name.endsWith('.zip')) return 'application/zip';
    if (name.endsWith('.doc')) return 'application/msword';
    if (name.endsWith('.docx')) {
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    }
    if (name.endsWith('.xls')) return 'application/vnd.ms-excel';
    if (name.endsWith('.xlsx')) {
      return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
    }
    return 'application/octet-stream';
  }

  Future<void> _submitTicket() async {
    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();

    if ((_selectedCategory == null) || (_selectedSubCategory == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context)!
                .pleaseSelectCategoryAndSubCategory)),
      );
      return;
    }
    if (subject.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                AppLocalizations.of(context)!.subjectAndMessageAreRequired)),
      );
      return;
    }
    if (subject.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context)!
                .subjectMustBeAtLeast10Characters)),
      );
      return;
    }
    if (message.length < 30) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context)!
                .messageMustBeAtLeast30Characters)),
      );
      return;
    }

    final notifier = ref.read(supportRequestFormProvider.notifier);
    String requestId;
    try {
      requestId = await notifier.createRequest(
        category: _selectedCategory!,
        subCategory: _selectedSubCategory!,
        subject: subject,
        message: message,
      );
    } catch (e) {
      return;
    }

    final state = ref.read(supportRequestFormProvider);
    state.when(
      data: (_) async {
        if (_attachments.isNotEmpty) {
          setState(() {
            _isUploading = true;
            _uploadProgress = List<double>.filled(_attachments.length, 0.0);
          });
          final service = ref.read(supportRequestServiceProvider);
          for (int i = 0; i < _attachments.length; i++) {
            final f = _attachments[i];
            try {
              await service.uploadAttachmentWithProgress(
                requestId: requestId,
                bytes: f.bytes!,
                fileName: f.name,
                contentType: _guessContentType(f.name),
                onProgress: (p) {
                  if (!mounted) return;
                  setState(() => _uploadProgress[i] = p);
                },
              );
              if (mounted) setState(() => _uploadProgress[i] = 1.0);
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content:
                          Text(AppLocalizations.of(context)!.failedToUpload)),
                );
              }
            }
          }
          setState(() => _isUploading = false);
        }
        _subjectController.clear();
        _messageController.clear();
        setState(() {
          _attachments.clear();
          _uploadProgress = [];
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(AppLocalizations.of(context)!.ticketSubmitted)),
          );
        }
      },
      loading: () {},
      error: (e, _) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.failedToSubmit)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isSubmitting =
        ref.watch(supportRequestFormProvider).isLoading || _isUploading;
    final canSubmit = !isSubmitting &&
        _meetsMinLengths &&
        _selectedCategory != null &&
        _selectedSubCategory != null;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context)!.supportRequest,
          style: textTheme.bodyLarge?.copyWith(fontSize: 20.sp),
        ),
        leading: CustomBackButton(),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 40.h),
              Center(
                child: Text(AppLocalizations.of(context)!.submitANewRequest,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp)),
              ),
              SizedBox(height: 10.h),
              Container(
                padding: EdgeInsets.all(12.h),
                width: double.infinity,
                decoration: R.decorations.getContainerBoxDecoration(
                  buildContext: context,
                  color: colorScheme.surface,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: CustomPopupMenu(
                              onSelected: (value) {
                                setState(() {
                                  _selectedCategory = value;
                                });
                              },
                              icon: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12.w, vertical: 16.w),
                                decoration: BoxDecoration(
                                  color: colorScheme.secondaryContainer,
                                  borderRadius: BorderRadius.circular(6.r),
                                  border: Border.all(
                                    color: colorScheme.outline,
                                    width: 1.w,
                                  ),
                                ),
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        _selectedCategory ??
                                            AppLocalizations.of(context)!
                                                .category,
                                        style: textTheme.bodySmall?.copyWith(
                                          fontSize: 14.sp,
                                          color: colorScheme.tertiaryFixed,
                                        ),
                                      ),
                                      SizedBox(width: 5.w),
                                      Icon(
                                        Icons.expand_more,
                                        size: 20.sp,
                                        color: colorScheme.tertiaryFixed,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              choices: _categories.map((e) => e.name).toList()),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: CustomPopupMenu(
                              onSelected: (value) {
                                setState(() {
                                  _selectedSubCategory = value;
                                });
                              },
                              icon: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12.w, vertical: 16.w),
                                decoration: BoxDecoration(
                                  color: colorScheme.secondaryContainer,
                                  borderRadius: BorderRadius.circular(6.r),
                                  border: Border.all(
                                    color: colorScheme.outline,
                                    width: 1.w,
                                  ),
                                ),
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        _selectedSubCategory ??
                                            AppLocalizations.of(context)!
                                                .subCategory,
                                        style: textTheme.bodySmall?.copyWith(
                                          fontSize: 14.sp,
                                          color: colorScheme.tertiaryFixed,
                                        ),
                                      ),
                                      SizedBox(width: 5.w),
                                      Icon(
                                        Icons.expand_more,
                                        size: 20.sp,
                                        color: colorScheme.tertiaryFixed,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              choices: _selectedCategory == null
                                  ? []
                                  : _categories
                                      .firstWhere(
                                          (c) => c.name == _selectedCategory)
                                      .subcategories
                                      .map((e) => e.name)
                                      .toList()),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    CustomFormField(
                        hintText: AppLocalizations.of(context)!.subject,
                        controller: _subjectController,
                        onChanged: (_) => setState(() {}),
                        validator: (v) {
                          final s = (v ?? '').trim();
                          if (s.isEmpty) {
                            return AppLocalizations.of(context)!
                                .subjectIsRequired;
                          }
                          if (s.length < 10) {
                            return AppLocalizations.of(context)!
                                .minimum10Characters;
                          }

                          if (s.length > 100) {
                            return AppLocalizations.of(context)!
                                .maximum100Characters;
                          }
                          return null;
                        }),
                    SizedBox(height: 4.h),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${_subjectController.text.trim().length}/100',
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 12.sp,
                          color: _subjectController.text.trim().length >= 10
                              ? colorScheme.tertiaryFixed
                              : colorScheme.error,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    CustomFormField(
                        maxLine: 4,
                        hintText: AppLocalizations.of(context)!.message,
                        controller: _messageController,
                        onChanged: (_) => setState(() {}),
                        validator: (v) {
                          final s = (v ?? '').trim();
                          if (s.isEmpty) {
                            return AppLocalizations.of(context)!
                                .messageIsRequired;
                          }
                          if (s.length < 30) {
                            return AppLocalizations.of(context)!
                                .minimum30Characters;
                          }
                          if (s.length > 1000) {
                            return AppLocalizations.of(context)!
                                .maximum1000Characters;
                          }
                          return null;
                        }),
                    SizedBox(height: 4.h),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${_messageController.text.trim().length}/1000',
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 12.sp,
                          color: _messageController.text.trim().length >= 30
                              ? colorScheme.tertiaryFixed
                              : colorScheme.error,
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Transform.rotate(
                          angle: 0.785,
                          child: Icon(
                            Icons.attach_file,
                            color: colorScheme.secondaryFixed,
                            size: 12.h,
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Text(AppLocalizations.of(context)!.attachment,
                            style: textTheme.bodySmall?.copyWith(
                                fontSize: 12.sp,
                                color: colorScheme.tertiaryFixed)),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: isSubmitting ? null : _pickAttachments,
                          icon: const Icon(Icons.add),
                          label: Text(AppLocalizations.of(context)!.add),
                        ),
                      ],
                    ),
                    if (_attachments.isNotEmpty) ...[
                      SizedBox(height: 8.h),
                      Column(
                        children: List.generate(_attachments.length, (i) {
                          final f = _attachments[i];
                          final isImage = ['png', 'jpg', 'jpeg', 'gif']
                              .contains((f.extension ?? '').toLowerCase());
                          return Container(
                            margin: EdgeInsets.only(bottom: 8.h),
                            padding: EdgeInsets.all(8.w),
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              borderRadius: BorderRadius.circular(8.r),
                              border:
                                  Border.all(color: colorScheme.outlineVariant),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                if (isImage && f.bytes != null)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6.r),
                                    child: Image.memory(
                                      f.bytes!,
                                      width: 48.w,
                                      height: 48.w,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                else
                                  Icon(Icons.insert_drive_file,
                                      size: 36.w, color: colorScheme.secondary),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        f.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.bodyMedium,
                                      ),
                                      if (_uploadProgress.isNotEmpty)
                                        Column(
                                          children: [
                                            SizedBox(height: 6.h),
                                            LinearProgressIndicator(
                                              value: _uploadProgress.length > i
                                                  ? _uploadProgress[i]
                                                  : null,
                                              minHeight: 6,
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                IconButton(
                                  icon: const Icon(Icons.close),
                                  onPressed: isSubmitting
                                      ? null
                                      : () => _removeAttachment(i),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ],
                    SizedBox(height: 15.h),
                    CustomMainButton(
                      buttonText: isSubmitting
                          ? AppLocalizations.of(context)!.submitting
                          : AppLocalizations.of(context)!.submitATicket,
                      onPressed: canSubmit ? _submitTicket : null,
                    )
                  ],
                ),
              ),
              SizedBox(height: 17.h),
              Text(AppLocalizations.of(context)!.requestList,
                  style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp)),
              SizedBox(height: 15.h),
              Consumer(builder: (context, ref, _) {
                final requestsAsync = ref.watch(supportRequestsStreamProvider);
                return requestsAsync.when(
                  data: (items) {
                    if (items.isEmpty) {
                      return Text(AppLocalizations.of(context)!.noRequestsYet,
                          style: textTheme.bodyMedium);
                    }
                    return Column(
                      children: items.map((ticket) {
                        final isOpen = ticket.status.toLowerCase() != 'closed';
                        return GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SupportRequestDetailScreen(
                                    requestId: ticket.id),
                              ),
                            );
                          },
                          child: TicketRequestTile(
                            ticketId: ticket.id,
                            isOpen: isOpen,
                          ),
                        );
                      }).toList(),
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Text(
                      AppLocalizations.of(context)!.failedToLoad,
                      style: textTheme.bodyMedium),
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
