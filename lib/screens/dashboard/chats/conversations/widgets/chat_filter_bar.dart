import 'package:chattik/global_widgets/dialog_box/confirmation_dialog.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../model/chat_filter_model.dart';
import '../provider/chat_filter_provider.dart';
import '../widgets/chat_filter_chip.dart';
import 'create_filter_dialog.dart';
import 'contact_list_to_filter_dialog.dart';
import 'reorder_filters_dialog.dart';

class ChatFilterBar extends ConsumerWidget {
  const ChatFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Use the enhanced provider that always provides filters
    final filters = ref.watch(ensureFiltersProvider);
    final selectedFilter = ref.watch(selectedChatFilterProvider);
    final filtersAsync = ref.watch(chatFiltersStreamProvider);

    return Container(
      height: 50.h,
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Row(
          children: [
            // Display filters - always show at least default filters
            ...filters.map((filter) {
              final isSelected = selectedFilter?.id == filter.id ||
                  (selectedFilter == null && filter.type == ChatFilterType.all);

              return ChatFilterChip(
                filter: filter,
                isSelected: isSelected,
                onTap: () {
                  ref.read(selectedChatFilterProvider.notifier).state = filter;
                },
                onLongPress: !filter.isDefault
                    ? () {
                        _showFilterOptions(context, ref, filter);
                      }
                    // show reorder dialog for default filters
                    : () {
                        showDialog(
                          context: context,
                          builder: (context) => ReorderFiltersDialog(),
                        );
                      },
              );
            }),

            // Add new filter button - show loading state if filters are still initializing
            filtersAsync.when(
              data: (dbFilters) =>
                  _buildAddFilterButton(context, ref, colorScheme, textTheme),
              loading: () => _buildLoadingButton(colorScheme, textTheme),
              error: (_, __) =>
                  _buildAddFilterButton(context, ref, colorScheme, textTheme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddFilterButton(BuildContext context, WidgetRef ref,
      ColorScheme colorScheme, TextTheme textTheme) {
    return GestureDetector(
      onTap: () => _showCreateFilterOptions(context, ref),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add,
              size: 16.sp,
              color: colorScheme.primary,
            ),
            SizedBox(width: 4.w),
            Text(
              AppLocalizations.of(context)!.newL,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 14.sp,
                color: colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingButton(ColorScheme colorScheme, TextTheme textTheme) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 12.sp,
            height: 12.sp,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: colorScheme.primary,
            ),
          ),
          SizedBox(width: 6.w),
          Text(
            'Loading...',
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14.sp,
              color: colorScheme.tertiary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateFilterOptions(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => CreateFilterOptionsSheet(ref: ref),
    );
  }

  void _showFilterOptions(
      BuildContext context, WidgetRef ref, ChatFilterModel filter) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => FilterOptionsSheet(filter: filter, ref: ref),
    );
  }
}

class CreateFilterOptionsSheet extends StatelessWidget {
  final WidgetRef ref;

  const CreateFilterOptionsSheet({super.key, required this.ref});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.all(20.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: colorScheme.tertiaryFixedDim,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          SizedBox(height: 20.h),

          Text(
            AppLocalizations.of(context)!.createNewFilter,
            style: textTheme.titleLarge?.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 20.h),

          // Create custom filter
          ListTile(
            leading: Icon(Icons.filter_list, color: colorScheme.primary),
            title: Text(
              AppLocalizations.of(context)!.customFilter,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 14.sp,
                color: colorScheme.tertiary,
              ),
            ),
            subtitle: Text(
              AppLocalizations.of(context)!.createAFilterWithSpecificChats,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 12.sp,
                color: colorScheme.tertiaryFixedDim,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) =>
                    CreateFilterDialog(type: ChatFilterType.custom),
              );
            },
          ),

          // Create from contact list
          ListTile(
            leading: Icon(Icons.contacts, color: colorScheme.primary),
            title: Text(
              AppLocalizations.of(context)!.fromContactList,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 14.sp,
                color: colorScheme.tertiary,
              ),
            ),
            subtitle: Text(
              AppLocalizations.of(context)!.createFilterFromExistingContactList,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 12.sp,
                color: colorScheme.tertiaryFixedDim,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) => ContactListToFilterDialog(),
              );
            },
          ),

          // Reorder filters
          ListTile(
            leading: Icon(Icons.reorder, color: colorScheme.primary),
            title: Text(
              AppLocalizations.of(context)!.reorderFilters,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 14.sp,
                color: colorScheme.tertiary,
              ),
            ),
            subtitle: Text(
              AppLocalizations.of(context)!.changeTheOrderOfYourCustomFilters,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 12.sp,
                color: colorScheme.tertiaryFixedDim,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) => ReorderFiltersDialog(),
              );
            },
          ),

          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}

class FilterOptionsSheet extends StatelessWidget {
  final ChatFilterModel filter;
  final WidgetRef ref;

  const FilterOptionsSheet(
      {super.key, required this.filter, required this.ref});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.all(20.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: colorScheme.outline.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          SizedBox(height: 20.h),

          Text(
            filter.name,
            style: textTheme.titleLarge?.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 20.h),

          // Edit filter
          ListTile(
            leading: Icon(Icons.edit, color: colorScheme.primary),
            title: Text(AppLocalizations.of(context)!.editFilter),
            onTap: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) => CreateFilterDialog(
                  type: filter.type,
                  existingFilter: filter,
                ),
              );
            },
          ),

          // Delete filter
          if (!filter.isDefault)
            ListTile(
              leading: Icon(Icons.delete, color: colorScheme.error),
              title: Text(AppLocalizations.of(context)!.deleteFilter),
              onTap: () async {
                _showDeleteConfirmation(context);
              },
            ),

          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  Future<void> _showDeleteConfirmation(BuildContext context) async {
    ConfirmationDialog().show(
        context: context,
        title: AppLocalizations.of(context)!.deleteFilter,
        description: AppLocalizations.of(context)!.areYouSureYouWantToDelete,
        onCancel: () {
          Navigator.pop(context);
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
    // showDialog(
    //   context: context,
    //   builder: (context) => AlertDialog(
    //     title: Text('Delete Filter'),
    //     content: Text('Are you sure you want to delete "${filter.name}"?'),
    //     actions: [
    //       TextButton(
    //         onPressed: () => Navigator.pop(context),
    //         child: Text('Cancel'),
    //       ),
    //       TextButton(
    //         onPressed: () async {
    //           Navigator.pop(context);
    //           await ref
    //               .read(chatFilterNotifierProvider.notifier)
    //               .deleteFilter(filter.id);

    //           // Reset to "All" filter
    //           final allFilters =
    //               await ref.read(chatFiltersStreamProvider.future);
    //           final allFilter = allFilters.firstWhere(
    //             (f) => f.type == ChatFilterType.all,
    //             orElse: () => getDefaultFilters().first,
    //           );
    //           ref.read(selectedChatFilterProvider.notifier).state = allFilter;
    //         },
    //         style: TextButton.styleFrom(
    //           foregroundColor: Theme.of(context).colorScheme.error,
    //         ),
    //         child: Text('Delete'),
    //       ),
    //     ],
    //   ),
    // );
  }
}
