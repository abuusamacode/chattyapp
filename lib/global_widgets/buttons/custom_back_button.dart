import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomBackButton extends StatelessWidget {
  final Function()? onPressed;
  const CustomBackButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return IconButton(
        onPressed: onPressed ??
            () {
              Navigator.of(context).pop();
            },
        icon: Icon(
          Icons.arrow_back_ios,
          size: 25.sp,
          color: colorScheme.tertiary,
        ));
  }
}
