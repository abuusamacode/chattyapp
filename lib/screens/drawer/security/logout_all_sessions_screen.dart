import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/screens/auth/provider/user_provider.dart';
import 'package:chattik/screens/dashboard/contest/provider/contest_profile_provider.dart';

import '../../../global_widgets/buttons/custom_back_button.dart';
import '../../../global_widgets/buttons/custom_main_button.dart';
import '../../../global_widgets/loading_indicator/loading_indicator_dialog.dart';
import '../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../../global_widgets/dialog_box/custom_dialog_box.dart';
import '../../../app_data/routes/app_routes.dart';
import 'service/logout_all_sessions_service.dart';

class LogoutAllSessionsScreen extends ConsumerStatefulWidget {
  const LogoutAllSessionsScreen({super.key});

  @override
  ConsumerState<LogoutAllSessionsScreen> createState() =>
      _LogoutAllSessionsScreenState();
}

class _LogoutAllSessionsScreenState
    extends ConsumerState<LogoutAllSessionsScreen> {
  final LogoutAllSessionsService _logoutService = LogoutAllSessionsService();
  bool _isLoading = false;
  bool _isCloudFunctionAvailable = false;

  @override
  void initState() {
    super.initState();
    _checkRecentLogoutStatus();
    _checkCloudFunctionAvailability();
  }

  /// Check if user has recently logged out from all sessions
  Future<void> _checkRecentLogoutStatus() async {
    final hasRecentLogout =
        await _logoutService.hasRecentlyLoggedOutAllSessions();
    if (hasRecentLogout) {
      // Show info about recent logout
      if (mounted) {
        CustomSnackBar(context).show(
          message:
              AppLocalizations.of(context)!.youRecentlyLoggedOutFromAllSessions,
          isError: false,
        );
      }
    }
  }

  /// Check if the Cloud Function for enhanced security is available
  Future<void> _checkCloudFunctionAvailability() async {
    final isAvailable = await _logoutService.isCloudFunctionAvailable();
    if (mounted) {
      setState(() {
        _isCloudFunctionAvailable = isAvailable;
      });
    }
  }

  /// Show confirmation dialog before logging out from all sessions
  void _showLogoutConfirmationDialog() {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    CustomDialogBox(context).show(
      height: 520,
      title: AppLocalizations.of(context)!.logoutFromAllSessions,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.logout,
            size: 48.sp,
            color: colorScheme.error,
          ),
          SizedBox(height: 16.h),
          Text(
            AppLocalizations.of(context)!
                .areYouSureYouWantToLogOutFromAllDevices,
            style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            AppLocalizations.of(context)!
                .thisWillTerminateAllActiveSessionsAcrossAllYourDevicesIncludingThisOneYouWillNeedToLogInAgainOnAllDevices,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 14.sp,
              color: colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(12.h),
            decoration: BoxDecoration(
              color: colorScheme.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: colorScheme.error.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.warning,
                  color: colorScheme.error,
                  size: 20.sp,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.thisActionCannotBeUndone,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      color: colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Spacer(),
          Row(
            children: [
              Expanded(
                child: CustomMainButton(
                  buttonText: AppLocalizations.of(context)!.cancel,
                  buttonColor: colorScheme.surface,
                  textColor: colorScheme.primary,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: CustomMainButton(
                  buttonText: AppLocalizations.of(context)!.logoutAll,
                  buttonColor: colorScheme.error,
                  onPressed: () async {
                    await _logoutAllSessions();
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      ref.read(userProvider.notifier).clearUser();
                      ref.read(contestProfileProvider.notifier).clearProfile();
                      Navigator.pushNamedAndRemoveUntil(
                          context, AppRoutes.authGate, (route) => false);
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Execute logout from all sessions
  Future<void> _logoutAllSessions() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    LoadingIndicatorDialog(context).show();

    // First check if Cloud Function is available
    final isCloudFunctionAvailable =
        await _logoutService.isCloudFunctionAvailable();

    if (isCloudFunctionAvailable) {
      // Use the enhanced logout method with Cloud Function
      await _logoutService.logoutAllSessionsEnhanced(
        ref: ref,
        onSuccess: () {
          LoadingIndicatorDialog(context).hide();
          CustomSnackBar(context).show(
            message: AppLocalizations.of(context)!
                .successfullyLoggedOutFromAllSessionsAcrossAllDevices,
            isError: false,
          );

          // Navigate to login screen
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.loginScreen,
            (route) => false,
          );
        },
        onError: (error) {
          LoadingIndicatorDialog(context).hide();
          setState(() {
            _isLoading = false;
          });
          CustomSnackBar(context).show(message: error);
        },
      );
    } else {
      // Use fallback method and inform user
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!
            .usingEnhancedLocalSecurityMeasuresCloudFunctionNotAvailable,
        isError: false,
      );

      await _logoutService.logoutAllSessionsEnhanced(
        ref: ref,
        forceLocalOnly: true,
        onSuccess: () {
          LoadingIndicatorDialog(context).hide();
          CustomSnackBar(context).show(
            message: AppLocalizations.of(context)!
                .successfullyLoggedOutWithEnhancedLocalSecurityMeasures,
            isError: false,
          );

          // Navigate to login screen
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.loginScreen,
            (route) => false,
          );
        },
        onError: (error) {
          LoadingIndicatorDialog(context).hide();
          setState(() {
            _isLoading = false;
          });
          CustomSnackBar(context).show(message: error);
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
        appBar: AppBar(
          leading: CustomBackButton(),
          title: Text(
            AppLocalizations.of(context)!.logoutOfAllSessions,
            style: textTheme.titleLarge?.copyWith(fontSize: 24.sp),
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20.h),

                // Main Information Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20.h),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: colorScheme.outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(12.h),
                            decoration: BoxDecoration(
                              color: colorScheme.error.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(
                              Icons.logout,
                              color: colorScheme.error,
                              size: 32.sp,
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(context)!
                                      .logoutFromAllDevices,
                                  style: textTheme.bodyLarge?.copyWith(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  AppLocalizations.of(context)!
                                      .terminateAllActiveSessions,
                                  style: textTheme.bodySmall?.copyWith(
                                    fontSize: 14.sp,
                                    color:
                                        colorScheme.onSurface.withOpacity(0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        AppLocalizations.of(context)!
                            .thisActionWillLogYouOutFromAllDevicesWhereYouReCurrentlySignedInIncludingThisOneAllActiveSessionsWillBeTerminatedImmediately,
                        style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 16.h),

                // Security Status Indicator
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16.h),
                  decoration: BoxDecoration(
                    color: _isCloudFunctionAvailable
                        ? colorScheme.primary.withOpacity(0.1)
                        : colorScheme.tertiary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: _isCloudFunctionAvailable
                          ? colorScheme.primary.withOpacity(0.3)
                          : colorScheme.tertiary.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isCloudFunctionAvailable
                            ? Icons.security
                            : Icons.security_outlined,
                        color: _isCloudFunctionAvailable
                            ? colorScheme.primary
                            : colorScheme.tertiary,
                        size: 24.sp,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isCloudFunctionAvailable
                                  ? AppLocalizations.of(context)!
                                      .maximumSecurityAvailable
                                  : AppLocalizations.of(context)!
                                      .enhancedLocalSecurity,
                              style: textTheme.titleSmall?.copyWith(
                                fontSize: 16.sp,
                                color: _isCloudFunctionAvailable
                                    ? colorScheme.primary
                                    : colorScheme.tertiary,
                              ),
                            ),
                            Text(
                              _isCloudFunctionAvailable
                                  ? AppLocalizations.of(context)!
                                      .allSessionsWillBeTerminatedAcrossAllDevicesUsingFirebaseSOfficialSessionManagement
                                  : AppLocalizations.of(context)!
                                      .localSessionWillBeTerminatedWithEnhancedSecurityMeasures,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 14.sp,
                                color: _isCloudFunctionAvailable
                                    ? colorScheme.primary
                                    : colorScheme.tertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 24.h),

                // What Happens Section
                Text(
                  AppLocalizations.of(context)!
                      .whatHappensWhenYouLogoutAllSessions,
                  style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp),
                ),
                SizedBox(height: 12.h),

                _buildInfoItem(
                  icon: Icons.devices,
                  title: AppLocalizations.of(context)!.allDevicesLoggedOut,
                  description: AppLocalizations.of(context)!
                      .youWillBeSignedOutFromAllDevicesIncludingPhonesTabletsAndComputers,
                ),

                _buildInfoItem(
                  icon: Icons.security,
                  title: AppLocalizations.of(context)!.sessionSecurity,
                  description: AppLocalizations.of(context)!
                      .allActiveAuthenticationTokensWillBeInvalidatedAndCannotBeUsedAgain,
                ),

                _buildInfoItem(
                  icon: Icons.refresh,
                  title: AppLocalizations.of(context)!.reAuthenticationRequired,
                  description: AppLocalizations.of(context)!
                      .youWillNeedToLogInAgainOnAnyDeviceYouWantToUse,
                ),

                _buildInfoItem(
                  icon: Icons.warning,
                  title: AppLocalizations.of(context)!.immediateEffect,
                  description: AppLocalizations.of(context)!
                      .theLogoutTakesEffectImmediatelyAcrossAllYourDevices,
                ),

                // Warning Section
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16.h),
                  decoration: BoxDecoration(
                    color: colorScheme.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: colorScheme.error.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber,
                        color: colorScheme.error,
                        size: 24.sp,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.importantNotice,
                              style: textTheme.titleSmall?.copyWith(
                                fontSize: 16.sp,
                                color: colorScheme.error,
                              ),
                            ),
                            Text(
                              AppLocalizations.of(context)!
                                  .thisActionCannotBeUndoneMakeSureYouHaveAccessToYourLoginCredentialsBeforeProceeding,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 14.sp,
                                color: colorScheme.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 24.h),

                // Logout Button
                SizedBox(
                  width: double.infinity,
                  child: CustomMainButton(
                    buttonText: _isLoading
                        ? AppLocalizations.of(context)!.processing
                        : AppLocalizations.of(context)!.logoutAllSessions,
                    buttonColor: colorScheme.error,
                    onPressed:
                        _isLoading ? null : _showLogoutConfirmationDialog,
                  ),
                ),

                SizedBox(height: 40.h),
              ],
            ),
          ),
        ));
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.h),
            decoration: BoxDecoration(
              color: colorScheme.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(
              icon,
              color: colorScheme.error,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  description,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 14.sp,
                    // color: colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
