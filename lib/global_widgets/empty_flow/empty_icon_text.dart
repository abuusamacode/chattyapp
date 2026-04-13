import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EmptyIconText extends StatelessWidget {
  final String icon;
  final String text;
  const EmptyIconText({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Column(
        children: [
          ImageIcon(
            AssetImage(icon),
            size: 130.sp,
            color: colorScheme.secondaryFixed,
          ),
          SizedBox(
            height: 10.h,
          ),
          ClipOval(
            child: Container(
              width: 180.w,
              height: 10.8.h,
              decoration: BoxDecoration(
                color: colorScheme.secondaryFixed.withAlpha(25),
              ),
            ),
          ),
          SizedBox(
            height: 14.h,
          ),
          Text(
            textAlign: TextAlign.center,
            text,
            style: textTheme.bodyMedium
                ?.copyWith(fontSize: 22.sp, color: colorScheme.secondaryFixed),
          ),
        ],
      ),
    );
  }
}
