// filepath: /Users/mac/astuteTech/Chattick/lib/app_data/service/points/points_ledger_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class UserPointsBalance {
  final int earned;
  final int purchased;
  const UserPointsBalance({required this.earned, required this.purchased});
  int get total => earned + purchased;
}

enum TxnCategory { earned, purchased }

class PointsLedgerService {
  PointsLedgerService._();
  static final PointsLedgerService instance = PointsLedgerService._();

  final _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userPointsRef(String userId) => _db
      .collection('Users')
      .doc(userId)
      .collection('user_points')
      .doc('balance');

  DocumentReference<Map<String, dynamic>> _userDoc(String userId) =>
      _db.collection('Users').doc(userId);

  CollectionReference<Map<String, dynamic>> _rewardHistoryCol(String userId) =>
      _db.collection('Users').doc(userId).collection('RewardHistory');

  CollectionReference<Map<String, dynamic>> _transactionsCol() =>
      _db.collection('transactions');

  Future<UserPointsBalance> getBalance(String userId) async {
    final s = await _userPointsRef(userId).get();
    if (!s.exists) return const UserPointsBalance(earned: 0, purchased: 0);
    final d = s.data()!;
    return UserPointsBalance(
      earned: (d['earned_points'] as num?)?.toInt() ?? 0,
      purchased: (d['purchased_points'] as num?)?.toInt() ?? 0,
    );
  }

  /// Helper: check if user can afford spending [points] using purchased then earned.
  Future<({bool ok, String? message, UserPointsBalance balance})> canAfford(
      {required String userId, required int points}) async {
    final bal = await getBalance(userId);
    final total = bal.total;
    if (points <= 0) {
      return (
        ok: false,
        message: 'Enter a valid amount of points',
        balance: bal
      );
    }
    if (total < points) {
      return (ok: false, message: "You don't have enough points", balance: bal);
    }
    return (ok: true, message: null, balance: bal);
  }

  /// Non-throwing spend: purchased first, then earned. Returns ok=false with message if insufficient.
  Future<({bool ok, String? message})> trySpendWithPriority({
    required String userId,
    required int points,
    required String txnType,
    String? source,
    String? description,
  }) async {
    final check = await canAfford(userId: userId, points: points);
    if (!check.ok) return (ok: false, message: check.message);
    try {
      await spendWithPriority(
        userId: userId,
        points: points,
        txnType: txnType,
        source: source,
        description: description,
      );
      return (ok: true, message: null);
    } catch (e) {
      // Preserve other unexpected errors but as a user-friendly message
      return (ok: false, message: 'Unable to complete transaction');
    }
  }

  /// Non-throwing spend from earned only. Returns ok=false with message if insufficient.
  Future<({bool ok, String? message})> trySpendEarnedOnly({
    required String userId,
    required int points,
    String txnType = 'WITHDRAWAL',
    String? source,
    String? description,
  }) async {
    final bal = await getBalance(userId);
    if (points <= 0) {
      return (ok: false, message: 'Enter a valid amount of points');
    }
    if (bal.earned < points) {
      return (ok: false, message: 'Insufficient withdrawable points');
    }
    try {
      await spendEarnedOnly(
        userId: userId,
        points: points,
        txnType: txnType,
        source: source,
        description: description,
      );
      return (ok: true, message: null);
    } catch (e) {
      return (ok: false, message: 'Unable to complete transaction');
    }
  }

  // Award EARNED points (contest win, referral, gift received)
  Future<void> awardEarned({
    required String userId,
    required int points,
    required String txnType, // e.g., 'CONTEST_WIN', 'REFERRAL', 'GIFT_RECEIVED'
    String? source,
    String? description,
  }) async {
    final now = FieldValue.serverTimestamp();
    final rewardDoc = _rewardHistoryCol(userId).doc();
    final txnDoc = _transactionsCol().doc();
    await _db.runTransaction((tx) async {
      final upRef = _userPointsRef(userId);
      final upSnap = await tx.get(upRef);
      final current = upSnap.data() ?? {};
      final earned = (current['earned_points'] as num?)?.toInt() ?? 0;
      final purchased = (current['purchased_points'] as num?)?.toInt() ?? 0;
      tx.set(
          upRef,
          {
            'user_id': userId,
            'earned_points': earned + points,
            'purchased_points': purchased,
            'updated_at': now,
          },
          SetOptions(merge: true));

      // Keep legacy Users.points in sync
      final userRef = _userDoc(userId);
      tx.update(userRef, {'points': FieldValue.increment(points)});

      // Audit: transactions
      tx.set(txnDoc, {
        'txn_id': txnDoc.id,
        'user_id': userId,
        'txn_type': txnType,
        'points': points,
        'source': source,
        'category': 'EARNED',
        'created_at': now,
      });

      // Legacy reward history for UI
      tx.set(rewardDoc, {
        'docId': rewardDoc.id,
        'reward': points,
        'description': description ?? txnType,
        'type': txnType.toLowerCase(),
        'status': 'added',
        'addedAt': now,
      });
    });
  }

