import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/app_data/model/language_model.dart';
import 'package:chattik/app_data/service/localization/localization_service.dart';
import 'package:chattik/core/logging/app_logger.dart';

/// State notifier for managing locale state
class LocalizationNotifier extends StateNotifier<Locale> {
  final LocalizationService _service;

  LocalizationNotifier(this._service, Locale initialLocale)
      : super(initialLocale);

  /// Change the current language
  Future<void> changeLanguage(LanguageModel language) async {
    try {
      // Save to SharedPreferences
      final success = await _service.saveLanguage(language.code);

      if (success) {
        // Update state to trigger UI rebuild
        state = Locale(language.code);
        AppLogger.instance
            .i('Language changed to: ${language.name} (${language.code})');
      } else {
        AppLogger.instance.w('Failed to save language preference');
      }
    } catch (e) {
      AppLogger.instance.e('Error changing language', e);
    }
  }

  /// Reset to default language (English)
  Future<void> resetToDefault() async {
    await changeLanguage(LanguageModel.defaultLanguage);
  }

  /// Clear language preference
  Future<void> clearPreference() async {
    try {
      await _service.clearLanguagePreference();
      state = Locale(LanguageModel.defaultLanguage.code);
      AppLogger.instance.i('Language preference cleared, reset to default');
    } catch (e) {
      AppLogger.instance.e('Error clearing language preference', e);
    }
  }
}

/// Provider for localization state
/// This provider manages the current locale and persists user preferences
final localizationProvider =
    StateNotifierProvider<LocalizationNotifier, Locale>((ref) {
  // This will be overridden in main.dart with the saved language
  return LocalizationNotifier(
    LocalizationService.instance,
    Locale(LanguageModel.defaultLanguage.code),
  );
});

/// Provider to get the current language model
final currentLanguageProvider = Provider<LanguageModel>((ref) {
  final locale = ref.watch(localizationProvider);
  return LanguageModel.getByCode(locale.languageCode) ??
      LanguageModel.defaultLanguage;
});

/// Provider to get all supported languages
final supportedLanguagesProvider = Provider<List<LanguageModel>>((ref) {
  return LanguageModel.supportedLanguages;
});
