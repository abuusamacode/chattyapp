import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';

class CustomSnackBar {
  final BuildContext context;

  CustomSnackBar(this.context);

  void show({required String message, bool isError = true}) {
    final colorScheme = Theme.of(context).colorScheme;

    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.TOP,
      backgroundColor: isError
          ? colorScheme.error.withValues(alpha: 0.9)
          : colorScheme.primary.withValues(alpha: 0.9),
      textColor: colorScheme.onSurface,
      fontAsset: "assets/fonts/Poppins-Medium.ttf",
      fontSize: 16.sp,
    );
  }
}
