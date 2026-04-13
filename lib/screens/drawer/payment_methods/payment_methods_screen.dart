import 'dart:async';
import 'package:chattik/app_data/service/payments/stripe_connect_events.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/app_data/service/payments/stripe_connect_service.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  bool _loading = true;
  bool _exists = false;
  bool _payoutsEnabled = false;
  bool _detailsSubmitted = false;
  List<String> _requirements = const [];
  StreamSubscription<void>? _stripeReturnedSub;

  @override
  void initState() {
    super.initState();
    _loadStatus();
    _stripeReturnedSub = StripeConnectEvents.instance.onReturned.listen((_) {
      if (mounted) _loadStatus();
    });
  }

  @override
  void dispose() {
    _stripeReturnedSub?.cancel();
    super.dispose();
  }

  Future<void> _loadStatus() async {
    setState(() => _loading = true);
    try {
      final status = await StripeConnectService().getStatus();
      if (!mounted) return;
      setState(() {
        _exists = status.exists;
        _payoutsEnabled = status.payoutsEnabled;
        _detailsSubmitted = status.detailsSubmitted;
        _requirements = status.requirements;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!.failedToLoadStripeStatus);
    }
  }

  Future<void> _openExternal(Uri url) async {
    final ok = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      CustomSnackBar(context)
          .show(message: AppLocalizations.of(context)!.unableToOpenLink);
    }
  }

  Future<void> _startOnboarding() async {
    try {
      final svc = StripeConnectService();
      await svc.createOrGetAccount();
      final link = await svc.createOnboardingLink(
        refreshUrl: 'https://chattick-llc.web.app/stripe-refresh.html',
        returnUrl: 'https://chattick-llc.web.app/stripe-return.html',
      );
      await _openExternal(link);
    } on FirebaseFunctionsException catch (e) {
      if (!mounted) return;
      CustomSnackBar(context).show(
          message: e.message ??
              AppLocalizations.of(context)!.failedToStartOnboarding);
    } catch (e) {
      if (!mounted) return;
      CustomSnackBar(context)
          .show(message: AppLocalizations.of(context)!.failedToStartOnboarding);
    }
  }

  Future<void> _openUpdate() async {
    try {
      final svc = StripeConnectService();
      final status = await svc.getStatus();
      if (!status.exists) {
        await _startOnboarding();
        return;
      }
      final link = await svc.createUpdateLink(
        refreshUrl: 'https://chattick-llc.web.app/stripe-refresh.html',
        returnUrl: 'https://chattick-llc.web.app/stripe-return.html',
      );
      await _openExternal(link);
    } on FirebaseFunctionsException catch (e) {
      if (!mounted) return;
      // Fallback to onboarding if server says precondition failed
      if (e.code == 'failed-precondition') {
        await _startOnboarding();
        return;
      }
      AppLogger.instance.e('Failed to open update link', e, e.stackTrace);
      CustomSnackBar(context).show(
          message: e.message ??
              AppLocalizations.of(context)!.failedToOpenUpdateLink);
    } catch (e, stackTrace) {
      if (!mounted) return;
      AppLogger.instance.e('Failed to open update link', e, stackTrace);
      CustomSnackBar(context)
          .show(message: AppLocalizations.of(context)!.failedToOpenUpdateLink);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(),
        centerTitle: true,
        title: Text(AppLocalizations.of(context)!.payoutMethod,
            style: textTheme.bodyLarge?.copyWith(fontSize: 20.sp)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStatus,
            tooltip: AppLocalizations.of(context)!.refresh,
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 8.h),
                  if (!_exists) ...[
                    _EmptyStripeCard(onSetup: _startOnboarding),
                  ] else ...[
                    _StripeStatusCard(
                      payoutsEnabled: _payoutsEnabled,
                      detailsSubmitted: _detailsSubmitted,
                      requirements: _requirements,
                    ),
                    SizedBox(height: 20.h),
                    Row(
                      children: [
                        Expanded(
                          child: CustomMainButton(
                            buttonText: _payoutsEnabled
                                ? AppLocalizations.of(context)!
                                    .changePayoutDetails
                                : AppLocalizations.of(context)!
                                    .continueOnboarding,
                            onPressed: _payoutsEnabled
                                ? _openUpdate
                                : _startOnboarding,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      AppLocalizations.of(context)!
                          .stripeHostsYourPayoutDetailsUseTheButtonAboveToUpdateBankAccountAddressOrIdentityDocuments,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _EmptyStripeCard extends StatelessWidget {
  final VoidCallback onSetup;
  const _EmptyStripeCard({required this.onSetup});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        color: colorScheme.surface,
        border: Border.all(color: colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.h,
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(Icons.account_balance, color: colorScheme.primary),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.setUpStripeToReceivePayouts,
                  style: textTheme.bodyLarge,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            AppLocalizations.of(context)!
                .connectYourAccountWithStripeToSecurelyReceivePayoutsWeUseStripeConnectExpress,
            style: textTheme.bodySmall,
          ),
          SizedBox(height: 16.h),
          CustomMainButton(
            buttonText: AppLocalizations.of(context)!.setUpPayoutsWithStripe,
            onPressed: onSetup,
          ),
        ],
      ),
    );
  }
}

class _StripeStatusCard extends StatelessWidget {
  final bool payoutsEnabled;
  final bool detailsSubmitted;
  final List<String> requirements;
  const _StripeStatusCard({
    required this.payoutsEnabled,
    required this.detailsSubmitted,
    required this.requirements,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    Color statusColor(bool ok) => ok ? Colors.green : colorScheme.error;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        color: colorScheme.surface,
        border: Border.all(color: colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.h,
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(Icons.account_balance_wallet,
                    color: colorScheme.primary),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppLocalizations.of(context)!.stripeConnectAccount,
                        style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp)),
                    SizedBox(height: 4.h),
                    Text(
                      AppLocalizations.of(context)!
                          .manageYourPayoutDetailsOnStripe,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              )
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)!.payoutsEnabled,
                  style: textTheme.bodyMedium),
              Text(
                payoutsEnabled
                    ? AppLocalizations.of(context)!.enabled
                    : AppLocalizations.of(context)!.disabled,
                style: textTheme.bodyMedium
                    ?.copyWith(color: statusColor(payoutsEnabled)),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)!.detailsSubmitted,
                  style: textTheme.bodyMedium),
              Text(
                detailsSubmitted
                    ? AppLocalizations.of(context)!.yes
                    : AppLocalizations.of(context)!.incomplete,
                style: textTheme.bodyMedium
                    ?.copyWith(color: statusColor(detailsSubmitted)),
              ),
            ],
          ),
          if (requirements.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(AppLocalizations.of(context)!.requirementsDue,
                style: textTheme.bodyMedium),
            SizedBox(height: 6.h),
            ...requirements.take(5).map(
                  (r) => Text('• $r', style: textTheme.bodySmall),
                ),
            if (requirements.length > 5)
              Text('• +${requirements.length - 5} more',
                  style: textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
