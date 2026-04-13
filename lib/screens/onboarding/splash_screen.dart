import 'dart:async';

import 'package:chattik/app_data/resources/resource.dart';
// import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/onboarding/service/first_run_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app_data/routes/app_routes.dart';
// import '../../local_database/local_database_helper.dart';
// import '../../app_data/local/isar_models/local_user_profile.dart';
// import '../dashboard/chats/chat/local_database/model/local_chat_room_model.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _startUp();
  }

  Future<void> _startUp() async {
    // Keep the same first-run + remember-me behavior
    final isFirstRun = await FirstRunService().isFirstRun();
    final prefs = await SharedPreferences.getInstance();
    final rememberMe = prefs.getBool('remember_me') ?? false;
    if (!rememberMe) {
      // Use central AuthService.signOut which also takes RTDB offline
      await AuthService().signOut();
    }

    // Local-first: check Isar for any existing local user or chats
    // Splash should wait only for local DB (already initialized in main.dart)
    // final isar = LocalDatabaseHelper.isar;
    // final hasAnyUser = (await isar.localUserProfiles.count()) > 0;
    // final hasAnyChat = (await isar.localChatRoomModels.count()) > 0;

    // Small delay to keep current splash animation feel
    await Future<void>.delayed(const Duration(milliseconds: 600));

    if (isFirstRun) {
      // AppLogger.instance.i("navigating to onboarding due to: "
      //     "isFirstRun=$isFirstRun, hasAnyUser=$hasAnyUser, hasAnyChat=$hasAnyChat");
      Navigator.pushReplacementNamed(context, AppRoutes.onboardingScreen);
      return;
    }

    // Proceed to auth gate; it will rely on deferred network init
    Navigator.pushNamedAndRemoveUntil(
        context, AppRoutes.authGate, (routes) => false);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft, // Dark Blue starts here
                end: Alignment.bottomRight, // Derived from the given degrees
                colors: [
                  Color(0xFF15425F), // Dark Blue
                  Color(0xFF4AB9C2), // Light Blue
                ],
              ),
              // Rounded corners
            ),
          ),
          Container(
            alignment: Alignment.center,
            child: Opacity(
              opacity: 0.6,
              child: Image.asset(
                "assets/animation/Gif-2.gif",
                height: 870.h,
                width: 870.w,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                R.images.logo,
                height: 196.h,
                width: 196.w,
              ),
              SizedBox(height: 20.h),
              Text(
                "ChatTick",
                style: textTheme.bodyMedium
                    ?.copyWith(fontSize: 35.sp, color: colorScheme.onSurface),
              ),
              SizedBox(height: 5.h),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 40.w,
                ),
                child: Text(
                  AppLocalizations.of(context)!
                      .chatsThatTickYourPrivacyAndSecurityConcerns,
                  style: textTheme.bodyMedium
                      ?.copyWith(fontSize: 18.sp, color: colorScheme.onSurface),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
