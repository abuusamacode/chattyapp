import 'package:chattik/core/logging/app_logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Map<String, dynamic> _compact(Map<String, dynamic> source) {
  source.removeWhere((key, value) => value == null);
  return source;
}

Map<String, dynamic> _freemiumPlan(String currency, FieldValue now) => {
      'id': 'freemium',
      'tier': 'freemium',
      'displayName': 'Basic',
      'order': 0,
      'isActive': true,
      'featureHighlights': [
        'No ads or data selling',
        'Unlimited encrypted messaging',
        '150 total call minutes (50 video)',
        '5 GB storage & downloads, 50 MB/file',
        'Use on 1 device',
        'Earn up to \$100/month, withdraw \$50 (3x)'
      ],
      'limits': _compact({
        'totalCallMinutesPerMonth': 150,
        'videoCallMinutesPerMonth': 50,
        'storageQuotaMB': 5120,
        'monthlyDownloadQuotaMB': 5120,
        'maxFileSizeMB': 50,
        'devicesAllowed': 1,
        'monthlyReferralLimit': 50,
        'monthlyEarningsCapUSD': 100.0,
        'withdrawalPolicy': {
          'maxAmountUSD': 50.0,
          'maxFrequencyPerMonth': 3,
          'minPoints': 100,
        },
      }),
      'capabilities': {
        'noAds': true,
        'noDataSelling': true,
        'minimalDataCollection': true,
        'dataOwnershipCompliance': true,
        'encryptedMessaging': true,
        'groupMessaging': true,
        'customContactLists': true,
        'contestAccessLevel': 'daily_low',
        'gifts': {
          'canSend': false,
          'canReceive': true,
          'level': 'receive_only',
        },
        'customizationLevel': 'none',
        'supportLevel': 'standard',
        'earlyAccess': false,
      },
      'variants': [
        {
          'id': 'freemium_monthly',
          'billingCycle': 'monthly',
          'price': 0.0,
          'currency': currency,
          'validityDays': 30,
          'isActive': true,
        },
      ],
      'updatedAt': now,
    };

Map<String, dynamic> _standardPlan(String currency, FieldValue now) => {
      'id': 'standard',
      'tier': 'standard',
      'displayName': 'Standard',
      'order': 1,
      'isActive': true,
      'featureHighlights': [
        'All Basic perks plus premium performance',
        '2,500 total call minutes (500 video)',
        '50 GB storage & downloads, 200 MB/file',
        'Use on 2 devices',
        'Earn up to \$2,000/month, withdraw \$500 (10x)'
      ],
      'limits': _compact({
        'totalCallMinutesPerMonth': 2500,
        'videoCallMinutesPerMonth': 500,
        'storageQuotaMB': 51200,
        'monthlyDownloadQuotaMB': 51200,
        'maxFileSizeMB': 200,
        'devicesAllowed': 2,
        'monthlyReferralLimit': 100,
        'monthlyEarningsCapUSD': 2000.0,
        'withdrawalPolicy': {
          'maxAmountUSD': 500.0,
          'maxFrequencyPerMonth': 10,
          'minPoints': 100,
        },
      }),
      'capabilities': {
        'noAds': true,
        'noDataSelling': true,
        'minimalDataCollection': true,
        'dataOwnershipCompliance': true,
        'encryptedMessaging': true,
        'groupMessaging': true,
        'customContactLists': true,
        'contestAccessLevel': 'daily_weekly',
        'gifts': {
          'canSend': true,
          'canReceive': true,
          'level': 'send_receive_medium',
        },
        'customizationLevel': 'limited',
        'supportLevel': 'limited_priority',
        'earlyAccess': false,
      },
      'variants': [
        {
          'id': 'standard_monthly',
          'billingCycle': 'monthly',
          'price': 9.99,
          'currency': currency,
          'validityDays': 30,
          'isActive': true,
        },
        {
          'id': 'standard_annual',
          'billingCycle': 'annual',
          'price': 99.0,
          'currency': currency,
          'validityDays': 365,
          'isActive': true,
        },
      ],
      'updatedAt': now,
    };

Map<String, dynamic> _premiumPlan(String currency, FieldValue now) => {
      'id': 'premium',
      'tier': 'premium',
      'displayName': 'Premium',
      'order': 2,
      'isActive': true,
      'featureHighlights': [
        'Unlimited everything with VIP access',
        '8,000 total call minutes (2,000 video)',
        '100 GB storage & downloads, 500 MB/file',
        'Use on 5 devices',
        'Unlimited earnings & high-value gifting'
      ],
      'limits': _compact({
        'totalCallMinutesPerMonth': 8000,
        'videoCallMinutesPerMonth': 2000,
        'storageQuotaMB': 102400,
        'monthlyDownloadQuotaMB': 102400,
        'maxFileSizeMB': 500,
        'devicesAllowed': 5,
        'withdrawalPolicy': {
          'maxAmountUSD': 2000.0,
          'maxFrequencyPerMonth': 10,
          'minPoints': 100,
        },
      }),
      'capabilities': {
        'noAds': true,
        'noDataSelling': true,
        'minimalDataCollection': true,
        'dataOwnershipCompliance': true,
        'encryptedMessaging': true,
        'groupMessaging': true,
        'customContactLists': true,
        'contestAccessLevel': 'all',
        'gifts': {
          'canSend': true,
          'canReceive': true,
          'level': 'send_receive_high',
        },
        'customizationLevel': 'full',
        'supportLevel': 'priority',
        'earlyAccess': true,
      },
      'variants': [
        {
          'id': 'premium_monthly',
          'billingCycle': 'monthly',
          'price': 19.99,
          'currency': currency,
          'validityDays': 30,
          'isActive': true,
        },
        {
          'id': 'premium_annual',
          'billingCycle': 'annual',
          'price': 199.0,
          'currency': currency,
          'validityDays': 365,
          'isActive': true,
        },
      ],
      'updatedAt': now,
    };

Future<Map<String, dynamic>> seedDefaultSubscriptionCatalog({
  bool force = false,
  String currency = 'USD',
}) async {
  final fs = FirebaseFirestore.instance;
  final coll = fs.collection('plans');
  final now = FieldValue.serverTimestamp();

  final plans = [
    _freemiumPlan(currency, now),
    _standardPlan(currency, now),
    _premiumPlan(currency, now),
  ];

  int created = 0;
  int skipped = 0;
  int updated = 0;

  for (final plan in plans) {
    final docId = plan['id'] as String;
    final data = Map<String, dynamic>.from(plan)..remove('id');
    final docRef = coll.doc(docId);
    final snap = await docRef.get();
    if (!snap.exists) {
      await docRef.set(data, SetOptions(merge: false));
      created++;
    } else if (force) {
      await docRef.set(data, SetOptions(merge: true));
      updated++;
    } else {
      skipped++;
    }
  }

  AppLogger.instance.i(
      'Plan catalog seeding completed. Created: $created, Updated: $updated, Skipped: $skipped');
  return {
    'created': created,
    'updated': updated,
    'skipped': skipped,
    'force': force,
    'totalPlans': plans.length,
  };
}

Future<Map<String, dynamic>> patchSubscriptionCatalogFeatureBullets() async {
  // Deprecated with new plan schema; retain for API compatibility.
  return {'patched': 0, 'total': 0, 'status': 'deprecated'};
}
