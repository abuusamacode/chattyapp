import 'dart:developer';

import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../global_widgets/buttons/custom_back_button.dart';
import '../../../global_widgets/buttons/custom_main_button.dart';
import '../../../global_widgets/loading_indicator/loading_indicator_dialog.dart';
import '../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../../global_widgets/dialog_box/custom_dialog_box.dart';
import '../service/mfa_service.dart';
import '../provider/user_provider.dart';

class MfaSettingsScreen extends ConsumerStatefulWidget {
  const MfaSettingsScreen({super.key});

  @override
  ConsumerState<MfaSettingsScreen> createState() => _MfaSettingsScreenState();
}

class _MfaSettingsScreenState extends ConsumerState<MfaSettingsScreen> {
  final MfaService _mfaService = MfaService();

  // Add state variables for real-time MFA status
  bool _isCheckingMfaStatus = true;
  bool _actualMfaEnabled = false;
  List<String> _actualMfaFactors = [];

  @override
  void initState() {
    super.initState();
    _checkActualMfaStatus();
  }

  /// Check the actual MFA status from Firebase Auth
  Future<void> _checkActualMfaStatus() async {
    setState(() {
      _isCheckingMfaStatus = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Check enrolled MFA factors from Firebase Auth
        final enrolledFactors = await user.multiFactor.getEnrolledFactors();
        final hasSmsMfa =
            enrolledFactors.any((factor) => factor is PhoneMultiFactorInfo);

        setState(() {
          _actualMfaEnabled = hasSmsMfa;
          _actualMfaFactors = hasSmsMfa ? ['sms'] : [];
          _isCheckingMfaStatus = false;
        });

        // Update user provider if there's a mismatch
        final currentUser = ref.read(userProvider);
        if (currentUser != null &&
            (currentUser.mfaEnabled != _actualMfaEnabled ||
                !_listsEqual(currentUser.mfaFactors, _actualMfaFactors))) {
          // Update Firestore to sync the state
          await FirebaseFirestore.instance
              .collection('Users')
              .doc(user.uid)
              .update({
            'mfaEnabled': _actualMfaEnabled,
            'mfaFactors': _actualMfaFactors,
          });

          // Update local user state
          ref.read(userProvider.notifier).updateMfaSettings(
                mfaEnabled: _actualMfaEnabled,
                mfaFactors: _actualMfaFactors,
              );
        }
      }
    } catch (e) {
      print('Error checking MFA status: $e');
      setState(() {
        _isCheckingMfaStatus = false;
      });
    }
  }

  bool _listsEqual(List<String> list1, List<String> list2) {
    if (list1.length != list2.length) return false;
    for (int i = 0; i < list1.length; i++) {
      if (list1[i] != list2[i]) return false;
    }
    return true;
  }

  void _toggleMfa(bool enable) {
    if (enable) {
      _showEnableMfaDialog();
    } else {
      _showDisableMfaDialog();
    }
  }

