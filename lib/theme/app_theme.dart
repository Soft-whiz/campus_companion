import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ---------------------------------------------------------------------------
/// Design tokens for Campus Companion.
///
/// Concept: a student's paper planner, digitized. Warm "index card" paper
/// tones instead of clinical white, an inked navy for structure, a marker
/// amber for anything time-sensitive (deadlines, due dates), and a sage
/// green reserved only for "you showed up" (attendance). Nothing is neon;
/// this should feel like a well-kept notebook, not a dashboard.
/// ---------------------------------------------------------------------------
class AppColors {
  AppColors._();

  // Core palette
  static const Color ink = Color(0xFF1B2340); // primary — structure, headers
  static const Color amber = Color(0xFFE8A33D); // accent — deadlines, energy
  static const Color sage = Color(0xFF4F8F76); // success — attendance, done
  static const Color coral = Color(0xFFE15B4D); // alert — overdue, at risk
  static const Color paper = Color(0xFFF7F4EC); // light background
  static const Color slate = Color(0xFF5B6178); // secondary text

  // Subject tag palette (used to color-code courses across the app)
  static const List<Color> subjectTags = [
    Color(0xFFE8A33D), // amber
    Color(0xFF4F8F76), // sage
    Color(0xFF5C7AEA), // periwinkle
    Color(0xFFE15B4D), // coral
    Color(0xFFB6598B), // plum
    Color(0xFF3FA7A0), // teal
  ];

  // Dark mode surfaces
  static const Color inkDarkBg = Color(0xFF12162B);
  static const Color inkDarkSurface = Color(0xFF1E2540);
  static const Color inkDarkSurfaceAlt = Color(0xFF262E4E);
}

class AppTheme {
  AppTheme._();

  static TextTheme _textTheme(Color base) {
    return TextTheme(
      displayLarge: GoogleFonts.spaceGrotesk(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: base,
      ),
      displayMedium: GoogleFonts.spaceGrotesk(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: base,
      ),
      headlineMedium: GoogleFonts.spaceGrotesk(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: base,
      ),
      titleLarge: GoogleFonts.spaceGrotesk(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: base,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: base,
      ),
      bodyLarge: GoogleFonts.inter(fontSize: 15, color: base),
      bodyMedium: GoogleFonts.inter(fontSize: 13.5, color: base),
      labelLarge: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: base,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.4,
        color: base,
      ),
    );
  }

  static ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.paper,
    colorScheme: const ColorScheme.light(
      primary: AppColors.ink,
      secondary: AppColors.amber,
      tertiary: AppColors.sage,
      error: AppColors.coral,
      surface: Colors.white,
    ),
    textTheme: _textTheme(AppColors.ink),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.spaceGrotesk(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
      iconTheme: const IconThemeData(color: AppColors.ink),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE4E0D4)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE4E0D4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.ink, width: 1.6),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: AppColors.ink,
      unselectedItemColor: AppColors.slate,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    dividerTheme: const DividerThemeData(color: Color(0xFFE4E0D4), thickness: 1),
    switchTheme: SwitchThemeData(
      thumbColor: MaterialStateProperty.resolveWith(
        (states) => states.contains(MaterialState.selected) ? AppColors.amber : Colors.white,
      ),
      trackColor: MaterialStateProperty.resolveWith(
        (states) => states.contains(MaterialState.selected)
            ? AppColors.amber.withOpacity(0.4)
            : const Color(0xFFE4E0D4),
      ),
    ),
  );

  static ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.inkDarkBg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.amber,
      secondary: AppColors.amber,
      tertiary: AppColors.sage,
      error: AppColors.coral,
      surface: AppColors.inkDarkSurface,
    ),
    textTheme: _textTheme(const Color(0xFFF4F2EA)),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.inkDarkBg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.spaceGrotesk(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: const Color(0xFFF4F2EA),
      ),
      iconTheme: const IconThemeData(color: Color(0xFFF4F2EA)),
    ),
    cardTheme: CardThemeData(
      color: AppColors.inkDarkSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.inkDarkSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.amber, width: 1.6),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.amber,
        foregroundColor: AppColors.ink,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.inkDarkSurface,
      selectedItemColor: AppColors.amber,
      unselectedItemColor: Color(0xFF8B90A8),
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.inkDarkSurfaceAlt, thickness: 1),
  );
}
