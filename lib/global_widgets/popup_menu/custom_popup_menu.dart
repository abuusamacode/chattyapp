import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
class CustomPopupMenu extends StatelessWidget {
  final Function(String)? onSelected;
  final Widget? icon;
  final List<String> choices;
  const CustomPopupMenu({super.key, this.onSelected, required this.choices, this.icon});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: colorScheme.outline, width: 1),

      ),
      color: colorScheme.surface,
      icon: icon?? Icon(
        Icons.more_vert_rounded,
        color: colorScheme.tertiary,
      ),
      onSelected: onSelected,
      itemBuilder: (BuildContext context) {
        return choices.map((String choice) {
          return PopupMenuItem<String>(
            value: choice,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  child: Text(
                    choice,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp
                    ),
                  ),
                ),
                if (choice != choices.last)
                  Divider(color: colorScheme.outline, height: 1),
              ],
            ),
          );
        }).toList();
      },
    );
  }
}