  void _showEnableMfaDialog() {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    CustomDialogBox(context).show(
      height: 420,
      title: AppLocalizations.of(context)!.enableTwoFactorAuthentication,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.security,
            size: 48.sp,
            color: colorScheme.primary,
          ),
          SizedBox(height: 16.h),
          Text(
            AppLocalizations.of(context)!
                .twoFactorAuthenticationAddsAnExtraLayerOfSecurityToYourAccount,
            style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            AppLocalizations.of(context)!.yourEmailMustBeVerifiedToEnableMfa,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 14.sp,
              color: colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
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
                  buttonText: AppLocalizations.of(context)!.enable,
                  onPressed: () {
                    Navigator.pop(context);
                    _enableMfa();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDisableMfaDialog() {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    CustomDialogBox(context).show(
      height: 420,
      title: AppLocalizations.of(context)!.disableTwoFactorAuthentication,
      child: Column(
        children: [
          Icon(
            Icons.warning,
            size: 48.sp,
            color: colorScheme.error,
          ),
          SizedBox(height: 16.h),
          Text(
            AppLocalizations.of(context)!
                .areYouSureYouWantToDisableTwoFactorAuthentication,
            style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            AppLocalizations.of(context)!.thisWillMakeYourAccountLessSecure,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 14.sp,
              color: colorScheme.error,
            ),
            textAlign: TextAlign.center,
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
                  buttonText: AppLocalizations.of(context)!.disable,
                  buttonColor: colorScheme.error,
                  onPressed: () {
                    Navigator.pop(context);
                    _disableMfa();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _enableMfa() async {
    final user = ref.read(userProvider);
    if (user == null) return;
    LoadingIndicatorDialog(context).show();
    // Start SMS MFA enrollment (step 1)
    await _mfaService.enrollSmsMfa(
      phoneNumber: user.phone.completePhoneNo,
      onCodeSent: (verificationId) {
        LoadingIndicatorDialog(context).hide();
        _showMfaCodeDialog(verificationId);
      },
      onError: (error) {
        LoadingIndicatorDialog(context).hide();
        CustomSnackBar(context).show(message: error);
      },
    );
  }

  void _showMfaCodeDialog(String verificationId) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final codeController = TextEditingController();
    CustomDialogBox(context).show(
      height: 320,
      title: AppLocalizations.of(context)!.enterVerificationCode,
      child: Column(
        children: [
          Text(
            AppLocalizations.of(context)!.enterThe6DigitCodeSentToYourPhone,
            style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          TextField(
            controller: codeController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.smsCode,
              counterText: '',
            ),
          ),
          Spacer(),
          Row(
            children: [
              Expanded(
                child: CustomMainButton(
                  buttonText: AppLocalizations.of(context)!.cancel,
                  buttonColor: colorScheme.surfaceContainerHighest,
                  textColor: colorScheme.onSurfaceVariant,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: CustomMainButton(
                  buttonText: AppLocalizations.of(context)!.verify,
                  onPressed: () async {
                    LoadingIndicatorDialog(context).show();
                    await _mfaService.completeEnrollSmsMfa(
                      verificationId: verificationId,
                      smsCode: codeController.text.trim(),
                      onSuccess: () async {
                        LoadingIndicatorDialog(context).hide();
                        Navigator.pop(context); // Close dialog
                        CustomSnackBar(context).show(
                          message: AppLocalizations.of(context)!
                              .twoFactorAuthenticationEnabledSuccessfully,
                          isError: false,
                        );
                        // Refresh user data and check actual MFA status
                        await AuthService().fetchAndSetUserDetails(
                            ref: ref, onUserNotFound: () {});
                        await _checkActualMfaStatus();
                      },
                      onError: (error) {
                        LoadingIndicatorDialog(context).hide();
                        CustomSnackBar(context).show(message: error);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _disableMfa() async {
    final user = ref.read(userProvider);
    if (user == null) return;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final passwordController = TextEditingController();

    // Show dialog to get password for reauthentication
    CustomDialogBox(context).show(
      height: 320.h,
      title: AppLocalizations.of(context)!.reAuthenticateToDisableMfa,
      child: Column(
        children: [
          Text(
            AppLocalizations.of(context)!
                .forSecurityPleaseEnterYourPasswordToDisableTwoFactorAuthentication,
            style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.password,
            ),
          ),
          Spacer(),
          Row(
            children: [
              Expanded(
                child: CustomMainButton(
                  buttonText: AppLocalizations.of(context)!.cancel,
                  buttonColor: colorScheme.surfaceContainerHighest,
                  textColor: colorScheme.onSurfaceVariant,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: CustomMainButton(
                  buttonText: AppLocalizations.of(context)!.disable,
                  buttonColor: colorScheme.error,
                  onPressed: () async {
                    Navigator.pop(context);
                    LoadingIndicatorDialog(context).show();
                    final credential = EmailAuthProvider.credential(
                      email: user.email.email,
                      password: passwordController.text.trim(),
                    );
                    await _mfaService.disableMfa(
                      ref: ref,
                      credential: credential,
                      onSuccess: () async {
                        LoadingIndicatorDialog(context).hide();
                        CustomSnackBar(context).show(
                          message: AppLocalizations.of(context)!
                              .twoFactorAuthenticationDisabledSuccessfully,
                          isError: false,
                        );
                        await AuthService().fetchAndSetUserDetails(
                            ref: ref, onUserNotFound: () {});
                        await _checkActualMfaStatus();
                      },
                      onError: (error) {
                        LoadingIndicatorDialog(context).hide();
                        CustomSnackBar(context).show(message: error);
                        log('Error disabling MFA: $error');
                      },
                      onMfaRequired: (exception) async {
                        LoadingIndicatorDialog(context).hide();
                        _handleSecondFactorChallenge(exception, credential);
                      },
                    );
                    _mfaService.clearMfaSession();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleSecondFactorChallenge(FirebaseAuthMultiFactorException exception,
      AuthCredential credential) async {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final codeController = TextEditingController();
    final resolver = exception.resolver;
    final smsHint = resolver.hints.firstWhere((h) => h is PhoneMultiFactorInfo)
        as PhoneMultiFactorInfo;

    // Start a new phone verification for MFA reauth
    String? verificationId;
    LoadingIndicatorDialog(context).show();
    await FirebaseAuth.instance.verifyPhoneNumber(
      multiFactorSession: resolver.session,
      multiFactorInfo: smsHint,
      verificationCompleted: (_) {},
      verificationFailed: (e) {
        LoadingIndicatorDialog(context).hide();
        CustomSnackBar(context)
            .show(message: AppLocalizations.of(context)!.mfaVerificationFailed);
      },
      codeSent: (verId, _) {
        verificationId = verId;
        LoadingIndicatorDialog(context).hide();
        // Show dialog to enter code
        CustomDialogBox(context).show(
          height: 320,
          title: AppLocalizations.of(context)!.enterSmsCode,
          child: Column(
            children: [
              Text(
                '${AppLocalizations.of(context)!.aVerificationCodeWasSentToYourPhoneEndingIn} \\${smsHint.phoneNumber.substring(smsHint.phoneNumber.length - 4)}. ${AppLocalizations.of(context)!.enterTheCodeToContinue}',
                style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.h),
              TextField(
                controller: codeController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)!.smsCode,
                  counterText: '',
                ),
              ),
              Spacer(),
              Row(
                children: [
                  Expanded(
                    child: CustomMainButton(
                      buttonText: AppLocalizations.of(context)!.cancel,
                      buttonColor: colorScheme.surfaceContainerHighest,
                      textColor: colorScheme.onSurfaceVariant,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: CustomMainButton(
                      buttonText: AppLocalizations.of(context)!.verify,
                      buttonColor: colorScheme.primary,
                      onPressed: () async {
                        Navigator.pop(context);
                        LoadingIndicatorDialog(context).show();
                        final smsCode = codeController.text.trim();
                        final assertion =
                            PhoneMultiFactorGenerator.getAssertion(
                          PhoneAuthProvider.credential(
                            verificationId: verificationId!,
                            smsCode: smsCode,
                          ),
                        );
                        try {
                          await resolver.resolveSignIn(assertion);
                          // After successful reauth, immediately retry disabling MFA, skipping reauth
                          await _mfaService.disableMfa(
                            ref: ref,
                            credential: null, // No credential needed
                            alreadyReauthenticated: true, // Skip reauth
                            onSuccess: () async {
                              LoadingIndicatorDialog(context).hide();
                              CustomSnackBar(context).show(
                                message:
                                    AppLocalizations.of(context)!.twoFactorAuthenticationDisabledSuccessfully,
                                isError: false,
                              );
                              await AuthService().fetchAndSetUserDetails(
                                  ref: ref, onUserNotFound: () {});
                              await _checkActualMfaStatus();
                            },
                            onError: (error) {
                              LoadingIndicatorDialog(context).hide();
                              CustomSnackBar(context).show(message: error);
                            },
                            onMfaRequired: (e) {
                              // If for some reason MFA is still required, show error
                              LoadingIndicatorDialog(context).hide();
                              CustomSnackBar(context).show(
                                  message:
                                      AppLocalizations.of(context)!.errorCompletingMfaReauthSecondFactorRequiredToDisableMfa);
                            },
                          );
                        } catch (e) {
                          LoadingIndicatorDialog(context).hide();
                          CustomSnackBar(context).show(
                              message:
                                  AppLocalizations.of(context)!.failedToVerifyCode);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
      codeAutoRetrievalTimeout: (_) {},
      timeout: const Duration(seconds: 60),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final user = ref.watch(userProvider);

    if (user == null) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Use actual MFA status if available, otherwise fall back to user provider
    final isMfaEnabled =
        _isCheckingMfaStatus ? user.mfaEnabled : _actualMfaEnabled;
    final isEmailVerified = user.email.isVerified;

    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(),
        title: Text(
          AppLocalizations.of(context)!.twoFactorAuthentication,
          style: textTheme.titleLarge?.copyWith(fontSize: 24.sp),
        ),
        actions: [
          // Add refresh button to manually check MFA status
          IconButton(
            icon: Icon(
              Icons.refresh,
              color: colorScheme.primary,
            ),
            onPressed: _checkActualMfaStatus,
            tooltip: AppLocalizations.of(context)!.refreshMfaStatus,
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20.h),

            // Loading indicator when checking MFA status
            if (_isCheckingMfaStatus) ...[
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.h),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 20.w,
                      height: 20.h,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      AppLocalizations.of(context)!.checkingMfaStatus,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
            ],

            // Status Card
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20.h),
              decoration: BoxDecoration(
                // color: isMfaEnabled
                //     ? colorScheme.primary.withOpacity(0.1)
                //     : colorScheme.tertiaryContainer.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                    color: isMfaEnabled
                        ? colorScheme.primary
                        : colorScheme.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isMfaEnabled ? Icons.security : Icons.security_outlined,
                        color: isMfaEnabled
                            ? colorScheme.primary
                            : colorScheme.secondary,
                        size: 32.sp,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.twoFactorAuthentication,
                              style: textTheme.bodyLarge
                                  ?.copyWith(fontSize: 18.sp),
                            ),
                            Row(
                              children: [
                                Text(
                                  isMfaEnabled ? AppLocalizations.of(context)!.enabled : AppLocalizations.of(context)!.disabled,
                                  style: textTheme.bodySmall?.copyWith(
                                    fontSize: 14.sp,
                                    color: isMfaEnabled
                                        ? colorScheme.primary
                                        : colorScheme.secondary,
                                  ),
                                ),
                                if (!_isCheckingMfaStatus &&
                                    _actualMfaEnabled != user.mfaEnabled) ...[
                                  SizedBox(width: 8.w),
                                  Icon(
                                    Icons.sync,
                                    size: 16.sp,
                                    color: colorScheme.primary,
                                  ),
                                  Text(
                                    AppLocalizations.of(context)!.updated,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 12.sp,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: isMfaEnabled,
                        onChanged: (isEmailVerified && !_isCheckingMfaStatus)
                            ? _toggleMfa
                            : null,
                        activeColor: colorScheme.primary,
                      ),
                    ],
                  ),
                  if (isMfaEnabled) ...[
                    SizedBox(height: 12.h),
                    Text(
                      AppLocalizations.of(context)!.yourAccountIsProtectedWithSmsVerification,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 14.sp,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            SizedBox(height: 24.h),

            // Email Verification Status
            if (!isEmailVerified) ...[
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
                      Icons.warning,
                      color: colorScheme.error,
                      size: 24.sp,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.emailVerificationRequired,
                            style: textTheme.titleSmall?.copyWith(
                              fontSize: 16.sp,
                              color: colorScheme.error,
                            ),
                          ),
                          Text(
                            AppLocalizations.of(context)!.youMustVerifyYourEmailAddressBeforeEnablingTwoFactorAuthentication,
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
            ],

            // Information Section
            Text(
              AppLocalizations.of(context)!.aboutTwoFactorAuthentication,
              style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp),
            ),
            SizedBox(height: 12.h),

            _buildInfoItem(
              icon: Icons.security,
              title: AppLocalizations.of(context)!.enhancedSecurity,
              description:
                  AppLocalizations.of(context)!.addsAnExtraLayerOfProtectionToYourAccountBeyondJustYourPassword,
            ),

            _buildInfoItem(
              icon: Icons.sms,
              title: AppLocalizations.of(context)!.smsVerification,
              description:
                  AppLocalizations.of(context)!.receiveVerificationCodesViaSmsToYourRegisteredPhoneNumber,
            ),

            _buildInfoItem(
              icon: Icons.login,
              title: AppLocalizations.of(context)!.secureLogin,
              description:
                  AppLocalizations.of(context)!.requiredForLoginAfterEnteringYourPasswordCorrectly,
            ),

            Spacer(),

            // Help Text
            Container(
              padding: EdgeInsets.all(16.h),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: colorScheme.outline.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: colorScheme.primary,
                    size: 20.sp,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.twoFactorAuthenticationSignificantlyImprovesYourAccountSecurity,
                      style: textTheme.bodySmall?.copyWith(fontSize: 14.sp),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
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
              color: colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(
              icon,
              color: colorScheme.primary,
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
                  style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
                ),
                SizedBox(height: 4.h),
                Text(
                  description,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 14.sp,
                    //      color: colorScheme.onSurface.withOpacity(0.7),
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
