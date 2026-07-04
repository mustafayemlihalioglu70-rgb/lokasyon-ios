import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// App Palette aligned exactly with reference design mockup
class AppPalette {
  AppPalette._();

  static const Color background = Color(0xFFFAF6EE); // Warm Cream Canvas
  static const Color primary = Color(0xFF7E8B52); // Olive Green
  static const Color darkAccent = Color(0xFF556037); // Deep Olive
  static const Color warmAccent = Color(0xFFE8A07C); // Coral / Terracotta
  static const Color white = Color(0xFFFFFFFF);
  static const Color primaryText = Color(0xFF2C2C2C); // Dark Charcoal
  static const Color secondaryText = Color(0xFF7A7A7A); // Muted Gray

  // Surface, Input, and Chip Tints
  static const Color glassSurface = Color(0xD9FAF6EE); // ~85% opacity warm glass
  static const Color inputFill = Color(0xFFF5F0E4); // Soft Cream Input Fill
  static const Color chipBackground = Color(0xFFEFEADF); // Beige inactive chip
  static const Color chipBorder = Color(0xFFE2DCCF);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color borderSubtle = Color(0x247E8B52);
  static const Color shadowColor = Color(0x0F000000); // Soft elevation shadow
  static const Color shadowDeep = Color(0x1A556037); // Deep warm shadow
}

/// Centralized Design System & Theme configuration for Lokasyon
class AppTheme {
  AppTheme._();

  static ThemeData get themeData {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppPalette.background,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: AppPalette.primary,
        onPrimary: AppPalette.white,
        primaryContainer: Color(0xFFE4E9D5),
        onPrimaryContainer: AppPalette.darkAccent,
        secondary: AppPalette.darkAccent,
        onSecondary: AppPalette.white,
        secondaryContainer: Color(0xFFEFEADF),
        onSecondaryContainer: AppPalette.darkAccent,
        tertiary: AppPalette.warmAccent,
        onTertiary: AppPalette.white,
        surface: AppPalette.background,
        onSurface: AppPalette.primaryText,
        surfaceContainerHighest: Color(0xFFF5F0E4),
        error: Color(0xFFD32F2F),
        onError: AppPalette.white,
        outline: AppPalette.chipBorder,
        shadow: AppPalette.shadowColor,
      ),

      // Typography
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: AppPalette.primaryText,
          letterSpacing: -0.8,
        ),
        displayMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppPalette.primaryText,
          letterSpacing: -0.4,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppPalette.primaryText,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppPalette.primaryText,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: AppPalette.primaryText,
        ),
        bodyMedium: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          color: AppPalette.secondaryText,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: AppPalette.secondaryText,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppPalette.primaryText,
        ),
      ),

      // AppBar Theme
      appBarTheme: const AppBarTheme(
        backgroundColor: AppPalette.background,
        foregroundColor: AppPalette.primaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(
          color: AppPalette.primaryText,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: AppPalette.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppPalette.borderSubtle, width: 1),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),

      // Button Themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppPalette.primary,
          foregroundColor: AppPalette.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppPalette.darkAccent,
          backgroundColor: AppPalette.white,
          side: const BorderSide(color: AppPalette.chipBorder),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppPalette.primary,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Bottom Sheet Theme
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),

      // Dialog Theme
      dialogTheme: DialogThemeData(
        backgroundColor: AppPalette.white,
        elevation: 8,
        shadowColor: AppPalette.shadowDeep,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),

      // Input Decoration Theme matching mockup (#F5F0E4 soft cream fill)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppPalette.inputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppPalette.primary, width: 1.5),
        ),
        hintStyle: const TextStyle(
          color: AppPalette.secondaryText,
          fontSize: 14,
        ),
      ),

      // Bottom Nav Bar Theme
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      // Divider Theme
      dividerTheme: const DividerThemeData(
        color: AppPalette.chipBorder,
        thickness: 1,
        space: 20,
      ),
    );
  }
}
