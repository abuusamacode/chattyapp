import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/withdrawal_history_model.dart';

class WithdrawalHistoryService {
  final _firestore = FirebaseFirestore.instance;

  Stream<List<WithdrawalHistoryModel>> getHistory(String userId) {
    return _firestore
        .collection('Users')
        .doc(userId)
        .collection('WithdrawalHistory')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => WithdrawalHistoryModel.fromJson(d.data()))
            .toList());
  }
}
