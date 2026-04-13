import 'domain_analytics.dart';

/// Analytics instrumenter for contest events
class ContestAnalytics extends DomainAnalytics {
  ContestAnalytics() : super(domain: 'contest');

  Future<void> logContestProfileCreated({
    required String userId,
    String? country,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('contest_profile_created', parameters: {
      'user_id': userId,
      if (country != null) 'country': country,
      ...?additionalParams,
    });
  }

  Future<void> logContestParticipation({
    required String contestId,
    required String userId,
    String? country,
    dynamic joinedAt,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('contest_participation', parameters: {
      'contest_id': contestId,
      'user_id': userId,
      if (country != null) 'country': country,
      if (joinedAt != null) 'joined_at': joinedAt.toString(),
      ...?additionalParams,
    });
  }

  Future<void> logContestGiftSent({
    required String contestId,
    required String userId,
    required String giftType,
    required int amount,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('contest_gift_sent', parameters: {
      'contest_id': contestId,
      'user_id': userId,
      'gift_type': giftType,
      'amount': amount,
      ...?additionalParams,
    });
  }

  Future<void> logContestPerformance({
    required String contestId,
    required String userId,
    required int rank,
    required int score,
    required bool isWinner,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('contest_performance', parameters: {
      'contest_id': contestId,
      'user_id': userId,
      'rank': rank,
      'score': score,
      'is_winner': isWinner,
      ...?additionalParams,
    });
  }
}
