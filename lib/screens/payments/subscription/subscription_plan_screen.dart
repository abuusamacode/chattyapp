import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/provider/user_provider.dart';
import 'package:chattik/screens/payments/subscription/provider/selected_subscription_notifier.dart';
import 'package:chattik/screens/payments/subscription/provider/active_subscription_provider.dart';
import 'package:chattik/screens/payments/subscription/widgets/subscription_plan_design.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:chattik/app_data/service/subscription/revenuecat_provider.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/app_data/service/subscription/plan_policy.dart';
import 'package:chattik/app_data/service/subscription/subscription_catalog_provider.dart';
import 'package:chattik/app_data/service/subscription/subscription_catalog_service.dart';
import 'package:chattik/screens/payments/subscription/service/subscription_service.dart';
import '../../../global_widgets/dialog_box/Image_button_dialog.dart';
import '../../../app_data/resources/resource.dart';
import 'model/subscription_model.dart';

// Added: bundle model for dynamic tiers
class _TierBundle {
  final String tier;
  final SubscriptionCatalogVariant? monthlyVariant;
  final SubscriptionCatalogVariant? annualVariant;
  final Package? monthlyPackage;
  final Package? annualPackage;
  final bool isFree;
  final List<String> features;

  const _TierBundle({
    required this.tier,
    this.monthlyVariant,
    this.annualVariant,
    this.monthlyPackage,
    this.annualPackage,
    required this.isFree,
    required this.features,
  });
}

class SubscriptionPlanScreen extends ConsumerStatefulWidget {
  const SubscriptionPlanScreen({super.key});

  @override
  ConsumerState<SubscriptionPlanScreen> createState() =>
      _SubscriptionPlanScreenState();
}

