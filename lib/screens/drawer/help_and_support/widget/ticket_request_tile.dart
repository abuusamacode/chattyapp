import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app_data/resources/resource.dart';

class TicketRequestTile extends StatelessWidget {
  final String ticketId;
  final bool isOpen;
  const TicketRequestTile(
      {super.key, required this.ticketId, required this.isOpen});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      decoration: R.decorations.getContainerBoxDecoration(
        buildContext: context,
        color: colorScheme.surface,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: 12.w,
        vertical: 21.h,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${AppLocalizations.of(context)!.ticket} #${ticketId.substring(0, 6)}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 16.sp,
                ),
          ),
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 22.w,
                  vertical: 5.h,
                ),
                decoration: BoxDecoration(
                  color: isOpen ? Color(0xFF85E37F) : Color(0xffF8C4C4),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  isOpen
                      ? AppLocalizations.of(context)!.open
                      : AppLocalizations.of(context)!.closed,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12.sp,
                        color: isOpen
                            ? Color(0xff0A9D7B)
                            : colorScheme.primaryFixed,
                      ),
                ),
              ),
              SizedBox(width: 20.w),
              Icon(
                Icons.visibility,
                color: colorScheme.secondary,
                size: 25.sp,
              ),
            ],
          )
        ],
      ),
    );
  }
}
