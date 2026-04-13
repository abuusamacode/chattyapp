import 'package:cloud_functions/cloud_functions.dart';

class StripeConnectService {
  // Use the same region as your deployed Cloud Functions (default is us-central1)
  final _functions = FirebaseFunctions.instanceFor(region: 'us-central1');

  Future<String?> createOrGetAccount() async {
    final callable = _functions.httpsCallable('createOrGetConnectAccount');
    final res = await callable();
    return (res.data as Map)['accountId'] as String?;
  }

  Future<
      ({
        bool exists,
        bool payoutsEnabled,
        bool detailsSubmitted,
        List<String> requirements
      })> getStatus() async {
    final callable = _functions.httpsCallable('getConnectAccountStatus');
    final res = await callable();
    final data = (res.data as Map);
    final exists = (data['exists'] as bool?) ?? false;
    final payoutsEnabled = (data['payoutsEnabled'] as bool?) ?? false;
    final detailsSubmitted = (data['detailsSubmitted'] as bool?) ?? false;
    final requirements =
        (data['requirements'] as List?)?.map((e) => e.toString()).toList() ??
            const <String>[];
    return (
      exists: exists,
      payoutsEnabled: payoutsEnabled,
      detailsSubmitted: detailsSubmitted,
      requirements: requirements
    );
  }

  Future<Uri> createOnboardingLink(
      {required String refreshUrl, required String returnUrl}) async {
    final callable = _functions.httpsCallable('createOnboardingLink');
    final res = await callable.call({
      'refreshUrl': refreshUrl,
      'returnUrl': returnUrl,
    });
    final data = (res.data as Map);
    return Uri.parse(data['url'] as String);
  }

  Future<Uri> createUpdateLink(
      {required String refreshUrl, required String returnUrl}) async {
    final callable = _functions.httpsCallable('createUpdateLink');
    final res = await callable.call({
      'refreshUrl': refreshUrl,
      'returnUrl': returnUrl,
    });
    final data = (res.data as Map);
    return Uri.parse(data['url'] as String);
  }

  Future<({bool ok, String? requestId, String? message, String? payoutId})>
      requestPayout({required int points}) async {
    try {
      final callable = _functions.httpsCallable('requestPayout');
      final res = await callable.call({'points': points});
      final data = (res.data as Map);
      return (
        ok: (data['ok'] as bool?) ?? false,
        requestId: data['requestId'] as String?,
        message: null,
        payoutId: data['payoutId'] as String?,
      );
    } on FirebaseFunctionsException catch (e) {
      return (
        ok: false,
        requestId: null,
        message: e.message ?? 'Stripe payout failed',
        payoutId: null
      );
    } catch (_) {
      return (
        ok: false,
        requestId: null,
        message: 'Stripe payout failed',
        payoutId: null
      );
    }
  }
}
