import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:drift/drift.dart' show Value;
import 'package:chattik/local_database/local_database_helper.dart';
import 'package:chattik/local_database/drift/app_drift_database.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/app_data/service/referral/referral_service.dart';

/// Service for syncing referral data between local Isar cache and Firestore
/// Provides offline-first behavior for referral features
class ReferralSyncService {
  static final ReferralSyncService _instance = ReferralSyncService._internal();
  factory ReferralSyncService() => _instance;
  ReferralSyncService._internal();

  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _logger = AppLogger.instance;
  final _referralService = ReferralService();

  bool _isSyncing = false;
  DateTime? _lastSyncTime;

  /// Check if sync is currently in progress
  bool get isSyncing => _isSyncing;

  /// Get last successful sync time
  DateTime? get lastSyncTime => _lastSyncTime;

  /// Perform full sync: pull referrals and rewards, push unsynced data
  Future<bool> syncNow() async {
    if (_isSyncing) {
      _logger.w('🔄 Referral sync already in progress');
      return false;
    }

    try {
      _isSyncing = true;
      _logger.i('🔄 Starting referral sync');

      await Future.wait([
        pullReferrals(),
        pullRewardsLedger(),
        pushUnsyncedData(),
      ]);

      _lastSyncTime = DateTime.now();
      _logger.i('🔄 Referral sync completed successfully');
      return true;
    } catch (e) {
      log('🔄 Error during referral sync: $e');
      return false;
    } finally {
      _isSyncing = false;
    }
  }

  /// Pull referrals from Firestore where user is inviter or invitee
  Future<void> pullReferrals() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      final userId = user.phoneNumber ?? user.uid;
      _logger.i('🔄 Pulling referrals for user $userId');

      final db = LocalDatabaseHelper.database;

      // Get referrals where user is the inviter
      final inviterSnapshot = await _firestore
          .collection('Referrals')
          .where('inviterId', isEqualTo: userId)
          .get();

      // Get referrals where user is the invitee
      final inviteeSnapshot = await _firestore
          .collection('Referrals')
          .where('inviteeId', isEqualTo: userId)
          .get();

      final allDocs = [
        ...inviterSnapshot.docs,
        ...inviteeSnapshot.docs,
      ];

      for (final doc in allDocs) {
        final data = doc.data();
        final referralId = doc.id;
        final inviterId = data['inviterId'] as String? ?? '';
        final inviteeId = data['inviteeId'] as String? ?? '';
        final inviteeName = data['inviteeName'] as String? ?? 'Unknown';
        final referralCode = data['referralCode'] as String? ?? '';
        final method = data['method'] as String? ?? 'unknown';
        final rewardEarned = (data['rewardEarned'] as num? ?? 0).toDouble();
        final pointsEarned =
            (data['pointsEarned'] as num? ?? rewardEarned).toDouble();
        final purchaseType = data['purchaseType'] as String?;
        final fraudFlag = data['fraudFlag'] as bool? ?? false;
        final createdAt = DateTime.fromMillisecondsSinceEpoch(
          (data['createdAt'] as int?) ?? DateTime.now().millisecondsSinceEpoch,
        );
        final lastSyncedAt = DateTime.now();

        // Check if already exists
        final existing =
            await db.localReferralModelsDao.getReferralById(referralId);

        if (existing != null) {
          // Update existing
          await db.localReferralModelsDao.updateReferral(
            LocalReferralModelsCompanion(
              isarId: Value(existing.isarId),
              rewardEarned: Value(rewardEarned),
              pointsEarned: Value(pointsEarned),
              fraudFlag: Value(fraudFlag),
              lastSyncedAt: Value(lastSyncedAt),
            ),
          );
        } else {
          // Insert new
          await db.localReferralModelsDao.insertReferral(
            LocalReferralModelsCompanion(
              referralId: Value(referralId),
              inviterId: Value(inviterId),
              inviteeId: Value(inviteeId),
              inviteeName: Value(inviteeName),
              referralCode: Value(referralCode),
              method: Value(method),
              rewardEarned: Value(rewardEarned),
              pointsEarned: Value(pointsEarned),
              purchaseType: Value(purchaseType),
              fraudFlag: Value(fraudFlag),
              needsSync: const Value(false),
              createdAt: Value(createdAt),
              lastSyncedAt: Value(lastSyncedAt),
            ),
          );
        }
      }

