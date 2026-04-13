/// Model representing a supported language in the application
class LanguageModel {
  final String code; // Language code (e.g., 'en', 'fr', 'ur')
  final String name; // English name (e.g., 'English', 'French', 'Urdu')
  final String nativeName; // Native name (e.g., 'English', 'Français', 'اردو')
  final bool isRTL; // Whether the language is right-to-left

  const LanguageModel({
    required this.code,
    required this.name,
    required this.nativeName,
    this.isRTL = false,
  });

  /// All supported languages in the application
  /// This list should match the ARB files in lib/l10n/
  static const List<LanguageModel> supportedLanguages = [
    LanguageModel(
      code: 'en',
      name: 'English',
      nativeName: 'English',
      isRTL: false,
    ),
    LanguageModel(
      code: 'fr',
      name: 'French',
      nativeName: 'Français',
      isRTL: false,
    ),
    LanguageModel(
      code: 'ur',
      name: 'Urdu',
      nativeName: 'اردو',
      isRTL: true,
    ),
  ];

  /// Get a language by its code
  static LanguageModel? getByCode(String code) {
    try {
      return supportedLanguages.firstWhere((lang) => lang.code == code);
    } catch (e) {
      return null;
    }
  }

  /// Default language (English)
  static const LanguageModel defaultLanguage = LanguageModel(
    code: 'en',
    name: 'English',
    nativeName: 'English',
    isRTL: false,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LanguageModel &&
          runtimeType == other.runtimeType &&
          code == other.code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'LanguageModel(code: $code, name: $name)';
}
