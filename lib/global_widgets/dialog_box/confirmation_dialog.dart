import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'custom_dialog_box.dart';

class ConfirmationDialog {
  ConfirmationDialog();

  void show(
      {required BuildContext context,
      String confirmButtonText = "Delete",
      required String title,
      required String description,
      required Function()? onConfirm,
      void Function()? onCancel}) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    CustomDialogBox(context).show(
        height: 279,
        title: title,
        child: Column(
          children: [
            Text(
              textAlign: TextAlign.center,
              description,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 22.sp,
              ),
            ),
            Spacer(),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12.r),
                    onTap: onCancel ??
                        () {
                          Navigator.pop(context);
                        },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 18.h),
                      decoration: BoxDecoration(
                          color: colorScheme.secondaryFixed,
                          borderRadius: BorderRadius.circular(12)),
                      child: Center(
                          child: Text(
                        AppLocalizations.of(context)!.cancel,
                        style: textTheme.bodyLarge?.copyWith(
                          fontSize: 16.sp,
                          color: colorScheme.onSurface,
                        ),
                      )),
                    ),
                  ),
                ),
                SizedBox(width: 20.w),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12.r),
                    onTap: onConfirm,
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 18.h),
                      decoration: BoxDecoration(
                          color: colorScheme.error,
                          borderRadius: BorderRadius.circular(12)),
                      child: Center(
                          child: Text(
                        confirmButtonText,
                        style: textTheme.bodyLarge?.copyWith(
                            fontSize: 16.sp, color: colorScheme.onSurface),
                      )),
                    ),
                  ),
                ),
              ],
            )
          ],
        ));
  }
}
