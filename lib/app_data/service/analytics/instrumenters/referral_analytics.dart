import 'domain_analytics.dart';

class ReferralAnalytics extends DomainAnalytics {
  ReferralAnalytics() : super(domain: 'referral');

  Future<void> logReferralInvited({
    required String referrerId,
    String? referralCode,
    String? channel,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('referral_invited', parameters: {
      'referrer_id': referrerId,
      if (referralCode != null) 'referral_code': referralCode,
      if (channel != null) 'channel': channel,
      ...?additionalParams,
    });
  }

  Future<void> logReferralJoined({
    required String referrerId,
    String? referredUserId,
    double? bonusAmount,
    Map<String, Object?>? additionalParams,
  }) async {
    await logEvent('referral_joined', parameters: {
      'referrer_id': referrerId,
      if (referredUserId != null) 'referred_user_id': referredUserId,
      if (bonusAmount != null) 'bonus_amount': bonusAmount,
      ...?additionalParams,
    });
  }
}
