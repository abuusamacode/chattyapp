import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
class CustomDatePicker{
  final BuildContext context;

  CustomDatePicker(this.context);

  Future<DateTime?> pickDate({String? initialDate}) async {
    final now = DateTime.now();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    DateTime defaultInitialDate = DateTime(now.year - 18);
    if (initialDate != null && initialDate.isNotEmpty) {
      try {
        defaultInitialDate = DateFormat('d/M/yyyy').parseStrict(initialDate);
      } catch (e) {
        // Fallback if parsing fails
        defaultInitialDate = DateTime(now.year - 18);
      }
    }

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      initialDatePickerMode: DatePickerMode.year,
      barrierLabel: "Select Date Of Birth",
      initialDate: defaultInitialDate,
      firstDate: DateTime(1900),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: ThemeData(
            colorScheme: ColorScheme.light(
              primary: colorScheme.primary,
              onPrimary: colorScheme.onSurface,
              onSurface: colorScheme.tertiaryFixed,
              surface: colorScheme.surface,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.primary,
              ),
            ),
            textTheme: textTheme.copyWith(
              bodyLarge: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
              titleMedium: textTheme.bodyLarge?.copyWith(fontSize: 16.sp),
              bodyMedium: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
              bodySmall: textTheme.bodySmall?.copyWith(fontSize: 16.sp),
            ),
          ),
          child: child!,
        );
      },
    );

    return pickedDate;
  }
}