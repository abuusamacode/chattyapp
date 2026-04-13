import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
class CustomDialogBox {
  final BuildContext context;

  CustomDialogBox(this.context);

  void show({
    double height = 708,
    bool giveBar = false,
    bool barrierDismissible = true,
    bool hideData = false,
    bool hideTitle =false,
    Function()? onTapClose,
    required String title,
    required Widget child,
  }) {
    showDialog(
      barrierDismissible: barrierDismissible,
      context: context,
      builder: (BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        return Center(
            child: Padding(
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Material(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              height: height.h,
              padding: !giveBar? EdgeInsets.only(
                left: 20.w,
                right: 20.w,
                top: 15.h,
                bottom: 25.h,
              ): null,
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border.all(color: colorScheme.outline),
                borderRadius:
                    BorderRadius.circular(12.r),
              ),
              child: Column(
                children: [
                  if(giveBar)...[
                    Container(
                      padding: EdgeInsets.symmetric(
                        vertical: 16.h,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(12.r),
                          topRight: Radius.circular(12.r),
                        ),
                      ),
                      width: double.infinity,
                      child: Center(child: Text(title,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 18.sp,
                        ), // Prevent overflow warning
                      )),
                    )
                  ]else if(hideData!= true)...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: onTapClose?? () {
                            Navigator.pop(context);
                          },
                          child: Container(
                            padding:
                            EdgeInsets.all(5.h),
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(color: colorScheme.secondaryFixed),
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              color: colorScheme.secondaryFixed,
                              size: 20.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if(!hideTitle)...[
                    Text(
                      textAlign: TextAlign.center,
                      title,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 22.sp
                      ),
                    ),
                    SizedBox(height:20.h),
                    ]
                  ],
                  Expanded(
                    child: child,
                  ),
                ],
              ),
            ),
          ),
        ));
      },
    );
  }
}
