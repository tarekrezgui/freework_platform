import 'package:flutter/material.dart';

class FreeWorkDZTheme {
  // Colors
  static const Color kIndigoDark = Color(0xFF1E1B4B);
  static const Color kIndigo = Color(0xFF3730A3);
  static const Color kIndigoMed = Color(0xFF4F46E5);
  static const Color kIndigoSoft = Color(0xFFEEF2FF);
  static const Color kIndigoPale = Color(0xFFE0E7FF);
  static const Color kBg = Color(0xFFF8F9FF);
  static const Color kSurface = Color(0xFFFFFFFF);
  static const Color kText1 = Color(0xFF111827);
  static const Color kText2 = Color(0xFF374151);
  static const Color kViolet = Color(0xFF818CF8);
  
  // Additional colors (add these)
  static const Color kError = Color(0xFFEF4444);
  static const Color kSuccess = Color(0xFF10B981);
  static const Color kWarning = Color(0xFFF59E0B);
  static const Color kInfo = Color(0xFF3B82F6);

  // Text Styles
  static const TextStyle displayStyle = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.bold,
    color: kText1,
    fontFamily: 'Helvetica',
  );
  
  static const TextStyle heading1Style = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: kText1,
    fontFamily: 'Helvetica',
  );
  
  static const TextStyle heading2Style = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: kText1,
    fontFamily: 'Helvetica',
  );
  
  static const TextStyle heading3Style = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.bold,
    color: kText1,
    fontFamily: 'Helvetica',
  );
  
  static const TextStyle bodyLStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: kText2,
    fontFamily: 'Helvetica',
  );
  
  static const TextStyle bodyMStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: kText2,
    fontFamily: 'Helvetica',
  );
  
  static const TextStyle captionStyle = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.normal,
    color: kText2,
    fontFamily: 'Helvetica',
  );
  
  static const TextStyle labelStyle = TextStyle(
    fontSize: 9,
    fontWeight: FontWeight.bold,
    color: kText1,
    fontFamily: 'Helvetica',
  );

  // Button Styles
  static ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: kIndigo,
    foregroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    minimumSize: const Size(double.infinity, 52),
    textStyle: bodyLStyle.copyWith(fontWeight: FontWeight.bold),
  );

  static ButtonStyle secondaryButtonStyle = OutlinedButton.styleFrom(
    foregroundColor: kIndigo,
    side: const BorderSide(color: kIndigo),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    minimumSize: const Size(double.infinity, 52),
    textStyle: bodyLStyle.copyWith(fontWeight: FontWeight.bold),
  );

  // Input Decoration
  static InputDecorationTheme inputDecorationTheme = InputDecorationTheme(
    filled: true,
    fillColor: kSurface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kIndigoPale, width: 1),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kIndigoPale, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kIndigoMed, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kError, width: 1),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kError, width: 2),
    ),
    labelStyle: bodyMStyle.copyWith(color: kText2.withOpacity(0.7)),
    hintStyle: bodyMStyle.copyWith(color: kText2.withOpacity(0.5)),
  );

  // App Theme Data
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: kIndigo,
      scaffoldBackgroundColor: kBg,
      fontFamily: 'Helvetica',
      appBarTheme: AppBarTheme(
        backgroundColor: kIndigoDark,
        foregroundColor: kSurface,
        elevation: 0,
        titleTextStyle: heading2Style.copyWith(color: kSurface),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButtonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(style: secondaryButtonStyle),
      inputDecorationTheme: inputDecorationTheme,
      textTheme: const TextTheme(
        displayLarge: displayStyle,
        headlineLarge: heading1Style,
        headlineMedium: heading2Style,
        headlineSmall: heading3Style,
        bodyLarge: bodyLStyle,
        bodyMedium: bodyMStyle,
        bodySmall: captionStyle,
        labelSmall: labelStyle,
      ),
      colorScheme: ColorScheme.light(
        primary: kIndigo,
        secondary: kViolet,
        error: kError,
        surface: kSurface,
        background: kBg,
      ),
    );
  }
}