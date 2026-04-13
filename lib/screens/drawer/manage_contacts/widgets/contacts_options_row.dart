import 'package:chattik/global_widgets/switch/custom_check_box.dart';
import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/drawer/manage_contacts/provider/contact_filters_provider.dart';
import 'package:chattik/screens/drawer/manage_contacts/provider/selected_contacts_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app_data/resources/resource.dart';

class ContactsOptionsRow extends ConsumerWidget {
  final Function()? onTapInvite;
  final Function()? onTapAdd;
  final Function()? onTapDelete;
  final Function()? onTapArrange;
  final Function()? onActiveOnlyToggle;
  const ContactsOptionsRow(
      {super.key,
      this.onTapInvite,
      this.onTapAdd,
      this.onTapDelete,
      this.onTapArrange,
      this.onActiveOnlyToggle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final selectedContacts = ref.watch(selectedContactsProvider);
    final activeOnly = ref.watch(activeOnlyFilterProvider);
    final alphabeticalSort = ref.watch(alphabeticalSortProvider);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            InkWell(
              onTap: () {
                ref.read(alphabeticalSortProvider.notifier).state =
                    !alphabeticalSort;
                if (onTapArrange != null) {
                  onTapArrange!();
                }
              },
              child: Container(
                height: 34.h,
                padding: EdgeInsets.symmetric(horizontal: 9.w),
                decoration: BoxDecoration(
                  color: alphabeticalSort
                      ? colorScheme.primary
                      : colorScheme.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: ImageIcon(
                  AssetImage(R.images.arrangeIcon),
                  color: alphabeticalSort
                      ? colorScheme.onPrimary
                      : colorScheme.primary,
                  size: 16.h,
                ),
              ),
            ),
            SizedBox(width: 5.w),
            CustomCheckBox(
              value: activeOnly,
              text: AppLocalizations.of(context)!.activeOnly,
              textStyle: textTheme.bodyMedium?.copyWith(
                fontSize: 16.sp,
              ),
              onChanged: (value) {
                ref.read(activeOnlyFilterProvider.notifier).state = value!;
                if (onActiveOnlyToggle != null) {
                  onActiveOnlyToggle!();
                }
              },
            ),
          ],
        ),
        //---------
        Row(
          children: [
            if (onTapInvite != null) ...[
              InkWell(
                onTap: onTapInvite,
                borderRadius: BorderRadius.circular(10.r),
                child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 9.w),
                    height: 34.h,
                    decoration: R.decorations.getContainerBoxDecoration(
                      buildContext: context,
                      color: colorScheme.surface,
                      borderColor: colorScheme.primary,
                      radius: 10.r,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ImageIcon(
                          AssetImage(R.images.linkIcon),
                          color: colorScheme.primary,
                          size: 12.sp,
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          AppLocalizations.of(context)!.invite,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    )),
              ),
            ] else if (onTapDelete != null) ...[
              selectedContacts.isNotEmpty
                  ? InkWell(
                      onTap: onTapDelete ??
                          () {
                            ref
                                .read(selectedContactsProvider.notifier)
                                .clearSelection();
                          },
                      borderRadius: BorderRadius.circular(10.r),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 5.w),
                        child: ImageIcon(
                          AssetImage(R.images.deleteIcon),
                          color: colorScheme.error,
                          size: 20.sp,
                        ),
                      ),
                    )
                  : const SizedBox(),
            ],
            SizedBox(width: 5.w),
            InkWell(
              onTap: onTapAdd ??
                  () {
                    Navigator.pushNamed(context, AppRoutes.addContactsScreen);
                  },
              borderRadius: BorderRadius.circular(10.r),
              child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 9.w),
                  height: 34.h,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add,
                        color: colorScheme.onSurface,
                        size: 16.sp,
                      ),
                      Text(
                        AppLocalizations.of(context)!.add,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 12.sp,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ],
                  )),
            )
          ],
        ),
      ],
    );
  }
}
