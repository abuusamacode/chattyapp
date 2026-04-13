import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
class CustomOutlineButton extends StatelessWidget {
  final Function()? onTap;
  final String buttonText;
  const CustomOutlineButton({super.key, this.onTap, required this.buttonText});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: colorScheme.primary, width: 2),
        ),
        child: Center(
          child: Text(
            buttonText,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14.sp,
              color: colorScheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}
