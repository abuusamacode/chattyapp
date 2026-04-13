// filepath: lib/app_data/service/subscription/revenuecat_provider.dart
import 'dart:async';
import 'dart:io';

// Removed unused: import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:chattik/screens/payments/points/service/points_service.dart';
import 'package:chattik/app_data/service/analytics/analytics_integration_helper.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/app_data/service/subscription/revenuecat_status.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart'; // Added for debug logging
import 'package:chattik/screens/payments/subscription/model/subscription_model.dart';
import 'package:chattik/app_data/service/subscription/plan_policy.dart';
import 'package:chattik/app_data/service/notification_service.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/payments/subscription/service/subscription_service.dart';
import 'package:chattik/screens/auth/provider/user_provider.dart';
import 'package:chattik/app_data/service/subscription/subscription_enforcer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// RevenueCat integration using Riverpod AsyncNotifier
///
/// References:
/// - Setup & initialize SDK: https://docs.revenuecat.com/docs/flutter
/// - Fetch offerings dynamically: https://docs.revenuecat.com/docs/offerings
/// - CustomerInfo & entitlements: https://docs.revenuecat.com/docs/entitlements
class RevenueCatState {
  final Offerings? offerings;
  final CustomerInfo? customerInfo;
  // List of non-subscription packages (used for consumables like points)
  final List<Package> consumablePackages;

  const RevenueCatState({
    this.offerings,
    this.customerInfo,
    this.consumablePackages = const [],
  });

  RevenueCatState copyWith({
    Offerings? offerings,
    CustomerInfo? customerInfo,
    List<Package>? consumablePackages,
  }) {
    return RevenueCatState(
      offerings: offerings ?? this.offerings,
      customerInfo: customerInfo ?? this.customerInfo,
      consumablePackages: consumablePackages ?? this.consumablePackages,
    );
  }

  List<String> get activeEntitlementIds =>
      customerInfo?.entitlements.active.keys.toList(growable: false) ??
      const [];

  bool get hasActiveSubscription => activeEntitlementIds.isNotEmpty;

  Offering? get currentOffering => offerings?.current;

  // Convenience: all subscription packages across offerings
  List<Package> get subscriptionPackages {
    final allOfferings =
        offerings?.all.values ?? const Iterable<Offering>.empty();
    return allOfferings
        .expand((o) => o.availablePackages)
        .where((p) => p.storeProduct.subscriptionPeriod != null)
        .toList(growable: false);
  }
}

class RevenueCatController extends AsyncNotifier<RevenueCatState> {
  // Helper: structured logging prefix
  static const _logCtx = 'RevenueCat';

  // Track previous customer info to detect entitlement changes
  // (Note: currently stored for future use and consistency; comparison happens via prev/current params)
  // ignore: unused_field
  CustomerInfo? _lastCustomerInfo;

  // CRITICAL FIX: Sync lock to prevent race conditions when multiple sync paths trigger simultaneously
  bool _syncInProgress = false;
  DateTime? _lastSyncTime;
  static const _syncDebounceMs = 2000; // Debounce sync operations by 2 seconds

  // Map ISO8601 period string to a readable type key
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

  String _inferPeriodTypeFromProductId(String productId) {
    final lower = productId.toLowerCase();
    if (lower.contains('annual') ||
        lower.contains('year') ||
        lower.contains('yearly')) {
      return 'annual';
    }
    if (lower.contains('semiannual') || lower.contains('6m')) {
      return 'semiannual';
    }
    if (lower.contains('quarter') ||
        lower.contains('quarterly') ||
        lower.contains('3m')) {
      return 'quarterly';
    }
    if (lower.contains('month') || lower.contains('monthly')) {
      return 'monthly';
    }
    if (lower.contains('week') || lower.contains('weekly')) {
      return 'weekly';
    }
    return 'unknown';
  }

  String _deriveTier(
      {required String entitlementId, required String productId}) {
    final e = entitlementId.toLowerCase();
    final p = productId.toLowerCase();

    if (e.contains('premium') || p.contains('premium')) return 'premium';
    if (e.contains('standard') || p.contains('standard')) return 'standard';
    if (e.contains('freemium') ||
        e.contains('free') ||
        p.contains('freemium') ||
        p.contains('free')) {
      return 'freemium';
    }

    // Unknown entitlement naming: default to standard rather than freemium.
    // IMPORTANT: Never use price==0 heuristics for tier.
    return 'standard';
  }

