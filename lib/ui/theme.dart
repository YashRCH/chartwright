import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: Colors.white,
      primaryColor: Colors.black,
      colorScheme: const ColorScheme.light(
        primary: Colors.black,
        secondary: Colors.black87,
        surface: Colors.white,
        background: Colors.white,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Colors.black,
        onBackground: Colors.black,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        titleTextStyle: GoogleFonts.merriweather(
          color: Colors.black,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.merriweather(color: Colors.black),
        displayMedium: GoogleFonts.merriweather(color: Colors.black),
        displaySmall: GoogleFonts.merriweather(color: Colors.black),
        headlineLarge: GoogleFonts.merriweather(color: Colors.black),
        headlineMedium: GoogleFonts.merriweather(color: Colors.black),
        headlineSmall: GoogleFonts.merriweather(color: Colors.black),
        titleLarge: GoogleFonts.merriweather(color: Colors.black),
        titleMedium: GoogleFonts.inter(color: Colors.black),
        titleSmall: GoogleFonts.inter(color: Colors.black),
        bodyLarge: GoogleFonts.inter(color: Colors.black87),
        bodyMedium: GoogleFonts.inter(color: Colors.black87),
        bodySmall: GoogleFonts.inter(color: Colors.black54),
        labelLarge: GoogleFonts.inter(color: Colors.black),
        labelMedium: GoogleFonts.inter(color: Colors.black),
        labelSmall: GoogleFonts.inter(color: Colors.black),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          shape: const BeveledRectangleBorder(),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.black,
          side: const BorderSide(color: Colors.black),
          shape: const BeveledRectangleBorder(),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
      ),
      iconTheme: const IconThemeData(color: Colors.black),
      dividerTheme: const DividerThemeData(color: Colors.black, thickness: 1),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.black,
      primaryColor: Colors.white,
      colorScheme: const ColorScheme.dark(
        primary: Colors.white,
        secondary: Colors.white70,
        surface: Colors.black,
        background: Colors.black,
        onPrimary: Colors.black,
        onSecondary: Colors.black,
        onSurface: Colors.white,
        onBackground: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: GoogleFonts.merriweather(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.merriweather(color: Colors.white),
        displayMedium: GoogleFonts.merriweather(color: Colors.white),
        displaySmall: GoogleFonts.merriweather(color: Colors.white),
        headlineLarge: GoogleFonts.merriweather(color: Colors.white),
        headlineMedium: GoogleFonts.merriweather(color: Colors.white),
        headlineSmall: GoogleFonts.merriweather(color: Colors.white),
        titleLarge: GoogleFonts.merriweather(color: Colors.white),
        titleMedium: GoogleFonts.inter(color: Colors.white),
        titleSmall: GoogleFonts.inter(color: Colors.white),
        bodyLarge: GoogleFonts.inter(color: Colors.white70),
        bodyMedium: GoogleFonts.inter(color: Colors.white70),
        bodySmall: GoogleFonts.inter(color: Colors.white54),
        labelLarge: GoogleFonts.inter(color: Colors.white),
        labelMedium: GoogleFonts.inter(color: Colors.white),
        labelSmall: GoogleFonts.inter(color: Colors.white),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          shape: const BeveledRectangleBorder(),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white),
          shape: const BeveledRectangleBorder(),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
      ),
      iconTheme: const IconThemeData(color: Colors.white),
      dividerTheme: const DividerThemeData(color: Colors.white, thickness: 1),
    );
  }

  // Define the core chart colors that will be the ONLY colors in the app
  static const List<Color> chartColors = [
    Color(0xFFE91E63), // Pink
    Color(0xFF2196F3), // Blue
    Color(0xFF4CAF50), // Green
    Color(0xFFFF9800), // Orange
    Color(0xFF9C27B0), // Purple
  ];
}
