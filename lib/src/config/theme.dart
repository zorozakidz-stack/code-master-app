import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Mission 6: The Color System
  static const Color accentGold = Color(0xFFD4AF37);
  static const Color accentBlue = Color(0xFF2196F3);
  static const Color accentGreen = Color(0xFF4CAF50);
  static const Color accentPurple = Color(0xFF9C27B0);
  static const Color accentRed = Color(0xFFF44336);
  static const Color accentOrange = Color(0xFFFF9800);
  static const Color darkBg = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color subtitleDark = Colors.white54;
  static const Color errorRed = Color(0xFFFF5252);
  static const Color successGreen = Color(0xFF00C853);
  static const Color warningOrange = Color(0xFFFFB74D);
  static const Color readingBg = Color(0xFFF5F0E8);

  static Color accentColor(int index) {
    switch (index) {
      case 1: return accentBlue;
      case 2: return accentGreen;
      case 3: return accentPurple;
      case 4: return accentRed;
      case 5: return accentOrange;
      default: return accentGold;
    }
  }

  // Mission 6: Background Gradients
  static const LinearGradient darkBgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF121212), Color(0xFF1A1A1A), Color(0xFF252525)],
  );

  static const LinearGradient lightBgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF8F9FA), Color(0xFFE9ECEF), Color(0xFFF8F9FA)],
  );

  // Mission 4: Golden Button Gradient
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFE082), Color(0xFFD4AF37), Color(0xFFB8860B)],
  );

  // Mission 2: Shadows
  static List<BoxShadow> getCardShadow(bool isDark) {
    return [
      BoxShadow(
        color: isDark ? accentGold.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
        blurRadius: 10,
        offset: const Offset(0, 4),
      )
    ];
  }

  static ThemeData lightTheme({double fontSize = 14.0, int accentIndex = 0, bool readingMode = false}) {
    double scale = fontSize / 14.0;
    final ac = accentColor(accentIndex);
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: ac,
      scaffoldBackgroundColor: readingMode ? readingBg : Colors.white,
      
      // Mission 5: Navigation
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.black),
        titleTextStyle: TextStyle(color: Colors.black, fontSize: 24, fontWeight: FontWeight.bold),
      ),

      // Mission 4: Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 2,
          backgroundColor: ac,
          foregroundColor: Colors.black87,
          textStyle: GoogleFonts.cairo(fontSize: readingMode ? 20 : 16, fontWeight: FontWeight.bold),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          side: BorderSide(color: ac, width: 2),
          foregroundColor: ac,
          textStyle: GoogleFonts.cairo(fontSize: readingMode ? 20 : 16, fontWeight: FontWeight.bold),
        ),
      ),

      // Mission 3: Typography
      textTheme: GoogleFonts.cairoTextTheme().copyWith(
        displayLarge: GoogleFonts.cairo(fontSize: 40 * scale, fontWeight: FontWeight.w700, color: Colors.black),
        headlineLarge: GoogleFonts.cairo(fontSize: 32 * scale, fontWeight: FontWeight.w700, color: Colors.black),
        headlineMedium: GoogleFonts.cairo(fontSize: 28 * scale, fontWeight: FontWeight.w600, color: Colors.black),
        titleLarge: GoogleFonts.cairo(fontSize: 24 * scale, fontWeight: FontWeight.w600, color: Colors.black),
        titleMedium: GoogleFonts.cairo(fontSize: 20 * scale, fontWeight: FontWeight.w600, color: Colors.black87),
        bodyLarge: GoogleFonts.cairo(fontSize: (readingMode ? 22 : 18) * scale, height: readingMode ? 2.0 : 1.6, color: Colors.black87),
        bodyMedium: GoogleFonts.cairo(fontSize: (readingMode ? 20 : 16) * scale, height: readingMode ? 1.8 : 1.5, color: Colors.black54),
        labelLarge: GoogleFonts.cairo(fontSize: (readingMode ? 18 : 16) * scale, fontWeight: FontWeight.bold, color: Colors.black87),
      ),
    );
  }

  static ThemeData darkTheme({double fontSize = 14.0, int accentIndex = 0, bool readingMode = false}) {
    double scale = fontSize / 14.0;
    final ac = accentColor(accentIndex);
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: ac,
      scaffoldBackgroundColor: darkBg,

      // Mission 5: Navigation
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
      ),

      // Mission 4: Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
          backgroundColor: ac,
          foregroundColor: Colors.black87,
          textStyle: GoogleFonts.cairo(fontSize: readingMode ? 20 : 16, fontWeight: FontWeight.bold),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          side: BorderSide(color: ac, width: 2),
          foregroundColor: ac,
          textStyle: GoogleFonts.cairo(fontSize: readingMode ? 20 : 16, fontWeight: FontWeight.bold),
        ),
      ),

      // Mission 3: Typography
      textTheme: GoogleFonts.cairoTextTheme().copyWith(
        displayLarge: GoogleFonts.cairo(fontSize: 40 * scale, fontWeight: FontWeight.w700, color: Colors.white),
        headlineLarge: GoogleFonts.cairo(fontSize: 32 * scale, fontWeight: FontWeight.w700, color: Colors.white),
        headlineMedium: GoogleFonts.cairo(fontSize: 28 * scale, fontWeight: FontWeight.w600, color: Colors.white),
        titleLarge: GoogleFonts.cairo(fontSize: 24 * scale, fontWeight: FontWeight.w600, color: Colors.white),
        titleMedium: GoogleFonts.cairo(fontSize: 20 * scale, fontWeight: FontWeight.w600, color: Colors.white),
        bodyLarge: GoogleFonts.cairo(fontSize: (readingMode ? 22 : 18) * scale, height: readingMode ? 2.0 : 1.6, color: Colors.white),
        bodyMedium: GoogleFonts.cairo(fontSize: (readingMode ? 20 : 16) * scale, height: readingMode ? 1.8 : 1.5, color: Colors.white70),
        labelLarge: GoogleFonts.cairo(fontSize: (readingMode ? 18 : 16) * scale, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }
}
