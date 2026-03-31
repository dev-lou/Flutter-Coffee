import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;
}

class AppDuration {
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 400);
  static const Duration slow = Duration(milliseconds: 700);
  static const Duration verySlow = Duration(milliseconds: 1200);
}

class AppCurve {
  static const easeOutCubic = Cubic(0.33, 1, 0.68, 1);
  static const easeInOutQuart = Cubic(0.76, 0, 0.24, 1);
  static const springy = Cubic(0.175, 0.885, 0.32, 1.275);
}

class AppShadows {
  static List<BoxShadow> glow(Color color, {double opacity = 0.3}) => [
    BoxShadow(
      color: color.withValues(alpha: opacity),
      blurRadius: 24,
      spreadRadius: 2,
    ),
  ];

  static List<BoxShadow> card = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.3),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> button(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.25),
      blurRadius: 20,
      offset: const Offset(0, 6),
    ),
  ];
}

class AppFonts {
  static TextStyle heading({
    double fontSize = 28,
    FontWeight fontWeight = FontWeight.w600,
    Color color = Colors.white,
    double letterSpacing = -0.3,
    double height = 1.2,
  }) => GoogleFonts.cormorantGaramond(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );

  static TextStyle body({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = Colors.white,
    double letterSpacing = 0.0,
    double height = 1.5,
  }) => GoogleFonts.plusJakartaSans(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );

  static TextStyle price({
    double fontSize = 20,
    FontWeight fontWeight = FontWeight.w700,
    Color color = Colors.white,
    double letterSpacing = -0.5,
  }) => GoogleFonts.spaceGrotesk(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
  );

  static TextStyle label({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w600,
    Color color = Colors.white,
    double letterSpacing = 1.5,
  }) => GoogleFonts.plusJakartaSans(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
  );
}

class AppTheme {
  static const Color bgDark = Color(0xFF0A0A14);
  static const Color bgDeepNavy = Color(0xFF080816);
  static const Color bgCard = Color(0x0DFFFFFF);
  static const Color bgCardElevated = Color(0x15FFFFFF);
  static const Color border = Color(0x14FFFFFF);
  static const Color borderGold = Color(0x30C8860A);
  static const Color white = Color(0xFFFFFFFF);
  static const Color greyText = Color(0xFF8E8E93);
  static const Color accentDefault = Color(0xFFC8860A);
  static const Color accentGoldLight = Color(0xFFD4A855);
  static const Color accentGoldDark = Color(0xFF8B5E0A);
  static const Color surfaceDark = Color(0xFF121220);
  static const Color surfaceFrosted = Color(0x0DFFFFFF);
  static const Color gold = Color(0xFFD4A855);

  /// Gold metallic gradient for premium buttons/badges
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFD4A855),
      Color(0xFFC8860A),
      Color(0xFFB8760A),
    ],
    stops: [0.0, 0.5, 1.0],
  );

  /// Frosted glass overlay gradient
  static const LinearGradient frostedGlass = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x18FFFFFF),
      Color(0x08FFFFFF),
    ],
  );

  static TextTheme get _textTheme {
    final cormorant = GoogleFonts.cormorantGaramondTextTheme();
    final jakarta = GoogleFonts.plusJakartaSansTextTheme();
    final space = GoogleFonts.spaceGroteskTextTheme();

    return jakarta.copyWith(
      // Headings - Cormorant Garant (luxury serif)
      displayLarge: cormorant.displayLarge?.copyWith(
        letterSpacing: -1.0,
        fontWeight: FontWeight.w600,
      ),
      displayMedium: cormorant.displayMedium?.copyWith(
        letterSpacing: -0.8,
        fontWeight: FontWeight.w600,
      ),
      displaySmall: cormorant.displaySmall?.copyWith(
        letterSpacing: -0.5,
        fontWeight: FontWeight.w600,
      ),
      headlineLarge: cormorant.headlineLarge?.copyWith(
        letterSpacing: -0.5,
        fontWeight: FontWeight.w600,
      ),
      headlineMedium: cormorant.headlineMedium?.copyWith(
        letterSpacing: -0.3,
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: cormorant.headlineSmall?.copyWith(
        letterSpacing: -0.3,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: cormorant.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleMedium: cormorant.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      // Body - Plus Jakarta Sans
      bodyLarge: jakarta.bodyLarge?.copyWith(
        color: white,
        height: 1.5,
        fontSize: 15,
      ),
      bodyMedium: jakarta.bodyMedium?.copyWith(
        color: white,
        height: 1.4,
        fontSize: 14,
      ),
      bodySmall: jakarta.bodySmall?.copyWith(
        color: greyText,
        height: 1.4,
        fontSize: 12,
      ),
      // Labels - Plus Jakarta Sans with tracking
      labelLarge: jakarta.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
      labelMedium: jakarta.labelMedium?.copyWith(
        fontWeight: FontWeight.w500,
        letterSpacing: 1.5,
        fontSize: 11,
      ),
      // Numbers override - Space Grotesk
      titleSmall: space.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      primaryColor: accentDefault,
      textTheme: _textTheme,
      colorScheme: const ColorScheme.dark(
        primary: accentDefault,
        surface: bgDark,
        onSurface: white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF12121C),
        selectedItemColor: accentDefault,
        unselectedItemColor: greyText,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentDefault,
          foregroundColor: white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0x0AFFFFFF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: accentDefault, width: 1.5),
        ),
        labelStyle: GoogleFonts.plusJakartaSans(color: greyText, fontSize: 14),
        hintStyle: GoogleFonts.plusJakartaSans(color: greyText, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
      ),
      cardTheme: CardThemeData(
        color: bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: border),
        ),
        elevation: 0,
      ),
    );
  }
}
