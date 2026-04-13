import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/screens/drawer/manage_contacts/provider/custom_contact_lists_provider.dart';
import 'package:chattik/screens/dashboard/chats/conversations/provider/chat_filter_provider.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';

class ContactListToFilterDialog extends ConsumerWidget {
  const ContactListToFilterDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customListsAsync = ref.watch(customContactListsStreamProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
          maxWidth: 400.w,
        ),
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create Filter from Contact List',
              style: textTheme.titleLarge?.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 20.h),

            Text(
              'Select a custom contact list to create a filter from:',
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 14.sp,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            SizedBox(height: 15.h),

            Expanded(
              child: customListsAsync.when(
                data: (contactLists) {
                  if (contactLists.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.folder_open,
                            size: 48.sp,
                            color: colorScheme.outline,
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            'No custom contact lists found',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'Create contact lists first to make filters from them',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface.withOpacity(0.5),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: contactLists.length,
                    itemBuilder: (context, index) {
                      final entry = contactLists.entries.elementAt(index);
                      final listName = entry.key;
                      final contactCount = entry.value;

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colorScheme.primary.withOpacity(0.1),
                          child: Icon(
                            Icons.people,
                            color: colorScheme.primary,
                            size: 20.sp,
                          ),
                        ),
                        title: Text(
                          listName,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          '$contactCount contact${contactCount != 1 ? 's' : ''}',
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 12.sp,
                            color: colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 16.sp,
                          color: colorScheme.outline,
                        ),
                        onTap: () async {
                          Navigator.of(context).pop();
                          await _createFilterFromContactList(
                              context, ref, listName, contactCount);
                        },
                      );
                    },
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48.sp,
                        color: colorScheme.error,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'Error loading contact lists',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(height: 20.h),

            // Cancel button
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(AppLocalizations.of(context)!.cancel),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createFilterFromContactList(
    BuildContext context,
    WidgetRef ref,
    String listName,
    int contactCount,
  ) async {
    try {
      // Get the contact IDs from the contact list
      // We'll need to integrate with the ContactsService to get the actual contact IDs
      // For now, this is a placeholder - you'll need to implement getCustomContactListIds
      // in your ContactsService if it doesn't exist

      await ref
          .read(chatFilterNotifierProvider.notifier)
          .createFilterFromContactList(
        listName: listName,
        contactIds: [], // This should be populated with actual contact IDs
      );

      if (context.mounted) {
        CustomSnackBar(context).show(
          message: 'Filter "$listName" created successfully',
          isError: false,
        );
      }
    } catch (e) {
      if (context.mounted) {
        CustomSnackBar(context).show(
          message: 'Error creating filter: $e',
          isError: true,
        );
      }
    }
  }
}
