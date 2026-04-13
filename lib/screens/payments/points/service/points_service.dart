import 'package:flutter/services.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:chattik/app_data/service/analytics/analytics_integration_helper.dart';
import 'package:chattik/app_data/service/notification_service.dart';
import 'dart:io';

import '../../../auth/service/auth_service.dart';
import '../../../../app_data/service/points/points_ledger_service.dart';
import 'package:chattik/app_data/service/points/admin_config_service.dart';
import 'package:chattik/app_data/service/subscription/subscription_enforcer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PointsService {
  final _authService = AuthService();
  final _functions = FirebaseFunctions.instance;

  Stream<int> getUserPointsStream(String userId) {
    return FirebaseFirestore.instance
        .collection('Users')
        .doc(userId)
        .collection('user_points')
        .doc('balance')
        .snapshots()
        .map((doc) {
      final d = doc.data() ?? const <String, dynamic>{};
      final earned = (d['earned_points'] as num?)?.toInt() ?? 0;
      final purchased = (d['purchased_points'] as num?)?.toInt() ?? 0;
      return earned + purchased;
    });
  }

  Future<void> subtractPoints({
    required int pointsToSubtract,
    required String description,
    required String type,
  }) async {
    throw UnimplementedError(
        'Client-side points writes are disabled; use Cloud Functions flows');
  }

  /// Non-throwing subtract. Returns ok=false with a message on insufficient points
  /// or other recoverable errors. Uses purchased-first spending priority.
  Future<({bool ok, String? message})> trySubtractPoints({
    required int pointsToSubtract,
    required String description,
    required String type,
  }) async {
    return (
      ok: false,
      message:
          'Client-side points writes are disabled; use Cloud Functions flows'
    );
  }

  /// Record points purchase for referral reward tracking
  /// Should be called BEFORE completing the points purchase
  /// Returns: {allowed: true, purchaseEventCreated: boolean}
  /// If purchaseEventCreated is true, referral reward will be triggered
  Future<({bool allowed, bool purchaseEventCreated})> recordPointsPurchase({
    required int pointsAmount,
    required String productId,
  }) async {
    try {
      final user = _authService.getCurrentUser();
      if (user == null) {
        AppLogger.instance.w('recordPointsPurchase: User not authenticated');
        return (allowed: true, purchaseEventCreated: false);
      }

      final platform = Platform.isIOS ? 'ios' : 'android';

      AppLogger.instance.i('Recording points purchase for referral', {
        'userId': user.uid,
        'pointsAmount': pointsAmount,
        'productId': productId,
        'platform': platform,
      });

      final callable = _functions.httpsCallable('recordPointsPurchase');
      final result = await callable.call({
        'userId': user.uid,
        'pointsAmount': pointsAmount,
        'productId': productId,
        'platform': platform,
      });

      final data = result.data as Map<String, dynamic>;
      final allowed = data['allowed'] as bool? ?? true;
      final created = data['purchaseEventCreated'] as bool? ?? false;

      AppLogger.instance.i('Points purchase recorded', {
        'allowed': allowed,
        'purchaseEventCreated': created,
      });

      return (allowed: allowed, purchaseEventCreated: created);
    } catch (e) {
      AppLogger.instance.e('Error recording points purchase', e);
      // Don't fail - still allow purchase to proceed
      return (allowed: true, purchaseEventCreated: false);
    }
  }

  /// Add points to the current user.
  /// If [type] is 'purchased' and [awardOnly] is false, this will first
  /// perform a RevenueCat consumable purchase dynamically, then award points.
  Future<void> addPoints({
    required int pointsToAdd,
    required String description,
    required String type,
    required String planName,
    String from = "system",
    bool awardOnly = false,
    void Function(String msg)? onSuccess,
    void Function(String error)? onFailed,
    WidgetRef? widgetRef,
  }) async {
    final myId = _authService.getCurrentUser()?.uid;

    try {
      if (awardOnly || type.toLowerCase() != 'purchased') {
        onFailed?.call(
            'Client-side points awards are disabled; use Cloud Functions');
        return;
      }

      final offerings = await Purchases.getOfferings();
      final consumablePackages = offerings.all.values
          .expand((o) => o.availablePackages)
          .where((p) => p.storeProduct.subscriptionPeriod == null)
          .toList(growable: false);

      AppLogger.instance.d("Points purchase: searching package", {
        'requestedPoints': pointsToAdd,
        'planName': planName,
        'consumableCount': consumablePackages.length,
      });

      int? extractExactPoints(StoreProduct sp) {
        final candidates = <String?>[
          sp.identifier,
          sp.title,
          sp.description,
        ];
        final found = <int>{};
        for (final raw in candidates) {
          if (raw == null) continue;
          // Split on common separators to isolate numeric tokens
          final parts = raw.split(RegExp(r'[\s\.:_\-/]'));
          for (final part in parts) {
            final numMatch = RegExp(r'^\d{1,4}$').firstMatch(part.trim());
            if (numMatch != null) {
              final val = int.tryParse(numMatch.group(0)!);
              if (val != null) found.add(val);
            }
          }
          // Fallback: also scan inline tokens with boundaries
          for (final m in RegExp(r'(?<!\d)(\d{1,4})(?!\d)').allMatches(raw)) {
            final val = int.tryParse(m.group(1)!);
            if (val != null) found.add(val);
          }
        }
        if (found.contains(pointsToAdd)) return pointsToAdd;
        return null; // no exact match for desired amount
      }

      Package? match;
      for (final pkg in consumablePackages) {
        final sp = pkg.storeProduct;
        final exact = extractExactPoints(sp);
        AppLogger.instance.d('Points product scan', {
          'productId': sp.identifier,
          'price': sp.price,
          'priceString': sp.priceString,
          'matchedExact': exact == pointsToAdd,
        });
        if (exact == pointsToAdd) {
          match = pkg;
          break;
        }
      }

      if (match == null) {
        AppLogger.instance.w('Points product exact match not found', {
          'requestedPoints': pointsToAdd,
        });
        onFailed?.call('No matching points product found');
        return;
      }

      AppLogger.instance.d('Points product purchasing', {
        'productId': match.storeProduct.identifier,
        'points': pointsToAdd,
      });

      await Purchases.purchasePackage(match);

      // Record points purchase for referral reward tracking
      // This should be called BEFORE award() to ensure referral tracking
      // even if the award fails for any reason
      try {
        final recordResult = await recordPointsPurchase(
          pointsAmount: pointsToAdd,
          productId: match.storeProduct.identifier,
        );
        AppLogger.instance.i('Referral reward trigger sent', {
          'purchaseEventCreated': recordResult.purchaseEventCreated,
        });
      } catch (e) {
        AppLogger.instance.w('Failed to record points purchase for referral', {
          'error': e.toString(),
        });
        // Don't fail the purchase if referral tracking fails
      }

      // Track points purchased analytics
      try {
        await AnalyticsIntegrationHelper.trackPointsPurchased(
          userId: myId!,
          amount: match.storeProduct.price,
          currency: 'USD',
          points: pointsToAdd,
        );
      } catch (e) {
        AppLogger.instance
            .w('Failed to track points purchase', {'error': e.toString()});
      }

      // Send in-app notification for points purchase
      try {
        await NotificationService.instance.sendPointsPurchaseNotification(
          recipientUid: myId!,
          priceString: match.storeProduct.priceString,
          productId: match.storeProduct.identifier,
          price: match.storeProduct.price,
          currency: match.storeProduct.currencyCode,
          points: pointsToAdd,
        );
      } catch (e) {
        AppLogger.instance.e('Failed to send points purchase notification: $e');
        // Don't fail the purchase if notification fails
      }

      onSuccess?.call('Purchase successful. Points will be credited shortly.');
    } on PlatformException catch (e) {
      if (e.code == PurchasesErrorCode.purchaseCancelledError.name) {
        onFailed?.call('Purchase cancelled');
      } else {
        AppLogger.instance.e('Points purchase platform error', e);
        onFailed?.call('Error purchasing points');
      }
    } catch (e) {
      AppLogger.instance.e('Points purchase unexpected error', e as Object?);
      onFailed?.call("Error purchasing points");
    }
  }

  Future<void> addPointsToContact({
    required String contactId,
    required int pointsToAdd,
    required String description,
    required String type,
    WidgetRef? widgetRef,
  }) async {
    throw UnimplementedError(
        'Client-side points writes are disabled; use Cloud Functions flows');
  }
}
