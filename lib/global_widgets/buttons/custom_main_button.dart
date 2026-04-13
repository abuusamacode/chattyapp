import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
class CustomMainButton extends StatelessWidget {
  final Function()? onPressed;
  final String buttonText;
  final Color? textColor;
  final Color? buttonColor;
  final Widget? child;
  const CustomMainButton({super.key, this.onPressed, required this.buttonText, this.buttonColor, this.child, this.textColor});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return TextButton(
      style: TextButton.styleFrom(
        backgroundColor: buttonColor??colorScheme.secondary,
        padding: EdgeInsets.symmetric(
          vertical: 19.h,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),

      ),
        onPressed: onPressed, child: Center(
          child: child??Text(buttonText,
                style: textTheme.bodyLarge?.copyWith(
                  fontSize: 18.sp,
                  color: textColor??colorScheme.onSurface,
                )
              ),
        ));
  }
}
