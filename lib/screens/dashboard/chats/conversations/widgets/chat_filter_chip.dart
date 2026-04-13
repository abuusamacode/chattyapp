import 'package:chattik/global_widgets/dialog_box/confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../model/chat_filter_model.dart';
import '../provider/chat_filter_provider.dart';
import '../provider/filtered_conversations_provider.dart';

class ChatFilterChip extends ConsumerWidget {
  final ChatFilterModel filter;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const ChatFilterChip({
    super.key,
    required this.filter,
    required this.isSelected,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Get conversation count for this filter
    final conversationCount =
        ref.watch(filterConversationCountProvider(filter));

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: EdgeInsets.only(right: 15.w),
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 5.h),
        decoration: BoxDecoration(
          color:
              isSelected ? colorScheme.primary : colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(10.r),
          border: null,
          boxShadow: null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Filter icon based on type
            _buildFilterIcon(colorScheme) ?? Container(),

            if (_buildFilterIcon(colorScheme) != null) SizedBox(width: 6.w),

            // Filter name
            Text(
              filter.name,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 14.sp,
                color:
                    isSelected ? colorScheme.onPrimary : colorScheme.tertiary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),

            // Conversation count (only show if > 0 and not selected)
            if (conversationCount > 0) ...[
              SizedBox(width: 6.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color:
                      isSelected ? colorScheme.onPrimary : colorScheme.primary,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  '$conversationCount',
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 10.sp,
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],

            // Delete icon for custom filters (show on long press or when selected)
            if (!filter.isDefault && isSelected) ...[
              SizedBox(width: 6.w),
              GestureDetector(
                onTap: () => _showDeleteDialog(context, ref),
                child: Icon(
                  Icons.close,
                  size: 16.sp,
                  color: colorScheme.onPrimary.withOpacity(0.7),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget? _buildFilterIcon(ColorScheme colorScheme) {
    IconData? iconData;

    switch (filter.type) {
      case ChatFilterType.all:
        return null; // No icon for "All"
      case ChatFilterType.unread:
        iconData = Icons.mark_chat_unread_outlined;
        break;
      case ChatFilterType.groups:
        iconData = Icons.group_outlined;
        break;
      case ChatFilterType.archived:
        iconData = Icons.archive_outlined;
        break;
      case ChatFilterType.broadcast:
        iconData = Icons.campaign_outlined;
        break;
      case ChatFilterType.custom:
        iconData = Icons.filter_list_outlined;
        break;
    }

    return Icon(
      iconData,
      size: 16.sp,
      color: isSelected ? colorScheme.onPrimary : colorScheme.tertiary,
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    ConfirmationDialog().show(
        context: context,
        title: "Delete Filter",
        description: "Are you sure you want to delete ${filter.name}?",
        onCancel: () {
          Navigator.pop(context);
        },
        onConfirm: () async {
          Navigator.pop(context);
          await ref
              .read(chatFilterNotifierProvider.notifier)
              .deleteFilter(filter.id);

          // Reset to "All" filter
          final allFilters = await ref.read(chatFiltersStreamProvider.future);
          final allFilter = allFilters.firstWhere(
            (f) => f.type == ChatFilterType.all,
            orElse: () => getDefaultFilters().first,
          );
          ref.read(selectedChatFilterProvider.notifier).state = allFilter;
        });
  }
}
