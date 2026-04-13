import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/reward_history_model.dart';

class RewardHistoryService {
  final _firestore = FirebaseFirestore.instance;

  Stream<List<RewardHistoryModel>> getRewardHistory(String myId) {
    return _firestore
        .collection('Users')
        .doc(myId)
        .collection('RewardHistory')
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return RewardHistoryModel.fromJson(
          data,
        );
      }).toList();
    });
  }
}
