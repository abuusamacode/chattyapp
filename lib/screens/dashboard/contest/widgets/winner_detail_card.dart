import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/contest/provider/fetch_user_contest_profile_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../app_data/resources/resource.dart';

class WinnerDetailCard extends ConsumerWidget {
  final int number;
  final String userId;
  final int winningPrize;

  const WinnerDetailCard(
      {super.key,
      required this.number,
      required this.winningPrize,
      required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final userContestProfile =
        ref.watch(fetchUserContestProfileProvider(userId));
    return userContestProfile.when(loading: () {
      return _containerShimmer();
    }, error: (error, stackTrace) {
      return _containerShimmer();
    }, data: (data) {
      return Padding(
        padding: EdgeInsets.only(bottom: 20.h, top: 25.h),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: EdgeInsets.all(15.h),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(10.r),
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
                      Text(
                        AppLocalizations.of(context)!.winnerName,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          color: colorScheme.surface,
                        ),
                      ),
                      Text(
                        data!.name,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          color: colorScheme.surface,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  // Email display removed - keep using the stored email but do not show it in the winner card.
                  // (Previously displayed AppLocalizations.of(context)!.email and data.email)
                  SizedBox(height: 10.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.winningPrice,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          color: colorScheme.surface,
                        ),
                      ),
                      Row(
                        children: [
                          Image.asset(
                            R.images.points,
                            width: 16.h,
                            height: 16.h,
                          ),
                          SizedBox(width: 5.w),
                          Text(
                            "$winningPrize ${AppLocalizations.of(context)!.points}",
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 14.sp,
                              color: colorScheme.surface,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              top: -18.h,
              right: 0,
              left: 0,
              child: Container(
                width: 37.h,
                height: 37.h,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: colorScheme.primary,
                    width: 1.w,
                  ),
                  color: colorScheme.surface,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    number.toString(),
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      );
    });
  }

  Widget _containerShimmer() {
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h, top: 25.h),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: 110.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(10.r),
          ),
        ),
      ),
    );
  }
}
