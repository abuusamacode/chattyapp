import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'custom_popup_menu.dart';
class ProfilePrivacyPopup extends StatelessWidget {
  final String privacy;
  final Function(String)? onSelected;
  const ProfilePrivacyPopup({super.key, required this.privacy, this.onSelected});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return CustomPopupMenu(
        onSelected: onSelected,
        icon: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w,vertical: 1.h),
          decoration: BoxDecoration(
            color: colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(5.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(privacy,style: textTheme.bodySmall?.copyWith(
            fontSize: 14.sp,
            color: colorScheme.primary
              ),),
              SizedBox(width:5.w),
              Icon(
                Icons.expand_more,
                size: 20.sp,
                color: colorScheme.primary,
              ),
            ],
          ),
        ),
        choices: [
          "Public",
          "Private",
          "Contacts",
        ]);
  }
}
