import 'dart:async';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import '../../../../payments/subscription/provider/selected_subscription_notifier.dart';
import '../../provider/otp_limiter_provider.dart';
import '../../provider/phone_no_notifiers.dart';

class VerifyNumber extends ConsumerStatefulWidget {
  final Function()? onTapChangeNumber;
  final Function(String)? onCompleted;
  final Function()? onRequestNewOTP;
  final TextEditingController otpController;

  const VerifyNumber({
    super.key,
    this.onRequestNewOTP,
    this.onCompleted,
    this.onTapChangeNumber,
    required this.otpController,
  });

  @override
  ConsumerState<VerifyNumber> createState() => _VerifyNumberState();
}

class _VerifyNumberState extends ConsumerState<VerifyNumber> {
  Timer? _timer;
  int _remainingSeconds = 0;

  @override
  void initState() {
    super.initState();
    // Call _startTimer when the screen is initialized
    _startTimer(Duration(minutes: 1)); // Assuming default cooldown of 1 minute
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

  void _handleRequestOtp() {
    final limiter = ref.read(otpLimiterProvider);

    if (limiter.canRequestOTP()) {
      limiter.recordRequest();
      widget.onRequestNewOTP?.call();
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
    if (_timer != null) {
      _timer!.cancel();
      _timer = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final selectedPhoneNo = ref.watch(phoneNumberNotifier);
    final subscription = ref.watch(selectedSubscriptionNotifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (subscription != null) ...[
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: colorScheme.outline),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.selectedPlan,
                      style: textTheme.bodySmall?.copyWith(fontSize: 16.sp),
                    ),
                    Text(
                      "${subscription.planName} ${subscription.formattedPriceLabel} ${subscription.price.round()}",
                      style: textTheme.bodyMedium?.copyWith(
                          fontSize: 20.sp, color: colorScheme.primary),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    AppLocalizations.of(context)!.changePlan,
                    style: textTheme.bodyMedium
                        ?.copyWith(fontSize: 14.sp, color: colorScheme.primary),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 25.h,
          ),
        ],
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
              selectedPhoneNo.completePhoneNo,
              style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
            ),
            InkWell(
              onTap: widget.onTapChangeNumber,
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
            controller: widget.otpController,
            length: 6,
            onCompleted: widget.onCompleted,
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
}
