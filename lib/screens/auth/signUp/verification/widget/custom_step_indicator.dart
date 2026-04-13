import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
class CustomStepIndicator extends StatelessWidget {
  final int currentStep;

  const CustomStepIndicator({super.key, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 30.h,
          height: 30.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colorScheme.primary,
          ),
          child: Center(
            child: Text("1",
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 18.sp,
                  color: colorScheme.onSurface,
                )),
          ),
        ),
        Expanded(
          child: Divider(
            thickness: 4,
            height: 0,
            color: currentStep==1? Color(0xffD9D9D9): colorScheme.primary,
          ),
        ),
        Container(
          width: 30.h,
          height: 30.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: currentStep==1?Color(0xffD9D9D9): colorScheme.primary,
          ),
          child: Center(
            child: Text("2",
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 18.sp,
                  color: colorScheme.onSurface,
                )),
          ),
        ),
        /*
        Expanded(
          child: Divider(
            thickness: 4,
            height: 0,
            color: currentStep==3?colorScheme.primary : Color(0xffD9D9D9) ,
          ),
        ),
        Container(
          width: 30.h,
          height: 30.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: currentStep==3?colorScheme.primary : Color(0xffD9D9D9) ,
          ),
          child: Center(
            child: Text("3",
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 18.sp,
                  color: colorScheme.onSurface,
                )),
          ),
        ),
        */
      ],
    );
  }
}
