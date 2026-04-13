import 'package:chattik/l10n/app_localizations.dart' show AppLocalizations;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../model/chat_filter_model.dart';
import '../provider/chat_filter_provider.dart';

class ReorderFiltersDialog extends ConsumerStatefulWidget {
  const ReorderFiltersDialog({super.key});

  @override
  ConsumerState<ReorderFiltersDialog> createState() =>
      _ReorderFiltersDialogState();
}

class _ReorderFiltersDialogState extends ConsumerState<ReorderFiltersDialog> {
  List<ChatFilterModel> _filters = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final filters = ref.read(ensureFiltersProvider);
      setState(() {
        // Only include non-default filters that can be reordered
        _filters = filters.where((filter) => !filter.isDefault).toList();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.reorder,
                  color: colorScheme.primary,
                  size: 24.sp,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    'Reorder Filters',
                    style: textTheme.titleLarge?.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    Icons.close,
                    color: colorScheme.tertiaryFixedDim,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              'Long press and drag to reorder your custom filters',
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 14.sp,
                color: colorScheme.tertiaryFixedDim,
              ),
            ),
            SizedBox(height: 20.h),

            // Filters list
            if (_filters.isEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.filter_list_off,
                        size: 48.sp,
                        color: colorScheme.tertiaryFixedDim,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'No custom filters to reorder',
                        style: textTheme.bodyLarge?.copyWith(
                          color: colorScheme.tertiary,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Create custom filters to organize them',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.tertiaryFixedDim,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: ReorderableListView.builder(
                  itemCount: _filters.length,
                  onReorder: _onReorder,
                  itemBuilder: (context, index) {
                    final filter = _filters[index];
                    return _buildFilterItem(
                        filter, index, colorScheme, textTheme);
                  },
                ),
              ),

            if (_filters.isNotEmpty) ...[
              SizedBox(height: 20.h),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(AppLocalizations.of(context)!.cancel),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveReorder,
                      child: _isLoading
                          ? SizedBox(
                              height: 20.h,
                              width: 20.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colorScheme.onPrimary,
                              ),
                            )
                          : Text(AppLocalizations.of(context)!.saveOrder),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFilterItem(
    ChatFilterModel filter,
    int index,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Card(
      key: ValueKey(filter.id),
      margin: EdgeInsets.only(bottom: 8.h),
      elevation: 2,
      child: ListTile(
        leading: Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(
            _getFilterIcon(filter.type),
            size: 20.sp,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          filter.name,
          style: textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          _getFilterDescription(filter),
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.tertiaryFixedDim,
          ),
        ),
        trailing: Icon(
          Icons.drag_handle,
          color: colorScheme.tertiaryFixedDim,
        ),
      ),
    );
  }

  IconData _getFilterIcon(ChatFilterType type) {
    switch (type) {
      case ChatFilterType.unread:
        return Icons.mark_chat_unread_outlined;
      case ChatFilterType.groups:
        return Icons.group_outlined;
      case ChatFilterType.archived:
        return Icons.archive_outlined;
      case ChatFilterType.broadcast:
        return Icons.campaign_outlined;
      case ChatFilterType.custom:
        return Icons.filter_list_outlined;
      default:
        return Icons.filter_list_outlined;
    }
  }

  String _getFilterDescription(ChatFilterModel filter) {
    switch (filter.type) {
      case ChatFilterType.unread:
        return 'Shows conversations with unread messages';
      case ChatFilterType.groups:
        return 'Shows group conversations';
      case ChatFilterType.archived:
        return 'Shows archived conversations';
      case ChatFilterType.broadcast:
        return 'Shows broadcast lists';
      case ChatFilterType.custom:
        return 'Custom filter with selected chats';
      default:
        return 'Shows all conversations';
    }
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final item = _filters.removeAt(oldIndex);
      _filters.insert(newIndex, item);
    });
  }

  Future<void> _saveReorder() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Get all filters including default ones to maintain their order
      final allFilters = ref.read(ensureFiltersProvider);
      final defaultFilters = allFilters.where((f) => f.isDefault).toList();

      // Create the reordered list with default filters first, then custom filters
      final reorderedIds = [
        ...defaultFilters.map((f) => f.id),
        ..._filters.map((f) => f.id),
      ];

      await ref
          .read(chatFilterNotifierProvider.notifier)
          .reorderFilters(reorderedIds);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.filterOrderSavedSuccessfully),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.failedToSaveFilterOrder),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
