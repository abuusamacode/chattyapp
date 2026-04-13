import 'package:chattik/screens/drawer/Rearwards_and_Withdrawals/service/reward_history_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/reward_history_model.dart';

final rewardHistoryStreamProvider = StreamProvider.family<List<RewardHistoryModel>, String>((ref, myId) {
  return RewardHistoryService().getRewardHistory(myId);
});