class _SubscriptionPlanScreenState
    extends ConsumerState<SubscriptionPlanScreen> {
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final seePlans = args?['seePlans'] == true;
    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Text(
                AppLocalizations.of(context)!.subscriptionPlan,
                style: textTheme.titleLarge?.copyWith(fontSize: 35.sp),
              ),
              SizedBox(height: 20.h),
              Consumer(
                builder: (context, ref, child) {
                  final rc = ref.watch(revenueCatProvider);

                  return rc.when(
                    loading: () => SizedBox(
                      height: 120.h,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    error: (err, st) => SizedBox(
                      height: 120.h,
                      child: Center(
                        child: Text(
                          AppLocalizations.of(context)!
                              .unableToLoadPlansPleaseTryAgainLater,
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    ),
                    data: (state) {
                      // Dynamic catalog variants (Firestore + cache)
                      final catalog = ref
                          .watch(subscriptionCatalogStreamProvider)
                          .maybeWhen(
                            data: (v) => v,
                            orElse: () => const <SubscriptionCatalogVariant>[],
                          );

                      // Group variants by tier
                      final Map<String, List<SubscriptionCatalogVariant>>
                          variantsByTier = {};
                      for (final v in catalog) {
                        final tier = v.tier.toLowerCase();
                        variantsByTier.putIfAbsent(tier, () => []).add(v);
                      }

                      // Collect packages from all offerings (RevenueCat)
                      final allOfferings = state.offerings?.all.values ??
                          const Iterable<Offering>.empty();
                      final allPackages = allOfferings
                          .expand((o) => o.availablePackages)
                          .toList(growable: false);

                      // Helper: match package to tier name (future tiers supported)
                      bool matchesTier(String id, String tier) {
                        final pattern = RegExp(r'(^|[ .:_\-])' +
                            RegExp.escape(tier) +
                            r'([ .:_\-]|$)');
                        return pattern.hasMatch(id.toLowerCase());
                      }

                      // Normalize subscription period code to variant type
                      String periodType(String? period) {
                        switch (period) {
                          case 'P1M':
                            return 'monthly';
                          case 'P1Y':
                            return 'annual';
                          case 'P1W':
                            return 'weekly';
                          case 'P3M':
                            return 'quarterly';
                          case 'P6M':
                            return 'semiannual';
                          default:
                            return 'unknown';
                        }
                      }

                      Package? selectBest(List<Package> list,
                          {bool highest = false}) {
                        if (list.isEmpty) return null;
                        list.sort((a, b) => a.storeProduct.price
                            .compareTo(b.storeProduct.price));
                        return highest ? list.last : list.first;
                      }

                      final List<_TierBundle> bundles = [];

                      // Derive tiers either from catalog or known defaults if empty
                      final defaultTiers = ['freemium', 'standard', 'premium'];
                      final Set<String> tierNames =
                          variantsByTier.keys.isNotEmpty
                              ? variantsByTier.keys.toSet()
                              : defaultTiers.toSet();

                      for (final tier in tierNames) {
                        final lowerTier = tier.toLowerCase();
                        final variants = variantsByTier[lowerTier] ??
                            const <SubscriptionCatalogVariant>[];
                        final monthlyVar = variants.firstWhereOrNull(
                              (e) => e.variantType.toLowerCase() == 'monthly',
                            ) ??
                            variants.firstWhereOrNull(
                              (e) => e.variantType.toLowerCase() == 'free',
                            );
                        final annualVar = variants.firstWhereOrNull(
                          (e) => e.variantType.toLowerCase() == 'annual',
                        );

                        // Match RC packages for this tier
                        final tierPackages = allPackages
                            .where((p) => matchesTier(
                                p.storeProduct.identifier, lowerTier))
                            .toList();
                        final monthlyPackages = tierPackages
                            .where((p) =>
                                periodType(p.storeProduct.subscriptionPeriod) ==
                                'monthly')
                            .toList();
                        final annualPackages = tierPackages
                            .where((p) =>
                                periodType(p.storeProduct.subscriptionPeriod) ==
                                'annual')
                            .toList();

                        Package? monthlyPkg = selectBest(monthlyPackages);
                        Package? annualPkg =
                            selectBest(annualPackages, highest: true);

                        // Feature fallback mapping for known tiers
                        List<String> fallbackFeatures;
                        if (lowerTier == 'freemium') {
                          fallbackFeatures = R.lists.freemiumFeatures;
                        } else if (lowerTier == 'standard') {
                          fallbackFeatures = R.lists.standardFeatures;
                        } else if (lowerTier == 'premium') {
                          fallbackFeatures = R.lists.premiumFeatures;
                        } else {
                          fallbackFeatures = [
                            'All Freemium Features',
                            'Priority messaging performance',
                            'Enhanced storage & upload limits',
                            'Tier: ${lowerTier.toUpperCase()}',
                          ];
                        }

                        final dynamicFeatureSource = monthlyVar ?? annualVar;
                        final dynamicFeatures = (dynamicFeatureSource != null &&
                                dynamicFeatureSource.features.isNotEmpty)
                            ? List<String>.from(dynamicFeatureSource.features)
                            : fallbackFeatures;

                        final mvPrice = monthlyVar?.price;
                        final isFree = lowerTier == 'freemium' ||
                            (((mvPrice ?? 0) == 0) && (monthlyPkg == null));

                        // Filter: if not free and no RC packages are found, do not show this tier
                        if (!isFree &&
                            monthlyPkg == null &&
                            annualPkg == null) {
                          continue;
                        }

                        bundles.add(_TierBundle(
                          tier: lowerTier,
                          monthlyVariant: monthlyVar,
                          annualVariant: annualVar,
                          monthlyPackage: monthlyPkg,
                          annualPackage: annualPkg,
                          features: dynamicFeatures,
                          isFree: isFree,
                        ));
                      }

                      // Ordering: known tiers first then others alphabetically
                      int tierSortWeight(String t) {
                        const order = {
                          'freemium': 0,
                          'standard': 1,
                          'premium': 2
                        };
                        return order[t] ?? 1000;
                      }

                      bundles.sort((a, b) {
                        final w =
                            tierSortWeight(a.tier) - tierSortWeight(b.tier);
                        return w != 0 ? w : a.tier.compareTo(b.tier);
                      });

                      String tierDisplay(String t) {
                        final loc = AppLocalizations.of(context)!;
                        switch (t) {
                          case 'freemium':
                            return loc.tierFreemium;
                          case 'standard':
                            return loc.tierStandard;
                          case 'premium':
                            return loc.tierPremium;
                          default:
                            return t[0].toUpperCase() + t.substring(1);
                        }
                      }

                      // Determine currently active subscription (if any) to render stateful UI
                      final activeAsync = ref.watch(activeSubscriptionNotifier);
                      SubscriptionPlanModel? activePlan =
                          ref.watch(userProvider)?.subscriptionPlan;
                      activePlan ??= activeAsync.maybeWhen(
                        data: (v) => v,
                        orElse: () => null,
                      );
                      final activeTierLower =
                          (activePlan?.tier ?? activePlan?.planName ?? '')
                              .toLowerCase();
                      final activeWeight = activeTierLower.isNotEmpty
                          ? tierSortWeight(activeTierLower)
                          : -1;

                      // Build cards dynamically
                      final cards = <Widget>[];
                      for (final b in bundles) {
                        String priceText;
                        String formattedPrice;
                        String periodSuffix = '/month';

                        if (b.isFree) {
                          priceText = '0.00';
                          formattedPrice = '\$0';
                          periodSuffix = '/month';
                        } else if (b.monthlyPackage != null) {
                          priceText = b.monthlyPackage!.storeProduct.price
                              .toStringAsFixed(2);
                          formattedPrice =
                              b.monthlyPackage!.storeProduct.priceString;
                          periodSuffix = '/month';
                        } else if (b.monthlyVariant != null) {
                          final p = b.monthlyVariant!.price;
                          priceText = p.toStringAsFixed(2);
                          formattedPrice =
                              '${b.monthlyVariant!.currency.toUpperCase()} ${p.toStringAsFixed(2)}';
                        } else if (b.annualPackage != null) {
                          priceText = b.annualPackage!.storeProduct.price
                              .toStringAsFixed(2);
                          formattedPrice =
                              b.annualPackage!.storeProduct.priceString;
                          periodSuffix = '/year';
                        } else if (b.annualVariant != null) {
                          final p = b.annualVariant!.price;
                          priceText = p.toStringAsFixed(2);
                          formattedPrice =
                              '${b.annualVariant!.currency.toUpperCase()} ${p.toStringAsFixed(2)}';
                          periodSuffix = '/year';
                        } else {
                          priceText = '—';
                          formattedPrice = '—';
                          periodSuffix = '';
                        }

                        void handleFreeSelect() {
                          final hasActivePaid =
                              (activePlan?.isActive ?? false) &&
                                  (activePlan?.tier?.toLowerCase() ?? '') !=
                                      PlanPolicy.tierFreemium;

                          if (hasActivePaid) {
                            CustomSnackBar(context).show(
                              message:
                                  'Please cancel your active subscription in the store before downgrading.',
                            );
                            return;
                          }

                          final primaryVariant =
                              b.monthlyVariant ?? b.annualVariant;
                          final definition = primaryVariant?.definition;
                          final limits = definition?.limits;
                          final caps = definition?.capabilities;

                          final base = SubscriptionPlanModel(
                            type: primaryVariant?.variantType ?? 'freemium',
                            planName: tierDisplay(b.tier),
                            price: primaryVariant?.price ?? 0,
                            formattedPriceLabel: primaryVariant != null
                                ? '${primaryVariant.currency.toUpperCase()} ${(primaryVariant.price).toStringAsFixed(2)}'
                                : '0',
                            createdAt: definition?.updatedAt ?? DateTime.now(),
                            tier: b.tier,
                            monthlyMessageLimit: limits?.monthlyMessageLimit,
                            monthlyCallMinutesLimit:
                                limits?.totalCallMinutesPerMonth,
                            videoCallMinutesLimit:
                                limits?.videoCallMinutesPerMonth,
                            maxFileSizeMB: limits?.maxFileSizeMB,
                            storageQuotaMB: limits?.storageQuotaMB,
                            monthlyDownloadQuotaMB:
                                limits?.monthlyDownloadQuotaMB,
                            devicesAllowed: limits?.devicesAllowed,
                            monthlyReferralLimit: limits?.monthlyReferralLimit,
                            monthlyEarningsCapUSD:
                                limits?.monthlyEarningsCapUSD,
                            withdrawalMaxAmountUSD:
                                limits?.withdrawalPolicy.maxAmountUSD,
                            withdrawalMaxFrequencyPerMonth:
                                limits?.withdrawalPolicy.maxFrequencyPerMonth,
                            withdrawalMinPoints:
                                limits?.withdrawalPolicy.minPoints,
                            giftsCanSend: caps?.gifts.canSend,
                            giftsCanReceive: caps?.gifts.canReceive,
                            giftLevel: caps?.gifts.level,
                            customizationLevel: caps?.customizationLevel,
                            supportLevel: caps?.supportLevel,
                            earlyAccess: caps?.earlyAccess,
                            contestAccessLevel: caps?.contestAccessLevel,
                            noAds: caps?.noAds,
                            noDataSelling: caps?.noDataSelling,
                            minimalDataCollection: caps?.minimalDataCollection,
                            dataOwnershipCompliance:
                                caps?.dataOwnershipCompliance,
                            encryptedMessaging: caps?.encryptedMessaging,
                            groupMessaging: caps?.groupMessaging,
                            customContactLists: caps?.customContactLists,
                            isActive: true,
                            features: b.features,
                          );
                          final model = PlanPolicy.applyDefaults(base);
                          final needProfileSetup =
                              (user?.profileImage == null ||
                                      user?.bio == null ||
                                      user?.dob == null) &&
                                  (args?['isRenew'] != true);
                          if (seePlans) {
                            ref
                                .read(selectedSubscriptionNotifier.notifier)
                                .state = model;
                            Navigator.pushNamed(
                                context, AppRoutes.verificationScreen);
                            return;
                          }
                          ImageButtonDialog(context).show(
                            text: AppLocalizations.of(context)!
                                .paymentsWillProcessesAfterThisStep,
                            image: R.images.time,
                            buttonText: AppLocalizations.of(context)!.confirm,
                            onPressed: () async {
                              Navigator.pop(context);
                              LoadingIndicatorDialog(context).show();
                              try {
                                await SubscriptionService()
                                    .downgradeToFreemium(model);

                                // Set subscriptionStatus true for freemium since it's a valid tier
                                ref
                                    .read(userProvider.notifier)
                                    .updateSubscription(
                                      subscriptionStatus: true,
                                      subscriptionPlan: model,
                                    );

                                ref.invalidate(activeSubscriptionNotifier);

                                LoadingIndicatorDialog(context).hide();
                                ImageButtonDialog(context).show(
                                  text: AppLocalizations.of(context)!
                                      .paymentComplete,
                                  image: R.images.receipt,
                                  buttonText: needProfileSetup
                                      ? AppLocalizations.of(context)!
                                          .setupProfile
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
                                  },
                                );
                              } catch (e) {
                                LoadingIndicatorDialog(context).hide();
                                CustomSnackBar(context).show(
                                  message: AppLocalizations.of(context)!.error,
                                );
                                AppLogger.instance.e(
                                    'Failed to downgrade to freemium manually: $e');
                              }
                            },
                          );
                        }

                        // Compute whether this bundle matches the user's active plan
                        final thisWeight = tierSortWeight(b.tier);
                        final isActivePlan = activePlan != null &&
                            (activeTierLower.isNotEmpty
                                ? (activeTierLower == b.tier.toLowerCase())
                                : (activePlan.planName
                                    .toLowerCase()
                                    .contains(b.tier.toLowerCase())));

                        // Decide CTA label keyword based on active state and relative rank
                        // actionLabel uses canonical keywords that the tile maps to localized text
                        String? ctaLabel;
                        if (activePlan == null) {
                          ctaLabel = b.isFree ? 'select' : 'subscribe';
                        } else if (isActivePlan) {
                          ctaLabel = 'current';
                        } else {
                          ctaLabel = (thisWeight > activeWeight)
                              ? 'upgrade'
                              : 'downgrade';
                        }

                        // Make the onPressed a no-op when already active
                        final VoidCallback? tileOnPressed = isActivePlan
                            ? null
                            : () async {
                                if (b.isFree) {
                                  handleFreeSelect();
                                  return;
                                }
                                await _showPeriodPickerAndPurchase(
                                  context: context,
                                  ref: ref,
                                  title: tierDisplay(b.tier),
                                  monthly: b.monthlyPackage,
                                  annual: b.annualPackage,
                                  needProfileSetup:
                                      (user?.profileImage == null ||
                                              user?.bio == null ||
                                              user?.dob == null) &&
                                          (args?['isRenew'] != true),
                                  seePlan: seePlans,
                                );
                              };

                        cards.add(SubscriptionPlanDesign(
                          title: tierDisplay(b.tier),
                          features: b.features,
                          price: priceText,
                          formattedPriceLabel: formattedPrice,
                          periodSuffix: periodSuffix,
                          isActive: isActivePlan,
                          actionLabel: ctaLabel,
                          onPressed: tileOnPressed,
                        ));
                        cards.add(SizedBox(width: 20.w));
                      }

                      if (cards.isEmpty) {
                        return SizedBox(
                          height: 120.h,
                          child: Center(
                            child: Text(
                              AppLocalizations.of(context)!
                                  .noSubscriptionTiersAvailable,
                              style: textTheme.bodyMedium,
                            ),
                          ),
                        );
                      }

                      return SizedBox(
                        height: 700.h,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: cards,
                        ),
                      );
                    },
                  );
                },
              ),
              SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.pushNamed(
                          context, AppRoutes.planComparisonScreen, arguments: {
                        "isRenew": args?["isRenew"],
                        "seePlans": seePlans
                      });
                    },
                    child: Text(
                      AppLocalizations.of(context)!.comparePlan,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 16.sp,
                        color: colorScheme.secondary,
                      ),
                    ),
                  ),
                  SizedBox(width: 24.w),
                  if (!seePlans)
                    Consumer(builder: (context, ref, _) {
                      return InkWell(
                        onTap: () async {
                          if (seePlans) {
                            CustomSnackBar(context).show(
                                message: AppLocalizations.of(context)!
                                    .loginOrSignupToSubscribeToAnyPlan);
                            return;
                          }
                          LoadingIndicatorDialog(context).show();
                          try {
                            await ref
                                .read(revenueCatProvider.notifier)
                                .restorePurchases();

                            // Build normalized plan from current entitlements
                            final plan = await ref
                                .read(revenueCatProvider.notifier)
                                .buildCurrentPlanModel();

                            if (plan == null) {
                              LoadingIndicatorDialog(context).hide();
                              CustomSnackBar(context).show(
                                  message: AppLocalizations.of(context)!
                                      .noActiveSubscriptionFoundToRestore);
                              return;
                            }

                            ref.read(userProvider.notifier).updateSubscription(
                                  subscriptionStatus: true,
                                  subscriptionPlan: plan,
                                );

                            LoadingIndicatorDialog(context).hide();
                            CustomSnackBar(context).show(
                                message: AppLocalizations.of(context)!
                                    .restoredPurchases);
                          } catch (_) {
                            LoadingIndicatorDialog(context).hide();
                            CustomSnackBar(context).show(
                                message: AppLocalizations.of(context)!
                                    .restoreFailed);
                          }
                        },
                        child: Text(
                          AppLocalizations.of(context)!.restore,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 16.sp,
                            color: colorScheme.secondary,
                          ),
                        ),
                      );
                    })
                ],
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}

