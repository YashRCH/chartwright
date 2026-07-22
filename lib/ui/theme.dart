import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF9F9F9), // Subtle off-white for premium iOS feel
      primaryColor: Colors.black,
      colorScheme: const ColorScheme.light(
        primary: Colors.black,
        secondary: Colors.black87,
        surface: Colors.white,
        background: Color(0xFFF9F9F9),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Colors.black,
        onBackground: Colors.black,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFFF9F9F9).withOpacity(0.9), // Glassy effect potential
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        titleTextStyle: GoogleFonts.playfairDisplay(
          color: Colors.black,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.playfairDisplay(color: Colors.black),
        displayMedium: GoogleFonts.playfairDisplay(color: Colors.black),
        displaySmall: GoogleFonts.playfairDisplay(color: Colors.black),
        headlineLarge: GoogleFonts.playfairDisplay(color: Colors.black),
        headlineMedium: GoogleFonts.playfairDisplay(color: Colors.black),
        headlineSmall: GoogleFonts.playfairDisplay(color: Colors.black),
        titleLarge: GoogleFonts.playfairDisplay(color: Colors.black),
        titleMedium: GoogleFonts.lora(color: Colors.black),
        titleSmall: GoogleFonts.lora(color: Colors.black),
        bodyLarge: GoogleFonts.lora(color: Colors.black87, fontSize: 17, height: 1.5), // iOS reading height
        bodyMedium: GoogleFonts.lora(color: Colors.black87),
        bodySmall: GoogleFonts.lora(color: Colors.black54),
        labelLarge: GoogleFonts.lora(color: Colors.black),
        labelMedium: GoogleFonts.lora(color: Colors.black),
        labelSmall: GoogleFonts.lora(color: Colors.black),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 8,
        shadowColor: Colors.black.withValues(alpha: 0.08), // Premium subtle shadow
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24), // iOS smooth rounded corners
          side: const BorderSide(color: Colors.black12, width: 0.5), // Hairline border
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: Colors.black.withOpacity(0.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.lora(fontWeight: FontWeight.w600, fontSize: 16),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.black,
          side: const BorderSide(color: Colors.black26, width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.lora(fontWeight: FontWeight.w600, fontSize: 16),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      iconTheme: const IconThemeData(color: Colors.black),
      dividerTheme: const DividerThemeData(color: Colors.black12, thickness: 1), // Soft hairline dividers
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF000000), // Pure OLED black
      primaryColor: Colors.white,
      colorScheme: const ColorScheme.dark(
        primary: Colors.white,
        secondary: Colors.white70,
        surface: Color(0xFF1C1C1E), // iOS elevated dark grey
        background: Colors.black,
        onPrimary: Colors.black,
        onSecondary: Colors.black,
        onSurface: Colors.white,
        onBackground: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.black.withOpacity(0.9),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: GoogleFonts.playfairDisplay(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.playfairDisplay(color: Colors.white),
        displayMedium: GoogleFonts.playfairDisplay(color: Colors.white),
        displaySmall: GoogleFonts.playfairDisplay(color: Colors.white),
        headlineLarge: GoogleFonts.playfairDisplay(color: Colors.white),
        headlineMedium: GoogleFonts.playfairDisplay(color: Colors.white),
        headlineSmall: GoogleFonts.playfairDisplay(color: Colors.white),
        titleLarge: GoogleFonts.playfairDisplay(color: Colors.white),
        titleMedium: GoogleFonts.lora(color: Colors.white),
        titleSmall: GoogleFonts.lora(color: Colors.white),
        bodyLarge: GoogleFonts.lora(color: Colors.white70, fontSize: 17, height: 1.5),
        bodyMedium: GoogleFonts.lora(color: Colors.white70),
        bodySmall: GoogleFonts.lora(color: Colors.white54),
        labelLarge: GoogleFonts.lora(color: Colors.white),
        labelMedium: GoogleFonts.lora(color: Colors.white),
        labelSmall: GoogleFonts.lora(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF1C1C1E),
        elevation: 8,
        shadowColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Colors.white10, width: 0.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.lora(fontWeight: FontWeight.w600, fontSize: 16),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white24, width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.lora(fontWeight: FontWeight.w600, fontSize: 16),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      iconTheme: const IconThemeData(color: Colors.white),
      dividerTheme: const DividerThemeData(color: Colors.white12, thickness: 1),
    );
  }

  static const List<Color> chartColors = [
    Color(0xFF6B8E23), // Matte Olive Drab
    Color(0xFFD96C6C), // Matte Terracotta
    Color(0xFF4682B4), // Matte Steel Blue
    Color(0xFFDDA0DD), // Matte Plum
    Color(0xFFF4A460), // Matte Sandy Brown
  ];
}
