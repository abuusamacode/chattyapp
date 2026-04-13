import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../app_data/model/user_visibility_status.dart';
import '../../../../global_widgets/status/user_status_indicator.dart';

class StatusSelectionTile extends StatelessWidget {
  final VisibilityStatus status;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  const StatusSelectionTile({
    super.key,
    required this.status,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        child: Row(
          children: [
            // Status indicator
            UserStatusIndicator(
              status: status,
              size: 16.sp,
              showText: false,
            ),
            SizedBox(width: 16.w),

            // Status info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status.displayName,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    description,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      color: colorScheme.tertiaryFixedDim,
                    ),
                  ),
                ],
              ),
            ),

            // Selection indicator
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
}
