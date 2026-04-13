import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/screens/auth/signUp/service/signup_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';

final phoneNumberNotifier = StateProvider<PhoneNoModel>((ref) {
  return PhoneNoModel(number: '', dialCode: "+92", canFind: true);
});

/// Helper extension for PhoneNoModel to get formatted phone number
extension PhoneNoModelExtension on PhoneNoModel {
  /// Gets the properly formatted international phone number using phone_numbers_parser
  String get formattedPhoneNumber {
    try {
      final fullPhoneNumber = dialCode + number;
      final parsedNumber = PhoneNumber.parse(fullPhoneNumber);

      if (parsedNumber.isValid()) {
        return parsedNumber.international;
      }
    } catch (e) {
      print('Error formatting phone number: $e');
    }
    // Fallback to original format if parsing fails
    return completePhoneNo;
  }

  /// Gets the national format (without country code)
  String get nationalFormat {
    try {
      final fullPhoneNumber = dialCode + number;
      final parsedNumber = PhoneNumber.parse(fullPhoneNumber);

      if (parsedNumber.isValid()) {
        return parsedNumber.nsn;
      }
    } catch (e) {
      print('Error getting national format: $e');
    }
    return number;
  }

  /// Validates if the current phone number is valid
  bool get isValid {
    try {
      final fullPhoneNumber = dialCode + number;
      final parsedNumber = PhoneNumber.parse(fullPhoneNumber);
      return parsedNumber.isValid();
    } catch (e) {
      return false;
    }
  }
}

// allowed countries list provider
final allowedCountriesProvider = FutureProvider<List<String>?>((ref) async {
  final signupService = SignupService();
  return await signupService.fetchAllowedCountries();
});
