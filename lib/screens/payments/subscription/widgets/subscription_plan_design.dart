import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SubscriptionPlanDesign extends StatelessWidget {
  final String price;
  final String title;
  final List<String> features;
  final Function()? onPressed;
  // If provided, this formatted price (e.g., "$9.99") will be used instead of composing with `price`.
  // Useful when using RevenueCat's StoreProduct.priceString.
  final String? formattedPriceLabel;
  // If provided, replaces the default "/month" suffix. E.g., "/year".
  final String? periodSuffix;
  // Whether this plan is the user's currently active plan
  final bool isActive;
  // Optional label to show as a small CTA (e.g. "Upgrade", "Downgrade", "Subscribe")
  final String? actionLabel;
  const SubscriptionPlanDesign(
      {super.key,
      required this.price,
      required this.features,
      required this.title,
      this.onPressed,
      this.formattedPriceLabel,
      this.periodSuffix,
      this.isActive = false,
      this.actionLabel});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.only(right: 20.w),
          width: 320.w,
          padding: EdgeInsets.symmetric(vertical: 19.h),
          decoration: BoxDecoration(
            color: colorScheme.primary,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.r),
              topRight: Radius.circular(20.r),
            ),
          ),
          child: Center(
            child: Text(
              title,
              style: textTheme.bodyLarge
                  ?.copyWith(fontSize: 30.sp, color: colorScheme.onSurface),
            ),
          ),
        ),
        SizedBox(height: 10.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 15.h),
          width: 320.w,
          height: 85.h,
          color: colorScheme.secondaryContainer,
          child: Text(
            textAlign: TextAlign.center,
            AppLocalizations.of(context)!.stayFlexibleWithAOneMonthCommitment,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 18.sp,
            ),
          ),
        ),
        SizedBox(height: 10.h),
        Container(
            padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 19.h),
            height: 320.h,
            width: 320.w,
            color: colorScheme.secondaryContainer,
            child: Column(
              children: features
                  .take(6) // only first 5
                  .map((e) => _rowTick(text: e, context: context))
                  .toList(),
            )),
        SizedBox(height: 10.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 20.h),
          width: 320.w,
          decoration: BoxDecoration(
              color: colorScheme.secondaryContainer,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20.r),
                bottomRight: Radius.circular(20.r),
              )),
          child: Text(
            "${AppLocalizations.of(context)!.daysFreeTrialThen} $price\$ ${AppLocalizations.of(context)!.monthlyYouCanCancelAnytime}",
            style: textTheme.bodySmall?.copyWith(
              fontSize: 14.sp,
            ),
          ),
        ),
        SizedBox(height: 10.h),
        SizedBox(
          width: 320.w,
          child: CustomMainButton(
            onPressed: isActive ? null : onPressed,
            buttonText: "",
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Padding(
                  padding: isActive
                      ? EdgeInsets.symmetric(vertical: 12.h)
                      : EdgeInsets.only(bottom: 15.h),
                  child: Builder(builder: (ctx) {
                    final loc = AppLocalizations.of(ctx)!;
                    String prefix;
                    if (isActive) {
                      prefix = loc.currentlyActive;
                    } else if (actionLabel != null) {
                      final low = actionLabel!.toLowerCase();
                      if (low == 'upgrade') {
                        prefix = loc.upgradeAt;
                      } else if (low == 'downgrade') {
                        prefix = loc.downgradeAt;
                      } else if (low == 'subscribe') {
                        prefix = loc.subscribe;
                      } else if (low == 'select') {
                        prefix = loc.select;
                      } else {
                        prefix = '$actionLabel at ';
                      }
                    } else {
                      prefix = loc.startingAt;
                    }

                    return Text(
                      prefix,
                      style: textTheme.bodyLarge?.copyWith(
                        fontSize: 16.sp,
                        color: colorScheme.onSurface,
                      ),
                    );
                  }),
                ),
                isActive
                    ? SizedBox.shrink()
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formattedPriceLabel ?? "\$$price",
                          style: textTheme.bodyLarge?.copyWith(
                            fontSize: 25.sp,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                isActive
                    ? SizedBox.shrink()
                    : Text(
                        periodSuffix ?? AppLocalizations.of(context)!.month,
                        style: textTheme.bodyLarge?.copyWith(
                          fontSize: 16.sp,
                          color: colorScheme.onSurface,
                        ),
                      ),
              ],
            ),
          ),
        )
      ],
    );
  }

  Widget _rowTick({required String text, required BuildContext context}) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check, color: colorScheme.primary, size: 18.sp),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(text,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                )),
          ),
        ],
      ),
    );
  }
}