  /// Build a SubscriptionPlanModel from a specific CustomerInfo snapshot.
  /// This avoids relying on cached provider state and prevents tier from being
  /// inferred via price heuristics.
  SubscriptionPlanModel? _buildPlanFromCustomerInfo(
    CustomerInfo info, {
    Offerings? offerings,
    StoreProduct? fallbackStoreProduct,
  }) {
    final ent = info.entitlements;
    if (ent.active.isEmpty) return null;

    // Select the highest tier entitlement deterministically.
    EntitlementInfo? selected;
    var selectedPriority = -1;
    const tierPriorities = {
      'premium': 3,
      'standard': 2,
      'freemium': 1,
    };

    for (final entitlement in ent.active.values) {
      final tier = _deriveTier(
        entitlementId: entitlement.identifier,
        productId: entitlement.productIdentifier,
      );
      final prio = tierPriorities[tier] ?? 0;
      if (prio > selectedPriority) {
        selectedPriority = prio;
        selected = entitlement;
      }
    }

    selected ??= ent.active.values.first;
    final productId = selected.productIdentifier;
    final derivedTier = _deriveTier(
      entitlementId: selected.identifier,
      productId: productId,
    );

    // Best-effort StoreProduct resolution (for price/title/period).
    StoreProduct? resolvedStoreProduct;
    try {
      final allOfferings =
          offerings?.all.values ?? state.valueOrNull?.offerings?.all.values;
      if (allOfferings != null) {
        for (final off in allOfferings) {
          for (final pkg in off.availablePackages) {
            if (pkg.storeProduct.identifier == productId) {
              resolvedStoreProduct = pkg.storeProduct;
              break;
            }
          }
          if (resolvedStoreProduct != null) break;
        }
      }
    } catch (_) {
      // ignore; fallback below
    }

    final sp = resolvedStoreProduct ??
        ((fallbackStoreProduct?.identifier == productId)
            ? fallbackStoreProduct
            : null);

    var type = _periodTypeFor(sp?.subscriptionPeriod);
    if (type == 'unknown') {
      type = _inferPeriodTypeFromProductId(productId);
    }

    DateTime? expirationAt;
    try {
      if (selected.expirationDate != null) {
        expirationAt = DateTime.parse(selected.expirationDate!);
      }
    } catch (_) {
      expirationAt = null;
    }

    final plan = SubscriptionPlanModel(
      type: type,
      planName: sp?.title ?? derivedTier,
      price: (sp?.price ?? 0).toDouble(),
      formattedPriceLabel: sp?.priceString,
      createdAt: DateTime.now(),
      tier: derivedTier,
      revenueCatProductId: productId,
      revenueCatEntitlementId: selected.identifier,
      entitlementIds: info.entitlements.active.keys.toList(growable: false),
      expirationAt: expirationAt,
      isActive: true,
    );

    return PlanPolicy.applyDefaults(plan);
  }

  @override
  Future<RevenueCatState> build() async {
    AppLogger.instance.d('$_logCtx build() invoked (initial load)');
    // Ensure the native RevenueCat SDK has been configured by startup
    // sequence. Many widgets may access this provider early (e.g. on
    // splash/navigation) so wait a short time for the deferred init
    // task in `main.dart` to finish. If it doesn't finish within the
    // timeout, return a safe empty state to avoid crashing native SDK.
    if (!revenueCatConfigured) {
      AppLogger.instance.d('$_logCtx waiting for RevenueCat configuration');
      try {
        await revenueCatConfiguredFuture.timeout(const Duration(seconds: 5));
      } catch (_) {
        AppLogger.instance.w(
            '$_logCtx RevenueCat configuration timed out; returning empty state');
        return const RevenueCatState();
      }
    }

    return await _safeLoadState(trigger: 'build');
  }

  Future<RevenueCatState> _safeLoadState({required String trigger}) async {
    try {
      final state = await _loadState();
      AppLogger.instance.d('$_logCtx state loaded', {
        'trigger': trigger,
        'hasOfferings': state.offerings != null,
        'activeEntitlements': state.activeEntitlementIds,
        'consumableCount': state.consumablePackages.length,
        'subscriptionPackageCount': state.subscriptionPackages.length,
      });
      return state;
    } catch (e, st) {
      AppLogger.instance
          .e('$_logCtx failed to load state (trigger=$trigger)', e, st);
      rethrow;
    }
  }

  Future<RevenueCatState> _loadState() async {
    final offerings = await Purchases.getOfferings();
    _logOfferings(offerings);
    final info = await Purchases.getCustomerInfo();
    _logCustomerInfo(info, source: 'initial/loadState');
    final consumables = _extractConsumablePackages(offerings);
    return RevenueCatState(
      offerings: offerings,
      customerInfo: info,
      consumablePackages: consumables,
    );
  }

  void _logOfferings(Offerings offerings) {
    final all = offerings.all;
    AppLogger.instance.d('$_logCtx offerings fetched', {
      'current': offerings.current?.identifier,
      'offeringKeys': all.keys.toList(),
      'totalOfferings': all.length,
    });
    for (final entry in all.entries) {
      final offering = entry.value;
      final pkgs = offering.availablePackages;
      AppLogger.instance.d('$_logCtx offering detail', {
        'offeringId': offering.identifier,
        'packageCount': pkgs.length,
      });
      for (final pkg in pkgs) {
        final sp = pkg.storeProduct;
        AppLogger.instance.d('$_logCtx package', {
          'offeringId': offering.identifier,
          'identifier': sp.identifier,
          'descriptionLen': sp.description.length,
          'price': sp.price,
          'priceString': sp.priceString,
          'currencyCode': sp.currencyCode,
          'subscriptionPeriod': sp.subscriptionPeriod,
          'isSubscription': sp.subscriptionPeriod != null,
        });
      }
    }
  }

