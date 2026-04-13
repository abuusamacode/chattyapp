import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/contest_model.dart';
import '../service/contest_service.dart';

final contestsStreamProvider =
    StreamProvider.family<List<ContestModel>, String>((ref, contestType) {
  return ContestService().streamContestsByType(contestType);
});

/// Provider for current active instances (shows only current instance per contest type)
/// - Daily: Shows today's instance only
/// - Weekly: Shows this week's instance only
/// - Monthly: Shows this month's instance only
final currentInstancesStreamProvider =
    StreamProvider.family<List<ContestWithInstance>, String>(
        (ref, contestType) {
  return ContestService().streamCurrentContestInstances(contestType);
});

/// Provider for completed instances (for results)
final completedInstancesStreamProvider =
    StreamProvider.family<List<ContestWithInstance>, String>(
        (ref, contestType) {
  return ContestService().streamCompletedContestInstances(contestType);
});
