import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/contest_profile_model.dart';
import '../service/contest_service.dart';

class ContestProfileNotifier extends StateNotifier<ContestProfileModel?> {
  ContestProfileNotifier(this._contestService) : super(null);

  final ContestService _contestService;

  Future<void> fetchMyContestProfile() async {
    final profile = await _contestService.getMyContestProfile();
    state = profile;
  }

  void updateProfileLocally(ContestProfileModel updatedProfile) {
    state = updatedProfile;
  }

  void clearProfile() {
    state = null;
  }
}

final contestProfileProvider =
StateNotifierProvider<ContestProfileNotifier, ContestProfileModel?>(
      (ref) => ContestProfileNotifier(ContestService()),
);