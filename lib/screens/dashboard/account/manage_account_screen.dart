import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/app_data/service/subscription/revenuecat_provider.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/global_widgets/usage_row/comprehensive_usage_metrics.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ManageAccountScreen extends ConsumerStatefulWidget {
  const ManageAccountScreen({super.key});

  @override
  ConsumerState<ManageAccountScreen> createState() =>
      _ManageAccountScreenState();
}

class _ManageAccountScreenState extends ConsumerState<ManageAccountScreen> {
  // expiry date calculation helper - prefers expirationAt from RevenueCat,
  // falls back to calculation based on plan type
  String _calculateExpiryDate(String planType, DateTime? activatedOn,
      {DateTime? expirationAt}) {
    // If we have the actual expiration date from RevenueCat, use it
    if (expirationAt != null) {
      return expirationAt.toString().split(' ').first;
    }

    // Fallback to calculation based on plan type
    if (activatedOn == null) return "N/A";

    AppLogger.instance.i(
        "Calculating expiry date for planType: $planType, activatedOn: $activatedOn");
    switch (planType.toLowerCase()) {
      case 'monthly':
        return DateTime(
                activatedOn.year, activatedOn.month + 1, activatedOn.day)
            .toString()
            .split(' ')
            .first;
      case 'annual':
        return DateTime(
                activatedOn.year + 1, activatedOn.month, activatedOn.day)
            .toString()
            .split(' ')
            .first;
      default:
        return "N/A";
    }
  }

