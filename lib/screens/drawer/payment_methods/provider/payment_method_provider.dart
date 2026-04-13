// State class for form management
import 'package:chattik/app_data/service/phone_number_service.dart';
import 'package:chattik/screens/drawer/payment_methods/model/payment_method_model.dart';
import 'package:chattik/screens/drawer/payment_methods/service/payment_method_service.dart';
import 'package:credit_card_type_detector/credit_card_type_detector.dart';
import 'package:credit_card_type_detector/models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PaymentMethodFormState {
  final PaymentAccountType selectedType;
  final bool isFormValid;
  final bool selectPrimary;
  final bool isSubmitting;
  final CreditCardType? detectedCardType;
  final String? accountProvider; // Card brand: visa, mastercard, etc.
  final String cardNumber;
  final String holderName;
  final String mobileNumber;
  final String mobileDialCode;
  final String paypalEmail;
  final String? validationError;

  const PaymentMethodFormState({
    this.selectedType = PaymentAccountType.debitCard,
    this.isFormValid = false,
    this.selectPrimary = true,
    this.isSubmitting = false,
    this.detectedCardType,
    this.accountProvider,
    this.cardNumber = '',
    this.holderName = '',
    this.mobileNumber = '',
    this.mobileDialCode = '+92', // Default to Pakistan
    this.paypalEmail = '',
    this.validationError,
  });

  PaymentMethodFormState copyWith({
    PaymentAccountType? selectedType,
    bool? isFormValid,
    bool? selectPrimary,
    bool? isSubmitting,
    CreditCardType? detectedCardType,
    String? accountProvider,
    String? cardNumber,
    String? holderName,
    String? mobileNumber,
    String? mobileDialCode,
    String? paypalEmail,
    String? validationError,
  }) {
    return PaymentMethodFormState(
      selectedType: selectedType ?? this.selectedType,
      isFormValid: isFormValid ?? this.isFormValid,
      selectPrimary: selectPrimary ?? this.selectPrimary,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      detectedCardType: detectedCardType ?? this.detectedCardType,
      accountProvider: accountProvider ?? this.accountProvider,
      cardNumber: cardNumber ?? this.cardNumber,
      holderName: holderName ?? this.holderName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      mobileDialCode: mobileDialCode ?? this.mobileDialCode,
      paypalEmail: paypalEmail ?? this.paypalEmail,
      validationError: validationError,
    );
  }

  /// Get formatted mobile number for display
  String get formattedMobileNumber {
    if (mobileNumber.isEmpty) return '';
    return PhoneNumberService.formatForDisplay(mobileNumber, mobileDialCode);
  }

  /// Get the complete mobile number with country code
  String get completeMobileNumber {
    if (mobileNumber.isEmpty) return '';
    final formatted = PhoneNumberService.validateAndFormatPhoneNumber(
        mobileNumber, mobileDialCode);
    return formatted ?? (mobileDialCode + mobileNumber);
  }
}

// Notifier for managing payment method form state
class PaymentMethodFormNotifier extends StateNotifier<PaymentMethodFormState> {
  PaymentMethodFormNotifier() : super(const PaymentMethodFormState());

  void updateSelectedType(PaymentAccountType type) {
    state = state.copyWith(
      selectedType: type,
      cardNumber: '',
      holderName: '',
      mobileNumber: '',
      paypalEmail: '',
      detectedCardType: null,
      isFormValid: false,
      validationError: null,
    );
  }

  void updateCardNumber(String value) {
    final clean = value.replaceAll(RegExp(r'\s+'), '');
    final types = detectCCType(clean);
    final detectedType = types.isNotEmpty ? types.first : null;

    // Map credit card type to account provider string
    String? provider;
    if (detectedType != null) {
      if (detectedType == CreditCardType.visa()) {
        provider = 'visa';
      } else if (detectedType == CreditCardType.mastercard()) {
        provider = 'mastercard';
      } else if (detectedType == CreditCardType.americanExpress()) {
        provider = 'amex';
      } else if (detectedType == CreditCardType.discover()) {
        provider = 'discover';
      } else if (detectedType == CreditCardType.dinersClub()) {
        provider = 'dinersclub';
      } else if (detectedType == CreditCardType.jcb()) {
        provider = 'jcb';
      }
    }

    state = state.copyWith(
      cardNumber: value,
      detectedCardType: detectedType,
      accountProvider: provider,
      validationError: null,
    );
    _validateForm();
  }

  void updateHolderName(String value) {
    state = state.copyWith(
      holderName: value,
      validationError: null,
    );
    _validateForm();
  }

