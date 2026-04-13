import 'package:chattik/core/logging/app_logger.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chattik/app_data/model/language_model.dart';

/// Service for managing user language preferences
/// Stores language preference per user in SharedPreferences
class LocalizationService {
  static final LocalizationService _instance = LocalizationService._internal();
  static LocalizationService get instance => _instance;

  LocalizationService._internal();

  // Key prefix for user-specific language storage
  static const String _languageKeyPrefix = 'user_language_';
  static const String _guestLanguageKey = 'guest_language';

  /// Get the SharedPreferences key for the current user
  String _getLanguageKey() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      return '$_languageKeyPrefix${user.uid}';
    }
    return _guestLanguageKey;
  }

  /// Save the language preference for the current user
  Future<bool> saveLanguage(String languageCode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _getLanguageKey();
      final success = await prefs.setString(key, languageCode);

      if (success) {
        AppLogger.instance.i('Language saved: $languageCode for key: $key');
      } else {
        AppLogger.instance.w('Failed to save language: $languageCode');
      }

      return success;
    } catch (e) {
      AppLogger.instance.e('Error saving language preference', e);
      return false;
    }
  }

  /// Get the saved language preference for the current user
  /// Returns null if no preference is saved
  Future<String?> getSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _getLanguageKey();
      final languageCode = prefs.getString(key);

      if (languageCode != null) {
        AppLogger.instance
            .d('Retrieved saved language: $languageCode for key: $key');
      }

      return languageCode;
    } catch (e) {
      AppLogger.instance.e('Error retrieving language preference', e);
      return null;
    }
  }

  /// Get the current language or default to English
  Future<LanguageModel> getCurrentLanguage() async {
    final savedCode = await getSavedLanguage();

    if (savedCode != null) {
      final language = LanguageModel.getByCode(savedCode);
      if (language != null) {
        return language;
      }
    }

    // Default to English if no saved preference or invalid code
    return LanguageModel.defaultLanguage;
  }

  /// Clear language preference for the current user
  /// Useful during logout or account deletion
  Future<bool> clearLanguagePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _getLanguageKey();
      final success = await prefs.remove(key);

      if (success) {
        AppLogger.instance.i('Language preference cleared for key: $key');
      }

      return success;
    } catch (e) {
      AppLogger.instance.e('Error clearing language preference', e);
      return false;
    }
  }

  /// Clear all language preferences (for all users)
  /// Use with caution - typically only for debugging or app reset
  Future<void> clearAllLanguagePreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();

      for (final key in keys) {
        if (key.startsWith(_languageKeyPrefix) || key == _guestLanguageKey) {
          await prefs.remove(key);
        }
      }

      AppLogger.instance.i('All language preferences cleared');
    } catch (e) {
      AppLogger.instance.e('Error clearing all language preferences', e);
    }
  }
}
