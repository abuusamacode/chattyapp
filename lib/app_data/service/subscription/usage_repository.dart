import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/app_data/model/subscription_usage.dart';

/// Computes YYYYMM key
String _monthKeyFrom(DateTime dt) =>
    '${dt.year}${dt.month.toString().padLeft(2, '0')}';

class UsageRepository {
  final FirebaseFirestore _db;
  UsageRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  /// Write server timestamp and read it back to get authoritative server time.
  Future<DateTime> _getServerTime() async {
    final ref = _db.collection('_meta').doc('serverTime');
    await ref
        .set({'ts': FieldValue.serverTimestamp()}, SetOptions(merge: true));
    final snap = await ref.get();
    final ts = snap.data()?['ts'];
    if (ts is Timestamp) return ts.toDate();
    return DateTime.now();
  }

  DocumentReference<Map<String, dynamic>> _usageDoc(
          {required String uid, required String monthKey}) =>
      _db.collection('Users').doc(uid).collection('usage').doc(monthKey);

  /// Stream a month's usage for UI
  Stream<SubscriptionUsage?> getUsage({
    required String uid,
    required String monthKey,
  }) {
    return _usageDoc(uid: uid, monthKey: monthKey).snapshots().map(
        (snap) => snap.exists ? SubscriptionUsage.fromSnapshot(snap) : null);
  }

