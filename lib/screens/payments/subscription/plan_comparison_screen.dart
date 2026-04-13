import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:chattik/app_data/service/subscription/revenuecat_provider.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/app_data/service/subscription/plan_policy.dart';
import 'package:chattik/app_data/service/subscription/local_subscription_plan_providers.dart';
import 'package:chattik/app_data/service/subscription/subscription_catalog_service.dart';
import 'package:chattik/screens/payments/subscription/provider/active_subscription_provider.dart';
import 'package:chattik/screens/payments/subscription/service/subscription_service.dart';

import '../../../global_widgets/dialog_box/Image_button_dialog.dart';
import '../../../global_widgets/loading_indicator/loading_indicator_dialog.dart';
import '../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../../app_data/resources/resource.dart';
import '../../../app_data/routes/app_routes.dart';
import 'model/subscription_model.dart';
import 'provider/selected_subscription_notifier.dart';

class PlanComparisonScreen extends StatefulWidget {
  const PlanComparisonScreen({super.key});

  @override
  State<PlanComparisonScreen> createState() => _PlanComparisonScreenState();
}

class _PlanComparisonScreenState extends State<PlanComparisonScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _subscribeUser(
      {required WidgetRef ref,
      required SubscriptionPlanModel subscriptionModel,
      bool needProfileSetup = false}) async {
    ImageButtonDialog(context).show(
        text: AppLocalizations.of(context)!.paymentsWillProcessesAfterThisStep,
        image: R.images.time,
        buttonText: AppLocalizations.of(context)!.confirm,
        onPressed: () async {
          Navigator.pop(context);
          LoadingIndicatorDialog(context).show();
          // IMPORTANT: Firestore subscription state is mirrored from RevenueCat
          // customer info (or backend webhooks). Avoid client-side writes here
          // to prevent clobbering paid subscription state.
          LoadingIndicatorDialog(context).hide();
          final normalized = PlanPolicy.applyDefaults(subscriptionModel);
          final isPaid =
              normalized.tier?.toLowerCase() != PlanPolicy.tierFreemium;
          ref.read(userProvider.notifier).updateSubscription(
              subscriptionStatus: isPaid, subscriptionPlan: normalized);

          ImageButtonDialog(context).show(
              text: AppLocalizations.of(context)!.paymentComplete,
              image: R.images.receipt,
              buttonText: needProfileSetup
                  ? AppLocalizations.of(context)!.setupProfile
                  : AppLocalizations.of(context)!.goToHome,
              onPressed: () {
                if (needProfileSetup) {
                  Navigator.pushNamedAndRemoveUntil(
                      context, AppRoutes.profileSetupScreen, (route) => false);
                } else {
                  Navigator.pushNamedAndRemoveUntil(
                      context, AppRoutes.authGate, (route) => false);
                }
              });
        });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(),
      ),
      body: Column(
        children: [
          Text(
            AppLocalizations.of(context)!.subscriptionPlan,
            style: textTheme.titleLarge?.copyWith(fontSize: 35.sp),
          ),
          SizedBox(
            height: 10.h,
          ),
          Row(
            children: [
              TabBar(
                tabAlignment: TabAlignment.start,
                isScrollable: true,
                padding: EdgeInsets.zero,
                dividerHeight: 0,
                labelPadding: EdgeInsets.symmetric(horizontal: 20.w),
                unselectedLabelStyle:
                    textTheme.bodyMedium?.copyWith(fontSize: 18.sp),
                labelStyle: textTheme.bodyMedium?.copyWith(fontSize: 18.sp),
                controller: _tabController,
                labelColor: colorScheme.primary,
                unselectedLabelColor: colorScheme.tertiary,
                indicatorColor: colorScheme.primary,
                tabs: const [
                  Tab(text: 'Monthly'),
                  Tab(text: 'Yearly'),
                ],
              ),
            ],
          ),
          SizedBox(
            height: 10.h,
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPlanTable(isYearly: false),
                _buildPlanTable(isYearly: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanTable({required bool isYearly}) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
        child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 5.h,
          ),
          Text(
            isYearly
                ? AppLocalizations.of(context)!.yearlyPricingPlansSave20
                : AppLocalizations.of(context)!
                    .monthlyPricingPlansBestValueWithStandard,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 22.sp,
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Consumer(builder: (context, ref, child) {
              final rc = ref.watch(revenueCatProvider);
              final plansAsync = ref.watch(ensuredActivePlansProvider);
              final plans = plansAsync.maybeWhen(
                  data: (d) => d,
                  orElse: () => const <SubscriptionPlanModel>[]);

              // Helper to apply defaults only once per tier
              final Map<String, SubscriptionPlanModel> localTierPlans = {
                for (final p in plans)
                  if ((p.tier ?? '').isNotEmpty)
                    (p.tier ?? '').toLowerCase(): PlanPolicy.applyDefaults(p)
              };

              // StreamBuilder later supplies variants; we prepare RC price mapping first
              Package? monthlyStandard;
              Package? monthlyPremium;
              Package? yearlyStandard;
              Package? yearlyPremium;

              rc.whenData((state) {
                final allOfferings = state.offerings?.all.values ??
                    const Iterable<Offering>.empty();
                final allPackages = allOfferings
                    .expand((o) => o.availablePackages)
                    .toList(growable: false);

                bool isStd(String id) => RegExp(r'(^|[\.:])standard([\.:]|$)')
                    .hasMatch(id.toLowerCase());
                bool isPrem(String id) => RegExp(r'(^|[\.:])premium([\.:]|$)')
                    .hasMatch(id.toLowerCase());

                final stdMonthly = allPackages
                    .where((p) =>
                        isStd(p.storeProduct.identifier) &&
                        p.storeProduct.subscriptionPeriod == 'P1M')
                    .toList();
                final stdYearly = allPackages
                    .where((p) =>
                        isStd(p.storeProduct.identifier) &&
                        p.storeProduct.subscriptionPeriod == 'P1Y')
                    .toList();
                final premMonthly = allPackages
                    .where((p) =>
                        isPrem(p.storeProduct.identifier) &&
                        p.storeProduct.subscriptionPeriod == 'P1M')
                    .toList();
                final premYearly = allPackages
                    .where((p) =>
                        isPrem(p.storeProduct.identifier) &&
                        p.storeProduct.subscriptionPeriod == 'P1Y')
                    .toList();

                int byPrice(StoreProduct a, StoreProduct b) =>
                    a.price.compareTo(b.price);
                stdMonthly
                    .sort((a, b) => byPrice(a.storeProduct, b.storeProduct));
                stdYearly
                    .sort((a, b) => byPrice(a.storeProduct, b.storeProduct));
                premMonthly
                    .sort((a, b) => byPrice(a.storeProduct, b.storeProduct));
                premYearly
                    .sort((a, b) => byPrice(a.storeProduct, b.storeProduct));

                monthlyStandard =
                    stdMonthly.isNotEmpty ? stdMonthly.first : null;
                yearlyStandard = stdYearly.isNotEmpty ? stdYearly.first : null;
                monthlyPremium = premMonthly.isNotEmpty
                    ? premMonthly.last
                    : null; // choose higher for premium perception
                yearlyPremium = premYearly.isNotEmpty ? premYearly.last : null;
              });

              String fmtFileLimit(SubscriptionPlanModel? p) {
                final v = p?.maxFileSizeMB;
                if (v == null) return '—';
                if (v >= 1024) return '${(v / 1024).toStringAsFixed(1)}GB';
                return '${v}MB';
              }

              String fmtDataVolume(int? mb) {
                if (mb == null) return '—';
                if (mb >= 1024) {
                  final gb = mb / 1024;
                  if (gb == gb.roundToDouble()) {
                    return '${gb.toStringAsFixed(0)}GB';
                  }
                  return '${gb.toStringAsFixed(1)}GB';
                }
                return '${mb}MB';
              }

              String fmtStorage(SubscriptionPlanModel? p) =>
                  fmtDataVolume(p?.storageQuotaMB);

              String fmtInt(int? v) => v == null ? '—' : v.toString();

              String fmtVideoCalls(SubscriptionPlanModel? p) {
                final v = p?.videoCallMinutesLimit;
                return v == null ? 'Included' : fmtInt(v);
              }

              String fmtDownloadQuota(SubscriptionPlanModel? p) =>
                  fmtDataVolume(p?.monthlyDownloadQuotaMB);

              String fmtDevicesAllowed(SubscriptionPlanModel? p) {
                final v = p?.devicesAllowed;
                return v == null || v <= 0
                    ? AppLocalizations.of(context)!.unlimited
                    : v.toString();
              }

              String fmtReferrals(SubscriptionPlanModel? p) {
                final v = p?.monthlyReferralLimit;
                return v == null || v <= 0
                    ? AppLocalizations.of(context)!.unlimited
                    : 'Up to $v';
              }

              String fmtCurrency(double? amount) {
                if (amount == null) {
                  return AppLocalizations.of(context)!.unlimited;
                }
                if (amount >= 1000) {
                  final short = amount / 1000;
                  final formatted = short == short.roundToDouble()
                      ? short.toStringAsFixed(0)
                      : short.toStringAsFixed(1);
                  return '\$${formatted}k';
                }
                return '\$${amount.toStringAsFixed(0)}';
              }

              String fmtEarnings(SubscriptionPlanModel? p) =>
                  fmtCurrency(p?.monthlyEarningsCapUSD);

              String fmtWithdrawal(SubscriptionPlanModel? p) {
                final limit = p?.withdrawalMaxAmountUSD;
                final frequency = p?.withdrawalMaxFrequencyPerMonth;
                final minPoints = p?.withdrawalMinPoints;
                if (limit == null) {
                  return AppLocalizations.of(context)!.unlimited;
                }
                final parts = <String>['Up to ${fmtCurrency(limit)}'];
                if (frequency != null) {
                  parts.add('${frequency}x/mo');
                }
                if (minPoints != null) {
                  parts.add('≥$minPoints pts');
                }
                return parts.join(' · ');
              }

              String fmtGifts(SubscriptionPlanModel? p) {
                if (p == null) return '—';
                if (p.giftsCanSend != true) {
                  return AppLocalizations.of(context)!.receiveOnly;
                }
                switch (p.giftLevel) {
                  case 'send_receive_high':
                    return AppLocalizations.of(context)!.sendReceiveHighValue;
                  case 'send_receive_medium':
                    return AppLocalizations.of(context)!.sendReceiveMediumValue;
                  default:
                    return 'Send & receive';
                }
              }

              String fmtCustomization(SubscriptionPlanModel? p) {
                final level = (p?.customizationLevel ?? '').toLowerCase();
                switch (level) {
                  case 'full':
                    return AppLocalizations.of(context)!.fullCustomization;
                  case 'limited':
                    return AppLocalizations.of(context)!.limitedOptions;
                  case 'none':
                    return AppLocalizations.of(context)!.notAvailable;
                  default:
                    return level.isEmpty
                        ? AppLocalizations.of(context)!.notSpecified
                        : level;
                }
              }

              String fmtSupport(SubscriptionPlanModel? p) {
                final level = (p?.supportLevel ?? '').toLowerCase();
                switch (level) {
                  case 'priority':
                    return AppLocalizations.of(context)!.prioritySupport;
                  case 'limited_priority':
                    return AppLocalizations.of(context)!.limitedPrioritySupport;
                  case 'standard':
                    return AppLocalizations.of(context)!.standardSupport;
                  default:
                    return level.isEmpty ? 'Standard support' : level;
                }
              }

              String fmtEarlyAccess(SubscriptionPlanModel? p) =>
                  (p?.earlyAccess ?? false)
                      ? AppLocalizations.of(context)!.yes
                      : AppLocalizations.of(context)!.no;

              String fmtContestAccess(SubscriptionPlanModel? p) {
                final level = (p?.contestAccessLevel ?? '').toLowerCase();
                switch (level) {
                  case 'all':
                    return AppLocalizations.of(context)!.allContests;
                  case 'daily_weekly':
                    return AppLocalizations.of(context)!.dailyWeekly;
                  case 'daily_low':
                    return AppLocalizations.of(context)!.dailyLowPrizes;
                  default:
                    return level.isEmpty ? '—' : level;
                }
              }

              String displayOrDash(String? v) {
                final t = v?.trim();
                if (t == null || t.isEmpty) return '—';
                return t;
              }

              // Build table from dynamic Firestore variants (features + remote price fallback)
              return StreamBuilder<List<SubscriptionCatalogVariant>>(
                stream: SubscriptionCatalogService.instance.watchCatalogOnce(),
                builder: (context, snap) {
                  final variants =
                      snap.data ?? const <SubscriptionCatalogVariant>[];

                  // Determine tier set (union of local plans + remote variants)
                  final tierSet = <String>{}
                    ..addAll(localTierPlans.keys)
                    ..addAll(variants.map((v) => v.tier));
                  if (tierSet.isEmpty) {
                    return Text(
                        AppLocalizations.of(context)!
                            .noSubscriptionDataAvailableConnectToTheInternetToSync,
                        style: Theme.of(context).textTheme.bodyMedium);
                  }

                  // Stable ordering: known tiers first, then others alphabetically
                  final knownOrder = ['freemium', 'standard', 'premium'];
                  final tiers = tierSet.toList();
                  tiers.sort((a, b) {
                    final ia = knownOrder.indexOf(a);
                    final ib = knownOrder.indexOf(b);
                    if (ia != -1 && ib != -1) return ia.compareTo(ib);
                    if (ia != -1) return -1;
                    if (ib != -1) return 1;
                    return a.compareTo(b);
                  });

                  SubscriptionCatalogVariant? pickVariant(
                      String tier, bool wantYearly) {
                    String norm(String? value) => (value ?? '').toLowerCase();
                    final preferred = wantYearly
                        ? ['annual', 'yearly']
                        : ['monthly', 'default', 'standard'];
                    for (final type in preferred) {
                      final match = variants.firstWhereOrNull(
                          (v) => v.tier == tier && norm(v.variantType) == type);
                      if (match != null) return match;
                    }
                    return variants.firstWhereOrNull((v) => v.tier == tier);
                  }

                  // Label mapping
                  String tierLabel(String t) {
                    switch (t) {
                      case 'freemium':
                        return 'Free';
                      case 'standard':
                        return 'Standard';
                      case 'premium':
                        return 'Premium';
                      default:
                        return t[0].toUpperCase() + t.substring(1);
                    }
                  }

                  // Per-tier resolved data
                  final tierVariants = {
                    for (final t in tiers) t: pickVariant(t, isYearly)
                  };

                  // Price labels per tier
                  String priceLabel(String t) {
                    if (t == 'freemium') {
                      return 'Free';
                    }
                    if (t == 'standard') {
                      final pkg = (isYearly ? yearlyStandard : monthlyStandard);
                      return pkg?.storeProduct.priceString ??
                          (tierVariants[t] != null
                              ? '${tierVariants[t]!.currency.toUpperCase()} ${tierVariants[t]!.price.toStringAsFixed(2)}'
                              : '—');
                    }
                    if (t == 'premium') {
                      final pkg = (isYearly ? yearlyPremium : monthlyPremium);
                      return pkg?.storeProduct.priceString ??
                          (tierVariants[t] != null
                              ? '${tierVariants[t]!.currency.toUpperCase()} ${tierVariants[t]!.price.toStringAsFixed(2)}'
                              : '—');
                    }
                    // Future tiers: fallback to Firestore variant pricing if present
                    final v = tierVariants[t];
                    if (v != null) {
                      return '${v.currency.toUpperCase()} ${v.price.toStringAsFixed(2)}';
                    }
                    final lp = localTierPlans[t];
                    if (lp != null &&
                        lp.formattedPriceLabel != null &&
                        lp.formattedPriceLabel!.isNotEmpty) {
                      return lp.formattedPriceLabel!;
                    }
                    if (lp != null) {
                      return '\$${lp.price.toStringAsFixed(2)}'.substring(1);
                    }
                    return '—';
                  }

                  // Yearly price row only when not in yearly view & an annual variant exists for that tier
                  bool hasAnnualVariant(String t) => variants
                      .any((v) => v.tier == t && v.variantType == 'annual');

                  // Quota helpers per tier
                  String fileLimit(String t) => fmtFileLimit(localTierPlans[t]);
                  String msgLimit(String t) =>
                      fmtInt(localTierPlans[t]?.monthlyMessageLimit);
                  String callLimit(String t) =>
                      fmtInt(localTierPlans[t]?.monthlyCallMinutesLimit);
                  String storage(String t) => fmtStorage(localTierPlans[t]);

                  // Feature extraction
                  Map<String, String> featureMapFor(String t) {
                    final v = tierVariants[t];
                    if (v == null) return {};
                    final map = <String, String>{};
                    for (final f in v.features) {
                      final lower = f.toLowerCase();
                      if (lower.contains('messages / month') ||
                          lower.contains('call minutes / month') ||
                          lower.contains('video minutes') ||
                          lower.contains('download quota') ||
                          lower.contains('devices') ||
                          lower.contains('referral') ||
                          lower.contains('contest') ||
                          lower.contains('earnings') ||
                          lower.contains('withdrawal') ||
                          lower.contains('gift') ||
                          lower.contains('customization') ||
                          lower.contains('support') ||
                          lower.contains('early access') ||
                          lower.contains('max upload') ||
                          lower.contains('storage') ||
                          lower.contains('discount')) {
                        continue;
                      }
                      final parts = f.split(':');
                      if (parts.length >= 2) {
                        final key = parts.first.trim();
                        final value = parts.sublist(1).join(':').trim();
                        map[key] = value.isEmpty
                            ? AppLocalizations.of(context)!.included
                            : value;
                      } else {
                        map[f.trim()] = AppLocalizations.of(context)!.included;
                      }
                    }
                    return map;
                  }

                  final perTierFeatures = {
                    for (final t in tiers) t: featureMapFor(t)
                  };

                  // Canonical keys plus any discovered new ones
                  final canonical = [
                    AppLocalizations.of(context)!.endToEndEncryption,
                    AppLocalizations.of(context)!.noAdsDataSharing,
                    AppLocalizations.of(context)!.themesStickers,
                    AppLocalizations.of(context)!.groupChats,
                    AppLocalizations.of(context)!.voiceVideoCalls,
                    AppLocalizations.of(context)!.cloudBackup,
                    AppLocalizations.of(context)!.exclusiveRewards,
                  ];
                  final dynamicExtra = <String>{};
                  for (final m in perTierFeatures.values) {
                    for (final k in m.keys) {
                      if (!canonical.any(
                          (c) => k.toLowerCase().startsWith(c.toLowerCase()))) {
                        dynamicExtra.add(k);
                      }
                    }
                  }
                  final featureKeys = [
                    ...canonical,
                    ...dynamicExtra.toList()..sort()
                  ];

                  String featureVal(String t, String key) {
                    final m = perTierFeatures[t] ?? {};
                    // prefix match allows stored key with variant details
                    final entry = m.entries.firstWhere(
                        (e) =>
                            e.key.toLowerCase().startsWith(key.toLowerCase()),
                        orElse: () => const MapEntry('', ''));
                    if (entry.key.isEmpty) return '—';
                    final raw = entry.value
                        .replaceAll('Not Included', '—')
                        .replaceAll(
                            'Included', AppLocalizations.of(context)!.yes);
                    return displayOrDash(raw);
                  }

                  // Build columns
                  final columns = <DataColumn>[
                        DataColumn(
                            label: Text(AppLocalizations.of(context)!.features,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                        fontSize: 16.sp,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary)))
                      ] +
                      tiers
                          .map((t) => DataColumn(
                              label: Text(tierLabel(t),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                          fontSize: 16.sp,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary))))
                          .toList();

                  // Build initial rows (pricing + quotas)
                  List<DataRow> rows = [];
                  rows.add(DataRow(cells: [
                    DataCell(Text(AppLocalizations.of(context)!.price,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))),
                    ...tiers.map((t) => DataCell(Text(priceLabel(t),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))))
                  ]));

                  if (!isYearly) {
                    // Yearly price comparison row (shows yearly price where available)
                    final anyAnnual = tiers.any(hasAnnualVariant);
                    if (anyAnnual) {
                      rows.add(DataRow(cells: [
                        DataCell(Text(AppLocalizations.of(context)!.yearlyPrice,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontSize: 14.sp))),
                        ...tiers.map((t) {
                          if (!hasAnnualVariant(t)) {
                            return DataCell(
                                Text(AppLocalizations.of(context)!.nA));
                          }
                          if (t == 'standard') {
                            return DataCell(Text(
                                yearlyStandard?.storeProduct.priceString ??
                                    priceLabel(t)));
                          }
                          if (t == 'premium') {
                            return DataCell(Text(
                                yearlyPremium?.storeProduct.priceString ??
                                    priceLabel(t)));
                          }
                          final variant = variants.firstWhereOrNull(
                              (v) => v.tier == t && v.variantType == 'annual');
                          if (variant == null) {
                            return const DataCell(Text('—'));
                          }
                          return DataCell(Text(
                              '${variant.currency.toUpperCase()} ${variant.price.toStringAsFixed(2)}'));
                        })
                      ]));
                    }
                  }

                  rows.add(DataRow(cells: [
                    DataCell(Text(
                        AppLocalizations.of(context)!.fileUploadNlimit,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))),
                    ...tiers.map((t) => DataCell(Text(fileLimit(t),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))))
                  ]));
                  rows.add(DataRow(cells: [
                    DataCell(Text(AppLocalizations.of(context)!.messagesNmonth,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))),
                    ...tiers.map((t) => DataCell(Text(msgLimit(t),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))))
                  ]));
                  rows.add(DataRow(cells: [
                    DataCell(Text(
                        AppLocalizations.of(context)!.callMinutesNmonth,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))),
                    ...tiers.map((t) => DataCell(Text(callLimit(t),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))))
                  ]));
                  rows.add(DataRow(cells: [
                    DataCell(Text(
                        AppLocalizations.of(context)!.videoMinutesNmonth,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))),
                    ...tiers.map((t) => DataCell(Text(
                        fmtVideoCalls(localTierPlans[t]),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))))
                  ]));
                  rows.add(DataRow(cells: [
                    DataCell(Text(AppLocalizations.of(context)!.downloadQuota,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))),
                    ...tiers.map((t) => DataCell(Text(
                        fmtDownloadQuota(localTierPlans[t]),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))))
                  ]));
                  rows.add(DataRow(cells: [
                    DataCell(Text(AppLocalizations.of(context)!.storageNquota,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))),
                    ...tiers.map((t) => DataCell(Text(storage(t),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))))
                  ]));
                  rows.add(DataRow(cells: [
                    DataCell(Text(AppLocalizations.of(context)!.devicesAllowed,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))),
                    ...tiers.map((t) => DataCell(Text(
                        fmtDevicesAllowed(localTierPlans[t]),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))))
                  ]));
                  rows.add(DataRow(cells: [
                    DataCell(Text(
                        AppLocalizations.of(context)!.monthlyReferrals,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))),
                    ...tiers.map((t) => DataCell(Text(
                        fmtReferrals(localTierPlans[t]),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))))
                  ]));
                  rows.add(DataRow(cells: [
                    DataCell(Text(AppLocalizations.of(context)!.contestAccess,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))),
                    ...tiers.map((t) => DataCell(Text(
                        fmtContestAccess(localTierPlans[t]),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))))
                  ]));
                  rows.add(DataRow(cells: [
                    DataCell(Text(
                        AppLocalizations.of(context)!.monthlyEarningsCap,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))),
                    ...tiers.map((t) => DataCell(Text(
                        fmtEarnings(localTierPlans[t]),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))))
                  ]));
                  rows.add(DataRow(cells: [
                    DataCell(Text(
                        AppLocalizations.of(context)!.withdrawalPolicy,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))),
                    ...tiers.map((t) => DataCell(Text(
                        fmtWithdrawal(localTierPlans[t]),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))))
                  ]));
                  rows.add(DataRow(cells: [
                    DataCell(Text(AppLocalizations.of(context)!.giftAccess,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))),
                    ...tiers.map((t) => DataCell(Text(
                        fmtGifts(localTierPlans[t]),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))))
                  ]));
                  rows.add(DataRow(cells: [
                    DataCell(Text(AppLocalizations.of(context)!.customization,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))),
                    ...tiers.map((t) => DataCell(Text(
                        fmtCustomization(localTierPlans[t]),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))))
                  ]));
                  rows.add(DataRow(cells: [
                    DataCell(Text(AppLocalizations.of(context)!.supportLevel,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))),
                    ...tiers.map((t) => DataCell(Text(
                        fmtSupport(localTierPlans[t]),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))))
                  ]));
                  rows.add(DataRow(cells: [
                    DataCell(Text(AppLocalizations.of(context)!.earlyAccess,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))),
                    ...tiers.map((t) => DataCell(Text(
                        fmtEarlyAccess(localTierPlans[t]),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))))
                  ]));

                  // Feature rows
                  for (final key in featureKeys) {
                    rows.add(DataRow(cells: [
                      DataCell(Text(key,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(fontSize: 14.sp))),
                      ...tiers.map((t) => DataCell(Text(featureVal(t, key),
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(fontSize: 14.sp))))
                    ]));
                  }
                  // Select button row
                  rows.add(DataRow(cells: [
                    DataCell(Text(AppLocalizations.of(context)!.selectPlan,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 14.sp))),
                    ...tiers.map((t) => _buildSelectButton(
                        ref,
                        tierLabel(t),
                        t,
                        t == 'freemium' ? 0 : (localTierPlans[t]?.price ?? 0.0),
                        isYearly,
                        package: t == 'standard'
                            ? (isYearly ? yearlyStandard : monthlyStandard)
                            : t == 'premium'
                                ? (isYearly ? yearlyPremium : monthlyPremium)
                                : null))
                  ]));

                  return DataTable(
                    columnSpacing: 10.w,
                    horizontalMargin: 0,
                    showBottomBorder: false,
                    decoration: BoxDecoration(
                        border: Border.all(color: Colors.transparent)),
                    dividerThickness: 0,
                    columns: columns,
                    rows: rows,
                  );
                },
              );
            }),
          ),
          SizedBox(
            height: 40.h,
          ),
        ],
      ),
    ));
  }

  DataCell _buildSelectButton(WidgetRef ref, String planLabel, String tierKey,
      double price, bool isYearly,
      {Package? package}) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final user = ref.watch(userProvider);
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final needProfileSetup = (user?.profileImage == null ||
            user?.bio == null ||
            user?.dob == null) &&
        args?["isRenew"] != true;
    final seePlans = args?["seePlans"] == true;

    // Determine active subscription and compute whether this tier is active / upgrade / downgrade
    final activeAsync = ref.watch(activeSubscriptionNotifier);
    final activePlan =
        activeAsync.maybeWhen(data: (v) => v, orElse: () => null);
    final activeTierLower =
        (activePlan?.tier ?? activePlan?.planName ?? '').toLowerCase();
    int tierSortWeight(String t) {
      const order = {'freemium': 0, 'standard': 1, 'premium': 2};
      return order[t] ?? 1000;
    }

    final thisWeight = tierSortWeight(tierKey.toLowerCase());
    final activeWeight =
        activeTierLower.isNotEmpty ? tierSortWeight(activeTierLower) : -1;
    final isActivePlan = activePlan != null &&
        (activeTierLower == tierKey.toLowerCase() ||
            activePlan.planName.toLowerCase().contains(tierKey.toLowerCase()));

    // Choose localized label prefix
    final loc = AppLocalizations.of(context)!;
    String labelPrefix;
    if (isActivePlan) {
      labelPrefix = loc.currentlyActive;
    } else if (activePlan == null) {
      labelPrefix = loc.get;
    } else {
      labelPrefix = thisWeight > activeWeight ? loc.upgradeAt : loc.downgradeAt;
    }

    String displayText;
    if (package != null &&
        labelPrefix != loc.currentlyActive &&
        labelPrefix != loc.get) {
      displayText = '$labelPrefix${package.storeProduct.priceString}';
    } else if (package != null && labelPrefix == loc.get) {
      displayText = '${loc.get} ${package.storeProduct.priceString}';
    } else {
      displayText = labelPrefix;
    }

    return DataCell(
      InkWell(
        onTap: isActivePlan
            ? null
            : () async {
                AppLogger.instance.d('PlanCompare tap', {
                  'plan': tierKey,
                  'isYearly': isYearly,
                  'packageId': package?.storeProduct.identifier,
                  'price': price,
                });
                if (seePlans && package != null) {
                  final selectedPlan = SubscriptionPlanModel(
                    planName: planLabel,
                    formattedPriceLabel: package.storeProduct.priceString,
                    price: price,
                    type: planLabel == 'Free'
                        ? 'freemium'
                        : isYearly
                            ? 'annual'
                            : 'monthly',
                  );

                  ref.read(selectedSubscriptionNotifier.notifier).state =
                      selectedPlan;
                  Navigator.pushNamed(context, AppRoutes.verificationScreen,
                      arguments: {
                        "package": package,
                      });
                  return;
                }
                if (package != null) {
                  ImageButtonDialog(context).show(
                      text: AppLocalizations.of(context)!
                          .paymentsWillProcessesAfterThisStep,
                      image: R.images.time,
                      buttonText: AppLocalizations.of(context)!.confirm,
                      onPressed: () async {
                        Navigator.pop(context);
                        LoadingIndicatorDialog(context).show();
                        try {
                          AppLogger.instance.d('PlanCompare purchase start', {
                            'productId': package.storeProduct.identifier,
                            'period': package.storeProduct.subscriptionPeriod,
                          });
                          await ref
                              .read(revenueCatProvider.notifier)
                              .purchasePackage(package);

                          // IMPORTANT: Do not write subscriptionPlan from UI.
                          // RevenueCatController.purchasePackage mirrors the purchase CustomerInfo
                          // into Firestore and updates userProvider.

                          LoadingIndicatorDialog(context).hide();
                          ImageButtonDialog(context).show(
                              text:
                                  AppLocalizations.of(context)!.paymentComplete,
                              image: R.images.receipt,
                              buttonText: needProfileSetup
                                  ? AppLocalizations.of(context)!.setupProfile
                                  : AppLocalizations.of(context)!.goToHome,
                              onPressed: () {
                                if (needProfileSetup) {
                                  Navigator.pushNamedAndRemoveUntil(
                                      context,
                                      AppRoutes.profileSetupScreen,
                                      (route) => false);
                                } else {
                                  Navigator.pushNamedAndRemoveUntil(context,
                                      AppRoutes.authGate, (route) => false);
                                }
                              });
                        } on PlatformException catch (e) {
                          LoadingIndicatorDialog(context).hide();
                          AppLogger.instance.w('PlanCompare purchase error', {
                            'code': e.code,
                            'message': e.message,
                          });
                          if (e.code ==
                              PurchasesErrorCode.purchaseCancelledError.name) {
                            return;
                          }
                          CustomSnackBar(context).show(
                              message: AppLocalizations.of(context)!
                                  .purchaseFailedPleaseTryAgain);
                        } catch (e) {
                          LoadingIndicatorDialog(context).hide();
                          AppLogger.instance.e(
                              'PlanCompare purchase unknown error',
                              e as Object?);
                          CustomSnackBar(context).show(
                              message: AppLocalizations.of(context)!
                                  .purchaseFailedPleaseTryAgain);
                        }
                      });
                  return;
                }

                // Freemium selection (no package)
                final hasActivePaid = (activePlan?.isActive ?? false) &&
                    (activePlan?.tier?.toLowerCase() ?? '') !=
                        PlanPolicy.tierFreemium;
                if (hasActivePaid) {
                  CustomSnackBar(context).show(
                    message:
                        'Please cancel your active subscription in the store before downgrading.',
                  );
                  return;
                }

                final model = PlanPolicy.applyDefaults(
                  SubscriptionPlanModel(
                    planName: planLabel,
                    price: 0,
                    formattedPriceLabel: '0',
                    type: 'freemium',
                    createdAt: DateTime.now(),
                    tier: tierKey,
                    isActive: true,
                    revenueCatProductId: 'freemium',
                    revenueCatEntitlementId: 'freemium',
                  ),
                );

                LoadingIndicatorDialog(context).show();
                try {
                  await SubscriptionService().downgradeToFreemium(model);
                  ref.read(userProvider.notifier).updateSubscription(
                        subscriptionStatus: true,
                        subscriptionPlan: model,
                      );
                  ref.invalidate(activeSubscriptionNotifier);
                  LoadingIndicatorDialog(context).hide();
                  CustomSnackBar(context).show(
                    message: AppLocalizations.of(context)!.paymentComplete,
                  );
                } catch (e) {
                  LoadingIndicatorDialog(context).hide();
                  AppLogger.instance.e('Manual freemium downgrade failed: $e');
                  CustomSnackBar(context).show(
                    message: AppLocalizations.of(context)!.error,
                  );
                }
              },
        borderRadius: BorderRadius.circular(5),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 19.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: isActivePlan
                ? colorScheme.surfaceVariant
                : colorScheme.secondary,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            displayText,
            style: textTheme.bodyLarge
                ?.copyWith(fontSize: 14.sp, color: colorScheme.onSurface),
          ),
        ),
      ),
    );
  }
}
