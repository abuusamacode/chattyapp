import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../service/otp_rate_limiter_service.dart';

final otpLimiterProvider = Provider<OtpRateLimiterService>((ref) {
  return OtpRateLimiterService();
});
