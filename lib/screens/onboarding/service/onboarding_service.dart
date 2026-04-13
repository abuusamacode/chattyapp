import 'package:chattik/screens/onboarding/model/onboarding_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OnboardingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Future<List<OnboardingModel>> fetchOnboardingData() async {
    try {
      final snapshot =
          await _firestore.collection('AppData').doc('onboarding_config').get();

      final data = snapshot.data();
      if (data == null) return [];

      final items = <OnboardingModel>[];

      // Sort keys to ensure consistent ordering
      final keys = data.keys.toList()..sort();

      for (final key in keys) {
        final value = data[key];

        if (value is Map<String, dynamic>) {
          final isActive = value['active'] is bool && value['active'] == true;

          if (isActive) {
            items.add(OnboardingModel.fromMap(value));
          }
        }
      }

      return items;
    } catch (e) {
      // bubble this up, don’t bury it
      throw Exception('Failed to fetch onboarding data: $e');
    }
  }
}
