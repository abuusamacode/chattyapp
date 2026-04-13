import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../app_data/model/user_visibility_status.dart';
import '../../../../app_data/provider/user_visibility_provider.dart';

/// Widget for configuring per-list visibility status
class PerListVisibilityConfig extends ConsumerStatefulWidget {
  const PerListVisibilityConfig({super.key});

  @override
  ConsumerState<PerListVisibilityConfig> createState() =>
      _PerListVisibilityConfigState();
}

class _PerListVisibilityConfigState
    extends ConsumerState<PerListVisibilityConfig> {
  // Map to track the selected visibility status for each contact list
  final Map<String, VisibilityStatus> _listStatusMap = {};
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeListStatuses();
    });
  }

  void _initializeListStatuses() {
    final visibilityState = ref.read(userVisibilityProvider);
    final availableContactLists = visibilityState.availableContactLists;
    final currentVisibility = visibilityState.visibilityModel;

    setState(() {
      for (final contactList in availableContactLists) {
        _listStatusMap[contactList.name] =
            currentVisibility.getStatusForContactList(contactList.name);
      }
    });
  }

  void _updateListStatus(String listName, VisibilityStatus status) {
    setState(() {
      _listStatusMap[listName] = status;
      _hasChanges = true;
    });
  }

  Future<void> _saveChanges() async {
    if (!mounted) return;

    // LoadingIndicatorDialog(context).show();

    try {
      await ref
          .read(userVisibilityProvider.notifier)
          .updateMultipleContactListVisibility(
            listStatusMap: _listStatusMap,
          );

      if (!mounted) return;

      // LoadingIndicatorDialog(context).hide();
      CustomSnackBar(context).show(
        message:
            AppLocalizations.of(context)!.visibilitySettingsUpdatedSuccessfully,
        isError: false,
      );

      if (mounted) {
        setState(() {
          _hasChanges = false;
        });

        // Navigate back to main screen
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;

      //   LoadingIndicatorDialog(context).hide();
      CustomSnackBar(context).show(
        message: 'Failed to update visibility settings',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final visibilityState = ref.watch(userVisibilityProvider);

    if (visibilityState.isLoading && _listStatusMap.isEmpty) {
      return Center(child: CircularProgressIndicator());
    }

    final availableContactLists = visibilityState.availableContactLists;

    if (availableContactLists.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40.h),
          child: Text(
            'No contact lists available',
            style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Description
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: colorScheme.secondaryContainer.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: colorScheme.outline.withOpacity(0.5)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                color: colorScheme.primary,
                size: 20.sp,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!
                          .setDifferentVisibilityStatusForEachContactList,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 12.sp,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      AppLocalizations.of(context)!
                          .noteContactsNotInAnyCustomListWillSeeTheMyContactsStatus,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 11.sp,
                        color: colorScheme.primary.withOpacity(0.8),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 20.h),

        // Contact Lists with Status Dropdowns
        Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: colorScheme.outline),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: availableContactLists.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              color: colorScheme.outline,
            ),
            itemBuilder: (context, index) {
              final contactList = availableContactLists[index];
              final currentStatus = _listStatusMap[contactList.name] ??
                  VisibilityStatus.invisible;

              return _buildContactListTile(
                contactList: contactList,
                currentStatus: currentStatus,
                textTheme: textTheme,
                colorScheme: colorScheme,
              );
            },
          ),
        ),

        SizedBox(height: 30.h),

        // Save Button
        CustomMainButton(
          buttonText: AppLocalizations.of(context)!.saveSettings,
          onPressed: _hasChanges ? _saveChanges : null,
        ),
      ],
    );
  }

  Widget _buildContactListTile({
    required ContactListModel contactList,
    required VisibilityStatus currentStatus,
    required TextTheme textTheme,
    required ColorScheme colorScheme,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          // Contact List Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      contactList.isDefault ? Icons.contacts : Icons.group,
                      size: 20.sp,
                      color: colorScheme.primary,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        contactList.name,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Padding(
                  padding: EdgeInsets.only(left: 28.w),
                  child: Text(
                    '${contactList.contactIds.length} ${AppLocalizations.of(context)!.contacts}',
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 12.w),

          // Status Dropdown
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: colorScheme.outline,
                width: 1.w,
              ),
            ),
            child: DropdownButton<VisibilityStatus>(
              value: currentStatus,
              underline: const SizedBox.shrink(),
              isDense: true,
              icon: Icon(
                Icons.arrow_drop_down,
                color: colorScheme.onSurface,
                size: 20.sp,
              ),
              items: _buildStatusDropdownItems(colorScheme, textTheme),
              onChanged: (VisibilityStatus? newStatus) {
                if (newStatus != null) {
                  _updateListStatus(contactList.name, newStatus);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  List<DropdownMenuItem<VisibilityStatus>> _buildStatusDropdownItems(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return [
      VisibilityStatus.online,
      VisibilityStatus.away,
      VisibilityStatus.doNotDisturb,
      VisibilityStatus.offline,
      VisibilityStatus.invisible,
    ].map((status) {
      return DropdownMenuItem<VisibilityStatus>(
        value: status,
        child: Row(
          children: [
            Container(
              width: 10.w,
              height: 10.w,
              decoration: BoxDecoration(
                color: status.statusColor,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              status.displayName,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 12.sp,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}
