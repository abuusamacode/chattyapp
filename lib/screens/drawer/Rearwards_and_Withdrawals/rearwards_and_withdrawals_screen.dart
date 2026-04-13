import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/dialog_box/custom_dialog_box.dart';
import 'package:chattik/global_widgets/form_field/custom_form_field.dart';
import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/global_widgets/buttons/small_filled_button.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/drawer/Rearwards_and_Withdrawals/provider/reward_histroy_stream_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app_data/resources/resource.dart';
import '../../payments/points/dialog/points_dialog.dart';
import 'package:chattik/screens/drawer/Rearwards_and_Withdrawals/provider/withdrawal_history_stream_provider.dart';
import 'package:chattik/app_data/service/points/admin_config_service.dart';
import 'package:chattik/app_data/service/points/points_ledger_service.dart';
import 'package:chattik/app_data/service/payments/stripe_connect_service.dart';
import 'package:chattik/app_data/service/payments/stripe_connect_events.dart';
import 'package:chattik/app_data/service/subscription/local_subscription_plan_providers.dart';
import 'package:chattik/screens/payments/subscription/model/subscription_model.dart';
import 'package:chattik/app_data/service/subscription/subscription_enforcer.dart';
import 'package:chattik/screens/drawer/Rearwards_and_Withdrawals/service/reward_history_export_service.dart';
import 'package:chattik/screens/drawer/Rearwards_and_Withdrawals/service/withdrawal_history_export_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/widgets/export_widgets.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/file_export_service.dart';

class RearwardsAndWithdrawalsScreen extends ConsumerStatefulWidget {
  const RearwardsAndWithdrawalsScreen({super.key});

  @override
  ConsumerState<RearwardsAndWithdrawalsScreen> createState() =>
      _RearwardsAndWithdrawalsScreenState();
}

