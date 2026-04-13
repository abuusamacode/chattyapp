import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../service/home_service.dart';

final unseenMessageCountStreamProvider = StreamProvider.family<int, String>((ref, myId) {
  return HomeService().streamTotalUnseenMessageCount(myId);
});
