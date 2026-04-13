import 'package:phone_numbers_parser/phone_numbers_parser.dart';

class PhoneNumberService {
  /// Validates and formats phone number using phone_numbers_parser
  static String? validateAndFormatPhoneNumber(
      String phoneNumber, String dialCode) {
    try {
      String input = phoneNumber.trim();
      String fullPhoneNumber;

      // Accept both with and without country code
      if (input.startsWith('+') || input.startsWith('00')) {
        // Already has country code
        fullPhoneNumber =
            input.startsWith('00') ? '+${input.substring(2)}' : input;
      } else {
        // Prepend dial code
        fullPhoneNumber = dialCode + input;
      }

      final parsedNumber = PhoneNumber.parse(fullPhoneNumber);
      if (!parsedNumber.isValid()) {
        return null; // Invalid phone number
      }

      return parsedNumber.international;
    } catch (e) {
      print('Phone number validation error: $e');
      return null;
    }
  }

  /// Gets the national format of phone number (without country code)
  static String getNationalFormat(String phoneNumber, String dialCode) {
    try {
      String input = phoneNumber.trim();
      String fullPhoneNumber;

      if (input.startsWith('+') || input.startsWith('00')) {
        fullPhoneNumber =
            input.startsWith('00') ? '+${input.substring(2)}' : input;
      } else {
        fullPhoneNumber = dialCode + input;
      }

      final parsedNumber = PhoneNumber.parse(fullPhoneNumber);
      if (parsedNumber.isValid()) {
        return parsedNumber.nsn;
      }
    } catch (e) {
      print('Error getting national format: $e');
    }
    return phoneNumber;
  }

  /// Validates if a phone number is valid with given dial code
  static bool isValidPhoneNumber(String phoneNumber, String dialCode) {
    try {
      String input = phoneNumber.trim();
      String fullPhoneNumber;

      if (input.startsWith('+') || input.startsWith('00')) {
        fullPhoneNumber =
            input.startsWith('00') ? '+${input.substring(2)}' : input;
      } else {
        fullPhoneNumber = dialCode + input;
      }

      final parsedNumber = PhoneNumber.parse(fullPhoneNumber);
      return parsedNumber.isValid();
    } catch (e) {
      return false;
    }
  }

  /// Validates phone number without country code requirement
  static bool isValidPhoneNumberOnly(String phoneNumber) {
    try {
      // Try to parse as-is first
      if (phoneNumber.startsWith('+')) {
        final parsedNumber = PhoneNumber.parse(phoneNumber);
        return parsedNumber.isValid();
      }

      // If no country code, try with common country codes
      final commonCountryCodes = ['+92', '+1', '+44', '+91', '+86', '+33'];

      for (final code in commonCountryCodes) {
        try {
          final fullNumber = code + phoneNumber;
          final parsedNumber = PhoneNumber.parse(fullNumber);
          if (parsedNumber.isValid()) {
            return true;
          }
        } catch (e) {
          continue;
        }
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Formats phone number for display
  static String formatForDisplay(String phoneNumber, String dialCode) {
    try {
      final formatted = validateAndFormatPhoneNumber(phoneNumber, dialCode);
      return formatted ?? phoneNumber;
    } catch (e) {
      return phoneNumber;
    }
  }

  /// Get country code from phone number
  static String? getCountryCode(String phoneNumber) {
    try {
      if (!phoneNumber.startsWith('+')) {
        return null;
      }

      final parsedNumber = PhoneNumber.parse(phoneNumber);
      if (parsedNumber.isValid()) {
        return '+${parsedNumber.countryCode}';
      }
    } catch (e) {
      print('Error getting country code: $e');
    }
    return null;
  }
}
