import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/subscription_model.dart';
import '../service/subscription_service.dart';

final activeSubscriptionNotifier =
    FutureProvider<SubscriptionPlanModel?>((ref) async {
  try {
    return await SubscriptionService().getSubscriptionData();
  } catch (error) {
    // Handle error if needed
    return null;
  }
});
