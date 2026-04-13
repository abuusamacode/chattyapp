import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TextBubble extends StatelessWidget {
  final String time;
  final String message;
  final bool sender;
  final double? fontSize;
  final bool isStarred;

  const TextBubble({
    super.key,
    required this.time,
    required this.message,
    required this.sender,
    this.fontSize,
    this.isStarred = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: Text(
            message,
            style: textTheme.bodySmall?.copyWith(
              fontSize: fontSize?.sp ?? 16.sp,
              color: sender ? colorScheme.tertiary : colorScheme.onSurface,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        if (isStarred) ...[
          Icon(
            Icons.star,
            size: 10.sp,
            color: sender ? colorScheme.tertiary : colorScheme.onSurface,
          ),
          SizedBox(width: 4.w),
        ],
        Text(
          time,
          style: textTheme.bodySmall?.copyWith(
            fontSize: 10.sp,
            color: sender ? colorScheme.tertiary : colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
