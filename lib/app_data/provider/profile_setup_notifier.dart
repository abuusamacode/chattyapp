import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedNamePrivacyNotifier = StateProvider<String>((ref) {
  return "Public";
});

final selectedAddressPrivacyNotifier = StateProvider<String>((ref) {
  return "Public";
});

final selectedDobPrivacyNotifier = StateProvider<String>((ref) {
  return "Public";
});

final selectedGenderPrivacyNotifier = StateProvider<String>((ref) {
  return "Public";
});

final selectedBioPrivacyNotifier = StateProvider<String>((ref) {
  return "Public";
});

final selectedProfilePrivacyNotifier = StateProvider<String>((ref) {
  return "Public";
});

final selectedUsernamePrivacyNotifier =
    StateProvider<String>((ref) => "Public");
final selectedEmailPrivacyNotifier = StateProvider<String>((ref) => "Public");
final selectedPhonePrivacyNotifier = StateProvider<String>((ref) => "Public");
