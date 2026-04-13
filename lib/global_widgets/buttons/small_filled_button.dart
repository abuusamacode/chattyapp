import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
class SmallFilledButton extends StatelessWidget {
  final Function()? onTap;
  final String text;
  final double horizontalPadding;
  final double verticalPadding;
  final double fontSize;
  final double borderRadius;
  final bool filled;
  final double? height;
  final Widget? widget;
  const SmallFilledButton({super.key, this.filled = true,this.borderRadius =6,this.fontSize = 12, this.onTap, required this.text, this.horizontalPadding = 6,  this.verticalPadding = 6, this.height, this.widget});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        height: height?.h,
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding.w, vertical: verticalPadding.h),
        decoration: BoxDecoration(
          color: filled? colorScheme.primary : colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Center(
          child: widget?? Text(text,
          style:textTheme.bodyMedium?.copyWith(
            fontSize: fontSize.sp,
            color:filled? colorScheme.onSurface : colorScheme.tertiary,
          ),),
        ),
      ),
    );
  }
}
