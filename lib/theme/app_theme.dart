import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Brand Color Palette ──
  static const Color accent = Color(0xFF25D9E6);
  static const Color accentDark = Color(0xFF18BFD1);
  static const Color accentLight = Color(0xFF63F3FF);
  static const Color bg = Color(0xFFF6FAFB);
  static const Color card = Color(0xFFFFFFFF);
  static const Color darkBg = Color(0xFF0F1720);
  static const Color text1 = Color(0xFF16232E);
  static const Color text2 = Color(0xFF64748B);
  static const Color text3 = Color(0xFF94A3B8);
  static const Color border = Color(0xFFE2EDF2);
  
  // Status Colors
  static const Color green = Color(0xFF16C47F);
  static const Color amber = Color(0xFFFFB020);
  static const Color red = Color(0xFFE53935);

  // Service Specific Accent Colors (Premium Custom Palette)
  static const Color parkingFg = Color(0xFF18BFD1);
  static const Color parkingBg = Color(0xFFE6FCFD);
  static const Color bookFg = Color(0xFF16C47F);
  static const Color bookBg = Color(0xFFE8FDF5);
  static const Color challanFg = Color(0xFFE53935);
  static const Color challanBg = Color(0xFFFEECEB);
  static const Color historyFg = Color(0xFF18BFD1); // Changed to match app brand
  static const Color historyBg = Color(0xFFE6FCFD);
  static const Color infoFg = Color(0xFF0EA5E9);
  static const Color infoBg = Color(0xFFF0F9FF);
  static const Color valetFg = Color(0xFFF59E0B);
  static const Color valetBg = Color(0xFFFEF3C7);
  static const Color offersFg = Color(0xFFEC4899);
  static const Color offersBg = Color(0xFFFDF2F8);

  static ThemeData get theme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: Brightness.light,
        background: bg,
        surface: card,
        primary: accent,
        onPrimary: text1,
        secondary: darkBg,
        onSecondary: Colors.white,
        error: red,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: bg,
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        // Display
        displayLarge: GoogleFonts.inter(
          fontSize: 32, fontWeight: FontWeight.w800, color: text1, letterSpacing: -1.0,
        ),
        displayMedium: GoogleFonts.inter(
          fontSize: 28, fontWeight: FontWeight.w800, color: text1, letterSpacing: -0.8,
        ),
        displaySmall: GoogleFonts.inter(
          fontSize: 24, fontWeight: FontWeight.w700, color: text1, letterSpacing: -0.6,
        ),
        // Headline
        headlineLarge: GoogleFonts.inter(
          fontSize: 22, fontWeight: FontWeight.w800, color: text1, letterSpacing: -0.4,
        ),
        headlineMedium: GoogleFonts.inter(
          fontSize: 20, fontWeight: FontWeight.w700, color: text1, letterSpacing: -0.3,
        ),
        headlineSmall: GoogleFonts.inter(
          fontSize: 18, fontWeight: FontWeight.w700, color: text1, letterSpacing: -0.2,
        ),
        // Title
        titleLarge: GoogleFonts.inter(
          fontSize: 17, fontWeight: FontWeight.w700, color: text1, letterSpacing: -0.1,
        ),
        titleMedium: GoogleFonts.inter(
          fontSize: 15, fontWeight: FontWeight.w600, color: text1,
        ),
        titleSmall: GoogleFonts.inter(
          fontSize: 13, fontWeight: FontWeight.w600, color: text1,
        ),
        // Body
        bodyLarge: GoogleFonts.inter(
          fontSize: 15, fontWeight: FontWeight.w400, color: text1, height: 1.5,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 13, fontWeight: FontWeight.w400, color: text2, height: 1.5,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: 11.5, fontWeight: FontWeight.w400, color: text3, height: 1.4,
        ),
        // Label
        labelLarge: GoogleFonts.inter(
          fontSize: 14, fontWeight: FontWeight.w700, color: text1,
        ),
        labelMedium: GoogleFonts.inter(
          fontSize: 12, fontWeight: FontWeight.w600, color: text2,
        ),
        labelSmall: GoogleFonts.inter(
          fontSize: 10.5, fontWeight: FontWeight.w700, color: text3, letterSpacing: 0.5,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18, fontWeight: FontWeight.w800, color: text1, letterSpacing: -0.4,
        ),
        iconTheme: const IconThemeData(color: text1),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: text1,
          elevation: 0,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.inter(
            fontSize: 15.5, fontWeight: FontWeight.w800, letterSpacing: -0.2,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: border, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: accent, width: 2),
        ),
        hintStyle: GoogleFonts.inter(color: text3, fontSize: 14),
        labelStyle: GoogleFonts.inter(color: text2, fontSize: 13, fontWeight: FontWeight.w600),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: border, width: 1.5),
        ),
        margin: EdgeInsets.zero,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: card,
        selectedItemColor: accentDark,
        unselectedItemColor: text3,
        selectedLabelStyle: GoogleFonts.inter(fontSize: 10.5, fontWeight: FontWeight.w700),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 10.5, fontWeight: FontWeight.w600),
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
      dividerTheme: const DividerThemeData(color: border, thickness: 1, space: 0),
    );
  }

  static ThemeData get darkTheme {
    const dBg = darkBg;
    const dCard = Color(0xFF17212C);
    const dBorder = Color(0xFF243040);
    const dText1 = Color(0xFFF1F5F9);
    const dText2 = Color(0xFF94A3B8);
    const dText3 = Color(0xFF64748B);

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: Brightness.dark,
        background: dBg,
        surface: dCard,
        primary: accent,
        onPrimary: text1,
        secondary: accentLight,
        onSecondary: text1,
        error: red,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: dBg,
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        displayLarge: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w800, color: dText1, letterSpacing: -1.0),
        displayMedium: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w800, color: dText1, letterSpacing: -0.8),
        displaySmall: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700, color: dText1, letterSpacing: -0.6),
        headlineLarge: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800, color: dText1, letterSpacing: -0.4),
        headlineMedium: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700, color: dText1, letterSpacing: -0.3),
        headlineSmall: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: dText1, letterSpacing: -0.2),
        titleLarge: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700, color: dText1, letterSpacing: -0.1),
        titleMedium: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: dText1),
        titleSmall: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: dText1),
        bodyLarge: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w400, color: dText1, height: 1.5),
        bodyMedium: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w400, color: dText2, height: 1.5),
        bodySmall: GoogleFonts.inter(fontSize: 11.5, fontWeight: FontWeight.w400, color: dText3, height: 1.4),
        labelLarge: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: dText1),
        labelMedium: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: dText2),
        labelSmall: GoogleFonts.inter(fontSize: 10.5, fontWeight: FontWeight.w700, color: dText3, letterSpacing: 0.5),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: dCard,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: dText1, letterSpacing: -0.4),
        iconTheme: const IconThemeData(color: dText1),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: text1,
          elevation: 0,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.inter(fontSize: 15.5, fontWeight: FontWeight.w800, letterSpacing: -0.2),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dCard,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: dBorder, width: 1.5)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: dBorder, width: 1.5)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: accent, width: 2)),
        hintStyle: GoogleFonts.inter(color: dText3, fontSize: 14),
        labelStyle: GoogleFonts.inter(color: dText2, fontSize: 13, fontWeight: FontWeight.w600),
      ),
      cardTheme: CardThemeData(
        color: dCard,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: dBorder, width: 1.5)),
        margin: EdgeInsets.zero,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: dCard,
        selectedItemColor: accentLight,
        unselectedItemColor: dText3,
        selectedLabelStyle: GoogleFonts.inter(fontSize: 10.5, fontWeight: FontWeight.w700),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 10.5, fontWeight: FontWeight.w600),
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
      dividerTheme: const DividerThemeData(color: dBorder, thickness: 1, space: 0),
    );
  }

  // ── Custom text styles ──
  static TextStyle brand(double size, {Color color = text1}) =>
      GoogleFonts.inter(fontSize: size, fontWeight: FontWeight.w900, color: color, letterSpacing: -0.8);

  static TextStyle mono(double size, {Color color = text1}) =>
      GoogleFonts.spaceMono(fontSize: size, fontWeight: FontWeight.w700, color: color, letterSpacing: 1.5);

  // ── Decoration helpers ──
  static BoxDecoration cardDecoration({double radius = 20, Color? color, bool hasBorder = true}) => BoxDecoration(
    color: color ?? card,
    borderRadius: BorderRadius.circular(radius),
    border: hasBorder ? Border.all(color: border, width: 1.5) : null,
    boxShadow: [
      BoxShadow(color: const Color(0xFF0F1720).withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4)),
    ],
  );

  static BoxDecoration accentGlowDecoration({double radius = 20}) => BoxDecoration(
    gradient: const LinearGradient(
      colors: [darkBg, Color(0xFF1E293B)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [
      BoxShadow(color: accent.withOpacity(0.12), blurRadius: 20, offset: const Offset(0, 6)),
    ],
  );
}