  void _logCustomerInfo(CustomerInfo info, {required String source}) {
    AppLogger.instance.d('$_logCtx customer info', {
      'source': source,
      'activeEntitlements': info.entitlements.active.keys.toList(),
      'allEntitlements': info.entitlements.all.keys.toList(),
      'originalAppUserId': info.originalAppUserId,
      'managementURLPresent': info.managementURL != null,
    });
  }

  /// Compare previous and current CustomerInfo to detect subscription lifecycle
  /// changes and emit analytics events accordingly.
  /// Also detects if entitlements changed and syncs subscription limits from RevenueCat.
  Future<void> _processCustomerInfoUpdate(
      CustomerInfo? previous, CustomerInfo? current) async {
    try {
      final prevActive =
          previous?.entitlements.active.keys.toSet() ?? <String>{};
      final currActive =
          current?.entitlements.active.keys.toSet() ?? <String>{};

      // CRITICAL FIX: Detect if entitlements changed and sync limits
      // When RevenueCat SDK detects a product change (e.g., via store receipt),
      // we need to sync the new limits to Firestore and userProvider.
      // This ensures the subscription enforcer gets updated immediately.
      if (prevActive != currActive) {
        await _syncSubscriptionOnEntitlementChange(current);
      }

      // Started: in curr but not in prev
      final started = currActive.difference(prevActive);
      for (final entId in started) {
        final ent = current?.entitlements.active[entId];
        try {
          final planId = ent?.productIdentifier ?? entId;
          final duration = _guessDurationFromEntitlement(ent);
          final sp = await _lookupStoreProduct(planId);
          final price = (sp?.price ?? 0).toDouble();
          final currency = sp?.currencyCode ?? 'USD';
          await AnalyticsIntegrationHelper.trackSubscriptionStarted(
            planId: planId,
            durationMonths: duration,
            amount: price,
            currency: currency,
          );
        } catch (e) {
          AppLogger.instance.w('Failed to track subscription started: $e');
        }
      }

      // Canceled: in prev but not in curr
      final canceled = prevActive.difference(currActive);
      for (final entId in canceled) {
        try {
          await AnalyticsIntegrationHelper.trackSubscriptionCanceled(
            planId: entId,
            reason: 'entitlement_removed',
            cancellationMethod: 'store_or_user_action',
          );
        } catch (e) {
          AppLogger.instance.w('Failed to track subscription canceled: $e');
        }
      }

      // Renewed: present in both but expiration or period has advanced — best-effort: log renewed when purchase occurs elsewhere
      // Note: RevenueCat notifies renewals via customerInfo updates; deep diffing of expirationDates requires parsing EntitlementInfo.expirationDate.
      // For now, log renewals when we observe the same entitlement but with a later expirationDate than previous.
      for (final entId in currActive.intersection(prevActive)) {
        final prevEnt = previous?.entitlements.active[entId];
        final currEnt = current?.entitlements.active[entId];
        final prevExpStr = prevEnt?.expirationDate;
        final currExpStr = currEnt?.expirationDate;
        DateTime? prevExp;
        DateTime? currExp;
        try {
          if (prevExpStr != null) prevExp = DateTime.parse(prevExpStr);
        } catch (_) {}
        try {
          if (currExpStr != null) currExp = DateTime.parse(currExpStr);
        } catch (_) {}
        if (prevExp != null && currExp != null && currExp.isAfter(prevExp)) {
          try {
            final planId = currEnt?.productIdentifier ?? entId;
            final duration = _guessDurationFromEntitlement(currEnt);
            final sp = await _lookupStoreProduct(planId);
            final amount = (sp?.price ?? 0).toDouble();
            final currency = sp?.currencyCode ?? 'USD';
            await AnalyticsIntegrationHelper.trackSubscriptionRenewed(
              planId: planId,
              durationMonths: duration,
              amount: amount,
              currency: currency,
            );
          } catch (e) {
            AppLogger.instance.w('Failed to track subscription renewed: $e');
          }
        }
      }
    } catch (e) {
      AppLogger.instance.w('Error processing customer info delta: $e');
    }
  }