      _logger.i('🔄 Pulled ${allDocs.length} referrals');
    } catch (e) {
      _logger.e('🔄 Error pulling referrals: $e');
      rethrow;
    }
  }

  /// Pull rewards ledger entries from Firestore
  Future<void> pullRewardsLedger() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      final userId = user.phoneNumber ?? user.uid;
      _logger.i('🔄 Pulling rewards ledger for user $userId');

      final db = LocalDatabaseHelper.database;

      // Get latest sync time
      final entries = await db.localRewardLedgersDao.getLedgersByUser(userId);
      final lastSyncTime = entries.isNotEmpty
          ? entries
              .reduce((a, b) => a.lastSyncedAt.isAfter(b.lastSyncedAt) ? a : b)
              .lastSyncedAt
          : DateTime(2020);

      // Get new entries since last sync
      final snapshot = await _firestore
          .collection('RewardsLedger')
          .where('userId', isEqualTo: userId)
          .where('createdAt', isGreaterThan: Timestamp.fromDate(lastSyncTime))
          .orderBy('createdAt', descending: true)
          .limit(100)
          .get();

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final entryId = doc.id;
        final points = (data['points'] as num? ?? 0).toDouble();
        final source = data['source'] as String? ?? 'unknown';
        final sourceId = data['sourceId'] as String?;
        final status = data['status'] as String? ?? 'pending';
        final createdAt = DateTime.fromMillisecondsSinceEpoch(
          (data['createdAt'] as int?) ?? DateTime.now().millisecondsSinceEpoch,
        );
        final expiresAt = data['expiresAt'] != null
            ? DateTime.fromMillisecondsSinceEpoch(data['expiresAt'] as int)
            : null;
        final lastSyncedAt = DateTime.now();

        // Check if already exists
        final existing = await (db.select(db.localRewardLedgers)
              ..where((tbl) => tbl.entryId.equals(entryId)))
            .getSingleOrNull();

        if (existing == null) {
          // Insert new
          await db.localRewardLedgersDao.insertEntry(
            LocalRewardLedgersCompanion(
              entryId: Value(entryId),
              userId: Value(userId),
              points: Value(points),
              source: Value(source),
              sourceId: Value(sourceId),
              status: Value(status),
              createdAt: Value(createdAt),
              expiresAt: Value(expiresAt),
              lastSyncedAt: Value(lastSyncedAt),
              needsSync: const Value(false),
            ),
          );
        }
      }

      _logger.i('🔄 Pulled ${snapshot.docs.length} reward entries');
    } catch (e) {
      log('🔄 Error pulling rewards ledger: $e');
      rethrow;
    }
  }

  /// Push unsynced local data to Firestore
  /// Currently, most writes go through Cloud Functions
  /// This is here for future extensibility
  Future<void> pushUnsyncedData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      _logger.i('🔄 Pushing unsynced referral data');

      final db = LocalDatabaseHelper.database;

      // Get referrals that need sync
      final unsyncedReferrals = await (db.select(db.localReferralModels)
            ..where((tbl) => tbl.needsSync.equals(true)))
          .get();

      if (unsyncedReferrals.isNotEmpty) {
        _logger.i('🔄 Found ${unsyncedReferrals.length} unsynced referrals');

        // In practice, referrals are created via Cloud Functions
        // Mark them as synced if they exist in Firestore
        for (final referral in unsyncedReferrals) {
          final exists = await _firestore
              .collection('Referrals')
              .doc(referral.referralId)
              .get();

          if (exists.exists) {
            await db.localReferralModelsDao.updateReferral(
              LocalReferralModelsCompanion(
                isarId: Value(referral.isarId),
                needsSync: const Value(false),
              ),
            );
          }
        }
      }

      _logger.i('🔄 Push completed');
    } catch (e) {
      _logger.e('🔄 Error pushing unsynced data: $e');
      rethrow;
    }
  }

  /// Refresh user's referral summary
  Future<void> refreshSummary() async {
    try {
      _logger.i('🔄 Refreshing referral summary');
      await _referralService.getReferralStats();
    } catch (e) {
      _logger.e('🔄 Error refreshing summary: $e');
      rethrow;
    }
  }

  /// Schedule periodic sync (called by BackgroundSyncManager)
  Future<void> scheduledSync() async {
    _logger.i('🔄 Running scheduled referral sync');
    await syncNow();
  }

  /// Get local referral summary (offline-first)
  Future<LocalReferralSummary?> getLocalSummary() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final userId = user.phoneNumber ?? user.uid;
      final db = LocalDatabaseHelper.database;

      return await db.localReferralSummariesDao.getSummaryByUserId(userId);
    } catch (e) {
      _logger.e('🔄 Error getting local summary: $e');
      return null;
    }
  }

  /// Get local referrals (offline-first)
  Future<List<LocalReferralModel>> getLocalReferrals() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return [];

      final userId = user.phoneNumber ?? user.uid;
      final db = LocalDatabaseHelper.database;

      return await db.localReferralModelsDao.getReferralsByInviter(userId);
    } catch (e) {
      _logger.e('🔄 Error getting local referrals: $e');
      return [];
    }
  }

  /// Get local rewards ledger (offline-first)
  Future<List<LocalRewardLedger>> getLocalRewards() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return [];

      final userId = user.phoneNumber ?? user.uid;
      final db = LocalDatabaseHelper.database;

      return await db.localRewardLedgersDao.getLedgersByUser(userId);
    } catch (e) {
      _logger.e('🔄 Error getting local rewards: $e');
      return [];
    }
  }
}
