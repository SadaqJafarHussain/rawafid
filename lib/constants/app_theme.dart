import 'package:flutter/material.dart';

/// App Theme Constants - Matching Website Design
/// Colors extracted from website screenshots
class AppTheme {
  // Primary Colors - Dark Navy Theme
  static const Color primaryNavy = Color(0xFF0e1533); // Deep navy background
  static const Color secondaryNavy = Color(0xFF1a1d4e); // Lighter navy
  static const Color accentNavy = Color(0xFF13154e); // Accent navy

  // Gold/Bronze Accent Colors
  static const Color primaryGold = Color(0xFFc5a25f); // Main gold
  static const Color lightGold = Color(0xFFd4b16f); // Lighter gold
  static const Color darkGold = Color(0xFFb89350); // Darker gold

  // Text Colors
  static const Color textLight = Colors.white; // Primary text on dark
  static const Color textGold = Color(0xFFc5a25f); // Gold text
  static const Color textGray = Color(0xFFb0b0b0); // Secondary text

  // Background Colors
  static const Color backgroundDark = Color(0xFF0e1533); // Main background
  static const Color cardBackground = Color(0xFF1a1d4e); // Card background
  static const Color overlayDark = Color(0xCC000000); // Dark overlay

  // Gradient Definitions
  static const LinearGradient goldGradient = LinearGradient(
    colors: [
      Color(0xFFc5a25f),
      Color(0xFFd4b16f),
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient navyGradient = LinearGradient(
    colors: [
      Color(0xFF0e1533),
      Color(0xFF1a1d4e),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [
      Color(0xFF1a1d4e),
      Color(0xFF13154e),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Button Styles
  static BoxDecoration goldButtonDecoration = BoxDecoration(
    gradient: goldGradient,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: primaryGold.withValues(alpha: 0.4),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );

  static BoxDecoration outlineGoldButtonDecoration = BoxDecoration(
    border: Border.all(color: primaryGold, width: 2),
    borderRadius: BorderRadius.circular(12),
  );

  // Card Decoration
  static BoxDecoration cardDecoration = BoxDecoration(
    gradient: cardGradient,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(
      color: primaryGold.withValues(alpha: 0.2),
      width: 1,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.2),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );

  // Divider Decoration - Horizontal gold line with rounded ends
  static Widget buildGoldDivider({
    double height = 2,
    double width = double.infinity,
    EdgeInsets margin = const EdgeInsets.symmetric(vertical: 16),
  }) {
    return Container(
      margin: margin,
      height: height,
      width: width,
      decoration: BoxDecoration(
        gradient: goldGradient,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
  }

  // Section Title Widget
  static Widget buildSectionTitle(String title, {TextAlign textAlign = TextAlign.center}) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: textLight,
        fontFamily: 'Cairo',
      ),
      textAlign: textAlign,
    );
  }

  // Gold Button Widget
  static Widget buildGoldButton({
    required String text,
    required VoidCallback onPressed,
    double fontSize = 16,
    EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: padding,
          decoration: goldButtonDecoration,
          child: Text(
            text,
            style: TextStyle(
              color: textLight,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
        ),
      ),
    );
  }

  // Outline Gold Button Widget
  static Widget buildOutlineGoldButton({
    required String text,
    required VoidCallback onPressed,
    double fontSize = 16,
    EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: padding,
          decoration: outlineGoldButtonDecoration,
          child: Text(
            text,
            style: TextStyle(
              color: primaryGold,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
        ),
      ),
    );
  }

  // Theme Data
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: primaryNavy,
      scaffoldBackgroundColor: backgroundDark,
      fontFamily: 'Cairo',

      // Color Scheme
      colorScheme: const ColorScheme.dark(
        primary: primaryGold,
        secondary: lightGold,
        surface: cardBackground,
        onPrimary: textLight,
        onSecondary: textLight,
        onSurface: textLight,
      ),

      // Text Theme
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, color: textLight),
        displayMedium: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, color: textLight),
        displaySmall: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, color: textLight),
        headlineLarge: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, color: textLight),
        headlineMedium: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600, color: textLight),
        headlineSmall: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600, color: textLight),
        titleLarge: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600, color: textLight),
        titleMedium: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w500, color: textLight),
        titleSmall: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w500, color: textLight),
        bodyLarge: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.normal, color: textLight),
        bodyMedium: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.normal, color: textLight),
        bodySmall: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.normal, color: textGray),
        labelLarge: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w500, color: textLight),
        labelMedium: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.normal, color: textLight),
        labelSmall: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.normal, color: textGray),
      ),

      // App Bar Theme
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundDark,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryGold),
        titleTextStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: textLight,
        ),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: cardBackground,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: primaryGold.withValues(alpha: 0.2)),
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardBackground,
        labelStyle: const TextStyle(fontFamily: 'Cairo', color: textGray),
        hintStyle: const TextStyle(fontFamily: 'Cairo', color: textGray),
        errorStyle: const TextStyle(fontFamily: 'Cairo', color: Colors.red),
        helperStyle: const TextStyle(fontFamily: 'Cairo', color: textGray),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryGold.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryGold.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryGold, width: 2),
        ),
      ),

      // Button Themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGold,
          foregroundColor: textLight,
          textStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryGold,
          textStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w500),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryGold,
          side: const BorderSide(color: primaryGold, width: 2),
          textStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w500),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      // Bottom Navigation Bar Theme
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: cardBackground,
        selectedItemColor: primaryGold,
        unselectedItemColor: textGray,
        selectedLabelStyle: TextStyle(fontFamily: 'Cairo'),
        unselectedLabelStyle: TextStyle(fontFamily: 'Cairo'),
      ),

      // Divider Theme
      dividerTheme: DividerThemeData(
        color: primaryGold.withValues(alpha: 0.2),
        thickness: 1,
      ),
    );
  }
}