  /// Sync subscription limits when entitlements change (e.g., user upgrades/downgrades via store).
  /// This is called when RevenueCat SDK detects a product change while app is in foreground.
  /// It ensures Firestore and userProvider are updated with new limits immediately.
  Future<void> _syncSubscriptionOnEntitlementChange(CustomerInfo? info) async {
    // CRITICAL FIX: Prevent race conditions with sync lock and debouncing
    if (_syncInProgress) {
      AppLogger.instance.d(
        '💰 [SUBSCRIPTION_SYNC] Sync already in progress, skipping duplicate call',
      );
      return;
    }

    // Debounce rapid sync calls (e.g., multiple listener triggers)
    final now = DateTime.now();
    if (_lastSyncTime != null) {
      final timeSinceLastSync = now.difference(_lastSyncTime!);
      if (timeSinceLastSync.inMilliseconds < _syncDebounceMs) {
        AppLogger.instance.d(
          '💰 [SUBSCRIPTION_SYNC] Debouncing sync call (${timeSinceLastSync.inMilliseconds}ms since last sync)',
        );
        return;
      }
    }

    _syncInProgress = true;
    _lastSyncTime = now;

    try {
      AppLogger.instance.i(
        '💰 [SUBSCRIPTION_SYNC] Entitlements changed detected. Syncing subscription limits from RevenueCat...',
      );
      AppLogger.instance.d(
          '💰 [SUBSCRIPTION_SYNC] Active entitlements: ${info?.entitlements.active.keys.toList() ?? []}');

      if (info == null) return;

      // Prefer the CustomerInfo snapshot we were given (avoids stale provider state).
      final plan = _buildPlanFromCustomerInfo(
        info,
        offerings: state.valueOrNull?.offerings,
      );
      if (plan == null) {
        AppLogger.instance.i(
          '$_logCtx No active entitlements in CustomerInfo; downgrading to freemium.',
        );

        // Build a normalized freemium plan to mirror downgrade locally.
        // Reconfirm with a fresh CustomerInfo to avoid transient gaps.
        CustomerInfo freshInfo;
        try {
          freshInfo = await Purchases.getCustomerInfo();
        } catch (_) {
          freshInfo = info; // fallback to provided snapshot
        }

        DateTime? expirationAt;
        try {
          final active = freshInfo.entitlements.active.values.toList();
          if (active.isNotEmpty) {
            // Entitlements reappeared; skip downgrade.
            AppLogger.instance.i(
                '$_logCtx Entitlements present after refetch; skipping downgrade');
            return;
          }
          // Try to use expiration from any entitlement in all map
          final anyEnt = freshInfo.entitlements.all.values.toList();
          for (final ent in anyEnt) {
            if (ent.expirationDate != null) {
              expirationAt = DateTime.tryParse(ent.expirationDate!);
              if (expirationAt != null) break;
            }
          }
        } catch (_) {
          // ignore; fall back to now
        }

        final freemium = PlanPolicy.applyDefaults(
          SubscriptionPlanModel(
            type: 'freemium',
            planName: 'Freemium',
            price: 0,
            formattedPriceLabel: '0',
            createdAt: DateTime.now(),
            tier: PlanPolicy.tierFreemium,
            isActive: true,
            revenueCatProductId: 'freemium',
            revenueCatEntitlementId: 'freemium',
            expirationAt: null,
            isCanceled: false,
            cancelReason: null,
            store: 'none',
            environment: 'production',
          ),
        );

        try {
          final user = AuthService().getCurrentUser();
          if (user != null) {
            await FirebaseFirestore.instance
                .collection('Users')
                .doc(user.uid)
                .set(
              {
                // Freemium is allowed access; set status true since freemium is a valid subscription tier
                'subscriptionStatus': true,
                'subscriptionPlan': {
                  'planName': freemium.planName,
                  'type': freemium.type,
                  'tier': freemium.tier,
                  'price': freemium.price,
                  'formattedPriceLabel': freemium.formattedPriceLabel,
                  'createdAt': Timestamp.now(),
                  'isActive': true,
                  'revenueCatProductId': freemium.revenueCatProductId,
                  'revenueCatEntitlementId': freemium.revenueCatEntitlementId,
                  'expirationAt': null,
                  'isCanceled': false,
                  'cancelReason': null,
                  'store': freemium.store,
                  'environment': freemium.environment,
                },
                'subscriptionLastSyncedAt': FieldValue.serverTimestamp(),
              },
              SetOptions(merge: true),
            );
          }
        } catch (e) {
          AppLogger.instance.w(
              '$_logCtx Failed to write freemium downgrade to Firestore: $e');
        }

        try {
          ref.read(userProvider.notifier).updateSubscription(
                subscriptionStatus: true,
                subscriptionPlan: freemium,
              );
          // CRITICAL FIX: Invalidate subscriptionEnforcerProvider to ensure it picks up changes
          ref.invalidate(subscriptionEnforcerProvider);
          AppLogger.instance.d(
              '$_logCtx Invalidated subscriptionEnforcerProvider after freemium downgrade');
        } catch (e) {
          AppLogger.instance.w('$_logCtx Failed to update UserProvider: $e');
        }

        // Emit analytics for expiry/downgrade
        try {
          await AnalyticsIntegrationHelper.trackSubscriptionCanceled(
            planId: 'freemium',
            reason: 'subscription_expired',
            cancellationMethod: 'automatic_downgrade_client',
          );
        } catch (e) {
          AppLogger.instance.w(
              '$_logCtx Failed to track subscription expiration analytics: $e');
        }

        AppLogger.instance.i(
          '$_logCtx Freemium downgrade completed after entitlement removal',
        );
        return;
      }

      await SubscriptionService().saveSubscriptionData(
        subscriptionPlan: plan,
        onSuccess: () {
          AppLogger.instance
              .i('$_logCtx Subscription saved to Firestore from RevenueCat');
        },
        onFailed: (error) {
          AppLogger.instance.w('$_logCtx Failed to save to Firestore: $error');
        },
      );

      // Update userProvider to trigger enforcer update
      try {
        ref.read(userProvider.notifier).updateSubscription(
              subscriptionStatus: true,
              subscriptionPlan: plan,
            );
        // CRITICAL FIX: Invalidate subscriptionEnforcerProvider to ensure it picks up changes
        ref.invalidate(subscriptionEnforcerProvider);
        AppLogger.instance.d(
            '$_logCtx Invalidated subscriptionEnforcerProvider after subscription sync');
      } catch (e) {
        AppLogger.instance.w('$_logCtx Failed to update UserProvider: $e');
      }

      AppLogger.instance.i(
        '$_logCtx Subscription synced successfully after entitlement change',
      );
    } catch (e) {
      AppLogger.instance.e(
        '$_logCtx Failed to sync subscription after entitlement change: $e',
      );

      // Don't rethrow - let app continue. User will sync on next login.
      // This ensures the fix doesn't break the app if sync fails.
    } finally {
      _syncInProgress = false;
    }
  }

