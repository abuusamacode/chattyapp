import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
class CustomCheckBox extends StatelessWidget {
  final bool value;
  final String text;
  final TextStyle? textStyle;
  final Function(bool?)? onChanged;
  const CustomCheckBox({super.key, required this.value, this.onChanged, required this.text, this.textStyle});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Checkbox(
            visualDensity: VisualDensity.compact,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5.r),
            ),
            side: BorderSide(
              color: colorScheme.primary,
              width: 1.5,
            ),
            activeColor: colorScheme.primary,
            value: value, onChanged: onChanged),
        Text(text,
          style: textStyle?? textTheme.bodySmall?.copyWith(
            fontSize: 14.sp
          ) ,
        ),
      ],
    );
  }
}
