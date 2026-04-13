import 'package:chattik/app_data/service/scheduled_message/scheduled_message_time_helper.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class ScheduleMessageDialog extends StatefulWidget {
  final Function(DateTime scheduledTime) onSchedule;

  const ScheduleMessageDialog({
    super.key,
    required this.onSchedule,
  });

  @override
  State<ScheduleMessageDialog> createState() => _ScheduleMessageDialogState();
}

class _ScheduleMessageDialogState extends State<ScheduleMessageDialog> {
  DateTime? _selectedDateTime;
  final DateTime _minDateTime = DateTime.now().add(const Duration(minutes: 1));
  final DateTime _maxDateTime = DateTime.now().add(const Duration(days: 7));

  Future<void> _selectDateTime() async {
    final colorScheme = Theme.of(context).colorScheme;

    // First pick date
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _minDateTime,
      firstDate: _minDateTime,
      lastDate: _maxDateTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: colorScheme,
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null) return;

    if (!mounted) return;

    // Then pick time
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: colorScheme,
          ),
          child: child!,
        );
      },
    );

    if (pickedTime == null) return;

    final selectedDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    // Validate the selected time is at least 1 minute in the future
    if (selectedDateTime.isBefore(_minDateTime)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Schedule time must be at least 1 minute in the future',
          ),
          backgroundColor: colorScheme.error,
        ),
      );
      return;
    }

    if (selectedDateTime.isAfter(_maxDateTime)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Cannot schedule message more than 7 days ahead',
          ),
          backgroundColor: colorScheme.error,
        ),
      );
      return;
    }

    setState(() {
      _selectedDateTime = selectedDateTime;
    });
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('h:mm a');

    String dateStr;
    if (dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day) {
      dateStr = AppLocalizations.of(context)!.today;
    } else if (dateTime.year == tomorrow.year &&
        dateTime.month == tomorrow.month &&
        dateTime.day == tomorrow.day) {
      dateStr = 'Tomorrow';
    } else {
      dateStr = dateFormat.format(dateTime);
    }

    return '$dateStr at ${timeFormat.format(dateTime)}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      title: Text(
        'Schedule Message',
        style: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select when you want to send this message',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.tertiary,
            ),
          ),
          SizedBox(height: 20.h),
          InkWell(
            onTap: _selectDateTime,
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 16.h,
              ),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: _selectedDateTime != null
                      ? colorScheme.primary
                      : colorScheme.outline,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    color: _selectedDateTime != null
                        ? colorScheme.primary
                        : colorScheme.tertiary,
                    size: 20.sp,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      _selectedDateTime != null
                          ? _formatDateTime(_selectedDateTime!)
                          : 'Select date and time',
                      style: textTheme.bodyLarge?.copyWith(
                        color: _selectedDateTime != null
                            ? colorScheme.onSurface
                            : colorScheme.tertiary,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: colorScheme.tertiary,
                    size: 16.sp,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withAlpha(128),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: colorScheme.primary,
                  size: 20.sp,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Message will be sent automatically at the scheduled time',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.tertiary,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Timezone: ${ScheduledMessageTimeHelper.getTimezoneOffsetString()}',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.tertiary.withAlpha(179),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            AppLocalizations.of(context)!.cancel,
            style: TextStyle(color: colorScheme.tertiary),
          ),
        ),
        ElevatedButton(
          onPressed: _selectedDateTime == null
              ? null
              : () {
                  widget.onSchedule(_selectedDateTime!);
                  Navigator.of(context).pop();
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.surface,
            disabledBackgroundColor: colorScheme.tertiary.withAlpha(100),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          child: Text(
            'Schedule',
            style: textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
