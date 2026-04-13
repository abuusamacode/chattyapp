import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app_data/resources/resource.dart';

class ProfileContestRankOverview extends StatelessWidget {
  const ProfileContestRankOverview({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(12.r),
        image: DecorationImage(
          image: AssetImage(R.images.radialLines),
          fit: BoxFit.cover,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _overviewBuilder(
                  context: context,
                  title: AppLocalizations.of(context)!.pointsTillDate,
                  value: 200,
                  icon: R.images.pointsIcon),
              _overviewBuilder(
                  context: context,
                  title: AppLocalizations.of(context)!.contestWin,
                  value: 54,
                  icon: R.images.contestWinIcon),
            ],
          ),
          SizedBox(height: 45.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _overviewBuilder(
                  context: context,
                  title: AppLocalizations.of(context)!.worldRank,
                  value: 853,
                  icon: R.images.worldRankIcon),
              _overviewBuilder(
                  context: context,
                  title: AppLocalizations.of(context)!.participated,
                  value: 85,
                  icon: R.images.participantIcon),
            ],
          ),
        ],
      ),
    );
  }

  Widget _overviewBuilder(
      {required BuildContext context,
      required String icon,
      required String title,
      required int value}) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        ImageIcon(
          AssetImage(icon),
          color: colorScheme.onSurface,
          size: 32.sp,
        ),
        SizedBox(width: 8.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: textTheme.bodySmall?.copyWith(
                  fontSize: 14.sp, color: colorScheme.onSurface, height: 1),
            ),
            SizedBox(height: 4.h),
            Text(value.toString(),
                style: textTheme.bodyLarge?.copyWith(
                  fontSize: 18.sp,
                  color: colorScheme.onSurface,
                  height: 1,
                ))
          ],
        )
      ],
    );
  }
}
