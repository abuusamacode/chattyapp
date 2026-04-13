import 'package:chattik/app_data/resources/resource.dart';
import 'package:chattik/screens/onboarding/model/onboarding_model.dart';
import 'package:chattik/screens/onboarding/service/onboarding_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider for OnboardingService instance
final onboardingServiceProvider = Provider<OnboardingService>((ref) {
  return OnboardingService();
});

/// FutureProvider for fetching onboarding data
/// Fetches dynamic data from Firestore, with fallback to hardcoded data
final onboardingDataProvider =
    FutureProvider<List<OnboardingModel>>((ref) async {
  try {
    final service = ref.watch(onboardingServiceProvider);
    final dynamicData = await service.fetchOnboardingData();

    // If dynamic data is available, use it
    if (dynamicData.isNotEmpty) {
      return dynamicData;
    }

    // Fallback to hardcoded data if dynamic data is empty
    return R.lists.onboardingItems;
  } catch (e) {
    // Log the error and fallback to hardcoded data
    print('Error fetching onboarding data: $e');
    return R.lists.onboardingItems;
  }
});
