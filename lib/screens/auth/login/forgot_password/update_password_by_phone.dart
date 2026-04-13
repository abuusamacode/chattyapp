import 'dart:async';

import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/app_data/validator/validator.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/login/service/login_service.dart';
import 'package:chattik/app_data/service/auth/logout_manager.dart';
import 'package:chattik/screens/auth/signUp/service/signup_service.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';

import '../../../../global_widgets/buttons/custom_back_button.dart';
import '../../../../global_widgets/form_field/custom_form_field.dart';
import '../../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../../../app_data/routes/app_routes.dart';
import '../../signUp/provider/otp_limiter_provider.dart';
import '../../signUp/verification/widget/custom_step_indicator.dart';

class UpdatePasswordByPhone extends ConsumerStatefulWidget {
  const UpdatePasswordByPhone({super.key});

  @override
  ConsumerState<UpdatePasswordByPhone> createState() =>
      _UpdatePasswordByPhoneState();
}

class _UpdatePasswordByPhoneState extends ConsumerState<UpdatePasswordByPhone>
    with WidgetsBindingObserver {
  final _formKey = GlobalKey<FormState>();
  late PageController _pageController;
  int _currentIndex = 0;
  final _phoneController = TextEditingController();
  String _dialCode = "+92";
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  Timer? _timer;
  int _remainingSeconds = 0;
  final _signupService = SignupService();
  String?
      _originalIdentifier; // Store the original identifier used in forgot password
  String? _userPhoneLastFourDigits; // Store last 4 digits of user's phone

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
    _pageController.addListener(() {
      setState(() {
        _currentIndex = _pageController.page!.round();
      });
    });
    _startTimer(Duration(minutes: 1));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Initialize user data here when context is fully available
    if (_originalIdentifier == null) {
      _initializeUserData();
    }
  }

  Future<void> _initializeUserData() async {
    // Get the original identifier from the navigation arguments
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _originalIdentifier = args?['identifier'] as String?;

    if (_originalIdentifier != null) {
      // Get the last 4 digits of the user's phone number for display
      final lastFourDigits = await LoginService().getUserPhoneLastFourDigits(
        identifier: _originalIdentifier!,
      );
      if (mounted) {
        setState(() {
          _userPhoneLastFourDigits = lastFourDigits;
        });
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.detached ||
        state == AppLifecycleState.inactive) {
      // Ensure a full logout when app is detached/inactive
      await LogoutManager.instance.completeLogout(ref: ref);
    }
  }

  Future<void> _updatePasswordFunction() async {
    LoadingIndicatorDialog(context).show();
    await LoginService().updatePasswordWithoutReAuth(
        newPassword: _passwordController.text.trim(),
        onSuccess: (userData) async {
          LoadingIndicatorDialog(context).hide();
          await LogoutManager.instance.completeLogout(ref: ref);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            CustomSnackBar(context).show(
                message:
                    AppLocalizations.of(context)!.passwordUpdatedSuccessfully,
                isError: false);
          });
          Navigator.pushNamedAndRemoveUntil(
              context, AppRoutes.authGate, (route) => false);
        },
        onFailed: (error) async {
          LoadingIndicatorDialog(context).hide();
          await LogoutManager.instance.completeLogout(ref: ref);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            CustomSnackBar(context).show(message: error, isError: true);
          });
          CustomSnackBar(context).show(message: error, isError: true);
        });
  }

  Future<void> _verifyOtp(String pin) async {
    LoadingIndicatorDialog(context).show();
    await _signupService.verifyOTP(
        smsCode: pin,
        onSuccess: (userData) {
          LoadingIndicatorDialog(context).hide();
          _pageController.animateToPage(2,
              duration: Duration(milliseconds: 300), curve: Curves.easeIn);
        },
        onFailed: (error) {
          LoadingIndicatorDialog(context).hide();
          _otpController.clear();
          CustomSnackBar(context)
              .show(message: AppLocalizations.of(context)!.failedToVerifyOtp);
        });
  }

  /// Validates and formats phone number using phone_numbers_parser
  String? _validateAndFormatPhoneNumber(String phoneNumber, String dialCode) {
    try {
      // Create the full phone number with dial code
      final fullPhoneNumber = dialCode + phoneNumber;

      // Parse the phone number
      final parsedNumber = PhoneNumber.parse(fullPhoneNumber);

      // Validate the phone number
      if (!parsedNumber.isValid()) {
        return null; // Invalid phone number
      }

      // Return the formatted international format
      return parsedNumber.international;
    } catch (e) {
      print('Phone number validation error: $e');
      return null;
    }
  }

  Future<void> _sendOTP({bool resend = false}) async {
    // Validate and format phone number using phone_numbers_parser
    final formattedPhoneNumber =
        _validateAndFormatPhoneNumber(_phoneController.text.trim(), _dialCode);
    print('Formatted Phone Number: $formattedPhoneNumber');

    if (formattedPhoneNumber == null) {
      CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!.pleaseEnterAValidPhoneNumber);
      return;
    }

    // SECURITY FIX: Verify that the entered phone number belongs to the user
    if (_originalIdentifier != null) {
      LoadingIndicatorDialog(context).show();

      final isValidPhoneNumber =
          await LoginService().verifyPhoneNumberBelongsToUser(
        identifier: _originalIdentifier!,
        phoneNumber: formattedPhoneNumber,
      );

      LoadingIndicatorDialog(context).hide();

      if (!isValidPhoneNumber) {
        CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!
              .thisPhoneNumberIsNotAssociatedWithYourAccount,
          isError: true,
        );
        return;
      }
    } else {
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!
            .sessionExpiredPleaseStartThePasswordResetProcessAgain,
        isError: true,
      );
      Navigator.pop(context);
      return;
    }

    LoadingIndicatorDialog(context).show();
    await _signupService.sendOTP(
        phoneNumber: formattedPhoneNumber,
        onCodeSent: () {
          LoadingIndicatorDialog(context).hide();
          CustomSnackBar(context).show(
              message: AppLocalizations.of(context)!.otpSentSuccessfully,
              isError: false);
          if (!resend) {
            _pageController.animateToPage(1,
                duration: Duration(milliseconds: 300), curve: Curves.easeIn);
          }
        },
        onFailed: (error) {
          LoadingIndicatorDialog(context).hide();
          CustomSnackBar(context).show(message: error, isError: true);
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

  Future<void> _handleRequestOtp() async {
    final limiter = ref.read(otpLimiterProvider);

    if (limiter.canRequestOTP()) {
      limiter.recordRequest();
      await _sendOTP();
      final wait = limiter.getCooldown();
      _startTimer(wait); // dynamic wait
    } else {
      final wait = limiter.getCooldown();
      CustomSnackBar(context).show(
          message:
              "${AppLocalizations.of(context)!.pleaseWait} ${_formatTime(wait.inSeconds)} ${AppLocalizations.of(context)!.beforeRequestingANewOtp}",
          isError: true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Ensure proper cleanup on dispose
    LogoutManager.instance.completeLogout(ref: ref);
    if (_timer != null) {
      _timer!.cancel();
      _timer = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                SizedBox(
                  height: 20.h,
                ),
                Text(
                  _currentIndex == 2
                      ? AppLocalizations.of(context)!.updatePassword
                      : AppLocalizations.of(context)!.verifyNumber,
                  style: textTheme.titleLarge?.copyWith(fontSize: 35.sp),
                ),
                SizedBox(
                  height: 50.h,
                ),
                CustomStepIndicator(currentStep: _currentIndex + 1),
                SizedBox(
                  height: 30.h,
                ),
                SizedBox(
                  height: 320.h,
                  child: PageView(
                    physics: NeverScrollableScrollPhysics(),
                    controller: _pageController,
                    children: [_enterNumber(), _enterCode(), _updatePassword()],
                  ),
                ),
                _currentIndex != 1
                    ? CustomMainButton(
                        buttonText: _currentIndex == 2
                            ? AppLocalizations.of(context)!.updatePassword
                            : AppLocalizations.of(context)!.next,
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            if (_currentIndex == 0) {
                              await _sendOTP();
                            } else if (_currentIndex == 2) {
                              _updatePasswordFunction();
                            }
                          }
                        })
                    : SizedBox.shrink(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _enterNumber() {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        SizedBox(
          height: 10.h,
        ),
        Text(
            AppLocalizations.of(context)!
                .yourEmailAddressIsNotVerifiedPleaseEnterYourRegisteredPhoneNumberToVerifyYourAccountAndResetYourPassword,
            style: textTheme.bodySmall?.copyWith(fontSize: 16.sp)),
        if (_userPhoneLastFourDigits != null) ...[
          SizedBox(height: 15.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: colorScheme.primary.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: colorScheme.primary,
                  size: 20.sp,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    '${AppLocalizations.of(context)!.enterThePhoneNumberEndingWith} $_userPhoneLastFourDigits',
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 14.sp,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        SizedBox(
          height: 20.h,
        ),
        CustomFormField(
            keyboardType: TextInputType.phone,
            controller: _phoneController,
            validator: Validator().emptyValidator,
            prefixIcon: CountryCodePicker(
              dialogBackgroundColor: colorScheme.surface,
              dialogTextStyle: textTheme.bodySmall?.copyWith(fontSize: 12.sp),
              searchDecoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.searchCountry,
                hintStyle: textTheme.bodySmall?.copyWith(fontSize: 12.sp),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: colorScheme.outline),
                ),
                prefixIconColor: colorScheme.primary,
              ),
              padding: EdgeInsets.zero,
              onChanged: (dialCode) {
                setState(() {
                  _dialCode = dialCode.toString();
                });
              },
              textStyle: textTheme.bodySmall?.copyWith(fontSize: 16),
              showFlag: true,
              hideCloseIcon: true,
              hideSearch: false,
              initialSelection: 'PK',
              showCountryOnly: false,
              showOnlyCountryWhenClosed: false,
              alignLeft: false,
            ),
            hintText: AppLocalizations.of(context)!.phoneNumber),
      ],
    );
  }

  Widget _enterCode() {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        SizedBox(
          height: 20.h,
        ),
        Text(AppLocalizations.of(context)!.enterVerificationCode,
            style: textTheme.bodyMedium?.copyWith(fontSize: 22.sp)),
        SizedBox(height: 10.h),
        Text(
          AppLocalizations.of(context)!.weSentAOneTimeCodeToYourRegisteredNumber,
          style: textTheme.bodySmall?.copyWith(fontSize: 16.sp),
        ),
        SizedBox(height: 20.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _dialCode + _phoneController.text.trim(),
              style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
            ),
            InkWell(
              onTap: () {
                _pageController.animateToPage(0,
                    duration: Duration(milliseconds: 300),
                    curve: Curves.easeIn);
              },
              child: Text(
                AppLocalizations.of(context)!.changeNumber,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 16.sp,
                  color: colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 20.h),
        Center(
          child: Pinput(
            controller: _otpController,
            length: 6,
            onCompleted: (code) async {
              await _verifyOtp(code);
            },
            autofocus: true,
            defaultPinTheme: PinTheme(
              padding: EdgeInsets.symmetric(horizontal: 27.w, vertical: 19.h),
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
              padding: EdgeInsets.symmetric(horizontal: 27.w, vertical: 19.h),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: colorScheme.primary),
              ),
            ),
          ),
        ),
        SizedBox(height: 25.h),
        Center(
          child: Column(
            children: [
              Text(
                _remainingSeconds > 0
                    ? _formatTime(_remainingSeconds)
                    : AppLocalizations.of(context)!.youCanRequestANewOtp,
                style: textTheme.bodySmall?.copyWith(fontSize: 16.sp),
              ),
              SizedBox(height: 20.h),
              InkWell(
                onTap: _remainingSeconds == 0 ? _handleRequestOtp : null,
                child: Text(
                  AppLocalizations.of(context)!.requestNewOtp,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 16.sp,
                    color: _remainingSeconds == 0
                        ? colorScheme.primary
                        : colorScheme.outline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _updatePassword() {
    return Column(
      children: [
        SizedBox(
          height: 20.h,
        ),
        CustomFormField(
          obscureText: true,
          showSuffixIcon: true,
          keyboardType: TextInputType.visiblePassword,
          controller: _passwordController,
          validator: Validator().passwordValidator,
          hintText: AppLocalizations.of(context)!.newPassword,
        ),
        SizedBox(height: 20.h),
        CustomFormField(
          obscureText: true,
          showSuffixIcon: true,
          keyboardType: TextInputType.visiblePassword,
          controller: _confirmPasswordController,
          validator: (value) {
            if (_confirmPasswordController.text.trim() !=
                _passwordController.text.trim()) {
              return AppLocalizations.of(context)!.passwordDoesNotMatch;
            }
            return null;
          },
          hintText: AppLocalizations.of(context)!.confirmPassword,
        ),
      ],
    );
  }
}
