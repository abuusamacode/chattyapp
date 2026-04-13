import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../buttons/custom_main_button.dart';
import 'custom_dialog_box.dart';

class ImageButtonDialog {
  BuildContext context;

  ImageButtonDialog(this.context);

  void show(
      {required String text,
      required String image,
      required String buttonText,
      Function()? onPressed}) {
    final textTheme = Theme.of(context).textTheme;
    CustomDialogBox(context).show(
        onTapClose: () => Navigator.of(context).pop(),
        barrierDismissible: true,
        height: 500,
        // hideData: true,
        title: "",
        child: Column(
          children: [
            Spacer(),
            Image.asset(
              image,
              width: 180.w,
              height: 180.h,
            ),
            SizedBox(
              height: 40.h,
            ),
            Text(
              text,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 22.sp,
              ),
            ),
            SizedBox(
              height: 30.h,
            ),
            CustomMainButton(buttonText: buttonText, onPressed: onPressed),
          ],
        ));
  }
}
