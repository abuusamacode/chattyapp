import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/payments/points/model/points_plan_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../app_data/resources/resource.dart';
import '../../../../global_widgets/buttons/custom_main_button.dart';

class PointsPlanCard extends StatelessWidget {
  final PointsPlanModel pointsPlan;
  final Function()? buyNow;

  const PointsPlanCard({
    super.key,
    required this.pointsPlan,
    this.buyNow,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(
        right: 20.w,
      ),
      child: SizedBox(
        width: 280.w,
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: 18.h),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.r),
                  topRight: Radius.circular(20.r),
                ),
              ),
              child: Center(
                child: Text(
                  pointsPlan.planName,
                  style: textTheme.bodyLarge
                      ?.copyWith(fontSize: 16.sp, color: colorScheme.onSurface),
                ),
              ),
            ),
            SizedBox(
              height: 10.h,
            ),
            Container(
              padding: EdgeInsets.only(
                left: 20.w,
                right: 20.w,
                top: 20.h,
                bottom: 20.h,
              ),
              color: colorScheme.secondaryContainer,
              child: Center(
                child: Column(
                  children: [
                    Image.asset(
                      R.images.points,
                      width: 100.w,
                      height: 100.h,
                    ),
                    SizedBox(
                      height: 10.h,
                    ),
                    Text(
                      pointsPlan.displayName,
                      style: textTheme.bodyLarge?.copyWith(
                          fontSize: 30.sp, color: colorScheme.primary),
                    ),
                    SizedBox(
                      height: 5.h,
                    ),
                    Text(
                      '${AppLocalizations.of(context)!.price}: ${pointsPlan.priceLabel}',
                      style: textTheme.bodyMedium?.copyWith(fontSize: 20.sp),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 20.h,
            ),
            CustomMainButton(
              buttonText: AppLocalizations.of(context)!.buyNow,
              onPressed: buyNow,
            )
          ],
        ),
      ),
    );
  }
}
