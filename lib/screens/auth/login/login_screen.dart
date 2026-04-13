import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/switch/custom_check_box.dart';
import 'package:chattik/global_widgets/form_field/custom_form_field.dart';
import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/login/service/login_service.dart';
import 'package:chattik/app_data/service/auth/logout_manager.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:chattik/app_data/resources/resource.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import '../../../global_widgets/dialog_box/custom_dialog_box.dart';
import '../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../../app_data/validator/validator.dart';
import '../../payments/subscription/provider/selected_subscription_notifier.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _rememberMe = true;

  Future<void> _login() async {
    LoadingIndicatorDialog(context).show();
    await LoginService().loginUser(
        saveBiometric: true,
        rememberMe: _rememberMe,
        identifier: _emailController.text.trim(),
        password: _passwordController.text,
        ref: ref, // Pass ref to enable subscription loading
        onSuccess: (subscriptionStatus) async {
          LoadingIndicatorDialog(context).hide();
          // Session registration now handled in LoginService.loginUser()
          // If session limit is exceeded, it will fail there and call onFailed
          if (subscriptionStatus) {
            Navigator.pushNamedAndRemoveUntil(
                context, AppRoutes.authGate, (routes) => false);
          } else {
            _renewSubscriptionDialog();
          }
        },
        onMfaRequired: (exception) {
          LoadingIndicatorDialog(context).hide();
          Navigator.pushNamed(
            context,
            AppRoutes.mfaVerificationScreen,
            arguments: {'exception': exception},
          );
        },
        onFailed: (error) {
          LoadingIndicatorDialog(context).hide();
          CustomSnackBar(context).show(
            message: error,
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: CustomBackButton(),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SafeArea(
                  child: Image.asset(
                    R.images.logo,
                    height: 200.h,
                    width: 200.w,
                  ),
                ),
                Text(AppLocalizations.of(context)!.welcomeToChattick,
                    style: textTheme.titleLarge?.copyWith(fontSize: 35.sp)),
                SizedBox(height: 10.h),
                Text(
                    AppLocalizations.of(context)!
                        .fillTheFollowingDetailsToLogin,
                    style: textTheme.bodySmall?.copyWith(fontSize: 18.sp)),
                SizedBox(height: 30),
                CustomFormField(
                    keyboardType: TextInputType.emailAddress,
                    validator: Validator().identifierValidator,
                    hintText: AppLocalizations.of(context)!.usernamePhoneEmail,
                    controller: _emailController),
                SizedBox(height: 25.h),
                CustomFormField(
                    validator: Validator().passwordValidator,
                    hintText: AppLocalizations.of(context)!.password,
                    keyboardType: TextInputType.visiblePassword,
                    showSuffixIcon: true,
                    obscureText: true,
                    controller: _passwordController),
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomCheckBox(
                        value: _rememberMe,
                        text: AppLocalizations.of(context)!.rememberMe,
                        onChanged: (value) {
                          setState(() {
                            _rememberMe = value!;
                          });
                        }),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                      ),
                      onPressed: () {
                        Navigator.pushNamed(context, AppRoutes.forgotPassword);
                      },
                      child: Text(
                        AppLocalizations.of(context)!.forgotPassword,
                        style: textTheme.bodyMedium?.copyWith(
                            fontSize: 14.sp, color: colorScheme.primary),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                CustomMainButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        await _login();
                      }
                    },
                    buttonText: AppLocalizations.of(context)!.login),
                SizedBox(height: 15.h),
                Text(AppLocalizations.of(context)!.orLoginWith,
                    style: textTheme.bodySmall?.copyWith(fontSize: 18.sp)),
                SizedBox(height: 15.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildAuthButton(R.images.fingerPrint, () {
                      _loginWithFingerprint();
                    }),
                  ],
                ),
                SizedBox(height: 15.h),
                Consumer(
                  builder:
                      (BuildContext context, WidgetRef ref, Widget? child) {
                    return RichText(
                        text: TextSpan(
                      text: AppLocalizations.of(context)!.donTHaveAnAccount,
                      style: textTheme.bodySmall?.copyWith(fontSize: 16.sp),
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(context)!.registerNow,
                          style: textTheme.bodyLarge?.copyWith(
                              fontSize: 16.sp, color: colorScheme.primary),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              ref
                                  .read(selectedSubscriptionNotifier.notifier)
                                  .state = null;
                              Navigator.pushNamed(
                                  context, AppRoutes.verificationScreen);
                            },
                        ),
                      ],
                    ));
                  },
                ),
                SizedBox(height: 40.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // void _showTrustDeviceDialog({required ColorScheme colorScheme}) {
  //   CustomDialogBox(context).show(
  //       height: 272,
  //       title: "Do you trust this device?", child: Column(
  //     children: [
  //       CustomMainButton(buttonText: "Yes", onPressed: () {
  //         Navigator.pushNamedAndRemoveUntil(
  //             context, AppRoutes.mainScreensHandler, (routes) => false);
  //       }),
  //       SizedBox(height: 20.h),
  //       CustomMainButton(
  //           buttonColor: colorScheme.outline,
  //           textColor: colorScheme.tertiary,
  //           buttonText: "No", onPressed: () {
  //         Navigator.pushNamedAndRemoveUntil(
  //             context, AppRoutes.mainScreensHandler, (routes) => false);
  //       }),
  //     ],
  //   ));
  // } //todo

  void _showFingerprintDialog() {
    final colorScheme = Theme.of(context).colorScheme;
    CustomDialogBox(context).show(
      height: 264,
      title: AppLocalizations.of(context)!.touchFingerprint,
      child: Container(
        padding: EdgeInsets.all(20.h),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: colorScheme.outline),
        ),
        child: ImageIcon(
          AssetImage(
            R.images.fingerPrint,
          ),
          color: colorScheme.primary,
          size: 70.sp,
        ),
      ),
    );
  }

  void _renewSubscriptionDialog() {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    CustomDialogBox(context).show(
        barrierDismissible: false,
        onTapClose: () async {
          await LogoutManager.instance.completeLogout(ref: ref);
          Navigator.pop(context);
        },
        height: 272,
        title: AppLocalizations.of(context)!.renewSubscription,
        child: Column(
          children: [
            Text(
                textAlign: TextAlign.center,
                AppLocalizations.of(context)!
                    .youNeedToRenewYourPaymentsToContinueUsingTheApp,
                style: textTheme.bodyMedium?.copyWith(
                    fontSize: 16.sp, color: colorScheme.tertiaryFixed)),
            Spacer(),
            CustomMainButton(
                buttonText: AppLocalizations.of(context)!.subscribe,
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.subscriptionPlanScreen,
                      arguments: {"isRenew": true});
                }),
          ],
        ));
  }

  Widget _buildAuthButton(String icon, Function()? onPressed) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.all(14.h),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: colorScheme.outline),
        ),
        child: ImageIcon(
          AssetImage(icon),
          color: colorScheme.primary,
          size: 31.sp,
        ),
      ),
    );
  }

  Future<void> _loginWithFingerprint() async {
    final LocalAuthentication localAuth = LocalAuthentication();
    final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
    _showFingerprintDialog();
    try {
      final canAuthenticate = await localAuth.canCheckBiometrics ||
          await localAuth.isDeviceSupported();
      if (!canAuthenticate) {
        Navigator.pop(context);
        CustomSnackBar(context)
            .show(message: "Biometric authentication not supported");
        return;
      }
      final didAuthenticate = await localAuth.authenticate(
        localizedReason: 'Authenticate with fingerprint or PIN',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
      Navigator.pop(context);
      if (!didAuthenticate) {
        CustomSnackBar(context).show(message: "Authentication failed");
        return;
      }

      final String? email = await secureStorage.read(key: 'biometric_email');
      final String? password =
          await secureStorage.read(key: 'biometric_password');

      if (email == null || password == null) {
        CustomSnackBar(context)
            .show(message: "Please login manually for the first time");
        return;
      }
      LoadingIndicatorDialog(context).show();

      await LoginService().loginUser(
        rememberMe: _rememberMe,
        identifier: email,
        password: password,
        saveBiometric: false,
        ref:
            ref, // Pass ref to enable subscription loading for biometric login too
        onSuccess: (subscriptionStatus) async {
          LoadingIndicatorDialog(context).hide();
          // Session registration now handled in LoginService.loginUser()
          // If session limit is exceeded, it will fail there and call onFailed
          if (subscriptionStatus) {
            Navigator.pushNamedAndRemoveUntil(
                context, AppRoutes.authGate, (routes) => false);
          } else {
            _renewSubscriptionDialog();
          }
        },
        onMfaRequired: (exception) {
          LoadingIndicatorDialog(context).hide();
          Navigator.pushNamed(
            context,
            AppRoutes.mfaVerificationScreen,
            arguments: {'exception': exception},
          );
        },
        onFailed: (error) {
          LoadingIndicatorDialog(context).hide();
          CustomSnackBar(context).show(message: error);
        },
      );
    } catch (e) {
      Navigator.pop(context);
      AppLogger.instance.e("Biometric login error", e);
      CustomSnackBar(context).show(message: "Biometric login failed");
    }
  }
}