  /// Heuristic to guess a duration (months) based on EntitlementInfo or product id
  int _guessDurationFromEntitlement(EntitlementInfo? ent) {
    final prodId = ent?.productIdentifier ?? '';
    final lower = prodId.toLowerCase();
    if (lower.contains('annual') || lower.contains('year')) return 12;
    if (lower.contains('monthly') || lower.contains('month')) return 1;
    if (lower.contains('weekly') || lower.contains('week')) return 0;
    if (lower.contains('quarter') || lower.contains('3m')) return 3;
    return 1; // default
  }

  /// Find a StoreProduct matching the productIdentifier across current offerings.
  /// Returns null if not found.
  Future<StoreProduct?> _lookupStoreProduct(String productIdentifier) async {
    try {
      // Guard against calling Purchases SDK before configuration
      if (!revenueCatConfigured) return null;

      final rcState = state.valueOrNull;
      Offerings? offerings = rcState?.offerings;
      offerings ??= await Purchases.getOfferings();
      for (final off in offerings.all.values) {
        for (final pkg in off.availablePackages) {
          if (pkg.storeProduct.identifier == productIdentifier) {
            return pkg.storeProduct;
          }
        }
      }
      return null;
    } catch (e) {
      AppLogger.instance
          .w('Failed to lookup StoreProduct for $productIdentifier: $e');
      return null;
    }
  }

  List<Package> _extractConsumablePackages(Offerings offerings) {
    // Heuristic: non-subscription products have null subscriptionPeriod
    final allOfferings = offerings.all.values;
    final result = allOfferings
        .expand((o) => o.availablePackages)
        .where((p) => p.storeProduct.subscriptionPeriod == null)
        .toList(growable: false);
    AppLogger.instance.d('$_logCtx extracted consumables', {
      'count': result.length,
      'ids': result.map((p) => p.storeProduct.identifier).toList(),
    });
    return result;
  }

  Future<void> refresh() async {
    AppLogger.instance.d('$_logCtx refresh() requested');

    // Guard against calling RevenueCat before the SDK is configured (cold start race)
    if (!revenueCatConfigured) {
      try {
        await revenueCatConfiguredFuture.timeout(const Duration(seconds: 5));
      } catch (_) {
        AppLogger.instance
            .w('$_logCtx refresh skipped: RevenueCat not configured yet');
        return;
      }
    }

    final prevInfo = state.valueOrNull?.customerInfo;
    state = const AsyncLoading();
    final guarded = await AsyncValue.guard(
        () async => await _safeLoadState(trigger: 'refresh'));
    state = guarded;
    try {
      await _processCustomerInfoUpdate(
          prevInfo, state.valueOrNull?.customerInfo);
      // Store current info for next entitlement change detection
      _lastCustomerInfo = state.valueOrNull?.customerInfo;
    } catch (e) {
      AppLogger.instance
          .w('Failed to process customer info delta on refresh: $e');
    }
  }

