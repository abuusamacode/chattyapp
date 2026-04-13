import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app_data/resources/resource.dart';
class VisibilityTile extends StatelessWidget {
  final String status;
  final Color statusColor;
  final Function()? onTap;
  final bool selected;
  const VisibilityTile({super.key, required this.status, required this.statusColor, this.onTap, required this.selected});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: 17.h,
          horizontal: 12.w,
        ),
        decoration: selected? R.decorations.getContainerBoxDecoration(
          buildContext: context,
          color: colorScheme.secondaryContainer,
          borderColor: colorScheme.primary,
          radius: 8,
        ): null,
        child: Row(
          mainAxisAlignment:  MainAxisAlignment.spaceBetween,
          children: [
            Text(status,
            style:  textTheme.bodyMedium?.copyWith(
              fontSize: 14.sp,
              color: selected? colorScheme.primary : colorScheme.tertiary,
            ),
            ),
            Container(
              width: 16.w,
              height: 16.h,
              decoration: BoxDecoration(
                color: Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: statusColor,
                  width: 5.w,
                )
              ),
            )
          ],
        ),
      ),
    );
  }
}
