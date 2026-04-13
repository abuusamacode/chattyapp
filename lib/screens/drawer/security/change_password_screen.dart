import 'dart:async';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../global_widgets/buttons/custom_back_button.dart';
import '../../../global_widgets/buttons/custom_main_button.dart';
import '../../../global_widgets/form_field/custom_form_field.dart';
import '../../../global_widgets/loading_indicator/loading_indicator_dialog.dart';
import '../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../../app_data/validator/validator.dart';
import '../../auth/service/mfa_service.dart';
import 'service/change_password_service.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _otpController = TextEditingController();

  final _changePasswordService = ChangePasswordService();
  final _mfaService = MfaService();

  int _currentStep = 0;
  bool _isMfaEnabled = false;
  String? _verificationId;
  PhoneMultiFactorInfo? _smsHint;
  FirebaseAuthMultiFactorException? _mfaException;

  Timer? _timer;
  int _remainingSeconds = 0;

  @override
  void initState() {
    super.initState();
    _checkMfaStatus();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _checkMfaStatus() async {
    final mfaEnabled = await _changePasswordService.isMfaEnabled();
    setState(() {
      _isMfaEnabled = mfaEnabled;
    });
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

  Future<void> _verifyCurrentPassword() async {
    if (!_formKey.currentState!.validate()) return;

    LoadingIndicatorDialog(context).show();

    await _changePasswordService.verifyCurrentPassword(
      currentPassword: _currentPasswordController.text.trim(),
      onSuccess: () {
        LoadingIndicatorDialog(context).hide();
        if (_isMfaEnabled) {
          // Proceed to MFA verification
          setState(() {
            _currentStep = 1;
          });
        } else {
          // Proceed directly to new password step
          setState(() {
            _currentStep = 2;
          });
        }
      },
      onError: (error) {
        LoadingIndicatorDialog(context).hide();
        CustomSnackBar(context).show(message: error);
      },
      onMfaRequired: (exception) {
        LoadingIndicatorDialog(context).hide();
        _mfaException = exception;
        _startMfaVerification();
      },
    );
  }

  void _startMfaVerification() {
    LoadingIndicatorDialog(context).show();

    _mfaService.handleMfaSignIn(
      exception: _mfaException!,
      onCodeSent: (verificationId, smsHint) {
        LoadingIndicatorDialog(context).hide();
        setState(() {
          _verificationId = verificationId;
          _smsHint = smsHint;
          _currentStep = 1;
        });
        _startTimer(Duration(minutes: 1));
        CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!.verificationCodeSentToYourPhone,
          isError: false,
        );
      },
      onError: (error) {
        LoadingIndicatorDialog(context).hide();
        CustomSnackBar(context).show(message: error);
      },
    );
  }

  void _verifyMfaCode(String code) {
    if (_verificationId == null || _mfaException == null) {
      CustomSnackBar(context).show(message: AppLocalizations.of(context)!.pleaseRequestANewCode);
      return;
    }

    LoadingIndicatorDialog(context).show();

    _mfaService.completeMfaSignIn(
      exception: _mfaException!,
      verificationId: _verificationId!,
      smsCode: code,
      onSuccess: () {
        LoadingIndicatorDialog(context).hide();
        setState(() {
          _currentStep = 2;
        });
        CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!.mfaVerificationSuccessful,
          isError: false,
        );
      },
      onError: (error) {
        LoadingIndicatorDialog(context).hide();
        _otpController.clear();
        CustomSnackBar(context).show(message: error);
      },
    );
  }

  void _resendMfaCode() {
    if (_remainingSeconds > 0) {
      CustomSnackBar(context).show(
        message:
            "${AppLocalizations.of(context)!.pleaseWait} ${_formatTime(_remainingSeconds)} ${AppLocalizations.of(context)!.beforeRequestingANewCode}",
        isError: true,
      );
      return;
    }
    _startMfaVerification();
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    LoadingIndicatorDialog(context).show();

    if (_isMfaEnabled && _mfaException != null) {
      // User has completed MFA verification, use the MFA-verified method
      await _changePasswordService.changePasswordWithMfaVerified(
        newPassword: _newPasswordController.text.trim(),
        onSuccess: () {
          LoadingIndicatorDialog(context).hide();
          _showSuccessDialog();
        },
        onError: (error) {
          LoadingIndicatorDialog(context).hide();
          CustomSnackBar(context).show(message: error);
        },
      );
    } else {
      // Direct password change for non-MFA users
      await _changePasswordService.changePassword(
        currentPassword: _currentPasswordController.text.trim(),
        newPassword: _newPasswordController.text.trim(),
        ref: ref,
        onSuccess: () {
          LoadingIndicatorDialog(context).hide();
          _showSuccessDialog();
        },
        onError: (error) {
          LoadingIndicatorDialog(context).hide();
          CustomSnackBar(context).show(message: error);
        },
        onMfaRequired: (exception) {
          LoadingIndicatorDialog(context).hide();
          CustomSnackBar(context).show(
            message: AppLocalizations.of(context)!
                .unexpectedMfaRequirementPleaseTryAgain,
          );
        },
      );
    }
  }

  void _showSuccessDialog() {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Row(
          children: [
            Icon(Icons.check_circle, color: colorScheme.primary, size: 24.sp),
            SizedBox(width: 8.w),
            Text(AppLocalizations.of(context)!.success,
                style: textTheme.titleLarge?.copyWith(fontSize: 20.sp)),
          ],
        ),
        content: Text(
          AppLocalizations.of(context)!.yourPasswordHasBeenChangedSuccessfully,
          style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: CustomMainButton(
              buttonText: AppLocalizations.of(context)!.ok,
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Go back to previous screen
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(),
        title: Text(
          AppLocalizations.of(context)!.changePassword,
          style: textTheme.titleLarge?.copyWith(fontSize: 24.sp),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20.h),

                // Step indicator
                _buildStepIndicator(),

                SizedBox(height: 30.h),

                // Content based on current step
                _buildStepContent(),

                SizedBox(height: 30.h),

                // Action button
                _buildActionButton(),

                SizedBox(height: 40.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    final colorScheme = Theme.of(context).colorScheme;
    final totalSteps = _isMfaEnabled ? 3 : 2;

    return Row(
      children: List.generate(totalSteps, (index) {
        final isActive = index <= _currentStep;
        final isCompleted = index < _currentStep;

        return Expanded(
          child: Row(
            children: [
              Container(
                width: 30.w,
                height: 30.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive ? colorScheme.primary : colorScheme.outline,
                ),
                child: Center(
                  child: isCompleted
                      ? Icon(Icons.check, color: Colors.white, size: 16.sp)
                      : Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14.sp,
                          ),
                        ),
                ),
              ),
              if (index < totalSteps - 1) ...[
                Expanded(
                  child: Container(
                    height: 2.h,
                    color:
                        isCompleted ? colorScheme.primary : colorScheme.outline,
                  ),
                ),
              ],
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildCurrentPasswordStep();
      case 1:
        return _buildMfaVerificationStep();
      case 2:
        return _buildNewPasswordStep();
      default:
        return Container();
    }
  }

  Widget _buildCurrentPasswordStep() {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.currentPassword,
          style: textTheme.titleMedium?.copyWith(fontSize: 18.sp),
        ),
        SizedBox(height: 8.h),
        Text(
          AppLocalizations.of(context)!
              .pleaseEnterYourCurrentPasswordToContinue,
          style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
        ),
        SizedBox(height: 20.h),
        CustomFormField(
          controller: _currentPasswordController,
          hintText: AppLocalizations.of(context)!.currentPassword,
          obscureText: true,
          showSuffixIcon: true,
          keyboardType: TextInputType.visiblePassword,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return AppLocalizations.of(context)!.currentPasswordIsRequired;
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildMfaVerificationStep() {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.twoFactorAuthentication,
          style: textTheme.titleMedium?.copyWith(fontSize: 18.sp),
        ),
        SizedBox(height: 8.h),
        Text(
          AppLocalizations.of(context)!.enterTheVerificationCodeSentToYourPhone,
          style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
        ),
        if (_smsHint != null) ...[
          SizedBox(height: 8.h),
          Text(
            "${AppLocalizations.of(context)!.codeSentTo}: ****${_smsHint!.phoneNumber.substring(_smsHint!.phoneNumber.length - 4)}",
            style: textTheme.bodySmall
                ?.copyWith(fontSize: 12.sp, color: colorScheme.primary),
          ),
        ],
        SizedBox(height: 20.h),
        Center(
          child: Pinput(
            controller: _otpController,
            length: 6,
            onCompleted: _verifyMfaCode,
            autofocus: true,
            defaultPinTheme: PinTheme(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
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
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: colorScheme.primary),
              ),
            ),
          ),
        ),
        SizedBox(height: 20.h),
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
                onTap: _remainingSeconds == 0 ? _resendMfaCode : null,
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
      ],
    );
  }

  Widget _buildNewPasswordStep() {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.newPassword,
          style: textTheme.titleMedium?.copyWith(fontSize: 18.sp),
        ),
        SizedBox(height: 8.h),
        Text(
          AppLocalizations.of(context)!.enterYourNewPassword,
          style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
        ),
        SizedBox(height: 20.h),
        CustomFormField(
          controller: _newPasswordController,
          hintText: AppLocalizations.of(context)!.newPassword,
          obscureText: true,
          showSuffixIcon: true,
          keyboardType: TextInputType.visiblePassword,
          validator: Validator().passwordValidator,
        ),
        SizedBox(height: 20.h),
        CustomFormField(
          controller: _confirmPasswordController,
          hintText: AppLocalizations.of(context)!.confirmNewPassword,
          obscureText: true,
          showSuffixIcon: true,
          keyboardType: TextInputType.visiblePassword,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return AppLocalizations.of(context)!.pleaseConfirmYourNewPassword;
            }
            if (value.trim() != _newPasswordController.text.trim()) {
              return AppLocalizations.of(context)!.passwordsDoNotMatch;
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildActionButton() {
    String buttonText;
    VoidCallback? onPressed;

    switch (_currentStep) {
      case 0:
        buttonText = AppLocalizations.of(context)!.verifyPassword;
        onPressed = _verifyCurrentPassword;
        break;
      case 1:
        return SizedBox.shrink(); // No button for MFA step, handled by Pinput
      case 2:
        buttonText = AppLocalizations.of(context)!.changePassword;
        onPressed = _changePassword;
        break;
      default:
        return SizedBox.shrink();
    }

    return CustomMainButton(
      buttonText: buttonText,
      onPressed: onPressed,
    );
  }
}