  /// CRITICAL FIX: Process CustomerInfo update directly from RevenueCat listener
  /// This method is called when RevenueCat SDK provides CustomerInfo via listener
  /// instead of fetching it again, which prevents race conditions and ensures
  /// immediate subscription updates.
  Future<void> processCustomerInfoUpdate(CustomerInfo customerInfo) async {
    AppLogger.instance.d(
        '💰 [SUBSCRIPTION_SYNC] processCustomerInfoUpdate() called directly from listener');
    AppLogger.instance.d(
        '💰 [SUBSCRIPTION_SYNC] Active entitlements: ${customerInfo.entitlements.active.keys.toList()}');

    try {
      final prevInfo = state.valueOrNull?.customerInfo ?? _lastCustomerInfo;
      final prevActive =
          prevInfo?.entitlements.active.keys.toSet() ?? <String>{};
      final currActive = customerInfo.entitlements.active.keys.toSet();

      AppLogger.instance
          .d('💰 [SUBSCRIPTION_SYNC] Previous entitlements: $prevActive');
      AppLogger.instance
          .d('💰 [SUBSCRIPTION_SYNC] Current entitlements: $currActive');

      // Update state with the provided CustomerInfo
      state = AsyncValue.data(RevenueCatState(
        customerInfo: customerInfo,
        offerings: state.valueOrNull?.offerings,
      ));

      // Process the update to detect changes and sync to Firestore
      await _processCustomerInfoUpdate(prevInfo, customerInfo);

      // Store current info for next entitlement change detection
      _lastCustomerInfo = customerInfo;

      AppLogger.instance.d(
          '💰 [SUBSCRIPTION_SYNC] Successfully processed CustomerInfo update from listener');
    } catch (e) {
      AppLogger.instance.e(
          '💰 [SUBSCRIPTION_SYNC] Failed to process CustomerInfo update: $e');
      // Fallback to refresh if direct processing fails
      await refresh();
    }
  }

  /// Purchase a subscription package and update state.
  /// Docs: https://docs.revenuecat.com/docs/offerings#purchase-a-package
  Future<CustomerInfo> purchasePackage(Package package) async {
    final sp = package.storeProduct;
    AppLogger.instance.d('$_logCtx purchase attempt', {
      'productId': sp.identifier,
      'price': sp.price,
      'priceString': sp.priceString,
      'subscriptionPeriod': sp.subscriptionPeriod,
    });
    try {
      final result = await Purchases.purchasePackage(package);
      final info = result.customerInfo;
      _logCustomerInfo(info, source: 'purchasePackage');

      // Track payment success analytics
      try {
        await AnalyticsIntegrationHelper.trackPaymentSuccess(
          amount: sp.price,
          currency: sp.currencyCode,
          paymentMethod: 'revenuecat',
          transactionId: sp.identifier,
        );
      } catch (e) {
        AppLogger.instance.e('Failed to track payment success: $e');
      }

      // Send in-app notification for subscription purchase success
      try {
        final user = AuthService().getCurrentUser();
        if (user != null) {
          await NotificationService.instance
              .sendSubscriptionPurchaseNotification(
            recipientUid: user.uid,
            priceString: sp.priceString,
            productId: sp.identifier,
            price: sp.price,
            currency: sp.currencyCode,
          );
        }
      } catch (e) {
        AppLogger.instance.e('Failed to send subscription notification: $e');
        // Don't fail the purchase if notification fails
      }

      // Update only customer info and process deltas
      final prevInfo = state.valueOrNull?.customerInfo;
      state = await AsyncValue.guard(() async {
        final current = state.valueOrNull ?? const RevenueCatState();
        return current.copyWith(customerInfo: info);
      });
      try {
        await _processCustomerInfoUpdate(
            prevInfo, state.valueOrNull?.customerInfo);
        // Store current info for next entitlement change detection
        _lastCustomerInfo = state.valueOrNull?.customerInfo;
      } catch (e) {
        AppLogger.instance
            .w('Failed to process customer info delta after purchase: $e');
      }

      // Single source-of-truth write: mirror RevenueCat purchase result into Firestore.
      // IMPORTANT: do NOT let UI flows overwrite subscriptionPlan with ad-hoc models.
      final mirrored = _buildPlanFromCustomerInfo(
        info,
        offerings: state.valueOrNull?.offerings,
        fallbackStoreProduct: sp,
      );
      if (mirrored != null) {
        await SubscriptionService().saveSubscriptionData(
          subscriptionPlan: mirrored,
          onSuccess: () {
            AppLogger.instance
                .i('$_logCtx Firestore mirrored from purchase CustomerInfo');
          },
          onFailed: (error) {
            AppLogger.instance
                .w('$_logCtx Firestore mirror from purchase failed: $error');
          },
        );
        try {
          ref.read(userProvider.notifier).updateSubscription(
                subscriptionStatus: true,
                subscriptionPlan: mirrored,
              );
        } catch (e) {
          AppLogger.instance
              .w('$_logCtx Failed to update UserProvider after purchase: $e');
        }
      } else {
        AppLogger.instance.w(
          '$_logCtx Purchase returned CustomerInfo with no active entitlements; skipping Firestore mirror',
          {
            'activeEntitlements': info.entitlements.active.keys.toList(),
            'productId': sp.identifier,
          },
        );
      }
      return info;
    } on PlatformException catch (e, st) {
      // Track payment failure analytics
      try {
        await AnalyticsIntegrationHelper.trackPaymentFailed(
          amount: sp.price,
          currency: sp.currencyCode,
          paymentMethod: 'revenuecat',
          errorCode: e.code,
          errorMessage: e.message,
        );
      } catch (analyticsError) {
        AppLogger.instance
            .e('Failed to track payment failure: $analyticsError');
      }

      AppLogger.instance.e('$_logCtx purchase error code=${e.code}', e, st, {
        'message': e.message,
        'details': e.details,
      });
      rethrow;
    }
  }

