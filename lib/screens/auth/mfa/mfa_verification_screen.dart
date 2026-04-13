import 'dart:async';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../global_widgets/buttons/custom_back_button.dart';
import '../../../global_widgets/loading_indicator/loading_indicator_dialog.dart';
import '../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../../app_data/routes/app_routes.dart';
import '../service/mfa_service.dart';

class MfaVerificationScreen extends ConsumerStatefulWidget {
  final FirebaseAuthMultiFactorException exception;
  const MfaVerificationScreen({super.key, required this.exception});
  @override
  ConsumerState<MfaVerificationScreen> createState() =>
      _MfaVerificationScreenState();
}

class _MfaVerificationScreenState extends ConsumerState<MfaVerificationScreen> {
  final TextEditingController _otpController = TextEditingController();
  final MfaService _mfaService = MfaService();
  String? _verificationId;
  PhoneMultiFactorInfo? _smsHint;
  bool _isCodeSent = false;
  bool _isInitialized = false;
  Timer? _timer;
  int _remainingSeconds = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _isInitialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _startMfaSignIn();
      });
    }
  }

  void _startMfaSignIn() async {
    LoadingIndicatorDialog(context).show();
    await _mfaService.handleMfaSignIn(
      exception: widget.exception,
      onCodeSent: (verificationId, smsHint) {
        LoadingIndicatorDialog(context).hide();
        setState(() {
          _verificationId = verificationId;
          _smsHint = smsHint;
          _isCodeSent = true;
        });
        _startTimer(Duration(minutes: 1));
        CustomSnackBar(context).show(
          message:
              AppLocalizations.of(context)!.verificationCodeSentToYourPhone,
          isError: false,
        );
      },
      onError: (error) {
        LoadingIndicatorDialog(context).hide();
        CustomSnackBar(context).show(message: error);
      },
    );
  }

  void _startTimer(Duration duration) {
    _remainingSeconds = duration.inSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _verifyMfaCode(String code) async {
    if (_verificationId == null) {
      CustomSnackBar(context)
          .show(message: AppLocalizations.of(context)!.pleaseRequestANewCode);
      return;
    }
    LoadingIndicatorDialog(context).show();
    await _mfaService.completeMfaSignIn(
      exception: widget.exception,
      verificationId: _verificationId!,
      smsCode: code,
      onSuccess: () {
        LoadingIndicatorDialog(context).hide();
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.authGate,
          (route) => false,
        );
      },
      onError: (error) {
        LoadingIndicatorDialog(context).hide();
        _otpController.clear();
        CustomSnackBar(context).show(message: error);
      },
    );
  }

  void _resendCode() {
    if (_remainingSeconds > 0) {
      CustomSnackBar(context).show(
        message:
            "${AppLocalizations.of(context)!.pleaseWait} ${_formatTime(_remainingSeconds)} ${AppLocalizations.of(context)!.beforeRequestingANewCode}",
        isError: true,
      );
      return;
    }
    _startMfaSignIn();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(),
        title: Text(
          AppLocalizations.of(context)!.twoFactorAuthentication,
          style: textTheme.titleLarge?.copyWith(fontSize: 24.sp),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 40.h),

            // Icon
            Container(
              padding: EdgeInsets.all(20.h),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorScheme.primary.withOpacity(0.1),
              ),
              child: Icon(
                Icons.security,
                size: 48.sp,
                color: colorScheme.primary,
              ),
            ),

            SizedBox(height: 30.h),

            // Title
            Text(
              AppLocalizations.of(context)!.verifyYourIdentity,
              style: textTheme.titleLarge?.copyWith(fontSize: 28.sp),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 16.h),

            // Description
            Text(
              '${AppLocalizations.of(context)!.weSentAVerificationCodeToYourRegisteredPhoneNumberEndingWith} ****${widget.exception.code.split(RegExp(r'\D')).last}',
              style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 40.h),

            // OTP Input
            if (_isCodeSent) ...[
              Center(
                child: Pinput(
                  controller: _otpController,
                  length: 6,
                  onCompleted: _verifyMfaCode,
                  autofocus: true,
                  defaultPinTheme: PinTheme(
                    padding:
                        EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: colorScheme.outline),
                    ),
                  ),
                  submittedPinTheme: PinTheme(
                    textStyle: textTheme.bodyLarge?.copyWith(
                      fontSize: 18.sp,
                      color: colorScheme.onSurface,
                    ),
                    padding:
                        EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: colorScheme.primary),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 30.h),

              // Timer and resend
              Center(
                child: Column(
                  children: [
                    Text(
                      _remainingSeconds > 0
                          ? _formatTime(_remainingSeconds)
                          : AppLocalizations.of(context)!.youCanRequestANewCode,
                      style: textTheme.bodySmall?.copyWith(fontSize: 14.sp),
                    ),
                    SizedBox(height: 16.h),
                    InkWell(
                      onTap: _remainingSeconds == 0 ? _resendCode : null,
                      child: Text(
                        AppLocalizations.of(context)!.resendCode,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 16.sp,
                          color: _remainingSeconds == 0
                              ? colorScheme.primary
                              : colorScheme.outline,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Loading state
              Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16.h),
                    Text(
                      AppLocalizations.of(context)!.sendingVerificationCode,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
                    ),
                  ],
                ),
              ),
            ],

            Spacer(),

            // Help text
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
                      AppLocalizations.of(context)!.thisExtraSecurityStepHelpsProtectYourAccountFromUnauthorizedAccess,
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
}