  /// Increment messages by [count] using transaction.
  /// Month rollover handled by computing monthKey from server time.
  Future<void> incrementMessages({
    required String uid,
    int count = 1,
  }) async {
    final serverNow = await _getServerTime();
    final monthKey = _monthKeyFrom(serverNow);
    final docRef = _usageDoc(uid: uid, monthKey: monthKey);

    await _db.runTransaction((txn) async {
      final snap = await txn.get(docRef);
      if (!snap.exists) {
        txn.set(docRef, {
          'monthKey': monthKey,
          'messagesSent': 0,
          'callMinutesUsed': 0,
          'videoMinutesUsed': 0,
          'storageUsedMB': 0,
          'downloadsUsedMB': 0,
          'referralsUsed': 0,
          'earningsThisMonth': 0.0,
          'withdrawalsThisMonth': 0,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      txn.update(docRef, {
        'messagesSent': FieldValue.increment(count),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Add [minutes] to call minutes using transaction.
  /// Month rollover handled by computing monthKey from server time.
  Future<void> addCallMinutes({
    required String uid,
    int minutes = 1,
  }) async {
    final serverNow = await _getServerTime();
    final monthKey = _monthKeyFrom(serverNow);
    final docRef = _usageDoc(uid: uid, monthKey: monthKey);

    await _db.runTransaction((txn) async {
      final snap = await txn.get(docRef);
      if (!snap.exists) {
        txn.set(docRef, {
          'monthKey': monthKey,
          'messagesSent': 0,
          'callMinutesUsed': 0,
          'videoMinutesUsed': 0,
          'storageUsedMB': 0,
          'downloadsUsedMB': 0,
          'referralsUsed': 0,
          'earningsThisMonth': 0.0,
          'withdrawalsThisMonth': 0,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      txn.update(docRef, {
        'callMinutesUsed': FieldValue.increment(minutes),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Add video call minutes
  Future<void> addVideoMinutes({
    required String uid,
    int minutes = 1,
  }) async {
    final serverNow = await _getServerTime();
    final monthKey = _monthKeyFrom(serverNow);
    final docRef = _usageDoc(uid: uid, monthKey: monthKey);

    await _db.runTransaction((txn) async {
      final snap = await txn.get(docRef);
      if (!snap.exists) {
        txn.set(docRef, {
          'monthKey': monthKey,
          'messagesSent': 0,
          'callMinutesUsed': 0,
          'videoMinutesUsed': 0,
          'storageUsedMB': 0,
          'downloadsUsedMB': 0,
          'referralsUsed': 0,
          'earningsThisMonth': 0.0,
          'withdrawalsThisMonth': 0,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      txn.update(docRef, {
        'videoMinutesUsed': FieldValue.increment(minutes),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Add storage usage
  Future<void> addStorageUsed({
    required String uid,
    int sizeMB = 0,
  }) async {
    final serverNow = await _getServerTime();
    final monthKey = _monthKeyFrom(serverNow);
    final docRef = _usageDoc(uid: uid, monthKey: monthKey);

    await _db.runTransaction((txn) async {
      final snap = await txn.get(docRef);
      if (!snap.exists) {
        txn.set(docRef, {
          'monthKey': monthKey,
          'messagesSent': 0,
          'callMinutesUsed': 0,
          'videoMinutesUsed': 0,
          'storageUsedMB': 0,
          'downloadsUsedMB': 0,
          'referralsUsed': 0,
          'earningsThisMonth': 0.0,
          'withdrawalsThisMonth': 0,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      txn.update(docRef, {
        'storageUsedMB': FieldValue.increment(sizeMB),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Add download usage
  Future<void> addDownloadUsed({
    required String uid,
    int sizeMB = 0,
  }) async {
    final serverNow = await _getServerTime();
    final monthKey = _monthKeyFrom(serverNow);
    final docRef = _usageDoc(uid: uid, monthKey: monthKey);

    await _db.runTransaction((txn) async {
      final snap = await txn.get(docRef);
      if (!snap.exists) {
        txn.set(docRef, {
          'monthKey': monthKey,
          'messagesSent': 0,
          'callMinutesUsed': 0,
          'videoMinutesUsed': 0,
          'storageUsedMB': 0,
          'downloadsUsedMB': 0,
          'referralsUsed': 0,
          'earningsThisMonth': 0.0,
          'withdrawalsThisMonth': 0,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      txn.update(docRef, {
        'downloadsUsedMB': FieldValue.increment(sizeMB),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Add referral usage
  Future<void> addReferralUsed({
    required String uid,
    int count = 1,
  }) async {
    final serverNow = await _getServerTime();
    final monthKey = _monthKeyFrom(serverNow);
    final docRef = _usageDoc(uid: uid, monthKey: monthKey);

    await _db.runTransaction((txn) async {
      final snap = await txn.get(docRef);
      if (!snap.exists) {
        txn.set(docRef, {
          'monthKey': monthKey,
          'messagesSent': 0,
          'callMinutesUsed': 0,
          'videoMinutesUsed': 0,
          'storageUsedMB': 0,
          'downloadsUsedMB': 0,
          'referralsUsed': 0,
          'earningsThisMonth': 0.0,
          'withdrawalsThisMonth': 0,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      txn.update(docRef, {
        'referralsUsed': FieldValue.increment(count),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Add earnings
  Future<void> addEarnings({
    required String uid,
    double amount = 0.0,
  }) async {
    final serverNow = await _getServerTime();
    final monthKey = _monthKeyFrom(serverNow);
    final docRef = _usageDoc(uid: uid, monthKey: monthKey);

    await _db.runTransaction((txn) async {
      final snap = await txn.get(docRef);
      if (!snap.exists) {
        txn.set(docRef, {
          'monthKey': monthKey,
          'messagesSent': 0,
          'callMinutesUsed': 0,
          'videoMinutesUsed': 0,
          'storageUsedMB': 0,
          'downloadsUsedMB': 0,
          'referralsUsed': 0,
          'earningsThisMonth': 0.0,
          'withdrawalsThisMonth': 0,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      txn.update(docRef, {
        'earningsThisMonth': FieldValue.increment(amount),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Add withdrawal count
  Future<void> addWithdrawal({
    required String uid,
    double amount = 0.0,
  }) async {
    final serverNow = await _getServerTime();
    final monthKey = _monthKeyFrom(serverNow);
    final docRef = _usageDoc(uid: uid, monthKey: monthKey);

    await _db.runTransaction((txn) async {
      final snap = await txn.get(docRef);
      if (!snap.exists) {
        txn.set(docRef, {
          'monthKey': monthKey,
          'messagesSent': 0,
          'callMinutesUsed': 0,
          'videoMinutesUsed': 0,
          'storageUsedMB': 0,
          'downloadsUsedMB': 0,
          'referralsUsed': 0,
          'earningsThisMonth': 0.0,
          'withdrawalsThisMonth': 0,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      txn.update(docRef, {
        'withdrawalsThisMonth': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}

// Riverpod providers
final usageRepositoryProvider = Provider<UsageRepository>((ref) {
  return UsageRepository();
});

/// Local monthKey for UI streams; updates on app restart.
final currentMonthKeyProvider = Provider<String>((ref) {
  final now = DateTime.now();
  return _monthKeyFrom(now);
});

/// StreamProvider family to observe usage for a given uid and monthKey.
final usageStreamProvider = StreamProvider.family
    .autoDispose<SubscriptionUsage?, ({String uid, String monthKey})>(
  (ref, params) {
    final repo = ref.watch(usageRepositoryProvider);
    return repo.getUsage(uid: params.uid, monthKey: params.monthKey);
  },
);
