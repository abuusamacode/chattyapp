import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:drift/drift.dart' show Value;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chattik/local_database/drift/app_drift_database.dart';
import 'package:chattik/local_database/local_database_helper.dart';
import 'package:chattik/core/logging/app_logger.dart';

/// Service for managing referral system
/// Handles code generation, claiming, link sharing, and stats retrieval
class ReferralService {
  static final ReferralService _instance = ReferralService._internal();
  factory ReferralService() => _instance;
  ReferralService._internal();

  final _firestore = FirebaseFirestore.instance;
  final _functions = FirebaseFunctions.instance;
  final _auth = FirebaseAuth.instance;
  final _logger = AppLogger.instance;
  AppDriftDatabase get _db => LocalDatabaseHelper.database;

  static const String _prefsPendingCodeKey = 'pending_referral_code';
  static const String _prefsCodeMethodKey = 'pending_referral_method';
  static const String _prefsDeviceHashKey = 'device_hash';
  static const String _prefsPendingDeviceHashKey =
      'pending_referral_device_hash';
  static const String _prefsReferralCodeKey = 'referral_code_cached';

  /// Generate or retrieve user's referral code
  Future<Map<String, dynamic>> getOrCreateReferralCode() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      _logger.i('🔗 Getting referral code for user ${user.uid}');

      // Call Cloud Function to create/get referral code
      final callable = _functions.httpsCallable('createReferralCode');
      final result = await callable.call();

      final data = result.data as Map<String, dynamic>;

