class OtpRateLimiterService {
  List<DateTime> _otpRequests = [];

  /// Call this when an OTP is sent successfully
  void recordRequest() {
    _otpRequests.add(DateTime.now());
  }

  /// Returns time left until next request is allowed
  Duration getCooldown() {
    final now = DateTime.now();
    _otpRequests = _otpRequests.where((dt) => now.difference(dt).inHours < 1).toList();

    if (_otpRequests.length < 2) {
      return _otpRequests.isEmpty
          ? Duration.zero
          : _otpRequests.last.add(Duration(minutes: 1)).difference(now);
    } else if (_otpRequests.length == 2) {
      return _otpRequests.last.add(Duration(minutes: 5)).difference(now);
    } else {
      return _otpRequests.last.add(Duration(hours: 1)).difference(now);
    }
  }

  bool canRequestOTP() {
    return getCooldown().inSeconds <= 0;
  }
}