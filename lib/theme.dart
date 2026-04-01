import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HerbifyTheme {
  // Core palette
  static const Color forestGreen = Color(0xFF1B4332);
  static const Color leafGreen = Color(0xFF2D6A4F);
  static const Color midGreen = Color(0xFF40916C);
  static const Color lightGreen = Color(0xFF74C69D);
  static const Color paleGreen = Color(0xFFB7E4C7);
  static const Color mintCream = Color(0xFFD8F3DC);
  static const Color offWhite = Color(0xFFF8FFF9);
  static const Color warmBrown = Color(0xFF6B4226);
  static const Color goldAccent = Color(0xFFD4A017);
  static const Color errorRed = Color(0xFFE63946);
  static const Color darkText = Color(0xFF1A2E1A);
  static const Color mutedText = Color(0xFF5C7A5C);

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: leafGreen,
      primary: leafGreen,
      secondary: midGreen,
      surface: offWhite,
      error: errorRed,
    ),
    textTheme: TextTheme(
      displayLarge: GoogleFonts.playfairDisplay(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        color: forestGreen,
      ),
      displayMedium: GoogleFonts.playfairDisplay(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: forestGreen,
      ),
      headlineLarge: GoogleFonts.playfairDisplay(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: forestGreen,
      ),
      headlineMedium: GoogleFonts.playfairDisplay(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        color: forestGreen,
      ),
      titleLarge: GoogleFonts.lato(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: darkText,
      ),
      titleMedium: GoogleFonts.lato(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: darkText,
      ),
      bodyLarge: GoogleFonts.lato(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: darkText,
        height: 1.6,
      ),
      bodyMedium: GoogleFonts.lato(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: mutedText,
        height: 1.5,
      ),
      labelLarge: GoogleFonts.lato(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: leafGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50),
        ),
        textStyle: GoogleFonts.lato(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.playfairDisplay(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: forestGreen,
      ),
      iconTheme: const IconThemeData(color: forestGreen),
    ),
    scaffoldBackgroundColor: offWhite,
  );
}