  // Award PURCHASED points (IAP)
  Future<void> awardPurchased({
    required String userId,
    required int points,
    String txnType = 'PURCHASE',
    String? source,
    String? description,
  }) async {
    final now = FieldValue.serverTimestamp();
    final rewardDoc = _rewardHistoryCol(userId).doc();
    final txnDoc = _transactionsCol().doc();
    await _db.runTransaction((tx) async {
      final upRef = _userPointsRef(userId);
      final upSnap = await tx.get(upRef);
      final current = upSnap.data() ?? {};
      final earned = (current['earned_points'] as num?)?.toInt() ?? 0;
      final purchased = (current['purchased_points'] as num?)?.toInt() ?? 0;
      tx.set(
          upRef,
          {
            'user_id': userId,
            'earned_points': earned,
            'purchased_points': purchased + points,
            'updated_at': now,
          },
          SetOptions(merge: true));

      // Keep legacy Users.points in sync
      final userRef = _userDoc(userId);
      tx.update(userRef, {'points': FieldValue.increment(points)});

      // Audit: transactions
      tx.set(txnDoc, {
        'txn_id': txnDoc.id,
        'user_id': userId,
        'txn_type': txnType,
        'points': points,
        'source': source,
        'category': 'PURCHASED',
        'created_at': now,
      });

      // Legacy reward history for UI
      tx.set(rewardDoc, {
        'docId': rewardDoc.id,
        'reward': points,
        'description': description ?? txnType,
        'type': txnType.toLowerCase(),
        'status': 'added',
        'addedAt': now,
      });
    });
  }

  // Spend points with priority: purchased first, then earned
  Future<void> spendWithPriority({
    required String userId,
    required int points,
    required String txnType, // e.g., 'GIFT_SENT', 'CONTEST_ENTRY'
    String? source,
    String? description,
  }) async {
    if (points <= 0) return;
    final now = FieldValue.serverTimestamp();
    final rewardDoc = _rewardHistoryCol(userId).doc();
    final txnPurchasedDoc = _transactionsCol().doc();
    final txnEarnedDoc = _transactionsCol().doc();

    await _db.runTransaction((tx) async {
      final upRef = _userPointsRef(userId);
      final upSnap = await tx.get(upRef);
      final current = upSnap.data() ?? {};
      int earned = (current['earned_points'] as num?)?.toInt() ?? 0;
      int purchased = (current['purchased_points'] as num?)?.toInt() ?? 0;

      final takeFromPurchased = points > purchased ? purchased : points;
      final remaining = points - takeFromPurchased;
      if (remaining > 0 && earned < remaining) {
        throw Exception('Insufficient points');
      }

      purchased -= takeFromPurchased;
      earned -= remaining;

      tx.set(
          upRef,
          {
            'user_id': userId,
            'earned_points': earned,
            'purchased_points': purchased,
            'updated_at': now,
          },
          SetOptions(merge: true));

      // Keep legacy Users.points in sync
      final userRef = _userDoc(userId);
      tx.update(userRef, {'points': FieldValue.increment(-points)});

      // Audit: transactions split by category
      if (takeFromPurchased > 0) {
        tx.set(txnPurchasedDoc, {
          'txn_id': txnPurchasedDoc.id,
          'user_id': userId,
          'txn_type': txnType,
          'points': takeFromPurchased,
          'source': source,
          'category': 'PURCHASED',
          'created_at': now,
        });
      }
      if (remaining > 0) {
        tx.set(txnEarnedDoc, {
          'txn_id': txnEarnedDoc.id,
          'user_id': userId,
          'txn_type': txnType,
          'points': remaining,
          'source': source,
          'category': 'EARNED',
          'created_at': now,
        });
      }

      // Legacy reward history (one consolidated negative entry)
      tx.set(rewardDoc, {
        'docId': rewardDoc.id,
        'reward': points,
        'description': description ?? txnType,
        'type': txnType.toLowerCase(),
        'status': 'subtracted',
        'addedAt': now,
      });
    });
  }

  // Spend from EARNED only (for withdrawals). Throws if insufficient.
  Future<void> spendEarnedOnly({
    required String userId,
    required int points,
    String txnType = 'WITHDRAWAL',
    String? source,
    String? description,
  }) async {
    if (points <= 0) return;
    final now = FieldValue.serverTimestamp();
    final rewardDoc = _rewardHistoryCol(userId).doc();
    final txnDoc = _transactionsCol().doc();

    await _db.runTransaction((tx) async {
      final upRef = _userPointsRef(userId);
      final upSnap = await tx.get(upRef);
      final current = upSnap.data() ?? {};
      int earned = (current['earned_points'] as num?)?.toInt() ?? 0;
      final purchased = (current['purchased_points'] as num?)?.toInt() ?? 0;
      if (earned < points) {
        throw Exception('Insufficient withdrawable points');
      }
      earned -= points;
      tx.set(
          upRef,
          {
            'user_id': userId,
            'earned_points': earned,
            'purchased_points': purchased,
            'updated_at': now,
          },
          SetOptions(merge: true));

      // Keep legacy Users.points in sync
      final userRef = _userDoc(userId);
      tx.update(userRef, {'points': FieldValue.increment(-points)});

      // Audit: transaction
      tx.set(txnDoc, {
        'txn_id': txnDoc.id,
        'user_id': userId,
        'txn_type': txnType,
        'points': points,
        'source': source,
        'category': 'EARNED',
        'created_at': now,
      });

      // Legacy reward history (negative entry)
      tx.set(rewardDoc, {
        'docId': rewardDoc.id,
        'reward': points,
        'description': description ?? txnType,
        'type': txnType.toLowerCase(),
        'status': 'subtracted',
        'addedAt': now,
      });
    });
  }

  Stream<UserPointsBalance> watchBalance(String userId) {
    return _userPointsRef(userId).snapshots().map((s) {
      final d = s.data() ?? const <String, dynamic>{};
      return UserPointsBalance(
        earned: (d['earned_points'] as num?)?.toInt() ?? 0,
        purchased: (d['purchased_points'] as num?)?.toInt() ?? 0,
      );
    });
  }
}
