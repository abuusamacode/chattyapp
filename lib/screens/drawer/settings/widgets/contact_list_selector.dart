import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../app_data/model/user_visibility_status.dart';
import '../../../../global_widgets/buttons/small_filled_button.dart';
import '../../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../../../app_data/provider/user_visibility_provider.dart';

class ContactListSelector extends ConsumerStatefulWidget {
  final List<ContactListModel> availableContactLists;
  final List<String> selectedContactLists;
  final Function(List<String>) onSelectionChanged;

  const ContactListSelector({
    super.key,
    required this.availableContactLists,
    required this.selectedContactLists,
    required this.onSelectionChanged,
  });

  @override
  ConsumerState<ContactListSelector> createState() =>
      _ContactListSelectorState();
}

class _ContactListSelectorState extends ConsumerState<ContactListSelector> {
  final TextEditingController _newListNameController = TextEditingController();

  @override
  void dispose() {
    _newListNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Available contact lists
        Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: colorScheme.outline),
          ),
          child: Column(
            children: [
              ...widget.availableContactLists.asMap().entries.map((entry) {
                final index = entry.key;
                final contactList = entry.value;
                final isSelected =
                    widget.selectedContactLists.contains(contactList.name);

                return Column(
                  children: [
                    _buildContactListTile(contactList, isSelected),
                    if (index < widget.availableContactLists.length - 1)
                      Divider(height: 1, color: colorScheme.outline),
                  ],
                );
              }),
            ],
          ),
        ),

        SizedBox(height: 16.h),

        // Create new list button
        SmallFilledButton(
          text: AppLocalizations.of(context)!.createNewList,
          onTap: _showCreateListDialog,
          // color: colorScheme.secondary,
          // textColor: colorScheme.onSecondary,
        ),
      ],
    );
  }

  Widget _buildContactListTile(ContactListModel contactList, bool isSelected) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: () => _toggleContactList(contactList.name),
      child: Container(
        padding: EdgeInsets.all(16.w),
        child: Row(
          children: [
            // List icon
            Icon(
              contactList.isDefault ? Icons.people : Icons.group,
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.tertiaryFixedDim,
              size: 20.sp,
            ),
            SizedBox(width: 16.w),

            // List info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contactList.name,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? colorScheme.primary : null,
                    ),
                  ),
                  if (contactList.contactIds.isNotEmpty) ...[
                    SizedBox(height: 2.h),
                    Text(
                      '${contactList.contactIds.length} ${AppLocalizations.of(context)!.contacts}',
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 11.sp,
                        color: colorScheme.tertiaryFixedDim,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Selection checkbox
            Container(
              width: 20.w,
              height: 20.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? colorScheme.primary : colorScheme.outline,
                  width: 2.w,
                ),
                color: isSelected ? colorScheme.primary : Colors.transparent,
              ),
              child: isSelected
                  ? Icon(
                      Icons.check,
                      size: 12.sp,
                      color: colorScheme.onPrimary,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  void _toggleContactList(String listName) {
    final newSelection = List<String>.from(widget.selectedContactLists);

    if (newSelection.contains(listName)) {
      newSelection.remove(listName);
    } else {
      newSelection.add(listName);
    }

    widget.onSelectionChanged(newSelection);
  }

  void _showCreateListDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.createContactList),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _newListNameController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.listName,
                hintText: AppLocalizations.of(context)!.enterListName,
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
            SizedBox(height: 16.h),
            Text(
              AppLocalizations.of(context)!
                  .youCanAddContactsToThisListLaterFromYourContactsPage,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    color: Theme.of(context).colorScheme.tertiaryFixedDim,
                  ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _newListNameController.clear();
            },
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: _createNewList,
            child: Text(AppLocalizations.of(context)!.create),
          ),
        ],
      ),
    );
  }

  Future<void> _createNewList() async {
    final listName = _newListNameController.text.trim();

    if (listName.isEmpty) {
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.pleaseEnterAListName,
        isError: true,
      );
      return;
    }

    // Check if list name already exists
    final existsAlready = widget.availableContactLists.any(
      (list) => list.name.toLowerCase() == listName.toLowerCase(),
    );

    if (existsAlready) {
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.aListWithThisNameAlreadyExists,
        isError: true,
      );
      return;
    }

    try {
      Navigator.pop(context);

      await ref.read(userVisibilityProvider.notifier).createContactList(
        name: listName,
        contactIds: [], // Empty initially
      );

      // Auto-select the new list
      final newSelection = [...widget.selectedContactLists, listName];
      widget.onSelectionChanged(newSelection);

      CustomSnackBar(context).show(
        message:
            '${AppLocalizations.of(context)!.contactList} "$listName" ${AppLocalizations.of(context)!.createdSuccessfully}',
        isError: false,
      );

      _newListNameController.clear();
    } catch (e) {
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.failedToCreateContactList,
        isError: true,
      );
    }
  }
}