// Top-level helper for mapping ISO8601 subscription periods to type labels
String _periodTypeFor(String? iso8601) {
  switch (iso8601) {
    case 'P1W':
      return 'weekly';
    case 'P1M':
      return 'monthly';
    case 'P3M':
      return 'quarterly';
    case 'P6M':
      return 'semiannual';
    case 'P1Y':
      return 'annual';
    default:
      return 'unknown';
  }
}

// Helper to let user choose Monthly/Annual then perform purchase and sync
Future<void> _showPeriodPickerAndPurchase({
  required BuildContext context,
  required WidgetRef ref,
  required String title,
  required Package? monthly,
  required Package? annual,
  required bool needProfileSetup,
  bool seePlan = false,
}) async {
  final options = <_Choice>[];
  if (monthly != null) {
    options.add(_Choice(
      label: AppLocalizations.of(context)!.monthlyLabel,
      package: monthly,
      priceLabel: monthly.storeProduct.priceString,
    ));
  }
  if (annual != null) {
    options.add(_Choice(
      label: AppLocalizations.of(context)!.annualPeriod,
      package: annual,
      priceLabel: annual.storeProduct.priceString,
    ));
  }

  if (options.isEmpty) {
    CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.noProductsAvailableFor(title));
    return;
  }

  final selected = await showDialog<_Choice>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text(AppLocalizations.of(context)!.chooseBillingPeriod,
            style: Theme.of(context).textTheme.bodyLarge),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: options
              .map((c) => ListTile(
                    title: Text(c.label,
                        style: Theme.of(context).textTheme.bodyMedium),
                    trailing: Text(c.priceLabel,
                        style: Theme.of(context).textTheme.bodyMedium),
                    onTap: () => Navigator.of(ctx).pop(c),
                  ))
              .toList(),
        ),
      );
    },
  );

  if (selected == null) return;

  AppLogger.instance.d('Subs period chosen', {
    'title': title,
    'choice': selected.label,
    'productId': selected.package.storeProduct.identifier,
    'price': selected.package.storeProduct.price,
  });

  if (seePlan) {
    final model = SubscriptionPlanModel(
      type: _periodTypeFor(selected.package.storeProduct.subscriptionPeriod),
      planName: title,
      price:
          selected.package.storeProduct.price.toDouble(), // converted to double
      formattedPriceLabel: selected.package.storeProduct.priceString,
    );
    ref.read(selectedSubscriptionNotifier.notifier).state = model;
    Navigator.pushNamed(context, AppRoutes.verificationScreen, arguments: {
      "package": selected.package,
    });
    return;
  }

  ImageButtonDialog(context).show(
    text: AppLocalizations.of(context)!.paymentsWillProcessesAfterThisStep,
    image: R.images.time,
    buttonText: AppLocalizations.of(context)!.confirm,
    onPressed: () async {
      Navigator.pop(context);
      LoadingIndicatorDialog(context).show();
      try {
        AppLogger.instance.d('Subs purchase confirm', {
          'productId': selected.package.storeProduct.identifier,
          'period': selected.package.storeProduct.subscriptionPeriod,
        });
        await ref
            .read(revenueCatProvider.notifier)
            .purchasePackage(selected.package);

        // IMPORTANT: Do not write subscriptionPlan from UI.
        // RevenueCatController.purchasePackage mirrors the purchase CustomerInfo
        // into Firestore and updates userProvider.

        LoadingIndicatorDialog(context).hide();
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
          },
        );
      } on PlatformException catch (e) {
        LoadingIndicatorDialog(context).hide();
        if (e.code == PurchasesErrorCode.purchaseCancelledError.name) return;
        AppLogger.instance.w('Subs purchase cancelledOrError', {
          'code': e.code,
          'message': e.message,
        });
        CustomSnackBar(context).show(
            message:
                AppLocalizations.of(context)!.purchaseFailedPleaseTryAgain);
      } catch (_) {
        LoadingIndicatorDialog(context).hide();
        AppLogger.instance.e('Subs purchase unknown error');
        CustomSnackBar(context).show(
            message:
                AppLocalizations.of(context)!.purchaseFailedPleaseTryAgain);
      }
    },
  );
}

class _Choice {
  final String label;
  final Package package;
  final String priceLabel;
  _Choice(
      {required this.label, required this.package, required this.priceLabel});
}
