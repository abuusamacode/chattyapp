import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/payments/subscription/provider/selected_subscription_notifier.dart';
import 'package:chattik/themes/provider/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:chattik/app_data/resources/resource.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AuthScreen extends ConsumerWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Consumer(
            builder: (context, ref, child) {
              final themeNotifier = ref.read(themeProvider.notifier);
              final isDark = themeNotifier.isDarkTheme;
              return IconButton(
                color: colorScheme.tertiary,
                icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                onPressed: () async {
                  final newMode =
                      isDark ? AppThemeMode.light : AppThemeMode.dark;
                  await themeNotifier.setThemeMode(newMode);
                },
                tooltip:
                    isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
              );
            },
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 50.h),
              Image.asset(
                R.images.logo,
                height: 279.66.h,
                width: 274.67.w,
              ),
              SizedBox(height: 50.h),
              Text(AppLocalizations.of(context)!.welcomeToChattick,
                  style: textTheme.titleLarge?.copyWith(fontSize: 35.sp)),
              SizedBox(height: 10.h),
              Text(
                  textAlign: TextAlign.center,
                  AppLocalizations.of(context)!
                      .privateSecureAdFreeNstayConnectedWithPeaceOfMindNoDataSellingNoAdsJustSecureMessaging,
                  style: textTheme.bodyMedium?.copyWith(fontSize: 18.sp)),
              SizedBox(height: 20.h),
              CustomMainButton(
                buttonText: AppLocalizations.of(context)!.login,
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.loginScreen);
                },
              ),
              SizedBox(height: 20.h),
              CustomMainButton(
                buttonColor: colorScheme.primaryContainer,
                buttonText: AppLocalizations.of(context)!.signUp,
                onPressed: () {
                  ref.read(selectedSubscriptionNotifier.notifier).state = null;
                  Navigator.pushNamed(context, AppRoutes.verificationScreen);
                },
              ),
              // SizedBox(height: 20.h),
              // CustomMainButton(
              //   buttonColor: colorScheme.primaryFixed,
              //   buttonText: AppLocalizations.of(context)!.seePlans,
              //   onPressed: () {
              //     Navigator.pushNamed(context, AppRoutes.subscriptionPlanScreen,
              //         arguments: {"seePlans": true});
              //   },
              // ),
              SizedBox(height: 30.h),
              Text(AppLocalizations.of(context)!.startChattingWithConfidence,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 20.sp,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
