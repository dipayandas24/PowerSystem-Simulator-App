import 'package:flutter/material.dart';

class AppTheme {
  // Material Design 3 Colors - Based on DESIGN.md
  
  // Primary (Teal) - Industrial Teal for stability and infrastructure
  static const Color primaryColor = Color(0xFF006152);
  static const Color onPrimaryColor = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF2A7A6A);
  static const Color onPrimaryContainer = Color(0xFFBAFFEC);
  static const Color inversePrimary = Color(0xFF88D5C2);
  
  // Secondary (Orange) - Vibrant Orange for call-to-action and alerts
  static const Color secondaryColor = Color(0xFF934B00);
  static const Color onSecondaryColor = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFC943B);
  static const Color onSecondaryContainer = Color(0xFF683300);
  
  // Tertiary (Yellow) - Energy Yellow for warnings and highlights
  static const Color tertiaryColor = Color(0xFF735C00);
  static const Color onTertiaryColor = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFCDA721);
  static const Color onTertiaryContainer = Color(0xFF4E3D00);
  
  // Surface/Background
  static const Color surfaceColor = Color(0xFFF9F9FF);
  static const Color onSurfaceColor = Color(0xFF111C2D);
  static const Color onSurfaceVariant = Color(0xFF3F4946);
  static const Color inverseSurfaceColor = Color(0xFF263143);
  static const Color inverseOnSurfaceColor = Color(0xFFECF1FF);
  
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF0F3FF);
  static const Color surfaceContainer = Color(0xFFE7EEFF);
  static const Color surfaceContainerHigh = Color(0xFFDEE8FF);
  static const Color surfaceContainerHighest = Color(0xFFD8E3FB);
  
  // Outline & Borders
  static const Color outlineColor = Color(0xFF6F7976);
  static const Color outlineVariant = Color(0xFFBEC9C4);
  static const Color surfaceVariant = Color(0xFFD8E3FB);
  
  // Error colors
  static const Color errorColor = Color(0xFFBA1A1A);
  static const Color onErrorColor = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);
  
  // Fixed colors (for specific use cases)
  static const Color primaryFixed = Color(0xFFA4F1DE);
  static const Color primaryFixedDim = Color(0xFF88D5C2);
  static const Color onPrimaryFixed = Color(0xFF00201A);
  static const Color onPrimaryFixedVariant = Color(0xFF005144);
  
  // Legacy colors (maintained for compatibility)
  static const Color darkBg = Color(0xFF1A1A1A);
  static const Color darkGrey = Color(0xFF333333);
  static const Color mediumGrey = Color(0xFF555555);
  static const Color lightGrey = Color(0xFFCCCCCC);
  static const Color white = Colors.white;
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color warningYellow = Color(0xFFFFEB3B);
  static const Color canvasWhite = Color(0xFFFFFFFF);
  static const Color gridGrey = Color(0xFFC0D6E4);

  // Component Colors
  static const Color generatorColor = Color(0xFFDE7D3A);
  static const Color busbarColor = Color(0xFF9370DB);
  static const Color transmissionLineColor = Color(0xFF14B8A6);
  static const Color loadColor = Color(0xFF0EA5E9);
  static const Color windGeneratorColor = Color(0xFF16A34A);
  static const Color faultColor = Color(0xFFDC2626);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Manrope',
      
      // Color scheme
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: primaryColor,
        onPrimary: onPrimaryColor,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: secondaryColor,
        onSecondary: onSecondaryColor,
        secondaryContainer: secondaryContainer,
        onSecondaryContainer: onSecondaryContainer,
        tertiary: tertiaryColor,
        onTertiary: onTertiaryColor,
        tertiaryContainer: tertiaryContainer,
        onTertiaryContainer: onTertiaryContainer,
        error: errorColor,
        onError: onErrorColor,
        errorContainer: errorContainer,
        onErrorContainer: onErrorContainer,
        background: surfaceColor,
        onBackground: onSurfaceColor,
        surface: surfaceColor,
        onSurface: onSurfaceColor,
        surfaceVariant: surfaceVariant,
        onSurfaceVariant: onSurfaceVariant,
        outline: outlineColor,
        outlineVariant: outlineVariant,
        inverseSurface: inverseSurfaceColor,
        onInverseSurface: inverseOnSurfaceColor,
        inversePrimary: inversePrimary,
      ),
      
      primaryColor: primaryColor,
      scaffoldBackgroundColor: surfaceColor,
      
      appBarTheme: const AppBarTheme(
        backgroundColor: surfaceContainerHigh,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: onSurfaceColor,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          fontFamily: 'Manrope',
        ),
        iconTheme: IconThemeData(
          color: onSurfaceColor,
        ),
      ),
      
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: secondaryColor,
          foregroundColor: onSecondaryColor,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w600,
            fontSize: 14,
            letterSpacing: 0.02,
          ),
        ),
      ),
      
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          side: const BorderSide(color: primaryColor, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w600,
            fontSize: 14,
            letterSpacing: 0.02,
          ),
        ),
      ),
      
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 48,
          fontWeight: FontWeight.w800,
          height: 56 / 48,
          letterSpacing: -0.02,
          color: onSurfaceColor,
        ),
        headlineLarge: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 32,
          fontWeight: FontWeight.w700,
          height: 40 / 32,
          letterSpacing: -0.01,
          color: onSurfaceColor,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 24,
          fontWeight: FontWeight.w600,
          height: 32 / 24,
          color: onSurfaceColor,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 20,
          fontWeight: FontWeight.w600,
          height: 28 / 20,
          color: onSurfaceColor,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 18,
          fontWeight: FontWeight.w400,
          height: 28 / 18,
          color: onSurfaceColor,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 24 / 16,
          color: onSurfaceColor,
        ),
        bodySmall: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 20 / 14,
          color: onSurfaceVariant,
        ),
        labelMedium: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 20 / 14,
          letterSpacing: 0.02,
          color: onSurfaceColor,
        ),
        labelSmall: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          height: 16 / 12,
          letterSpacing: 0.05,
          color: onSurfaceColor,
        ),
      ),
      
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: outlineVariant, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: outlineVariant, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        labelStyle: const TextStyle(
          color: onSurfaceVariant,
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
        hintStyle: const TextStyle(
          color: onSurfaceVariant,
          fontFamily: 'Manrope',
          fontSize: 14,
        ),
      ),
      
      dialogBackgroundColor: surfaceColor,
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceColor,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: outlineVariant, width: 1),
        ),
        titleTextStyle: const TextStyle(
          color: onSurfaceColor,
          fontFamily: 'Manrope',
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        contentTextStyle: const TextStyle(
          color: onSurfaceColor,
          fontFamily: 'Manrope',
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}