  /// Purchase a consumable package (e.g., points) and award points in-app.
  /// After successful purchase, increments the user's points and writes history.
  Future<void> purchaseConsumablePackage(Package package) async {
    final sp = package.storeProduct;
    AppLogger.instance.d('$_logCtx consumable purchase attempt', {
      'productId': sp.identifier,
      'price': sp.price,
      'priceString': sp.priceString,
    });
    try {
      final _ = await Purchases.purchasePackage(package);
      final points = _parsePointsFromStoreProduct(sp) ?? 0;

      // Track payment success analytics for consumable
      try {
        await AnalyticsIntegrationHelper.trackPaymentSuccess(
          amount: sp.price,
          currency: sp.currencyCode,
          paymentMethod: 'revenuecat_consumable',
          transactionId: sp.identifier,
        );
      } catch (e) {
        AppLogger.instance.e('Failed to track consumable payment success: $e');
      }

      AppLogger.instance.d('$_logCtx consumable purchased', {
        'productId': sp.identifier,
        'parsedPoints': points,
      });
      if (points <= 0) {
        AppLogger.instance
            .w('$_logCtx no points inferred from product; skipping award', {
          'productId': sp.identifier,
        });
        await refresh();
        return;
      }

      // Send in-app notification for points purchase success
      try {
        final user = AuthService().getCurrentUser();
        if (user != null) {
          await NotificationService.instance.sendPointsPurchaseNotification(
            recipientUid: user.uid,
            priceString: sp.priceString,
            productId: sp.identifier,
            price: sp.price,
            currency: sp.currencyCode,
            points: points,
          );
        }
      } catch (e) {
        AppLogger.instance.e('Failed to send points purchase notification: $e');
        // Don't fail the purchase if notification fails
      }

      await PointsService().addPoints(
        pointsToAdd: points,
        description: 'Purchased ${sp.title}',
        type: 'purchased',
        awardOnly: true,
        planName: sp.title,
      );
      AppLogger.instance.d('$_logCtx points awarded', {
        'productId': sp.identifier,
        'points': points,
      });
      await refresh();
    } on PlatformException catch (e, st) {
      // Track consumable payment failure analytics
      try {
        await AnalyticsIntegrationHelper.trackPaymentFailed(
          amount: sp.price,
          currency: sp.currencyCode,
          paymentMethod: 'revenuecat_consumable',
          errorCode: e.code,
          errorMessage: e.message,
        );
      } catch (analyticsError) {
        AppLogger.instance
            .e('Failed to track consumable payment failure: $analyticsError');
      }

      AppLogger.instance
          .e('$_logCtx consumable purchase error code=${e.code}', e, st, {
        'message': e.message,
        'details': e.details,
      });
      rethrow;
    }
  }

  /// Restore purchases and update state.
  /// Docs: https://docs.revenuecat.com/docs/restoring-purchases
  Future<CustomerInfo> restorePurchases() async {
    AppLogger.instance.d('$_logCtx restorePurchases() invoked');
    final info = await Purchases.restorePurchases();
    _logCustomerInfo(info, source: 'restorePurchases');
    final prevInfo = state.valueOrNull?.customerInfo;
    state = await AsyncValue.guard(() async {
      final current = state.valueOrNull ?? const RevenueCatState();
      return current.copyWith(customerInfo: info);
    });
    try {
      await _processCustomerInfoUpdate(
          prevInfo, state.valueOrNull?.customerInfo);
    } catch (e) {
      AppLogger.instance
          .w('Failed to process customer info delta after restore: $e');
    }
    return info;
  }

  /// Helper: infer points amount from StoreProduct identifier or title.
  int? _parsePointsFromStoreProduct(StoreProduct product) {
    final candidates = <String?>[
      product.identifier,
      product.title,
      product.description,
    ];
    for (final s in candidates) {
      if (s == null) continue;
      final match = RegExp(r'(\d{1,4})').firstMatch(s);
      if (match != null) {
        final val = int.tryParse(match.group(1)!);
        if (val != null) {
          AppLogger.instance.d('$_logCtx parse points candidate', {
            'sourceStringLength': s.length,
            'value': val,
            'productId': product.identifier,
          });
          return val;
        }
      }
    }
    AppLogger.instance.w('$_logCtx unable to parse points from product', {
      'productId': product.identifier,
    });
    return null;
  }

  /// Public getter for active entitlements
  List<String> getActiveEntitlements() {
    return state.valueOrNull?.activeEntitlementIds ?? const [];
  }

  /// Public getter for consumable packages
  List<Package> getConsumablePackages() {
    return state.valueOrNull?.consumablePackages ?? const [];
  }

