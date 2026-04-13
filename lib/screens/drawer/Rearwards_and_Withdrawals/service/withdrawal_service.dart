import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/withdrawal_request_model.dart';
import 'package:chattik/app_data/service/points/admin_config_service.dart';
import 'package:chattik/app_data/service/points/points_ledger_service.dart';
import 'package:chattik/app_data/service/firestore_notification_service.dart';
import 'package:chattik/app_data/model/firestore_notification_model.dart';

class WithdrawalService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = AuthService();
  final _notificationService = FirestoreNotificationService.instance;

  CollectionReference<Map<String, dynamic>> _requestsCol(String userId) =>
      _firestore
          .collection('WithdrawalRequests')
          .doc(userId)
          .collection('Requests');

  CollectionReference<Map<String, dynamic>> _historyCol(String userId) =>
      _firestore
          .collection('Users')
          .doc(userId)
          .collection('WithdrawalHistory');

  DocumentReference<Map<String, dynamic>> _paymentMethodRef(
          String userId, String methodId) =>
      _firestore
          .collection('Users')
          .doc(userId)
          .collection('PaymentMethods')
          .doc(methodId);

  DocumentReference<Map<String, dynamic>> _userPointsRef(String userId) =>
      _firestore
          .collection('Users')
          .doc(userId)
          .collection('user_points')
          .doc('balance');

  DocumentReference<Map<String, dynamic>> _userDoc(String userId) =>
      _firestore.collection('Users').doc(userId);

  CollectionReference<Map<String, dynamic>> _transactionsCol() =>
      _firestore.collection('transactions');

  CollectionReference<Map<String, dynamic>> _rewardHistoryCol(String userId) =>
      _firestore.collection('Users').doc(userId).collection('RewardHistory');

  Future<String> createWithdrawalRequest({
    required String methodId,
    required String maskedDisplay,
    required int points,
    required double amountUsd,
  }) async {
    final user = _auth.getCurrentUser();
    if (user?.phoneNumber == null) {
      throw Exception('User not authenticated');
    }
    final userId = user!.phoneNumber!;

    // Fetch raw (encrypted) method doc
    final methodSnap = await _paymentMethodRef(userId, methodId).get();
    if (!methodSnap.exists) {
      throw Exception('Payment method not found');
    }
    final m = methodSnap.data()!; // contains encrypted fields

    final cfg = await AdminConfigService.instance.getOnce();

    final now = Timestamp.now();
    final reqRef = _requestsCol(userId).doc();

    final model = WithdrawalRequestModel(
      requestId: reqRef.id,
      userId: userId,
      methodId: methodId,
      methodType: (m['type'] as String?) ?? 'unknown',
      methodProvider: m['accountProvider'] as String?,
      encAccountNumber: m['accountNumber'] as String?,
      encHolderName: m['holderName'] as String?,
      encMobileNumber: m['mobileNumber'] as String?,
      encMobileDialCode: m['mobileDialCode'] as String?,
      encEmail: m['email'] as String?,
      maskedDisplay: maskedDisplay,
      points: points,
      amountUsd: amountUsd,
      status: WithdrawalStatus.pending,
      transactionId: null,
      adminNote: null,
      createdAt: now,
      updatedAt: now,
    );

    // Perform a single atomic transaction for balance change + logs + request
    await _firestore.runTransaction((tx) async {
      // Validate earned balance and threshold
      final upSnap = await tx.get(_userPointsRef(userId));
      final data = upSnap.data() ?? <String, dynamic>{};
      final earned = (data['earned_points'] as num?)?.toInt() ?? 0;
      final purchased = (data['purchased_points'] as num?)?.toInt() ?? 0;

      if (earned < cfg.minWithdrawThreshold) {
        throw Exception('Below minimum withdraw threshold');
      }
      if (points <= 0 || points > earned) {
        throw Exception('Insufficient withdrawable points');
      }

      // Deduct from earned only
      final newEarned = earned - points;
      tx.set(
          _userPointsRef(userId),
          {
            'user_id': userId,
            'earned_points': newEarned,
            'purchased_points': purchased,
            'updated_at': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true));

      // Keep legacy Users.points in sync
      tx.update(_userDoc(userId), {'points': FieldValue.increment(-points)});

      // Log transactions and reward history
      final txnDoc = _transactionsCol().doc();
      tx.set(txnDoc, {
        'txn_id': txnDoc.id,
        'user_id': userId,
        'txn_type': 'WITHDRAWAL',
        'points': points,
        'source': methodId,
        'category': 'EARNED',
        'created_at': FieldValue.serverTimestamp(),
      });

      final rhDoc = _rewardHistoryCol(userId).doc();
      tx.set(rhDoc, {
        'docId': rhDoc.id,
        'reward': points,
        'description':
            'Withdrawal request (${maskedDisplay.isEmpty ? model.methodType : maskedDisplay})',
        'type': 'withdrawal',
        'status': 'subtracted',
        'addedAt': FieldValue.serverTimestamp(),
      });

      tx.set(
          _userDoc(userId),
          {
            'updatedAt': now,
          },
          SetOptions(merge: true));

      // Create request and mirror to user history
      tx.set(reqRef, model.toJson());
      final historyRef = _historyCol(userId).doc(reqRef.id);
      tx.set(historyRef, {
        'requestId': reqRef.id,
        'methodId': methodId,
        'methodType': model.methodType,
        'methodProvider': model.methodProvider,
        'encAccountNumber': model.encAccountNumber,
        'encHolderName': model.encHolderName,
        'encMobileNumber': model.encMobileNumber,
        'encMobileDialCode': model.encMobileDialCode,
        'encEmail': model.encEmail,
        'maskedDisplay': maskedDisplay,
        'points': points,
        'amountUsd': amountUsd,
        'status': model.status.name,
        'createdAt': now,
        'updatedAt': now,
      });
    });

    // Send in-app notification to user
    try {
      await _notificationService.sendNotification(
        recipientUid: userId,
        title: 'Withdrawal Requested',
        body:
            'Your withdrawal request for $points points (\$${amountUsd.toStringAsFixed(2)}) has been submitted.',
        type: FirestoreNotificationType.withdrawal,
        category: FirestoreNotificationCategory.paymentsWithdrawals,
        payload: {
          'requestId': reqRef.id,
          'points': points,
          'amountUsd': amountUsd,
          'status': 'pending',
        },
        navigationRoute: '/withdrawals',
      );
    } catch (e) {
      print('Error sending withdrawal requested notification: $e');
      // Don't fail the withdrawal if notification fails
    }

    return reqRef.id;
  }

  /// Non-throwing variant. Validates eligibility and returns ok/message.
  Future<({bool ok, String? message, String? requestId})>
      createWithdrawalRequestSafe({
    required String methodId,
    required String maskedDisplay,
    required int points,
    required double amountUsd,
  }) async {
    final user = _auth.getCurrentUser();
    if (user?.phoneNumber == null) {
      return (ok: false, message: 'Not authenticated', requestId: null);
    }
    final userId = user!.phoneNumber!;

    // Validate method exists
    final methodSnap = await _paymentMethodRef(userId, methodId).get();
    if (!methodSnap.exists) {
      return (ok: false, message: 'Payment method not found', requestId: null);
    }
    final m = methodSnap.data()!;

    // Live balance check (earned only)
    final afford = await PointsLedgerService.instance
        .trySpendEarnedOnly(userId: userId, points: points);
    if (!afford.ok) {
      return (ok: false, message: afford.message, requestId: null);
    }

    // Build model and perform atomic write of request + history
    final now = Timestamp.now();
    final reqRef = _requestsCol(userId).doc();

    final model = WithdrawalRequestModel(
      requestId: reqRef.id,
      userId: userId,
      methodId: methodId,
      methodType: (m['type'] as String?) ?? 'unknown',
      methodProvider: m['accountProvider'] as String?,
      encAccountNumber: m['accountNumber'] as String?,
      encHolderName: m['holderName'] as String?,
      encMobileNumber: m['mobileNumber'] as String?,
      encMobileDialCode: m['mobileDialCode'] as String?,
      encEmail: m['email'] as String?,
      maskedDisplay: maskedDisplay,
      points: points,
      amountUsd: amountUsd,
      status: WithdrawalStatus.pending,
      transactionId: null,
      adminNote: null,
      createdAt: now,
      updatedAt: now,
    );

    // Mirror to user history document
    await _firestore.runTransaction((tx) async {
      tx.set(reqRef, model.toJson());
      final historyRef = _historyCol(userId).doc(reqRef.id);
      tx.set(historyRef, {
        'requestId': reqRef.id,
        'methodId': methodId,
        'methodType': model.methodType,
        'methodProvider': model.methodProvider,
        'encAccountNumber': model.encAccountNumber,
        'encHolderName': model.encHolderName,
        'encMobileNumber': model.encMobileNumber,
        'encMobileDialCode': model.encMobileDialCode,
        'encEmail': model.encEmail,
        'maskedDisplay': maskedDisplay,
        'points': points,
        'amountUsd': amountUsd,
        'status': model.status.name,
        'createdAt': now,
        'updatedAt': now,
      });
    });

    // Send in-app notification to user
    try {
      await _notificationService.sendNotification(
        recipientUid: userId,
        title: 'Withdrawal Requested',
        body:
            'Your withdrawal request for $points points (\$${amountUsd.toStringAsFixed(2)}) has been submitted.',
        type: FirestoreNotificationType.withdrawal,
        category: FirestoreNotificationCategory.paymentsWithdrawals,
        payload: {
          'requestId': reqRef.id,
          'points': points,
          'amountUsd': amountUsd,
          'status': 'pending',
        },
        navigationRoute: '/withdrawals',
      );
    } catch (e) {
      print('Error sending withdrawal requested notification: $e');
      // Don't fail the withdrawal if notification fails
    }

    return (ok: true, message: null, requestId: reqRef.id);
  }
}
