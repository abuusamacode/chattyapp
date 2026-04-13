import 'package:shared_preferences/shared_preferences.dart';
import '../provider/theme_provider.dart';

class ThemePersistenceService {
  static const String _themeModeKey = 'theme_mode';
  static const String _colorSchemeKey = 'color_scheme';

  /// Save the current theme mode to SharedPreferences
  static Future<void> saveThemeMode(AppThemeMode themeMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, themeMode.name);
  }

  /// Save the current color scheme to SharedPreferences
  static Future<void> saveColorScheme(AppColorScheme colorScheme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_colorSchemeKey, colorScheme.name);
  }

  /// Load the saved theme mode from SharedPreferences
  static Future<AppThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final themeModeString = prefs.getString(_themeModeKey);

    if (themeModeString != null) {
      switch (themeModeString) {
        case 'system':
          return AppThemeMode.system;
        case 'light':
          return AppThemeMode.light;
        case 'dark':
          return AppThemeMode.dark;
        default:
          return AppThemeMode.system;
      }
    }

    return AppThemeMode.system; // Default to system theme
  }

  /// Load the saved color scheme from SharedPreferences
  static Future<AppColorScheme> loadColorScheme() async {
    final prefs = await SharedPreferences.getInstance();
    final colorSchemeString = prefs.getString(_colorSchemeKey);

    if (colorSchemeString != null) {
      switch (colorSchemeString) {
        case 'default_':
          return AppColorScheme.default_;
        case 'pink':
          return AppColorScheme.pink;
        case 'blue':
          return AppColorScheme.blue;
        case 'purple':
          return AppColorScheme.purple;
        default:
          return AppColorScheme.default_;
      }
    }

    return AppColorScheme.default_; // Default color scheme
  }

  /// Clear all saved theme preferences
  static Future<void> clearThemePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_themeModeKey);
    await prefs.remove(_colorSchemeKey);
  }
}
