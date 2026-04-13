import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../app_themes.dart';
import '../services/theme_persistence_service.dart';

/// Enum for theme modes
enum AppThemeMode { system, light, dark }

/// Enum for color schemes
enum AppColorScheme { default_, pink, blue, purple }

/// Notifier to manage the app's theme
class ThemeNotifier extends Notifier<ThemeData> {
  AppThemeMode _currentThemeMode = AppThemeMode.system;
  AppColorScheme _currentColorScheme = AppColorScheme.default_;
  bool _isInitialized = false;

  @override
  ThemeData build() {
    if (!_isInitialized) {
      _initializeTheme();
    }
    return _getThemeData();
  }

  AppThemeMode get currentThemeMode => _currentThemeMode;
  AppColorScheme get currentColorScheme => _currentColorScheme;

  /// Initialize theme from SharedPreferences
  Future<void> _initializeTheme() async {
    _isInitialized = true;
    try {
      _currentThemeMode = await ThemePersistenceService.loadThemeMode();
      _currentColorScheme = await ThemePersistenceService.loadColorScheme();

      // Listen to system theme changes
      _listenToSystemThemeChanges();

      // Update the state with loaded preferences
      state = _getThemeData();
    } catch (e) {
      // If there's an error loading preferences, use defaults
      _currentThemeMode = AppThemeMode.system;
      _currentColorScheme = AppColorScheme.default_;
    }
  }

  /// Listen to system theme changes
  void _listenToSystemThemeChanges() {
    WidgetsBinding.instance.platformDispatcher.onPlatformBrightnessChanged =
        () {
      // Only update if we're in system mode
      if (_currentThemeMode == AppThemeMode.system) {
        state = _getThemeData();
      }
    };
  }

  /// Get current theme data based on mode and color scheme
  ThemeData _getThemeData() {
    bool isDark = _currentThemeMode == AppThemeMode.dark ||
        (_currentThemeMode == AppThemeMode.system &&
            WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                Brightness.dark);

    ThemeData themeData;
    switch (_currentColorScheme) {
      case AppColorScheme.default_:
        themeData =
            isDark ? AppThemes.defaultDarkTheme : AppThemes.defaultLightTheme;
        break;
      case AppColorScheme.pink:
        themeData = isDark ? AppThemes.pinkDarkTheme : AppThemes.pinkLightTheme;
        break;
      case AppColorScheme.blue:
        themeData = isDark ? AppThemes.blueDarkTheme : AppThemes.blueLightTheme;
        break;
      case AppColorScheme.purple:
        themeData =
            isDark ? AppThemes.purpleDarkTheme : AppThemes.purpleLightTheme;
        break;
    }

    // Update status bar theme
    _updateStatusBarTheme(isDark);

    // Ensure AppBar widgets (and other widgets that read AppBarTheme)
    // will use a consistent system overlay style so navigation and
    // screen transitions don't revert the status bar appearance.
    final overlay = isDark
        ? SystemUiOverlayStyle.light
            .copyWith(statusBarColor: Colors.transparent)
        : SystemUiOverlayStyle.dark
            .copyWith(statusBarColor: Colors.transparent);

    // Copy ThemeData and ensure AppBarTheme.systemOverlayStyle is set.
    themeData = themeData.copyWith(
      appBarTheme: themeData.appBarTheme.copyWith(
        systemOverlayStyle: overlay,
      ),
    );

    return themeData;
  }

  /// Update status bar theme based on current theme brightness
  void _updateStatusBarTheme(bool isDark) {
    // Use the predefined styles to avoid platform-specific mismatches.
    // On Android, statusBarIconBrightness controls icon color; on iOS,
    // statusBarBrightness is used. Setting both via the predefined
    // styles ensures consistent behavior across platforms.
    final overlay = isDark
        ? SystemUiOverlayStyle.light
            .copyWith(statusBarColor: Colors.transparent)
        : SystemUiOverlayStyle.dark
            .copyWith(statusBarColor: Colors.transparent);

    SystemChrome.setSystemUIOverlayStyle(overlay);
  }

  /// Check if current theme is dark
  bool get isDarkTheme {
    return _currentThemeMode == AppThemeMode.dark ||
        (_currentThemeMode == AppThemeMode.system &&
            WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                Brightness.dark);
  }

  /// Change theme mode (System, Light, Dark)
  Future<void> setThemeMode(AppThemeMode mode) async {
    _currentThemeMode = mode;
    await ThemePersistenceService.saveThemeMode(mode);
    state = _getThemeData();
  }

  /// Change color scheme (Default, Pink, Blue)
  Future<void> setColorScheme(AppColorScheme colorScheme) async {
    _currentColorScheme = colorScheme;
    await ThemePersistenceService.saveColorScheme(colorScheme);
    state = _getThemeData();
  }

  /// Get list of color scheme names for popup menu
  List<String> getColorSchemes() {
    return ["Default", "Pink", "Blue", "Purple"];
  }

  /// Convert string to AppColorScheme enum
  AppColorScheme _stringToColorScheme(String value) {
    switch (value) {
      case "Default":
        return AppColorScheme.default_;
      case "Pink":
        return AppColorScheme.pink;
      case "Blue":
        return AppColorScheme.blue;
      case "Purple":
        return AppColorScheme.purple;
      default:
        return AppColorScheme.default_;
    }
  }

  /// Set color scheme from string (for popup menu)
  Future<void> setColorSchemeFromString(String value) async {
    await setColorScheme(_stringToColorScheme(value));
  }

  /// Get current color scheme name
  String getCurrentColorSchemeName() {
    switch (_currentColorScheme) {
      case AppColorScheme.default_:
        return "Default";
      case AppColorScheme.pink:
        return "Pink";
      case AppColorScheme.blue:
        return "Blue";
      case AppColorScheme.purple:
        return "Purple";
    }
  }

  /// Initialize theme preferences (call this at app startup)
  Future<void> initializeThemePreferences() async {
    if (!_isInitialized) {
      await _initializeTheme();
    }
  }

  /// Force refresh theme (useful for system theme changes)
  void refreshTheme() {
    state = _getThemeData();
  }

  // Legacy methods for backward compatibility
  Future<void> setTheme(String themeName) async {
    switch (themeName) {
      case "Light":
        await setThemeMode(AppThemeMode.light);
        break;
      case "Dark":
        await setThemeMode(AppThemeMode.dark);
        break;
      case "PinkLight":
        await setColorScheme(AppColorScheme.pink);
        await setThemeMode(AppThemeMode.light);
        break;
      case "PinkDark":
        await setColorScheme(AppColorScheme.pink);
        await setThemeMode(AppThemeMode.dark);
        break;
      case "BlueLight":
        await setColorScheme(AppColorScheme.blue);
        await setThemeMode(AppThemeMode.light);
        break;
      case "BlueDark":
        await setColorScheme(AppColorScheme.blue);
        await setThemeMode(AppThemeMode.dark);
        break;
      case "PurpleLight":
        await setColorScheme(AppColorScheme.purple);
        await setThemeMode(AppThemeMode.light);
        break;
      case "PurpleDark":
        await setColorScheme(AppColorScheme.purple);
        await setThemeMode(AppThemeMode.dark);
      default:
        await setThemeMode(AppThemeMode.system);
    }
  }

  List<String> getThemes() {
    return [
      "Light",
      "Dark",
      "PinkLight",
      "PinkDark",
      "BlueLight",
      "BlueDark",
      "PurpleLight",
      "PurpleDark"
    ];
  }
}

/// Provider for theme management
final themeProvider =
    NotifierProvider<ThemeNotifier, ThemeData>(() => ThemeNotifier());
