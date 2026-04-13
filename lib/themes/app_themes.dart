import 'package:flutter/material.dart';

class AppThemes {
  static final ThemeData defaultLightTheme = ThemeData(
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      shadow: Color(0xFF000000),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFFFFFFFF),
      primary: Color(0xFF1BA1B6),
      primaryFixed: Color(0xFF008080),
      primaryContainer: Color(0xFF0D98BA),
      secondary: Color(0xFF20B2AA),
      outline: Color(0xFFEBEBEB),
      secondaryFixed: Color(0xFFC1C1C1),
      secondaryContainer: Color(0xFFF9F9F9),
      tertiary: Color(0xFF303030),
      tertiaryFixed: Color(0xFF656565),
      tertiaryFixedDim: Color(0xFFBCBCBC),
      error: Color(0xFFFF5757),
    ),
    iconTheme: const IconThemeData(
      color: Color(0xFF303030),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: Color(0xFFFFFFFF),
    ),
    scaffoldBackgroundColor: const Color(0xFFFFFFFF),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Color(0xFF1BA1B6),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: const Color(0xFFFFFFFF),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: const Color(0xFFFFFFFF),
      surfaceTintColor: const Color(0xFF1BA1B6),
      headerBackgroundColor: const Color(0xFF1BA1B6),
      headerForegroundColor: const Color(0xFFFFFFFF),
      dayBackgroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const Color(0xFF1BA1B6);
        }
        return Colors.transparent;
      }),
      dayForegroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const Color(0xFFFFFFFF);
        }
        return const Color(0xFF303030);
      }),
      todayBackgroundColor: MaterialStateProperty.all(Colors.transparent),
      todayForegroundColor: MaterialStateProperty.all(const Color(0xFF1BA1B6)),
      weekdayStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFF656565),
      ),
      dayStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Color(0xFF303030),
      ),
      yearStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFF303030),
      ),
      confirmButtonStyle: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(const Color(0xFF1BA1B6)),
        foregroundColor: MaterialStateProperty.all(const Color(0xFFFFFFFF)),
      ),
      cancelButtonStyle: ButtonStyle(
        foregroundColor: MaterialStateProperty.all(const Color(0xFF1BA1B6)),
      ),
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontFamily: "Rakkas",
        fontWeight: FontWeight.w400,
        color: Color(0xFF1BA1B6),
      ),
      bodyLarge: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFF303030),
      ),
      bodyMedium: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Color(0xFF303030),
      ),
      bodySmall: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w400,
        color: Color(0xFF303030),
      ),
    ),
  );

  static final ThemeData defaultDarkTheme = ThemeData(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      shadow: Color(0xFF000000),
      surface: Color(0xFF222531),
      onSurface: Color(0xFFFFFFFF),
      primary: Color(0xFF1BA1B6),
      primaryFixed: Color(0xFF008080),
      primaryContainer: Color(0xFF0D98BA),
      secondary: Color(0xFF20B2AA),
      outline: Color(0xFFEBEBEB),
      secondaryFixed: Color(0xFFC1C1C1),
      secondaryContainer: Color(0xFF323645),
      tertiary: Color(0xFFFFFFFF),
      tertiaryFixed: Color(0xFFFFFFFF),
      tertiaryFixedDim: Color(0xFFBCBCBC),
      error: Color(0xFFFF5757),
    ),
    iconTheme: const IconThemeData(
      color: Color(0xFFFFFFFF),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: Color(0xFF222531),
    ),
    scaffoldBackgroundColor: const Color(0xFF222531),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Color(0xFF1BA1B6),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: const Color(0xFF222531),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: const Color(0xFF222531),
      surfaceTintColor: const Color(0xFF1BA1B6),
      headerBackgroundColor: const Color(0xFF1BA1B6),
      headerForegroundColor: const Color(0xFFFFFFFF),
      dayBackgroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const Color(0xFF1BA1B6);
        }
        return Colors.transparent;
      }),
      dayForegroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const Color(0xFFFFFFFF);
        }
        return const Color(0xFFFFFFFF);
      }),
      todayBackgroundColor: MaterialStateProperty.all(Colors.transparent),
      todayForegroundColor: MaterialStateProperty.all(const Color(0xFF1BA1B6)),
      weekdayStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFFBCBCBC),
      ),
      dayStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Color(0xFFFFFFFF),
      ),
      yearStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFFFFFFFF),
      ),
      confirmButtonStyle: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(const Color(0xFF1BA1B6)),
        foregroundColor: MaterialStateProperty.all(const Color(0xFFFFFFFF)),
      ),
      cancelButtonStyle: ButtonStyle(
        foregroundColor: MaterialStateProperty.all(const Color(0xFF1BA1B6)),
      ),
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontFamily: "Rakkas",
        fontWeight: FontWeight.w400,
        color: Color(0xFFFFFFFF),
      ),
      bodyLarge: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFFFFFFFF),
      ),
      bodyMedium: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Color(0xFFFFFFFF),
      ),
      bodySmall: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w400,
        color: Color(0xFFFFFFFF),
      ),
    ),
  );

  static final ThemeData pinkLightTheme = ThemeData(
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      shadow: Color(0xFF000000),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFFFFFFFF),
      primary: Color(0xFFA52046),
      primaryFixed: Color(0xFF008080),
      primaryContainer: Color(0xFF0D98BA),
      secondary: Color(0xFFFF5449),
      outline: Color(0xFFEBEBEB),
      secondaryFixed: Color(0xFFC1C1C1),
      secondaryContainer: Color(0xFFF9F9F9),
      tertiary: Color(0xFF303030),
      tertiaryFixed: Color(0xFF656565),
      tertiaryFixedDim: Color(0xFFBCBCBC),
      error: Color(0xFFFF5757),
    ),
    iconTheme: const IconThemeData(
      color: Color(0xFF303030),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: Color(0xFFFFFFFF),
    ),
    scaffoldBackgroundColor: const Color(0xFFFFFFFF),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Color(0xFFA52046),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: const Color(0xFFFFFFFF),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: const Color(0xFFFFFFFF),
      surfaceTintColor: const Color(0xFFA52046),
      headerBackgroundColor: const Color(0xFFA52046),
      headerForegroundColor: const Color(0xFFFFFFFF),
      dayBackgroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const Color(0xFFA52046);
        }
        return Colors.transparent;
      }),
      dayForegroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const Color(0xFFFFFFFF);
        }
        return const Color(0xFF303030);
      }),
      todayBackgroundColor: MaterialStateProperty.all(Colors.transparent),
      todayForegroundColor: MaterialStateProperty.all(const Color(0xFFA52046)),
      weekdayStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFF656565),
      ),
      dayStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Color(0xFF303030),
      ),
      yearStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFF303030),
      ),
      confirmButtonStyle: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(const Color(0xFFA52046)),
        foregroundColor: MaterialStateProperty.all(const Color(0xFFFFFFFF)),
      ),
      cancelButtonStyle: ButtonStyle(
        foregroundColor: MaterialStateProperty.all(const Color(0xFFA52046)),
      ),
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontFamily: "Rakkas",
        fontWeight: FontWeight.w400,
        color: Color(0xFF1BA1B6),
      ),
      bodyLarge: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFF303030),
      ),
      bodyMedium: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Color(0xFF303030),
      ),
      bodySmall: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w400,
        color: Color(0xFF303030),
      ),
    ),
  );

  static final ThemeData pinkDarkTheme = ThemeData(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      shadow: Color(0xFF000000),
      surface: Color(0xFF191113),
      onSurface: Color(0xFFFFFFFF),
      primary: Color(0xFFA52046),
      primaryFixed: Color(0xFF008080),
      primaryContainer: Color(0xFF0D98BA),
      secondary: Color(0xFFFF5449),
      outline: Color(0xFFEBEBEB),
      secondaryFixed: Color(0xFFC1C1C1),
      secondaryContainer: Color(0xFF372E2F),
      tertiary: Color(0xFFFFFFFF),
      tertiaryFixed: Color(0xFFFFFFFF),
      tertiaryFixedDim: Color(0xFFBCBCBC),
      error: Color(0xFFFF5757),
    ),
    iconTheme: const IconThemeData(
      color: Color(0xFFFFFFFF),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: Color(0xFF222531),
    ),
    scaffoldBackgroundColor: const Color(0xFF191113),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Color(0xFFA52046),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: const Color(0xFF191113),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: const Color(0xFF191113),
      surfaceTintColor: const Color(0xFFA52046),
      headerBackgroundColor: const Color(0xFFA52046),
      headerForegroundColor: const Color(0xFFFFFFFF),
      dayBackgroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const Color(0xFFA52046);
        }
        return Colors.transparent;
      }),
      dayForegroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const Color(0xFFFFFFFF);
        }
        return const Color(0xFFFFFFFF);
      }),
      todayBackgroundColor: MaterialStateProperty.all(Colors.transparent),
      todayForegroundColor: MaterialStateProperty.all(const Color(0xFFA52046)),
      weekdayStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFFBCBCBC),
      ),
      dayStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Color(0xFFFFFFFF),
      ),
      yearStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFFFFFFFF),
      ),
      confirmButtonStyle: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(const Color(0xFFA52046)),
        foregroundColor: MaterialStateProperty.all(const Color(0xFFFFFFFF)),
      ),
      cancelButtonStyle: ButtonStyle(
        foregroundColor: MaterialStateProperty.all(const Color(0xFFA52046)),
      ),
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontFamily: "Rakkas",
        fontWeight: FontWeight.w400,
        color: Color(0xFFFFFFFF),
      ),
      bodyLarge: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFFFFFFFF),
      ),
      bodyMedium: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Color(0xFFFFFFFF),
      ),
      bodySmall: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w400,
        color: Color(0xFFFFFFFF),
      ),
    ),
  );

  static final ThemeData blueLightTheme = ThemeData(
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      shadow: Color(0xFF000000),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFFFFFFFF),
      primary: Color(0xFF3A86FF),
      primaryFixed: Color(0xFF008080),
      primaryContainer: Color(0xFF0D98BA),
      secondary: Color(0xFF3A86FF),
      outline: Color(0xFFEBEBEB),
      secondaryFixed: Color(0xFFC1C1C1),
      secondaryContainer: Color(0xFFF9F9F9),
      tertiary: Color(0xFF303030),
      tertiaryFixed: Color(0xFF656565),
      tertiaryFixedDim: Color(0xFFBCBCBC),
      error: Color(0xFFFF5757),
    ),
    iconTheme: const IconThemeData(
      color: Color(0xFF303030),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: Color(0xFFFFFFFF),
    ),
    scaffoldBackgroundColor: const Color(0xFFFFFFFF),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Color(0xFF3A86FF),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: const Color(0xFFFFFFFF),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: const Color(0xFFFFFFFF),
      surfaceTintColor: const Color(0xFF3A86FF),
      headerBackgroundColor: const Color(0xFF3A86FF),
      headerForegroundColor: const Color(0xFFFFFFFF),
      dayBackgroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const Color(0xFF3A86FF);
        }
        return Colors.transparent;
      }),
      dayForegroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const Color(0xFFFFFFFF);
        }
        return const Color(0xFF303030);
      }),
      todayBackgroundColor: MaterialStateProperty.all(Colors.transparent),
      todayForegroundColor: MaterialStateProperty.all(const Color(0xFF3A86FF)),
      weekdayStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFF656565),
      ),
      dayStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Color(0xFF303030),
      ),
      yearStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFF303030),
      ),
      confirmButtonStyle: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(const Color(0xFF3A86FF)),
        foregroundColor: MaterialStateProperty.all(const Color(0xFFFFFFFF)),
      ),
      cancelButtonStyle: ButtonStyle(
        foregroundColor: MaterialStateProperty.all(const Color(0xFF3A86FF)),
      ),
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontFamily: "Rakkas",
        fontWeight: FontWeight.w400,
        color: Color(0xFF1BA1B6),
      ),
      bodyLarge: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFF303030),
      ),
      bodyMedium: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Color(0xFF303030),
      ),
      bodySmall: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w400,
        color: Color(0xFF303030),
      ),
    ),
  );

  static final ThemeData blueDarkTheme = ThemeData(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      shadow: Color(0xFF000000),
      surface: Color(0xFF0B132B),
      onSurface: Color(0xFFFFFFFF),
      primary: Color(0xFF3A86FF),
      primaryFixed: Color(0xFF008080),
      primaryContainer: Color(0xFF0D98BA),
      secondary: Color(0xFF3A86FF),
      outline: Color(0xFFEBEBEB),
      secondaryFixed: Color(0xFFC1C1C1),
      secondaryContainer: Color(0xFF232B40),
      tertiary: Color(0xFFFFFFFF),
      tertiaryFixed: Color(0xFFFFFFFF),
      tertiaryFixedDim: Color(0xFFBCBCBC),
      error: Color(0xFFFF5757),
    ),
    iconTheme: const IconThemeData(
      color: Color(0xFFFFFFFF),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: Color(0xFF222531),
    ),
    scaffoldBackgroundColor: const Color(0xFF0B132B),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Color(0xFF3A86FF),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: const Color(0xFF0B132B),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: const Color(0xFF0B132B),
      surfaceTintColor: const Color(0xFF3A86FF),
      headerBackgroundColor: const Color(0xFF3A86FF),
      headerForegroundColor: const Color(0xFFFFFFFF),
      dayBackgroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const Color(0xFF3A86FF);
        }
        return Colors.transparent;
      }),
      dayForegroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const Color(0xFFFFFFFF);
        }
        return const Color(0xFFFFFFFF);
      }),
      todayBackgroundColor: MaterialStateProperty.all(Colors.transparent),
      todayForegroundColor: MaterialStateProperty.all(const Color(0xFF3A86FF)),
      weekdayStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFFBCBCBC),
      ),
      dayStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Color(0xFFFFFFFF),
      ),
      yearStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFFFFFFFF),
      ),
      confirmButtonStyle: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(const Color(0xFF3A86FF)),
        foregroundColor: MaterialStateProperty.all(const Color(0xFFFFFFFF)),
      ),
      cancelButtonStyle: ButtonStyle(
        foregroundColor: MaterialStateProperty.all(const Color(0xFF3A86FF)),
      ),
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontFamily: "Rakkas",
        fontWeight: FontWeight.w400,
        color: Color(0xFFFFFFFF),
      ),
      bodyLarge: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFFFFFFFF),
      ),
      bodyMedium: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Color(0xFFFFFFFF),
      ),
      bodySmall: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w400,
        color: Color(0xFFFFFFFF),
      ),
    ),
  );

  static final ThemeData purpleLightTheme = ThemeData(
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      shadow: Color(0xFF000000),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFFFFFFFF),
      primary: Color(0xFF4A148C),
      primaryFixed: Color(0xFF008080),
      primaryContainer: Color(0xFF0D98BA),
      secondary: Color(0xFFBA68C8),
      outline: Color(0xFFEBEBEB),
      secondaryFixed: Color(0xFF4A148C),
      secondaryContainer: Color(0xFFEDD9F1),
      tertiary: Color(0xFF303030),
      tertiaryFixed: Color(0xFFA980AF),
      tertiaryFixedDim: Color(0xFFBCBCBC),
      error: Color(0xFFFF5757),
    ),
    iconTheme: const IconThemeData(
      color: Color(0xFF303030),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: Color(0xFFFFFFFF),
    ),
    scaffoldBackgroundColor: const Color(0xFFFFFFFF),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Color(0xFF4A148C),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: const Color(0xFFFFFFFF),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: const Color(0xFFFFFFFF),
      surfaceTintColor: const Color(0xFF4A148C),
      headerBackgroundColor: const Color(0xFF4A148C),
      headerForegroundColor: const Color(0xFFFFFFFF),
      dayBackgroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const Color(0xFF4A148C);
        }
        return Colors.transparent;
      }),
      dayForegroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const Color(0xFFFFFFFF);
        }
        return const Color(0xFF303030);
      }),
      todayBackgroundColor: MaterialStateProperty.all(Colors.transparent),
      todayForegroundColor: MaterialStateProperty.all(const Color(0xFF4A148C)),
      weekdayStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFF656565),
      ),
      dayStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Color(0xFF303030),
      ),
      yearStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFF4A148C),
      ),
      confirmButtonStyle: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(const Color(0xFF4A148C)),
        foregroundColor: MaterialStateProperty.all(const Color(0xFFFFFFFF)),
      ),
      cancelButtonStyle: ButtonStyle(
        foregroundColor: MaterialStateProperty.all(const Color(0xFF4A148C)),
      ),
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontFamily: "Rakkas",
        fontWeight: FontWeight.w400,
        color: Color(0xFF4A148C),
      ),
      bodyLarge: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFF4A148C),
      ),
      bodyMedium: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Color(0xFF4A148C),
      ),
      bodySmall: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w400,
        color: Color(0xFF4A148C),
      ),
    ),
  );

  static final ThemeData purpleDarkTheme = ThemeData(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      shadow: Color(0xFF000000),
      surface: Color(0xFF040404),
      onSurface: Color(0xFFFFFFFF),
      primary: Color(0xFF4A148C),
      primaryFixed: Color(0xFF008080),
      primaryContainer: Color(0xFF0D98BA),
      secondary: Color(0xFFBA68C8),
      outline: Color(0xFFEBEBEB),
      secondaryFixed: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFF141414),
      tertiary: Color(0xFFFFFFFF),
      tertiaryFixed: Color(0xFFFFFFFF),
      tertiaryFixedDim: Color(0xFFBCBCBC),
      error: Color(0xFFFF5757),
    ),
    iconTheme: const IconThemeData(
      color: Color(0xFFFFFFFF),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: Color(0xFF222531),
    ),
    scaffoldBackgroundColor: const Color(0xFF040404),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Color(0xFF4A148C),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: const Color(0xFF040404),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: const Color(0xFF040404),
      surfaceTintColor: const Color(0xFF4A148C),
      headerBackgroundColor: const Color(0xFF4A148C),
      headerForegroundColor: const Color(0xFFFFFFFF),
      dayBackgroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const Color(0xFF4A148C);
        }
        return Colors.transparent;
      }),
      dayForegroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const Color(0xFFFFFFFF);
        }
        return const Color(0xFFFFFFFF);
      }),
      todayBackgroundColor: MaterialStateProperty.all(Colors.transparent),
      todayForegroundColor: MaterialStateProperty.all(const Color(0xFF4A148C)),
      weekdayStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFFBCBCBC),
      ),
      dayStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Color(0xFFFFFFFF),
      ),
      yearStyle: const TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFFFFFFFF),
      ),
      confirmButtonStyle: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(const Color(0xFF4A148C)),
        foregroundColor: MaterialStateProperty.all(const Color(0xFFFFFFFF)),
      ),
      cancelButtonStyle: ButtonStyle(
        foregroundColor: MaterialStateProperty.all(const Color(0xFF4A148C)),
      ),
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontFamily: "Rakkas",
        fontWeight: FontWeight.w400,
        color: Color(0xFFFFFFFF),
      ),
      bodyLarge: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w600,
        color: Color(0xFFFFFFFF),
      ),
      bodyMedium: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Color(0xFFFFFFFF),
      ),
      bodySmall: TextStyle(
        fontFamily: "Poppins",
        fontWeight: FontWeight.w400,
        color: Color(0xFFFFFFFF),
      ),
    ),
  );
}
