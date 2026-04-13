import 'package:phone_numbers_parser/phone_numbers_parser.dart';

class Validator {
  String? Function(dynamic) emptyValidator = (value) {
    if (value == null || value.trim().isEmpty) {
      return 'Field cannot be empty';
    }
    return null;
  };

  String? Function(dynamic) emailValidator = (value) {
    if (value == null || value.toString().trim().isEmpty) {
      return 'Field cannot be empty';
    }

    // Updated regex for validating email
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value.toString().trim())) {
      return 'Invalid email address';
    }

    return null;
  };

  String? Function(dynamic) passwordValidator = (value) {
    if (value == null || value.toString().trim().isEmpty) {
      return 'Password is required';
    }

    final password = value.toString();

    if (password.length < 8) {
      return 'Password must be at least 8 characters long';
    }

    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return 'Password must contain at least one lowercase letter';
    }

    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'Password must contain at least one uppercase letter';
    }

    if (!RegExp(r'\d').hasMatch(value)) {
      return 'Password must contain at least one number';
    }

    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) {
      return 'Password must contain at least one special character';
    }

    return null;
  };

  String? Function(dynamic) nameValidator = (value) {
    if (value == null || value.toString().trim().isEmpty) {
      return 'Name is required';
    }

    final name = value.toString().trim();
    final parts = name.split(' ').where((part) => part.isNotEmpty).toList();

    if (parts.length < 2) {
      return 'Please enter full name';
    }

    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(name)) {
      return 'Name must only contain letters';
    }

    return null;
  };

  String? Function(dynamic) dobValidator = (value) {
    if (value == null || value.toString().trim().isEmpty) {
      return 'Date of birth is required';
    }

    try {
      final parts = value.toString().split('/');
      if (parts.length != 3) {
        return 'Invalid date format';
      }

      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);

      final dob = DateTime(year, month, day);
      final now = DateTime.now();
      final age = now.year -
          dob.year -
          ((now.month < dob.month ||
                  (now.month == dob.month && now.day < dob.day))
              ? 1
              : 0);

      if (age < 16) {
        return 'You must be at least 16 years old';
      }

      return null;
    } catch (e) {
      return 'Invalid date';
    }
  };

  String? Function(dynamic) get identifierValidator => (value) {
        if (value == null || value.toString().trim().isEmpty) {
          return 'Field cannot be empty';
        }

        final input = value.toString().trim();

        if (input.contains('@')) {
          // Email validation
          final emailRegex =
              RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
          if (!emailRegex.hasMatch(input)) {
            return 'Invalid email address';
          }
        } else if (RegExp(r'^\+?[0-9]+$').hasMatch(input)) {
          // Phone number validation using phone_numbers_parser
          return _validatePhoneNumber(input);
        } else {
          // Username validation
          if (input.length < 4) {
            return 'Username must be at least 4 characters';
          }
        }

        return null;
      };

  /// Validates phone number using phone_numbers_parser
  String? _validatePhoneNumber(String phoneNumber) {
    try {
      // Ensure phone number starts with +
      String formattedNumber = phoneNumber;
      if (!formattedNumber.startsWith('+')) {
        return 'Phone number must start with + followed by country code';
      }

      // Parse and validate the phone number
      final parsedNumber = PhoneNumber.parse(formattedNumber);

      if (!parsedNumber.isValid()) {
        return 'Invalid phone number format';
      }

      return null; // Valid phone number
    } catch (e) {
      return 'Invalid phone number format';
    }
  }

  /// Validates phone number with dial code
  String? validatePhoneNumberWithDialCode(String phoneNumber, String dialCode) {
    if (phoneNumber.trim().isEmpty) {
      return 'Phone number is required';
    }

    try {
      final fullPhoneNumber = dialCode + phoneNumber.trim();
      final parsedNumber = PhoneNumber.parse(fullPhoneNumber);

      if (!parsedNumber.isValid()) {
        return 'Invalid phone number';
      }

      return null;
    } catch (e) {
      return 'Invalid phone number format';
    }
  }
}