class _RearwardsAndWithdrawalsScreenState
    extends ConsumerState<RearwardsAndWithdrawalsScreen> {
  String? selectedWithdrawalMethod = "PayPal";
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page!.toInt();
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _openUrl(Uri url) async {
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!.unableToOpenStripeOnboarding);
    }
  }

  Future<bool> _ensureStripeOnboarding() async {
    final svc = StripeConnectService();
    final status = await svc.getStatus();
    if (status.exists && status.payoutsEnabled) return true;
    await svc.createOrGetAccount();
    AppLogger.instance.d('Stripe onboarding initiated');
    final link = await svc.createOnboardingLink(
      refreshUrl: 'https://chattick-llc.web.app/stripe-refresh.html',
      returnUrl: 'https://chattick-llc.web.app/stripe-return.html',
    );
    AppLogger.instance.d('Stripe onboarding link created: $link');
    await _openUrl(link);
    return false;
  }

  Future<void> _openUpdateDetails() async {
    try {
      final svc = StripeConnectService();
      final status = await svc.getStatus();
      if (!status.exists) {
        await _ensureStripeOnboarding();
        return;
      }
      final link = await svc.createUpdateLink(
        refreshUrl: 'https://chattick-llc.web.app/stripe-refresh.html',
        returnUrl: 'https://chattick-llc.web.app/stripe-return.html',
      );
      await _openUrl(link);
    } catch (e) {
      CustomSnackBar(context)
          .show(message: AppLocalizations.of(context)!.failedToOpenUpdateLink);
    }
  }

  Future<void> _withdrawViaStripe(
      {required int points, required double amountUsd}) async {
    try {
      // Enforce withdrawal limits via subscription enforcer
      final enforcer = ref.read(subscriptionEnforcerProvider.notifier);
      final allow = enforcer.canWithdraw(amount: amountUsd, userPoints: points);
      if (!allow.allowed) {
        CustomSnackBar(context).show(
            message: allow.reason ??
                AppLocalizations.of(context)!.withdrawalNotAllowed);
        return;
      }
      final svc = StripeConnectService();
      final status = await svc.getStatus();
      AppLogger.instance.d('Stripe status: $status');
      if (!status.exists || !status.payoutsEnabled) {
        final ready = await _ensureStripeOnboarding();
        if (!ready) return;
      }

      final res = await svc.requestPayout(points: points);
      AppLogger.instance.d('Payout request result: $res');
      if (res.ok) {
        try {
          await enforcer.recordWithdrawal(amount: amountUsd);
        } catch (_) {}
        _showSuccessDialog(points: points, amountUsd: amountUsd);
      } else {
        CustomSnackBar(context).show(
            message: res.message ?? AppLocalizations.of(context)!.payoutFailed);
      }
    } catch (e) {
      CustomSnackBar(context)
          .show(message: AppLocalizations.of(context)!.payoutFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final rewardHistory = ref.watch(rewardHistoryStreamProvider(
        AuthService().getCurrentUser()!.phoneNumber!));
    final withdrawalHistory = ref.watch(withdrawalHistoryStreamProvider(
        AuthService().getCurrentUser()!.phoneNumber!));
    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(),
        centerTitle: true,
        title: Text(AppLocalizations.of(context)!.rearwardsWithdrawals,
            style: textTheme.bodyLarge?.copyWith(fontSize: 20.sp)),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          children: [
            SizedBox(
              height: 20.h,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      _showWithDrawToDiaLog();
                    },
                    borderRadius: BorderRadius.circular(12.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 20.h),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Center(
                        child: Text(
                          AppLocalizations.of(context)!.withdraw,
                          style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurface, fontSize: 16.sp),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 20.w,
                ),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      PointsDialog(context).buyPointsDialog();
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 20.h),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryFixed,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Center(
                        child: Text(
                          AppLocalizations.of(context)!.buyPoints,
                          style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurface, fontSize: 16.sp),
                        ),
                      ),
                    ),
                  ),
                )
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _openUpdateDetails,
                icon: const Icon(Icons.manage_accounts),
                label: Text(AppLocalizations.of(context)!.changePayoutDetails),
              ),
            ),
            SizedBox(
              height: 40.h,
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                StreamBuilder<UserPointsBalance>(
                  stream: PointsLedgerService.instance.watchBalance(
                      AuthService().getCurrentUser()!.phoneNumber!),
                  builder: (context, snapshot) {
                    final bal = snapshot.data ??
                        const UserPointsBalance(earned: 0, purchased: 0);
                    final total = bal.total;
                    return Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 20.w, vertical: 16.h),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.r),
                        color: colorScheme.primary.withValues(alpha: 0.2),
                        border: Border.all(color: colorScheme.outline),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.totalPoints,
                                style: textTheme.bodyMedium
                                    ?.copyWith(fontSize: 16.sp),
                              ),
                              Row(
                                children: [
                                  Image.asset(
                                    R.images.points,
                                    width: 16.w,
                                    height: 16.h,
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    "$total",
                                    style: textTheme.bodyLarge?.copyWith(
                                      fontSize: 20.sp,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: colorScheme.tertiary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    AppLocalizations.of(context)!
                                        .earnedWithdrawable,
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              Text(
                                "${bal.earned}",
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                          SizedBox(height: 6.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: colorScheme.secondary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    AppLocalizations.of(context)!
                                        .purchasedNonWithdrawable,
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              Text(
                                "${bal.purchased}",
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            SizedBox(
              height: 20.h,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SmallFilledButton(
                    onTap: () {
                      _pageController.animateToPage(0,
                          duration: Duration(milliseconds: 300),
                          curve: Curves.easeInOut);
                    },
                    borderRadius: 10,
                    verticalPadding: 5,
                    fontSize: 14,
                    filled: _currentPage == 0 ? true : false,
                    height: 30,
                    horizontalPadding: 15,
                    text: AppLocalizations.of(context)!.rewardsHistory),
                SmallFilledButton(
                    onTap: () {
                      _pageController.animateToPage(1,
                          duration: Duration(milliseconds: 300),
                          curve: Curves.easeInOut);
                    },
                    borderRadius: 10,
                    verticalPadding: 5,
                    fontSize: 14,
                    filled: _currentPage == 1 ? true : false,
                    height: 30,
                    horizontalPadding: 5,
                    text: AppLocalizations.of(context)!.withdrawalsHistory),
                InkWell(
                  onTap: _handleExportBoth,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 30.h,
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.download_sharp,
                      color: colorScheme.primary,
                      size: 20.sp,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 20.h,
            ),
            Expanded(
              child: PageView.builder(
                  physics: AlwaysScrollableScrollPhysics(),
                  controller: _pageController,
                  onPageChanged: (int page) {
                    setState(() {
                      _currentPage = page;
                    });
                  },
                  itemCount: 2,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return SingleChildScrollView(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Rewards History Header
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 15.w, vertical: 12.h),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10.r),
                                    color: colorScheme.primary
                                        .withValues(alpha: 0.2),
                                    border:
                                        Border.all(color: colorScheme.outline)),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      AppLocalizations.of(context)!.title,
                                      style: textTheme.bodyMedium?.copyWith(
                                          fontSize: 16.sp,
                                          color: colorScheme.primary),
                                    ),
                                    Text(AppLocalizations.of(context)!.points,
                                        style: textTheme.bodyMedium?.copyWith(
                                            fontSize: 16.sp,
                                            color: colorScheme.primary)),
                                  ],
                                ),
                              ),
                              SizedBox(height: 20.h),
                              // Rewards History List
                              rewardHistory.when(
                                data: (data) {
                                  if (data.isEmpty) {
                                    return Padding(
                                      padding: EdgeInsets.only(top: 20.h),
                                      child: Text(
                                          AppLocalizations.of(context)!
                                              .noRewardHistoryFound,
                                          style: textTheme.bodyMedium),
                                    );
                                  }
                                  return ListView.builder(
                                    itemCount: data.length,
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemBuilder: (context, index) {
                                      final reward = data[index];
                                      return Container(
                                        margin: EdgeInsets.only(bottom: 20.h),
                                        padding: EdgeInsets.only(
                                            left: 15.w,
                                            top: 10.h,
                                            right: 30.w,
                                            bottom: 10.h),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(10.r),
                                          color: colorScheme.secondaryContainer,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                reward.description,
                                                overflow: TextOverflow.ellipsis,
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(fontSize: 14.sp),
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  EdgeInsets.only(left: 10.w),
                                              child: Text(
                                                reward.status == "added"
                                                    ? "+${reward.reward}"
                                                    : "-${reward.reward}",
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                        fontSize: 14.sp,
                                                        color: reward.status ==
                                                                "added"
                                                            ? colorScheme
                                                                .tertiary
                                                            : colorScheme
                                                                .error),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  );
                                },
                                loading: () => const Center(
                                    child: CircularProgressIndicator()),
                                error: (err, stack) =>
                                    Text(AppLocalizations.of(context)!.error),
                              ),
                            ]),
                      );
                    }
                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: 12.h),
                          withdrawalHistory.when(
                            data: (items) {
                              if (items.isEmpty) {
                                return Padding(
                                  padding: EdgeInsets.only(top: 8.h),
                                  child: Text(
                                      AppLocalizations.of(context)!
                                          .noWithdrawalsYet,
                                      style: textTheme.bodyMedium),
                                );
                              }
                              return ListView.builder(
                                itemCount: items.length,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemBuilder: (context, index) {
                                  final w = items[index];
                                  final status = (w.status).toLowerCase();
                                  Color statusColor;
                                  if (status == 'approved') {
                                    statusColor = colorScheme.tertiary;
                                  } else if (status == 'rejected' ||
                                      status == 'failed' ||
                                      status == 'cancelled') {
                                    statusColor = colorScheme.error;
                                  } else {
                                    statusColor = colorScheme.primary;
                                  }
                                  final title =
                                      w.maskedDisplay?.isNotEmpty == true
                                          ? w.maskedDisplay!
                                          : w.methodType;

                                  return Container(
                                    margin: EdgeInsets.only(bottom: 16.h),
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 15.w, vertical: 12.h),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10.r),
                                      color: colorScheme.secondaryContainer,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(title,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: textTheme.bodyMedium
                                                      ?.copyWith(
                                                    fontSize: 14.sp,
                                                  )),
                                              SizedBox(height: 4.h),
                                              Text(
                                                "${w.points} ${AppLocalizations.of(context)!.points}  =  \$${w.amountUsd.toStringAsFixed(2)}",
                                                style: textTheme.bodySmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          status[0].toUpperCase() +
                                              status.substring(1),
                                          style: textTheme.bodyMedium?.copyWith(
                                            fontSize: 14.sp,
                                            color: statusColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                            loading: () => const Center(
                                child: CircularProgressIndicator()),
                            error: (e, s) =>
                                Text(AppLocalizations.of(context)!.error),
                          ),
                        ],
                      ),
                    );
                  }),
            ),
            SizedBox(
              height: 40.h,
            ),
          ],
        ),
      ),
    );
  }

  void _showWithDrawToDiaLog() {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final pointsCtrl = TextEditingController(text: '0');
    final pointsVN = ValueNotifier<int>(0);

    int parsePoints(String v) {
      final n = int.tryParse(v.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      return n < 0 ? 0 : n;
    }

    final currentUserId = AuthService().getCurrentUser()!.phoneNumber!;
    final cfgFuture = AdminConfigService.instance.getOnce();
    final balStream = PointsLedgerService.instance.watchBalance(currentUserId);

    final maxHeight = MediaQuery.of(context).size.height * 0.82;

    CustomDialogBox(context).show(
        height: maxHeight,
        title: AppLocalizations.of(context)!.withdrawTo,
        child: AnimatedPadding(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: maxHeight - 80,
              ),
              child: LayoutBuilder(
                builder: (ctx, constraints) {
                  return FutureBuilder<AdminConfig>(
                    future: cfgFuture,
                    builder: (context, cfgSnap) {
                      if (!cfgSnap.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final cfg = cfgSnap.data!;

                      // Get subscription plan with timeout - if it takes more than 3 seconds, use defaults
                      return FutureBuilder<SubscriptionPlanModel?>(
                        future: _getSubscriptionPlanWithTimeout(),
                        builder: (context, subscriptionSnapshot) {
                          // Get withdrawal policy from subscription or use defaults
                          final subscriptionPlan = subscriptionSnapshot.data;
                          final minThreshold =
                              subscriptionPlan?.withdrawalMinPoints ?? 100;
                          final maxAmountUSD =
                              subscriptionPlan?.withdrawalMaxAmountUSD ?? 50.0;
                          final maxFrequencyPerMonth = subscriptionPlan
                                  ?.withdrawalMaxFrequencyPerMonth ??
                              3;

                          return StreamBuilder<UserPointsBalance>(
                            stream: balStream,
                            builder: (context, balSnap) {
                              if (!balSnap.hasData) {
                                return const Center(
                                    child: CircularProgressIndicator());
                              }
                              final bal = balSnap.data!;
                              final availableEarned = bal.earned;

                              return SingleChildScrollView(
                                physics: const ClampingScrollPhysics(),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    StreamBuilder<void>(
                                      // Rebuild this block whenever we return from Stripe
                                      stream: StripeConnectEvents
                                          .instance.onReturned,
                                      builder: (context, _) {
                                        return FutureBuilder<
                                            ({
                                              bool exists,
                                              bool payoutsEnabled,
                                              bool detailsSubmitted,
                                              List<String> requirements
                                            })>(
                                          future: StripeConnectService()
                                              .getStatus(),
                                          builder: (context, snap) {
                                            if (snap.connectionState ==
                                                ConnectionState.waiting) {
                                              return const Padding(
                                                padding: EdgeInsets.symmetric(
                                                    vertical: 24),
                                                child: Center(
                                                    child:
                                                        CircularProgressIndicator()),
                                              );
                                            }
                                            final st = snap.data ??
                                                (
                                                  exists: false,
                                                  payoutsEnabled: false,
                                                  detailsSubmitted: false,
                                                  requirements: const <String>[],
                                                );
                                            return Container(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 16.w,
                                                  vertical: 16.h),
                                              decoration: BoxDecoration(
                                                color: colorScheme.surface,
                                                borderRadius:
                                                    BorderRadius.circular(10.r),
                                                border: Border.all(
                                                    color: colorScheme.outline),
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Icon(
                                                          Icons
                                                              .account_balance_wallet,
                                                          color: colorScheme
                                                              .primary),
                                                      SizedBox(width: 8.w),
                                                      Text(
                                                          AppLocalizations.of(
                                                                  context)!
                                                              .stripeConnectAccount,
                                                          style: textTheme
                                                              .bodyMedium
                                                              ?.copyWith(
                                                                  fontSize:
                                                                      16.sp)),
                                                    ],
                                                  ),
                                                  SizedBox(height: 8.h),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Text(
                                                          AppLocalizations.of(
                                                                  context)!
                                                              .payoutsEnabled,
                                                          style: textTheme
                                                              .bodySmall),
                                                      Text(
                                                        st.payoutsEnabled
                                                            ? AppLocalizations
                                                                    .of(
                                                                        context)!
                                                                .enabled
                                                            : AppLocalizations
                                                                    .of(context)!
                                                                .disabled,
                                                        style: textTheme
                                                            .bodySmall
                                                            ?.copyWith(
                                                                color: st
                                                                        .payoutsEnabled
                                                                    ? Colors
                                                                        .green
                                                                    : colorScheme
                                                                        .error),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 4.h),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Text(
                                                          AppLocalizations.of(
                                                                  context)!
                                                              .detailsSubmitted,
                                                          style: textTheme
                                                              .bodySmall),
                                                      Text(
                                                        st.detailsSubmitted
                                                            ? AppLocalizations
                                                                    .of(
                                                                        context)!
                                                                .yes
                                                            : AppLocalizations
                                                                    .of(context)!
                                                                .incomplete,
                                                        style: textTheme
                                                            .bodySmall
                                                            ?.copyWith(
                                                                color: st
                                                                        .detailsSubmitted
                                                                    ? Colors
                                                                        .green
                                                                    : colorScheme
                                                                        .error),
                                                      ),
                                                    ],
                                                  ),
                                                  if (st.requirements
                                                      .isNotEmpty) ...[
                                                    SizedBox(height: 6.h),
                                                    Text(
                                                        AppLocalizations.of(
                                                                context)!
                                                            .requirementsDue,
                                                        style: textTheme
                                                            .bodySmall),
                                                    ...st.requirements
                                                        .take(3)
                                                        .map((r) => Text('• $r',
                                                            style: textTheme
                                                                .bodySmall)),
                                                  ],
                                                  SizedBox(height: 12.h),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: CustomMainButton(
                                                          buttonText: st
                                                                      .exists &&
                                                                  st
                                                                      .payoutsEnabled
                                                              ? AppLocalizations
                                                                      .of(
                                                                          context)!
                                                                  .changePayoutDetails
                                                              : AppLocalizations
                                                                      .of(context)!
                                                                  .setUpWithStripe,
                                                          onPressed: () async {
                                                            if (st.exists &&
                                                                st.payoutsEnabled) {
                                                              await _openUpdateDetails();
                                                            } else {
                                                              await _ensureStripeOnboarding();
                                                            }
                                                          },
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 6.h),
                                                  Text(
                                                    AppLocalizations.of(
                                                            context)!
                                                        .stripeHostsYourPayoutDetailsUseTheButtonAboveToUpdateBankAccountAddressOrIdentityDocuments,
                                                    style: textTheme.bodySmall,
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        );
                                      },
                                    ),
                                    SizedBox(height: 12.h),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 15.h,
                                        horizontal: 15.w,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colorScheme.secondaryContainer,
                                        borderRadius:
                                            BorderRadius.circular(10.r),
                                      ),
                                      child: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                  AppLocalizations.of(context)!
                                                      .availableEarned,
                                                  style: textTheme.bodyMedium
                                                      ?.copyWith(
                                                          fontSize: 16.sp)),
                                              Text("$availableEarned",
                                                  style: textTheme.bodyMedium
                                                      ?.copyWith(
                                                          fontSize: 16.sp)),
                                            ],
                                          ),
                                          SizedBox(height: 6.h),
                                          // Withdrawal policy section
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                                vertical: 8.h,
                                                horizontal: 12.w),
                                            decoration: BoxDecoration(
                                              color: colorScheme.surface,
                                              borderRadius:
                                                  BorderRadius.circular(6.r),
                                              border: Border.all(
                                                  color: colorScheme.outline
                                                      .withValues(alpha: 0.3)),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  AppLocalizations.of(context)!
                                                      .yourWithdrawalPolicy,
                                                  style: textTheme.bodySmall
                                                      ?.copyWith(
                                                          color: colorScheme
                                                              .primary,
                                                          fontWeight:
                                                              FontWeight.w600),
                                                ),
                                                SizedBox(height: 4.h),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                        AppLocalizations.of(
                                                                context)!
                                                            .minThreshold,
                                                        style: textTheme
                                                            .bodySmall),
                                                    Text(
                                                        "$minThreshold ${AppLocalizations.of(context)!.points}",
                                                        style: textTheme
                                                            .bodySmall),
                                                  ],
                                                ),
                                                SizedBox(height: 2.h),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                        AppLocalizations.of(
                                                                context)!
                                                            .maxPerWithdrawal,
                                                        style: textTheme
                                                            .bodySmall),
                                                    Text(
                                                        "\$${maxAmountUSD.toStringAsFixed(0)}",
                                                        style: textTheme
                                                            .bodySmall),
                                                  ],
                                                ),
                                                SizedBox(height: 2.h),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                        AppLocalizations.of(
                                                                context)!
                                                            .maxFrequency,
                                                        style: textTheme
                                                            .bodySmall),
                                                    Text(
                                                        "$maxFrequencyPerMonth/${AppLocalizations.of(context)!.month}",
                                                        style: textTheme
                                                            .bodySmall),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(height: 10.h),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  AppLocalizations.of(context)!
                                                      .withdrawPoints,
                                                  style: textTheme.bodyMedium
                                                      ?.copyWith(
                                                          fontSize: 16.sp),
                                                ),
                                              ),
                                              SizedBox(width: 10.w),
                                              SizedBox(
                                                width: 120.w,
                                                child: CustomFormField(
                                                  hintText: '0',
                                                  keyboardType:
                                                      TextInputType.number,
                                                  controller: pointsCtrl,
                                                  onChanged: (v) {
                                                    pointsVN.value =
                                                        parsePoints(v);
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10.h),
                                          ValueListenableBuilder<int>(
                                            valueListenable: pointsVN,
                                            builder: (_, ptsRaw, __) {
                                              final pts =
                                                  ptsRaw > availableEarned
                                                      ? availableEarned
                                                      : ptsRaw;
                                              final amountUsd =
                                                  pts * cfg.pointToMoneyRate;
                                              final remaining =
                                                  availableEarned - pts;
                                              return Column(
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Text(
                                                        "${AppLocalizations.of(context)!.youWillReceive} :",
                                                        style: textTheme
                                                            .bodyMedium
                                                            ?.copyWith(
                                                                fontSize:
                                                                    16.sp),
                                                      ),
                                                      Text(
                                                          "\$${amountUsd.toStringAsFixed(2)}",
                                                          style: textTheme
                                                              .bodyMedium
                                                              ?.copyWith(
                                                                  fontSize:
                                                                      16.sp)),
                                                    ],
                                                  ),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Text(
                                                          AppLocalizations.of(
                                                                  context)!
                                                              .pointsToMoneyRate,
                                                          style: textTheme
                                                              .bodySmall),
                                                      Text(
                                                          "${cfg.pointToMoneyRate}",
                                                          style: textTheme
                                                              .bodySmall),
                                                    ],
                                                  ),
                                                  SizedBox(height: 10.h),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Text(
                                                        AppLocalizations.of(
                                                                context)!
                                                            .remainingEarned,
                                                        style: textTheme
                                                            .bodyMedium
                                                            ?.copyWith(
                                                                fontSize:
                                                                    16.sp),
                                                      ),
                                                      Text("$remaining",
                                                          style: textTheme
                                                              .bodyMedium
                                                              ?.copyWith(
                                                                  fontSize:
                                                                      16.sp)),
                                                    ],
                                                  ),
                                                ],
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 20.h),
                                    CustomMainButton(
                                      buttonText: AppLocalizations.of(context)!
                                          .withdrawNow,
                                      onPressed: () async {
                                        final ptsInput = pointsVN.value;
                                        if (ptsInput <= 0) {
                                          CustomSnackBar(context).show(
                                            message: AppLocalizations.of(
                                                    context)!
                                                .pleaseEnterValidPointsToWithdraw,
                                          );
                                          return;
                                        }
                                        if (ptsInput < minThreshold) {
                                          CustomSnackBar(context).show(
                                            message:
                                                '${AppLocalizations.of(context)!.minimumWithdrawThresholdIs} $minThreshold ${AppLocalizations.of(context)!.points}',
                                          );
                                          return;
                                        }
                                        if (availableEarned < minThreshold) {
                                          CustomSnackBar(context).show(
                                            message:
                                                '${AppLocalizations.of(context)!.youNeedAtLeast} $minThreshold ${AppLocalizations.of(context)!.pointsToWithdraw}',
                                          );
                                          return;
                                        }
                                        final amountUsd =
                                            ptsInput * cfg.pointToMoneyRate;
                                        if (amountUsd > maxAmountUSD) {
                                          CustomSnackBar(context).show(
                                            message:
                                                '${AppLocalizations.of(context)!.maximumWithdrawalAmountIs} \$${maxAmountUSD.toStringAsFixed(0)} ${AppLocalizations.of(context)!.perTransaction}',
                                          );
                                          return;
                                        }
                                        if (ptsInput > availableEarned) {
                                          CustomSnackBar(context).show(
                                            message: AppLocalizations.of(
                                                    context)!
                                                .insufficientWithdrawablePoints,
                                          );
                                          return;
                                        }
                                        Navigator.pop(context);
                                        await _withdrawViaStripe(
                                          points: ptsInput,
                                          amountUsd:
                                              (ptsInput * cfg.pointToMoneyRate),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                },
              ),
            )));
  }

  void _showSuccessDialog({required int points, required double amountUsd}) {
    final textTheme = Theme.of(context).textTheme;
    CustomDialogBox(context).show(
      height: 320,
      title: AppLocalizations.of(context)!.success,
      child: Column(
        children: [
          Text(
            "${AppLocalizations.of(context)!.wohooYourMoneyIsOnTheWay} $points ${AppLocalizations.of(context)!.points} (\$${amountUsd.toStringAsFixed(2)}) ${AppLocalizations.of(context)!.withdrawRequested}",
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 22.sp,
            ),
          ),
          Spacer(),
          CustomMainButton(
            buttonText: AppLocalizations.of(context)!.done,
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  /// Helper method to get subscription plan with timeout fallback
  Future<SubscriptionPlanModel?> _getSubscriptionPlanWithTimeout() async {
    try {
      // Use a timeout to prevent infinite loading
      return await ref
          .read(currentActiveSubscriptionPlanProvider.future)
          .timeout(const Duration(seconds: 3));
    } catch (e) {
      // If subscription loading fails or times out, return null (use defaults)
      print('Subscription plan loading timed out or failed: $e');
      return null;
    }
  }

  /// Handle export of both rewards and withdrawals
  void _handleExportBoth() async {
    try {
      final userId = AuthService().getCurrentUser()?.phoneNumber ?? 'unknown';
      if (!context.mounted) return;

      // Show progress dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Exporting rewards and withdrawals...'),
            ],
          ),
        ),
      );

      // Fetch both histories as futures
      final rewards = await ref.read(
        rewardHistoryStreamProvider(
          AuthService().getCurrentUser()!.phoneNumber!,
        ).future,
      );

      final withdrawals = await ref.read(
        withdrawalHistoryStreamProvider(
          AuthService().getCurrentUser()!.phoneNumber!,
        ).future,
      );

      String? rewardPath;
      String? withdrawalPath;
      int totalExported = 0;

      // Export rewards if available
      if (rewards.isNotEmpty) {
        rewardPath = await RewardHistoryExportService.instance
            .exportRewardHistoryWithSummary(
          rewards,
          userId: userId,
        );
        if (rewardPath != null) totalExported++;
      }

      // Export withdrawals if available
      if (withdrawals.isNotEmpty) {
        withdrawalPath = await WithdrawalHistoryExportService.instance
            .exportWithdrawalHistoryWithSummary(
          withdrawals,
          userId: userId,
        );
        if (withdrawalPath != null) totalExported++;
      }

      if (!context.mounted) return;
      Navigator.pop(context); // Close progress dialog

      // Show success or failure message
      if (totalExported > 0) {
        final exportedItems = [
          if (rewardPath != null) 'Rewards',
          if (withdrawalPath != null) 'Withdrawals',
        ].join(' & ');

        showExportSnackbar(
          context,
          message: '$exportedItems exported successfully',
          isSuccess: true,
          onShareTap: () async {
            // Share reward file if available
            if (rewardPath != null) {
              await FileExportService.instance.shareFile(rewardPath);
            }
            // Share withdrawal file if available
            if (withdrawalPath != null) {
              await FileExportService.instance.shareFile(withdrawalPath);
            }
          },
        );
      } else {
        showExportSnackbar(
          context,
          message: 'No data to export',
          isSuccess: false,
        );
      }
    } catch (e) {
      AppLogger.instance.e('Error exporting rewards and withdrawals: $e');
      if (context.mounted) {
        Navigator.pop(context); // Close progress dialog
        showExportSnackbar(
          context,
          message: 'Error exporting data: ${e.toString()}',
          isSuccess: false,
        );
      }
    }
  }
}
