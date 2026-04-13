import 'dart:developer';

import 'package:chattik/app_data/service/subscription/revenuecat_provider.dart';
import 'package:chattik/app_data/service/referral/referral_service.dart';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/dialog_box/Image_button_dialog.dart';
import 'package:chattik/global_widgets/dialog_box/custom_dialog_box.dart';
import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/app_data/validator/validator.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/auth/signUp/service/signup_service.dart';
import 'package:chattik/app_data/service/session/session_service.dart';
import 'package:chattik/global_widgets/form_field/custom_form_field.dart';
import 'package:chattik/screens/auth/signUp/verification/widget/create_account.dart';
import 'package:chattik/screens/auth/signUp/verification/widget/custom_step_indicator.dart';
import 'package:chattik/screens/auth/signUp/verification/widget/enter_number.dart';
import 'package:chattik/screens/auth/signUp/verification/widget/verify_number.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../../../../app_data/resources/resource.dart';
import '../../../payments/subscription/provider/selected_subscription_notifier.dart';
import '../provider/phone_no_notifiers.dart';
import 'package:chattik/screens/auth/provider/signup_provider.dart';

class VerificationScreen extends ConsumerStatefulWidget {
  const VerificationScreen({super.key});

  @override
  ConsumerState<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends ConsumerState<VerificationScreen> {
  final SignupService _signupService = SignupService();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _referralCodeController =
      TextEditingController(); // delete 9data
  late PageController _pageController;
  int _currentIndex = 0;
  bool _checkTerms = false;
  String _usernameValidationMessage = "";
  bool _hasPendingReferral = false;

  @override
  void initState() {
    super.initState();

    // Signal that we are in signup flow to prevent AuthGate from logging out
    // due to missing user profile
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(isSigningUpProvider.notifier).state = true;
    });
    _pageController = PageController(initialPage: _currentIndex);
    _pageController.addListener(() {
      setState(() {
        _currentIndex = _pageController.page!.round();
      });
      // Check for pending referral when entering Create Account page (index 2)
      if (_currentIndex == 2 && !_hasPendingReferral) {
        _checkForPendingReferral();
      }
    });
    _usernameController.addListener(_checkUsernameAvailability);
    _nameController.addListener(_onNameChanged); // Add listener here
  }

  Future<void> _checkForPendingReferral() async {
    try {
      final pendingReferral = await ReferralService().getPendingReferral();
      setState(() {
        _hasPendingReferral = pendingReferral != null;
      });
      if (_hasPendingReferral) {
        if (kDebugMode) {
          print(
              'Pending referral detected: ${pendingReferral?['referralCode']} via ${pendingReferral?['method']}');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error checking pending referral: $e');
      }
    }
  }

  Future<void> _verifyOtp(String pin) async {
    LoadingIndicatorDialog(context).show();
    await _signupService.verifyOTP(
        smsCode: pin,
        onSuccess: (userData) async {
          LoadingIndicatorDialog(context).hide();
          // Register session with backend so server can enforce concurrent device limits
          try {
            await SessionService.instance.registerSessionIfNeeded();
            print('✓ Session registered after OTP verification');
          } on SessionLimitExceededException {
            // Session limit reached during signup - sign out and show error
            print('❌ Session limit reached during signup');
            try {
              await AuthService().signOut();
            } catch (signOutError) {
              print('⚠️ Error signing out after session limit: $signOutError');
            }
            if (mounted) {
              _showSessionLimitDialog();
              // Navigate back to initial screen
              Navigator.popUntil(context, (route) => route.isFirst);
            }
            return;
          } catch (_) {
            // Log other session errors but continue (non-fatal for signup)
            print('⚠️ Session registration failed during signup');
          }
          Navigator.pushNamed(context, AppRoutes.subscriptionPlanScreen);
        },
        onFailed: (error) {
          LoadingIndicatorDialog(context).hide();
          _otpController.clear();
          CustomSnackBar(context)
              .show(message: AppLocalizations.of(context)!.failedToVerifyOtp);
        });
  }

  void _onNameChanged() async {
    final name = _nameController.text.trim();

    final parts = name.split(' ').where((part) => part.isNotEmpty).toList();
    final hasFullName = parts.length >= 2;

    if (_usernameController.text.isEmpty && hasFullName) {
      String generatedUsername =
          await _signupService.generateChatAppUsername(name);
      setState(() {
        _usernameController.text = generatedUsername;
      });
    }
  }

  void _nextPage() {
    if (_currentIndex < 2) {
      _pageController.animateToPage(
        _currentIndex + 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
    }
  }

  void _previousPage() {
    if (_currentIndex > 0) {
      _pageController.animateToPage(
        _currentIndex - 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
    }
  }

  void _checkUsernameAvailability() async {
    final username = _usernameController.text.trim();
    if (username.isNotEmpty) {
      final taken = await SignupService().isUsernameTaken(username);
      setState(() {
        _usernameValidationMessage =
            taken ? AppLocalizations.of(context)!.usernameAlreadyTaken : "";
      });
    }
  }

  /// Validates and formats phone number using phone_numbers_parser
  String? _validateAndFormatPhoneNumber(String phoneNumber, String dialCode) {
    try {
      String input = phoneNumber.trim();
      String fullPhoneNumber;
      // Accept both with and without country code
      if (input.startsWith('+') || input.startsWith('00')) {
        // Already has country code
        fullPhoneNumber =
            input.startsWith('00') ? '+${input.substring(2)}' : input;
      } else {
        // Prepend dial code
        fullPhoneNumber = dialCode + input;
      }
      final parsedNumber = PhoneNumber.parse(fullPhoneNumber);
      if (!parsedNumber.isValid()) {
        return null; // Invalid phone number
      }
      return parsedNumber.international;
    } catch (e) {
      print('Phone number validation error: $e');
      return null;
    }
  }

  /// Gets the national format of phone number (without country code)
  String _getNationalFormat(String phoneNumber, String dialCode) {
    try {
      String input = phoneNumber.trim();
      String fullPhoneNumber;
      if (input.startsWith('+') || input.startsWith('00')) {
        fullPhoneNumber =
            input.startsWith('00') ? '+${input.substring(2)}' : input;
      } else {
        fullPhoneNumber = dialCode + input;
      }
      final parsedNumber = PhoneNumber.parse(fullPhoneNumber);
      if (parsedNumber.isValid()) {
        return parsedNumber.nsn;
      }
    } catch (e) {
      print('Error getting national format: $e');
    }
    return phoneNumber;
  }

  Future<void> _sendOtp({bool resend = false}) async {
    final dialCode = ref.read(phoneNumberNotifier).dialCode;
    final phoneNumber = _phoneNumberController.text.trim();

    if (kDebugMode) {
      print(
          "------------------------------------------------------------------");
      print("🔍 [OTP_FLOW] Starting OTP process...");
      print("📱 [OTP_FLOW] Input: $phoneNumber (Dial: $dialCode)");
    }

    // Validate and format phone number using phone_numbers_parser
    final formattedPhoneNumber =
        _validateAndFormatPhoneNumber(phoneNumber, dialCode);

    if (kDebugMode) {
      print("📍 [OTP_FLOW] Formatted: $formattedPhoneNumber");
    }

    if (formattedPhoneNumber == null) {
      if (kDebugMode) {
        print("❌ [OTP_FLOW] Validation failed!");
      }
      CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!.pleaseEnterAValidPhoneNumber);
      return;
    }

    LoadingIndicatorDialog(context).show();

    if (kDebugMode) {
      print("🔎 [OTP_FLOW] Checking registration status...");
    }
    final isValid =
        await _signupService.isPhoneNumberRegistered(formattedPhoneNumber);

    if (kDebugMode) {
      print("📊 [OTP_FLOW] Registered status response: $isValid");
    }

    if (isValid) {
      LoadingIndicatorDialog(context).hide();
      CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!.phoneNumberAlreadyRegistered);
      return;
    }

    if (kDebugMode) {
      print("📡 [OTP_FLOW] Requesting Firebase to send OTP...");
    }
    await _signupService.sendOTP(
        phoneNumber: formattedPhoneNumber,
        onCodeSent: () {
          if (kDebugMode) {
            print("✅ [OTP_FLOW] Success: OTP is on its way!");
            print(
                "------------------------------------------------------------------");
          }
          LoadingIndicatorDialog(context).hide();
          CustomSnackBar(context).show(
              message: AppLocalizations.of(context)!
                  .verificationCodeSentToYourNumber,
              isError: false);
          if (!resend) {
            _nextPage();
          }
        },
        onFailed: (error) {
          if (kDebugMode) {
            print("❌ [OTP_FLOW] Failure: $error");
            print(
                "------------------------------------------------------------------");
          }
          LoadingIndicatorDialog(context).hide();
          CustomSnackBar(context)
              .show(message: AppLocalizations.of(context)!.failedToSendOtp);
          if (kDebugMode) {
            print("Failed to send OTP $error");
          }
        });
  }

  Future<void> _linkEmailAndPassword() async {
    final subscription = ref.read(selectedSubscriptionNotifier);
    final phoneNumber = ref.read(phoneNumberNotifier);
    // delete 9data
    // Capture manual referral code if provided
    final referralCode = _referralCodeController.text.trim();
    if (referralCode.isNotEmpty) {
      try {
        await ReferralService().capturePendingReferral(
          referralCode,
          'manual_signup',
        );
      } catch (e) {
        // Non-fatal: log but continue signup
        if (kDebugMode) {
          print("Failed to capture referral code: $e");
        }
      }
    }

    LoadingIndicatorDialog(context).show();
    await _signupService.linkEmailAndCredentials(
      name: _nameController.text.trim(),
      subscriptionPlan: subscription,
      username: _usernameController.text.trim(),
      phoneNo: phoneNumber,
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      onSuccess: () {
        final args =
            ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        final package = args?["package"] as Package?;
        LoadingIndicatorDialog(context).hide();
        if (subscription != null && package != null) {
          ImageButtonDialog(context).show(
              text: AppLocalizations.of(context)!
                  .paymentsWillProcessesAfterThisStep,
              image: R.images.time,
              buttonText: AppLocalizations.of(context)!.confirm,
              onPressed: () async {
                Navigator.pop(context);
                LoadingIndicatorDialog(context).show();
                try {
                  await ref
                      .read(revenueCatProvider.notifier)
                      .purchasePackage(package);

                  // IMPORTANT: Do not write subscriptionPlan from UI.
                  // RevenueCatController.purchasePackage mirrors the purchase CustomerInfo
                  // into Firestore and updates userProvider.

                  LoadingIndicatorDialog(context).hide();

                  ImageButtonDialog(context).show(
                      text: AppLocalizations.of(context)!.paymentComplete,
                      image: R.images.receipt,
                      buttonText: AppLocalizations.of(context)!.setupProfile,
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushNamedAndRemoveUntil(context,
                            AppRoutes.profileSetupScreen, (routes) => false);
                      });
                } on PlatformException catch (e) {
                  LoadingIndicatorDialog(context).hide();
                  if (e.code ==
                      PurchasesErrorCode.purchaseCancelledError.name) {
                    return;
                  }
                  CustomSnackBar(context).show(
                      message: AppLocalizations.of(context)!
                          .purchaseFailedPleaseTryAgain);
                } catch (_) {
                  LoadingIndicatorDialog(context).hide();
                  CustomSnackBar(context).show(
                      message: AppLocalizations.of(context)!
                          .purchaseFailedPleaseTryAgain);
                }
              });
        } else {
          _showAAccountCreatedDialog(
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.subscriptionPlanScreen);
            },
          );
        }
      },
      onFailed: (error) async {
        LoadingIndicatorDialog(context).hide();
        CustomSnackBar(context).show(message: error);
        // If this is a critical error (email already in use, etc.), user is in limbo state
        // Consider signing them out to clean up state, but only for specific errors
        if (error.contains('already') || error.contains('linked')) {
          print(
              '⚠️ Critical signup error - user may need to sign out manually: $error');
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final countriesAsync = ref.watch(allowedCountriesProvider);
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
                  _currentIndex == 0
                      ? "Sign up with phone"
                      : AppLocalizations.of(context)!.verifyNumber,
                  style: textTheme.titleLarge?.copyWith(fontSize: 35.sp),
                ),
                SizedBox(
                  height: 50.h,
                ),
                CustomStepIndicator(currentStep: _currentIndex == 0 ? 1 : 2),
                SizedBox(
                  height: 30.h,
                ),
                SizedBox(
                  height: 475.h,
                  child: PageView(
                    physics: NeverScrollableScrollPhysics(),
                    controller: _pageController,
                    children: [
                      SingleChildScrollView(
                        child: Column(
                          children: [
                            countriesAsync.when(
                                data: (allowedCountries) => EnterNumber(
                                      allowedCountries: allowedCountries,
                                      controller: _phoneNumberController,
                                      validator: Validator().emptyValidator,
                                      onChanged: (code) {
                                        ref
                                            .read(phoneNumberNotifier.notifier)
                                            .update(
                                              (state) => state.copyWith(
                                                  dialCode: code.toString()),
                                            );
                                      },
                                    ),
                                loading: () => Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                error: (error, stack) {
                                  log('Error loading allowed countries: $error');
                                  return EnterNumber(
                                    controller: _phoneNumberController,
                                    validator: Validator().emptyValidator,
                                    onChanged: (code) {
                                      ref
                                          .read(phoneNumberNotifier.notifier)
                                          .update(
                                            (state) => state.copyWith(
                                                dialCode: code.toString()),
                                          );
                                    },
                                  );
                                }),
                            SizedBox(height: 20.h),
                            CustomFormField(
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return AppLocalizations.of(context)!
                                      .usernameIsRequired;
                                }
                                if (value.length < 4) {
                                  return AppLocalizations.of(context)!
                                      .usernameMustBeAtLeast4Characters;
                                }
                                if (_usernameValidationMessage.isNotEmpty) {
                                  return _usernameValidationMessage;
                                }
                                return null;
                              },
                              keyboardType: TextInputType.name,
                              controller: _usernameController,
                              hintText: "Username",
                            ),
                            SizedBox(height: 15.h),
                            CustomFormField(
                              controller: _referralCodeController,
                              keyboardType: TextInputType.text,
                              hintText: "Referral Code (Optional)",
                              validator: (value) {
                                if (value == null || value.trim().isEmpty)
                                  return null;
                                if (value.length < 4)
                                  return "Referral code must be at least 4 characters";
                                if (value.length > 20)
                                  return "Referral code must be less than 20 characters";
                                if (!RegExp(r'^[a-zA-Z0-9_-]+$')
                                    .hasMatch(value))
                                  return "Referral code can only contain letters, numbers, - and _";
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      VerifyNumber(
                          otpController: _otpController,
                          onTapChangeNumber: () {
                            _previousPage();
                          },
                          onCompleted: (pin) async {
                            await _verifyOtp(pin);
                          }),
                      /*
                      CreateAccount(
                          usernameValidator: (value) {
                            if (value == null || value.isEmpty) {
                              return AppLocalizations.of(context)!
                                  .usernameIsRequired;
                            }
                            if (value.length < 4) {
                              return AppLocalizations.of(context)!
                                  .usernameMustBeAtLeast4Characters;
                            }
                            if (_usernameValidationMessage.isNotEmpty) {
                              return _usernameValidationMessage;
                            }
                            return null;
                          },
                          nameController: _nameController,
                          passwordController: _passwordController,
                          emailController: _emailController,
                          usernameController: _usernameController,
                          // delete 9data
                          referralCodeController: _referralCodeController,
                          value: _checkTerms,
                          onChanged: (value) {
                            setState(() {
                              _checkTerms = value!;
                            });
                          }),
                      */
                    ],
                  ),
                ),
                //page view
                _currentIndex != 1
                    ? CustomMainButton(
                        buttonText: AppLocalizations.of(context)!.next,
                        onPressed: () async {
                          if (_currentIndex == 0) {
                            if (_formKey.currentState!.validate()) {
                              final dialCode =
                                  ref.read(phoneNumberNotifier).dialCode;
                              final phoneNumber =
                                  _phoneNumberController.text.trim();

                              // Validate and format phone number using phone_numbers_parser
                              final formattedPhoneNumber =
                                  _validateAndFormatPhoneNumber(
                                      phoneNumber, dialCode);

                              if (formattedPhoneNumber == null) {
                                CustomSnackBar(context).show(
                                    message: AppLocalizations.of(context)!
                                        .pleaseEnterAValidPhoneNumber);
                                return;
                              }

                              ref
                                  .read(phoneNumberNotifier.notifier)
                                  .update((state) => state.copyWith(
                                        number: _getNationalFormat(
                                            phoneNumber, dialCode),
                                      ));
                              await _sendOtp();
                            }
                          }

                          if (_currentIndex == 2) {
                            if (_formKey.currentState!.validate()) {
                              if (!_checkTerms) {
                                CustomSnackBar(context).show(
                                    message: AppLocalizations.of(context)!
                                        .pleaseAcceptTheTermsAndConditions);
                                return;
                              }
                              await _linkEmailAndPassword();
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

  void _showAAccountCreatedDialog({required Function()? onPressed}) {
    final textTheme = Theme.of(context).textTheme;
    CustomDialogBox(context).show(
        barrierDismissible: false,
        height: 440,
        title: "",
        hideData: true,
        child: Center(
          child: Column(
            children: [
              Image.asset(
                R.images.registered,
                height: 179.h,
                width: 157.67.w,
              ),
              SizedBox(
                height: 20.h,
              ),
              Text(
                textAlign: TextAlign.center,
                AppLocalizations.of(context)!
                    .yourAccountIsCreatedSelectAPlanToSubscribeAndSetupProfile,
                style: textTheme.bodyMedium?.copyWith(fontSize: 22.sp),
              ),
              SizedBox(
                height: 20.h,
              ),
              CustomMainButton(
                  buttonText: AppLocalizations.of(context)!.next,
                  onPressed: onPressed)
            ],
          ),
        ));
  }

  void _showSessionLimitDialog() {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    CustomDialogBox(context).show(
      barrierDismissible: false,
      height: 280,
      title: 'Device Limit Reached',
      child: Column(
        children: [
          Text(
            textAlign: TextAlign.center,
            'You have reached the maximum number of devices for your account. Please sign out from another device before creating an account on this device.',
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 16.sp,
              color: colorScheme.tertiaryFixed,
            ),
          ),
          const Spacer(),
          CustomMainButton(
            buttonText: 'OK',
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
