import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/screens/drawer/Rearwards_and_Withdrawals/service/withdrawal_history_service.dart';
import '../model/withdrawal_history_model.dart';

final withdrawalHistoryStreamProvider =
    StreamProvider.family<List<WithdrawalHistoryModel>, String>((ref, myId) {
  return WithdrawalHistoryService().getHistory(myId);
});
