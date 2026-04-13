import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../app_data/model/user_visibility_status.dart';

/// Widget to display user's visibility status with colored indicator
class UserStatusIndicator extends StatelessWidget {
  final VisibilityStatus status;
  final double size;
  final bool showText;
  final TextStyle? textStyle;
  final EdgeInsets? padding;

  const UserStatusIndicator({
    super.key,
    required this.status,
    this.size = 12.0,
    this.showText = false,
    this.textStyle,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Widget indicator = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: status.statusColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: colorScheme.surface,
          width: 2.0,
        ),
      ),
    );

    if (!showText) {
      return padding != null
          ? Padding(padding: padding!, child: indicator)
          : indicator;
    }

    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          indicator,
          SizedBox(width: 6.w),
          Text(
            status.displayName,
            style: textStyle ??
                textTheme.bodySmall?.copyWith(
                  fontSize: 12.sp,
                  color: status.statusColor,
                ),
          ),
        ],
      ),
    );
  }
}

/// Widget for displaying status in chat app bar
class ChatStatusIndicator extends StatelessWidget {
  final String userId;
  final TextStyle? textStyle;

  const ChatStatusIndicator({
    super.key,
    required this.userId,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    // This will be implemented with provider in the next step
    return Text(
      AppLocalizations.of(context)!.online, // Placeholder - will be dynamic
      style: textStyle ??
          Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 12.sp,
                height: 1,
                color: const Color(0xff14A423),
              ),
    );
  }
}

/// Widget for quick status selection
class QuickStatusSelector extends StatelessWidget {
  final VisibilityStatus currentStatus;
  final Function(VisibilityStatus) onStatusChanged;
  final bool isCompact;

  const QuickStatusSelector({
    super.key,
    required this.currentStatus,
    required this.onStatusChanged,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final statuses = [
      VisibilityStatus.online,
      VisibilityStatus.away,
      VisibilityStatus.doNotDisturb,
      VisibilityStatus.invisible,
    ];

    if (isCompact) {
      return PopupMenuButton<VisibilityStatus>(
        initialValue: currentStatus,
        onSelected: onStatusChanged,
        child: UserStatusIndicator(
          status: currentStatus,
          size: 16.sp,
          showText: true,
        ),
        itemBuilder: (context) => statuses
            .map((status) => PopupMenuItem(
                  value: status,
                  child: UserStatusIndicator(
                    status: status,
                    size: 14.sp,
                    showText: true,
                  ),
                ))
            .toList(),
      );
    }

    return Wrap(
      spacing: 12.w,
      children: statuses
          .map((status) => GestureDetector(
                onTap: () => onStatusChanged(status),
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: currentStatus == status
                        ? status.statusColor.withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: currentStatus == status
                          ? status.statusColor
                          : Theme.of(context).colorScheme.outline,
                    ),
                  ),
                  child: UserStatusIndicator(
                    status: status,
                    size: 12.sp,
                    showText: true,
                  ),
                ),
              ))
          .toList(),
    );
  }
}