  void updateMobileNumber(String value) {
    state = state.copyWith(
      mobileNumber: value,
      validationError: null,
    );
    _validateForm();
  }

  void updateMobileDialCode(String dialCode) {
    state = state.copyWith(
      mobileDialCode: dialCode,
      validationError: null,
    );
    _validateForm();
  }

  void updatePaypalEmail(String value) {
    state = state.copyWith(
      paypalEmail: value,
      validationError: null,
    );
    _validateForm();
  }

  void togglePrimary() {
    state = state.copyWith(selectPrimary: !state.selectPrimary);
  }

  void setSubmitting(bool isSubmitting) {
    state = state.copyWith(isSubmitting: isSubmitting);
  }

  void setValidationError(String? error) {
    state = state.copyWith(validationError: error);
  }

  // Public method to trigger validation
  void validateForm() {
    _validateForm();
  }

  void _validateForm() {
    bool isValid = false;
    String? error;

    switch (state.selectedType) {
      case PaymentAccountType.debitCard:
        final cardValid =
            state.cardNumber.isNotEmpty && luhnCheck(state.cardNumber);
        final nameValid = state.holderName.trim().isNotEmpty;

        if (!cardValid && state.cardNumber.isNotEmpty) {
          error = 'Invalid card number';
        } else if (!nameValid && state.holderName.isNotEmpty) {
          error = 'Card holder name is required';
        }

        isValid = cardValid && nameValid;
        break;

      case PaymentAccountType.jazzCash:
      case PaymentAccountType.easyPaisa:
        final nameValid = state.holderName.trim().isNotEmpty;
        bool mobileValid = false;

        if (state.mobileNumber.isNotEmpty) {
          mobileValid = PhoneNumberService.isValidPhoneNumber(
              state.mobileNumber, state.mobileDialCode);

          if (!mobileValid) {
            error = 'Invalid mobile number format';
          }
        }

        if (!nameValid && state.holderName.isNotEmpty) {
          error = 'Account holder name is required';
        }

        isValid = mobileValid && nameValid;
        break;

      case PaymentAccountType.paypal:
        final emailValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
            .hasMatch(state.paypalEmail.trim());
        final nameValid = state.holderName.trim().isNotEmpty;

        if (!emailValid && state.paypalEmail.isNotEmpty) {
          error = 'Invalid email format';
        } else if (!nameValid && state.holderName.isNotEmpty) {
          error = 'Account holder name is required';
        }

        isValid = emailValid && nameValid;
        break;
    }

    state = state.copyWith(
      isFormValid: isValid,
      validationError: error,
    );
  }

  // Luhn algorithm for card validation
  bool luhnCheck(String input) {
    final digitsOnly = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return false;
    int sum = 0;
    bool alternate = false;
    for (int i = digitsOnly.length - 1; i >= 0; i--) {
      int n = int.parse(digitsOnly[i]);
      if (alternate) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      alternate = !alternate;
    }
    return sum % 10 == 0;
  }

  void resetForm() {
    state = const PaymentMethodFormState();
  }

  /// Validates and formats the current mobile number
  String? getValidatedMobileNumber() {
    if (state.mobileNumber.isEmpty) return null;

    return PhoneNumberService.validateAndFormatPhoneNumber(
      state.mobileNumber,
      state.mobileDialCode,
    );
  }

  /// Gets the national format of the current mobile number
  String? getNationalFormatMobileNumber() {
    if (state.mobileNumber.isEmpty) return null;

    return PhoneNumberService.getNationalFormat(
      state.mobileNumber,
      state.mobileDialCode,
    );
  }
}

// Provider for the form state
final paymentMethodFormProvider =
    StateNotifierProvider<PaymentMethodFormNotifier, PaymentMethodFormState>(
        (ref) {
  return PaymentMethodFormNotifier();
});

// Provider for payment methods stream with proper error handling
final paymentMethodsProvider = StreamProvider<List<PaymentMethodModel>>((ref) {
  try {
    return PaymentMethodService().watchMyPaymentMethods();
  } catch (e) {
    // Return empty stream on error to prevent provider crashes
    return const Stream<List<PaymentMethodModel>>.empty();
  }
});

// Provider for payment methods loading state
final paymentMethodsLoadingProvider = Provider<bool>((ref) {
  final asyncValue = ref.watch(paymentMethodsProvider);
  return asyncValue.isLoading;
});

// Provider for payment methods error state
final paymentMethodsErrorProvider = Provider<String?>((ref) {
  final asyncValue = ref.watch(paymentMethodsProvider);
  return asyncValue.hasError ? asyncValue.error.toString() : null;
});

enum PaymentAccountType { jazzCash, easyPaisa, debitCard, paypal }