      if (data['success'] == true) {
        _logger.i('🔗 Referral code: ${data['referralCode']}');

        // Cache locally
        await _cacheReferralSummary(
          data['referralCode'] as String,
        );

        return {
          'success': true,
          'referralCode': data['referralCode'],
          'referralLink': data['referralLink'],
        };
      } else {
        throw Exception('Failed to create referral code');
      }
    } catch (e) {
      _logger.e('🔗 Error getting referral code: $e');
      rethrow;
    }
  }

  /// Cache referral code and summary locally
  Future<void> _cacheReferralSummary(String code) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      final userId = user.phoneNumber ?? user.uid;

      await _saveReferralCodeToPrefs(code);

      final db = _db;
      final existing =
          await db.localReferralSummariesDao.getSummaryByUserId(userId);

      final summaryCompanion = LocalReferralSummariesCompanion(
        isarId:
            existing != null ? Value(existing.isarId) : const Value.absent(),
        userId: Value(userId),
        totalReferrals: Value(existing?.totalReferrals ?? 0),
        successfulReferrals: Value(existing?.successfulReferrals ?? 0),
        totalPointsEarned: Value(existing?.totalPointsEarned ?? 0.0),
        availablePointsBalance: Value(existing?.availablePointsBalance ?? 0.0),
        lastSyncedAt: Value(DateTime.now()),
        needsSync: const Value(false),
      );

      if (existing != null) {
        await db.localReferralSummariesDao.updateSummary(summaryCompanion);
      } else {
        await db.localReferralSummariesDao.insertSummary(summaryCompanion);
      }
    } catch (e) {
      _logger.e('🔗 Error caching referral summary: $e');
    }
  }

  /// Capture referral code from deep link or manual entry
  /// Stores it locally until user signs up
  Future<void> capturePendingReferral(
    String referralCode,
    String method,
  ) async {
    try {
      _logger.i('🔗 Capturing pending referral: $referralCode via $method');

      final deviceHash = await _getDeviceHash();
      final prefs = await SharedPreferences.getInstance();

      // Store in SharedPreferences for immediate access and persistence
      await prefs.setString(_prefsPendingCodeKey, referralCode);
      await prefs.setString(_prefsCodeMethodKey, method);
      await prefs.setString(_prefsPendingDeviceHashKey, deviceHash);

      _logger.i('🔗 Pending referral captured successfully');
    } catch (e) {
      _logger.e('🔗 Error capturing pending referral: $e');
    }
  }

  /// Get pending referral code (if any exists before signup)
  Future<Map<String, String>?> getPendingReferral() async {
    try {
      // First check SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_prefsPendingCodeKey);
      final method = prefs.getString(_prefsCodeMethodKey);

      if (code != null && code.isNotEmpty) {
        return {
          'referralCode': code,
          'method': method ?? 'manual',
        };
      }

      return null;
    } catch (e) {
      _logger.e('🔗 Error getting pending referral: $e');
      return null;
    }
  }

  /// Claim referral after signup
  /// Should be called immediately after user creates account
  Future<bool> claimReferral({
    String? referralCode,
    String? method,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Get referral code from parameter or pending storage
      String? code = referralCode;
      String? claimMethod = method;

      if (code == null) {
        final pending = await getPendingReferral();
        if (pending == null) {
          _logger.i('🔗 No pending referral to claim');
          return false;
        }
        code = pending['referralCode'];
        claimMethod = pending['method'];
      }

      _logger.i('🔗 Claiming referral: $code via $claimMethod');

      final deviceHash = await _getDeviceHash();

      // Call Cloud Function to claim referral
      final callable = _functions.httpsCallable('claimReferral');
      final result = await callable.call({
        'referralCode': code,
        'method': claimMethod ?? 'manual',
        'deviceHash': deviceHash,
      });

      final data = result.data as Map<String, dynamic>;

      if (data['success'] == true) {
        _logger.i('🔗 Referral claimed successfully');

        // Clear pending referral
        await _clearPendingReferral();

        return true;
      } else {
        _logger.w('🔗 Referral claim failed: ${data['error']}');
        return false;
      }
    } catch (e) {
      _logger.e('🔗 Error claiming referral: $e');
      return false;
    }
  }

  /// Clear pending referral from storage
  Future<void> _clearPendingReferral() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsPendingCodeKey);
      await prefs.remove(_prefsCodeMethodKey);
      await prefs.remove(_prefsPendingDeviceHashKey);
    } catch (e) {
      _logger.e('🔗 Error clearing pending referral: $e');
    }
  }

  /// Get referral stats (points-based earnings, referrals count, list of referrals)
  Future<Map<String, dynamic>> getReferralStats() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      _logger.i('🔗 Getting referral stats for user: ${user.uid}');

      // Call Cloud Function
      final callable = _functions.httpsCallable('getReferralStats');
      final result = await callable.call();

      _logger.i('🔗 Firebase raw response: ${result.data}');

      final data = result.data as Map<String, dynamic>;

      _logger.i('🔗 Firebase response - success: ${data['success']}');
      _logger.i('🔗 Firebase response - referralCode: ${data['referralCode']}');
      _logger.i(
          '🔗 Firebase response - totalPointsEarned: ${data['totalPointsEarned']}');
      _logger
          .i('🔗 Firebase response - referralCount: ${data['referralCount']}');
      _logger.i(
          '🔗 Firebase response - referrals length: ${(data['referrals'] as List<dynamic>?)?.length ?? 0}');

      if (data['referrals'] != null) {
        final referralsList = data['referrals'] as List<dynamic>;
        for (int i = 0; i < referralsList.length; i++) {
          final ref = _castToStringDynamic(referralsList[i] as Map);
          _logger.i('🔗 Referral $i: ${ref.toString()}');
        }
      }

      if (data['success'] == true) {
        _logger.i('🔗 Caching stats locally...');
        // Cache stats locally
        await _updateLocalStats(
          data['referralCode'] as String?,
          (data['totalPointsEarned'] as num?)?.toDouble() ?? 0.0,
          data['referralCount'] as int? ?? 0,
          data['referrals'] as List<dynamic>? ?? [],
        );
        _logger.i('🔗 Stats cached successfully');

        return data;
      } else {
        _logger
            .e('🔗 Firebase returned success: false, error: ${data['error']}');
        throw Exception('Failed to get referral stats');
      }
    } catch (e, stackTrace) {
      _logger.e('🔗 Error getting referral stats: $e');
      _logger.e('🔗 Stack trace: $stackTrace');

      // Return cached data on error
      return await _getCachedStats();
    }
  }

  /// Update local stats cache
  Future<void> _updateLocalStats(
    String? code,
    double earnings,
    int count,
    List<dynamic> referrals,
  ) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      final userId = user.phoneNumber ?? user.uid;

      _logger.i('🔗 Updating local stats for userId: $userId');
      _logger.i(
          '🔗 Code: $code, Earnings: $earnings, Count: $count, Referrals to save: ${referrals.length}');
      final db = _db;
      await _saveReferralCodeToPrefs(code ?? '');

      final existingSummary =
          await db.localReferralSummariesDao.getSummaryByUserId(userId);
      final summaryCompanion = LocalReferralSummariesCompanion(
        isarId: existingSummary != null
            ? Value(existingSummary.isarId)
            : const Value.absent(),
        userId: Value(userId),
        totalReferrals: Value(count),
        successfulReferrals: Value(count),
        totalPointsEarned: Value(earnings),
        availablePointsBalance: Value(earnings),
        lastSyncedAt: Value(DateTime.now()),
        needsSync: const Value(false),
      );

      if (existingSummary != null) {
        await db.localReferralSummariesDao.updateSummary(summaryCompanion);
      } else {
        await db.localReferralSummariesDao.insertSummary(summaryCompanion);
      }

      for (final ref in referrals) {
        final refData = _castToStringDynamic(ref as Map);
        final referralId = refData['referralId'] as String;

        _logger.i('🔗 Processing referral: $referralId');

        final inviteeId = refData['inviteeId'] as String? ?? '';
        final inviteeName = refData['inviteeUsername'] as String? ?? 'Unknown';
        final method = refData['method'] as String? ?? 'unknown';
        final rewardEarned = (refData['rewardEarned'] as num?)?.toDouble() ??
            (refData['pointsEarned'] as num?)?.toDouble() ??
            0.0;
        final pointsEarned =
            (refData['pointsEarned'] as num?)?.toDouble() ?? rewardEarned;
        final purchaseType = refData['purchaseType'] as String?;
        final createdAt = refData['createdAt'] != null
            ? _parseTimestamp(refData['createdAt'])
            : DateTime.now();
        final lastSyncedAt = DateTime.now();

        final existing =
            await db.localReferralModelsDao.getReferralById(referralId);

        final companion = LocalReferralModelsCompanion(
          isarId:
              existing != null ? Value(existing.isarId) : const Value.absent(),
          referralId: Value(referralId),
          inviterId: Value(userId),
          inviteeId: Value(inviteeId),
          inviteeName: Value(inviteeName),
          referralCode: Value(code ?? refData['referralCode'] as String? ?? ''),
          method: Value(method),
          rewardEarned: Value(rewardEarned),
          pointsEarned: Value(pointsEarned),
          purchaseType: Value(purchaseType),
          fraudFlag: Value(existing?.fraudFlag ?? false),
          createdAt: Value(existing?.createdAt ?? createdAt),
          lastSyncedAt: Value(lastSyncedAt),
          needsSync: const Value(false),
        );

        if (existing != null) {
          await db.localReferralModelsDao.updateReferral(companion);
        } else {
          await db.localReferralModelsDao.insertReferral(companion);
          _logger.i('🔗 Successfully created new local referral: $referralId');
        }
      }

      _logger.i('🔗 Finished updating all ${referrals.length} referrals');
    } catch (e, stackTrace) {
      _logger.e('🔗 Error updating local stats: $e');
      _logger.e('🔗 Stack trace: $stackTrace');
    }
  }

  /// Get cached stats from Isar
  Future<Map<String, dynamic>> _getCachedStats() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        _logger.w('🔗 Cannot get cached stats - user not authenticated');
        return {
          'success': false,
          'error': 'User not authenticated',
        };
      }

      final userId = user.phoneNumber ?? user.uid;

      _logger.i('🔗 Getting cached stats for userId: $userId');
      final db = _db;
      final summary =
          await db.localReferralSummariesDao.getSummaryByUserId(userId);

      if (summary == null) {
        _logger.w('🔗 No cached summary found');
        return {
          'success': false,
          'error': 'No cached data available',
        };
      }

      final referralCode = await _getReferralCodeFromPrefs();
      _logger.i(
          '🔗 Found cached summary - code: ${referralCode ?? ''}, earnings: ${summary.totalPointsEarned}, count: ${summary.totalReferrals}');

      final referrals =
          await db.localReferralModelsDao.getReferralsByInviter(userId);

      _logger.i('🔗 Found ${referrals.length} cached referrals');

      for (int i = 0; i < referrals.length; i++) {
        final r = referrals[i];
        _logger.i(
            '🔗 Cached referral $i: id=${r.referralId}, invitee=${r.inviteeId}, name=${r.inviteeName}, points=${r.pointsEarned}');
      }

      return {
        'success': true,
        'referralCode': referralCode,
        'totalPointsEarned': summary.totalPointsEarned,
        'referralCount': summary.totalReferrals,
        'referrals': referrals
            .map((r) => {
                  'referralId': r.referralId,
                  'inviteeId': r.inviteeId,
                  'inviteeName': r.inviteeName,
                  'pointsEarned': r.pointsEarned,
                  'rewardEarned': r.rewardEarned,
                  'purchaseType': r.purchaseType,
                  'createdAt': r.createdAt.millisecondsSinceEpoch,
                  'method': r.method,
                })
            .toList(),
        'cached': true,
      };
    } catch (e, stackTrace) {
      _logger.e('🔗 Error getting cached stats: $e');
      _logger.e('🔗 Stack trace: $stackTrace');
      return {
        'success': false,
        'error': 'Failed to retrieve cached data',
      };
    }
  }

  /// Generate device hash for fraud prevention
  /// Uses platform + device ID + install time
  Future<String> _getDeviceHash() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Check if we already have a hash
      final existingHash = prefs.getString(_prefsDeviceHashKey);
      if (existingHash != null && existingHash.isNotEmpty) {
        return existingHash;
      }

      // Generate new hash
      final deviceInfo = DeviceInfoPlugin();
      String platform;
      String deviceId;

      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        platform = 'android';
        deviceId = androidInfo.id.isNotEmpty
            ? androidInfo.id
            : (androidInfo.fingerprint.isNotEmpty
                ? androidInfo.fingerprint
                : 'unknown');
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        platform = 'ios';
        deviceId = iosInfo.identifierForVendor ?? 'unknown';
      } else {
        platform = 'unknown';
        deviceId = 'unknown';
      }

      final installTime = prefs.getInt('app_install_time') ??
          DateTime.now().millisecondsSinceEpoch;
      if (!prefs.containsKey('app_install_time')) {
        await prefs.setInt('app_install_time', installTime);
      }

      final fingerprint = '$platform-$deviceId-$installTime';
      final bytes = utf8.encode(fingerprint);
      final hash = sha256.convert(bytes).toString();

      // Cache the hash
      await prefs.setString(_prefsDeviceHashKey, hash);

      return hash;
    } catch (e) {
      _logger.e('🔗 Error generating device hash: $e');
      return 'unknown';
    }
  }

  /// Read Android Install Referrer (if available)
  /// This is called once after app install on Android
  Future<String?> readInstallReferrer() async {
    try {
      if (!Platform.isAndroid) return null;

      // Check if already processed
      final prefs = await SharedPreferences.getInstance();
      final processed = prefs.getBool('install_referrer_processed') ?? false;
      if (processed) return null;

      // Try to get referrer from SharedPreferences
      // (This would be set by native Android code that reads Install Referrer API)
      final referrer = prefs.getString('install_referrer');

      if (referrer != null && referrer.isNotEmpty) {
        // Mark as processed
        await prefs.setBool('install_referrer_processed', true);

        // Parse referrer parameter
        // Expected format: ref=CODE
        final uri = Uri.tryParse('?$referrer');
        if (uri != null) {
          final code = uri.queryParameters['ref'];
          if (code != null && code.isNotEmpty) {
            _logger.i('🔗 Install referrer code found: $code');
            return code;
          }
        }
      }

      return null;
    } catch (e) {
      _logger.e('🔗 Error reading install referrer: $e');
      return null;
    }
  }

  /// Process incoming universal link (iOS/Android)
  Future<void> processUniversalLink(Uri uri) async {
    try {
      _logger.i('🔗 Processing universal link: $uri');

      // Extract referral code from query parameter
      final code = uri.queryParameters['r'];

      if (code != null && code.isNotEmpty) {
        await capturePendingReferral(code, 'universal_link');
        _logger.i('🔗 Universal link processed: $code');
      } else {
        _logger.w('🔗 No referral code in universal link');
      }
    } catch (e) {
      _logger.e('🔗 Error processing universal link: $e');
    }
  }

  /// Check if user was referred
  Future<bool> isUserReferred() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final userId = user.phoneNumber ?? user.uid;
      final userDoc = await _firestore.collection('Users').doc(userId).get();

      return userDoc.data()?['referredBy'] != null;
    } catch (e) {
      _logger.e('🔗 Error checking if user referred: $e');
      return false;
    }
  }

  Future<void> _saveReferralCodeToPrefs(String code) async {
    if (code.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsReferralCodeKey, code);
    } catch (e) {
      _logger.w('🔗 Failed to cache referral code locally: $e');
    }
  }

  Future<String?> _getReferralCodeFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_prefsReferralCodeKey);
    } catch (e) {
      _logger.w('🔗 Failed to read cached referral code: $e');
      return null;
    }
  }

  DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp is int) {
      return DateTime.fromMillisecondsSinceEpoch(timestamp);
    } else if (timestamp is num) {
      return DateTime.fromMillisecondsSinceEpoch(timestamp.toInt());
    } else if (timestamp is Map) {
      // Handle Firestore Timestamp format with _seconds and _nanoseconds
      final seconds = timestamp['_seconds'] as int?;
      if (seconds != null) {
        return DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
      }
    }
    return DateTime.now();
  }

  Map<String, dynamic> _castToStringDynamic(Map map) {
    final result = <String, dynamic>{};
    map.forEach((key, value) {
      result[key.toString()] = value;
    });
    return result;
  }
}