  /// Public getter for subscription packages (flattened)
  List<Package> getSubscriptionPackages() {
    return state.valueOrNull?.subscriptionPackages ?? const [];
  }

  /// Get current active subscription plan of user.
  /// Returns null if no active subscription.
  EntitlementInfo? get currentSubscriptionPlan {
    final entitlements = state.valueOrNull?.customerInfo?.entitlements;
    if (entitlements == null || entitlements.active.isEmpty) {
      return null;
    }

    // Prioritize premium if available
    if (entitlements.active.containsKey('premium')) {
      return entitlements.active['premium'];
    }

    if (entitlements.active.containsKey('standard')) {
      return entitlements.active['standard'];
    }

    // Fallback to first active entitlement if new ones are added later
    return entitlements.active.values.first;
  }

  /// Open the native subscription management UI (cancellation / upgrade / downgrade).
  /// Official RevenueCat docs recommend using CustomerInfo.managementURL when available.
  /// Fallbacks: Play Store subscriptions page (Android) and App Store subscriptions (iOS).
  Future<bool> openManageSubscriptions() async {
    AppLogger.instance.d('$_logCtx openManageSubscriptions invoked');

    // Guard against calling before RevenueCat is configured
    if (!revenueCatConfigured) {
      AppLogger.instance
          .w('$_logCtx openManageSubscriptions: RevenueCat not configured');
      // Fall back to platform-specific subscription management URLs
      if (Platform.isAndroid) {
        return await launchUrl(
            Uri.parse('https://play.google.com/store/account/subscriptions'),
            mode: LaunchMode.externalApplication);
      } else {
        return await launchUrl(
            Uri.parse('https://apps.apple.com/account/subscriptions'),
            mode: LaunchMode.externalApplication);
      }
    }

    try {
      final info = await Purchases.getCustomerInfo();
      _logCustomerInfo(info, source: 'openManageSubscriptions');
      final uri = info.managementURL;
      if (uri != null) {
        AppLogger.instance.d('$_logCtx launching managementURL', {
          'url': uri.toString(),
        });

        final ok = await launchUrl(Uri.parse(uri),
            mode: LaunchMode.externalApplication);
        return ok;
      }
      // Fallbacks
      final pkg = await PackageInfo.fromPlatform();
      final activeEntitlement = info.entitlements.active.values.isNotEmpty
          ? info.entitlements.active.values.first
          : null;
      final productId = activeEntitlement?.productIdentifier;

      if (Platform.isAndroid) {
        // Construct Play Store URL (SKU & package optional)
        final playUrl =
            Uri.parse('https://play.google.com/store/account/subscriptions');
        AppLogger.instance.d('$_logCtx launching Android fallback', {
          'url': playUrl.toString(),
          'productId': productId,
          'packageName': pkg.packageName,
        });
        return await launchUrl(playUrl, mode: LaunchMode.externalApplication);
      } else {
        final appStoreUrl =
            Uri.parse('https://apps.apple.com/account/subscriptions');
        AppLogger.instance.d('$_logCtx launching iOS fallback', {
          'url': appStoreUrl.toString(),
          'productId': productId,
        });
        return await launchUrl(appStoreUrl,
            mode: LaunchMode.externalApplication);
      }
    } catch (e, st) {
      AppLogger.instance.e('$_logCtx openManageSubscriptions error', e, st);
      return false;
    }
  }

  /// Build a normalized SubscriptionPlanModel from the currently active entitlement.
  /// Returns null if there is no active subscription.
  /// Enhanced with tier priority - selects highest tier when multiple entitlements are active.
  Future<SubscriptionPlanModel?> buildCurrentPlanModel() async {
    try {
      // Ensure RevenueCat is configured before making SDK calls
      if (!revenueCatConfigured) {
        AppLogger.instance.d(
            '$_logCtx buildCurrentPlanModel: waiting for RevenueCat configuration');
        try {
          await revenueCatConfiguredFuture.timeout(const Duration(seconds: 5));
        } catch (_) {
          AppLogger.instance.w(
              '$_logCtx buildCurrentPlanModel: RevenueCat not configured, returning null');
          return null;
        }
      }

      // Always build from a fresh CustomerInfo snapshot.
      // (RevenueCat only updates customer info on outbound requests.)
      final rcState = await _loadState();
      final info = rcState.customerInfo;
      if (info == null) return null;

      final plan = _buildPlanFromCustomerInfo(
        info,
        offerings: rcState.offerings,
      );
      if (plan == null) return null;

      AppLogger.instance.d('$_logCtx normalized plan from CustomerInfo', {
        'activeEntitlements': info.entitlements.active.keys.toList(),
        'planName': plan.planName,
        'type': plan.type,
        'tier': plan.tier,
        'price': plan.price,
      });
      return plan;
    } catch (e, st) {
      AppLogger.instance.e('$_logCtx buildCurrentPlanModel error', e, st);
      return null;
    }
  }
}

final revenueCatProvider =
    AsyncNotifierProvider<RevenueCatController, RevenueCatState>(
  () => RevenueCatController(),
);
