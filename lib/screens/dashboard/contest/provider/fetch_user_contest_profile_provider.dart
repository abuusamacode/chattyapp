import 'package:chattik/screens/dashboard/contest/service/contest_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/contest_profile_model.dart';

final fetchUserContestProfileProvider = FutureProvider.family<ContestProfileModel?, String>((ref, userId) {
  return ContestService().fetchContestProfileByUserId(userId);
});