import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomIconPopupMenu {
  final BuildContext context;

  CustomIconPopupMenu(this.context);

  void  show({
    required Offset position,
    List<String>? optionIcons,
    required List<String> optionText,
    required Function(String value) onChanged,
  }) async{
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx,
        position.dy,
      ),
      items: List.generate(optionText.length, (index) {
        final text = optionText[index];
        final hasIcon = optionIcons != null && optionIcons.length > index;
        final iconPath = hasIcon ? optionIcons[index] : null;

        List<PopupMenuEntry<String>> menuItems = [];

        menuItems.add(PopupMenuItem<String>(
          height: 42.h,
          value: text,
          child: Row(
            children: [
              if (hasIcon)
                ImageIcon(
                  AssetImage(iconPath!),
                  color: colorScheme.tertiaryFixed,
                  size: 20.sp,
                ),
              if (hasIcon) SizedBox(width: 5.w),
              Text(
                text,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
        ));

        if (index < optionText.length - 1) {
          menuItems.add(
            PopupMenuItem<String>(
              height: 0,
              padding: EdgeInsets.zero,
              enabled: false,
              child: Divider(
                color: colorScheme.outline,
                height: 0,
                thickness: 1,
              ),
            ),
          );
        }

        return menuItems;
      }).expand((i) => i).toList(),
      elevation: 0,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colorScheme.outline, width: 1),
        borderRadius: BorderRadius.circular(10.r),
      ),
    ).then((selected) {
      if (selected != null) {
        onChanged(selected);
      }
    });
  }
}