  // Helper to get subscription status text (canceled, billing issue, etc.)
  String? _getSubscriptionStatusNote(BuildContext context) {
    final user = ref.read(userProvider);
    final plan = user?.subscriptionPlan;
    if (plan == null) return null;

    if (plan.hasBillingIssue == true) {
      return "⚠️ Billing issue - please update payment method";
    }
    if (plan.isCanceled == true && !plan.isExpired) {
      return "Subscription canceled - access until expiry";
    }
    if (plan.isExpired) {
      return "Subscription expired";
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // helper to format plan name: if it contains '(', show only text before it
    String formattedPlanName(String? planName) {
      if (planName == null || planName.trim().isEmpty) {
        return AppLocalizations.of(context)!.freePlan;
      }
      final idx = planName.indexOf('(');
      return idx >= 0 ? planName.substring(0, idx).trim() : planName;
    }

    final user = ref.watch(userProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    if (user == null || user.subscriptionPlan == null) {
      // print which data is null
      AppLogger.instance.w(
          "User or subscriptionPlan is null: user=${user == null}, subscriptionPlan=${user?.subscriptionPlan == null}");

      return Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.manageAccount,
            style: textTheme.bodyMedium?.copyWith(fontSize: 20.sp),
          ),
        ),
        body: Center(
          child: Text(
            AppLocalizations.of(context)!.noUserDataAvailable,
            style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.manageAccount,
          style: textTheme.bodyMedium?.copyWith(fontSize: 20.sp),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.usage,
                style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
              ),
              SizedBox(height: 18.h),
              ComprehensiveUsageMetrics(),
              SizedBox(height: 20.h),
              Text(
                AppLocalizations.of(context)!.subscriptionDetails,
                style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
              ),
              SizedBox(height: 15.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
                decoration: BoxDecoration(
                  border: Border.all(color: colorScheme.outline),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppLocalizations.of(context)!.activePlan,
                        style: textTheme.bodySmall?.copyWith(fontSize: 16.sp)),
                    Text(
                      formattedPlanName(user.subscriptionPlan?.planName),
                      style: textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp, color: colorScheme.primary),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
              // Show subscription status warning if applicable
              if (_getSubscriptionStatusNote(context) != null)
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  margin: EdgeInsets.only(bottom: 16.h),
                  decoration: BoxDecoration(
                    color: user.subscriptionPlan?.hasBillingIssue == true
                        ? colorScheme.errorContainer
                        : colorScheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        user.subscriptionPlan?.hasBillingIssue == true
                            ? Icons.warning_amber_rounded
                            : Icons.info_outline,
                        color: user.subscriptionPlan?.hasBillingIssue == true
                            ? colorScheme.error
                            : colorScheme.tertiary,
                        size: 20.sp,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          _getSubscriptionStatusNote(context)!,
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 13.sp,
                            color:
                                user.subscriptionPlan?.hasBillingIssue == true
                                    ? colorScheme.onErrorContainer
                                    : colorScheme.onTertiaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.expiryIn,
                    style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
                  ),
                  Text(
                    _calculateExpiryDate(
                      user.subscriptionPlan!.type,
                      user.subscriptionPlan!.createdAt,
                      expirationAt: user.subscriptionPlan!.expirationAt,
                    ),
                    style: textTheme.bodyLarge
                        ?.copyWith(fontSize: 14.sp, color: colorScheme.primary),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.activatedOn,
                    style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
                  ),
                  Text(
                    user.subscriptionPlan != null
                        ? user.subscriptionPlan!.createdAt
                            .toString()
                            .split(' ')
                            .first
                        : AppLocalizations.of(context)!.nA,
                    style: textTheme.bodyLarge
                        ?.copyWith(fontSize: 14.sp, color: colorScheme.primary),
                  ),
                ],
              ),
              Divider(
                color: colorScheme.outline,
                thickness: 1,
                height: 40.h,
              ),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //   children: [
              //     Text(
              //       'Auto Renew:',
              //       style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
              //     ),
              //     CustomSwitch(
              //         value: _autoRenew,
              //         onTap: () {
              //           setState(() {
              //             _autoRenew = !_autoRenew;
              //           });
              //         }),
              //   ],
              // ),
              SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 10.w,
                children: [
                  Expanded(
                    child: CustomMainButton(
                      buttonColor: colorScheme.secondaryFixed,
                      textColor: colorScheme.onSecondaryFixed,
                      buttonText: AppLocalizations.of(context)!.cancel,
                      onPressed: () {
                        // handle by opening manage subscription URL
                        ref
                            .read(revenueCatProvider.notifier)
                            .openManageSubscriptions();
                      },
                    ),
                  ),
                  Expanded(
                    child: CustomMainButton(
                      buttonText: AppLocalizations.of(context)!.managePlans,
                      onPressed: () {
                        Navigator.pushNamed(
                            context, AppRoutes.subscriptionPlanScreen);
                      },
                    ),
                  ),
                ],
              ),
              // InkWell(
              //   onTap: () => Navigator.pushNamed(
              //       context, AppRoutes.subscriptionPlanScreen),
              //   child: Container(
              //     padding:
              //         EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
              //     decoration: BoxDecoration(
              //       border: Border.all(color: colorScheme.outline),
              //       borderRadius: BorderRadius.circular(12.r),
              //     ),
              //     child: Row(
              //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //       children: [
              //         Text('Manage Plan',
              //             style:
              //                 textTheme.bodySmall?.copyWith(fontSize: 16.sp)),
              //       ],
              //     ),
              //   ),
              // ),
              SizedBox(height: 20.h),
              // Row(
              //   children: [
              //     Expanded(
              //       child: Container(
              //         padding: EdgeInsets.symmetric(vertical: 20.h),
              //         decoration: BoxDecoration(
              //           color: colorScheme.secondaryContainer,
              //           borderRadius: BorderRadius.circular(12.r),
              //         ),
              //         child: Center(
              //           child: Text(
              //             'Cancel',
              //             textAlign: TextAlign.center,
              //             style: textTheme.bodyMedium?.copyWith(
              //                 fontSize: 16.sp, color: colorScheme.secondary),
              //           ),
              //         ),
              //       ),
              //     ),
              //     SizedBox(width: 20.w),
              //     Expanded(
              //       child: Container(
              //         padding: EdgeInsets.symmetric(vertical: 20.h),
              //         decoration: BoxDecoration(
              //           color: colorScheme.secondary,
              //           borderRadius: BorderRadius.circular(12.r),
              //         ),
              //         child: Center(
              //           child: Text(
              //             'Renew Subscription',
              //             textAlign: TextAlign.center,
              //             style: textTheme.bodyMedium?.copyWith(
              //                 fontSize: 16.sp, color: colorScheme.onSurface),
              //           ),
              //         ),
              //       ),
              //     ),
              //   ],
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
