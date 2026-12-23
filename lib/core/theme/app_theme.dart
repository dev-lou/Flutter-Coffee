import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Editorial Sky design system, light mode.
/// Rules and tokens live in design-system/DESIGN_SYSTEM.md and tokens.css.
///
/// Type voices:
/// - Bricolage Grotesque: display, UI, numbers, labels
/// - Newsreader: long editorial copy only
/// - IBM Plex Mono: tiny uppercase eyebrow labels only
/// - Anybody Italic: one accent word only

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
  static const easeOut = Cubic(0.16, 1, 0.3, 1);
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

  /// Long, soft, low-opacity shadow tinted navy.
  static List<BoxShadow> card = [
    BoxShadow(
      color: const Color(0xFF0E1A2B).withValues(alpha: 0.08),
      blurRadius: 36,
      spreadRadius: -18,
      offset: const Offset(0, 20),
    ),
  ];

  static List<BoxShadow> button(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.22),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];
}

class AppFonts {
  /// Display heading: Bricolage Grotesque.
  static TextStyle heading({
    double fontSize = 28,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppTheme.foreground,
    double letterSpacing = -0.02,
    double height = 1.08,
  }) => GoogleFonts.bricolageGrotesque(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );

  /// UI body text: Bricolage Grotesque.
  static TextStyle body({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppTheme.foreground,
    double letterSpacing = 0.0,
    double height = 1.5,
  }) => GoogleFonts.bricolageGrotesque(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );

  /// Numbers and prices: Bricolage Grotesque, bold.
  static TextStyle price({
    double fontSize = 20,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppTheme.foreground,
    double letterSpacing = -0.01,
  }) => GoogleFonts.bricolageGrotesque(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
  );

  /// Small UI labels, chips, tags: Bricolage Grotesque, semibold.
  static TextStyle label({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppTheme.foreground,
    double letterSpacing = 0.2,
  }) => GoogleFonts.bricolageGrotesque(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
  );

  /// Tiny uppercase eyebrow or meta label: IBM Plex Mono.
  static TextStyle mono({
    double fontSize = 10,
    FontWeight fontWeight = FontWeight.w500,
    Color color = AppTheme.mutedFg,
    double letterSpacing = 1.4,
  }) => GoogleFonts.ibmPlexMono(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
  );

  /// Long editorial copy: Newsreader.
  static TextStyle editorial({
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppTheme.mutedFg,
    double letterSpacing = 0.0,
    double height = 1.55,
  }) => GoogleFonts.newsreader(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );

  /// Button and control text: Bricolage Grotesque, semibold.
  static TextStyle button({
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppTheme.foreground,
    double letterSpacing = -0.005,
  }) => GoogleFonts.bricolageGrotesque(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
  );

  /// Expressive italic accent for 1 to 3 words: Anybody Italic.
  static TextStyle accent({
    double fontSize = 28,
    FontWeight fontWeight = FontWeight.w800,
    Color color = AppTheme.accent,
    double letterSpacing = -0.03,
    double height = 1.0,
  }) => GoogleFonts.anybody(
    fontSize: fontSize,
    fontWeight: fontWeight,
    fontStyle: FontStyle.italic,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );
}

class AppTheme {
  // Editorial Sky tokens, light mode.
  static const Color background = Color(0xFFF4F8FD);
  static const Color foreground = Color(0xFF0E1A2B);
  static const Color card = Color(0xFFFFFFFF);
  static const Color cardHover = Color(0xFFEEF5FD);
  static const Color border = Color(0xFFD9E4F0);
  static const Color accent = Color(0xFF1D4F8F);
  static const Color accentHover = Color(0xFF153B6D);
  static const Color accentSoft = Color(0x171D4F8F);
  static const Color muted = Color(0xFFE8F0F8);
  static const Color mutedFg = Color(0xFF47586C);
  static const Color tagBg = Color(0xFFE8F0F8);
  static const Color tagText = Color(0xFF33475C);
  static const Color ink = Color(0xFF0C1626);
  static const Color paper = Color(0xFFEEF5FD);
  static const Color ember = Color(0xFF8EC5FF);
  static const Color danger = Color(0xFFB42318);
  static const Color success = Color(0xFF1F7A4D);

  // Older names kept so existing screens still compile.
  static const Color bgDark = background;
  static const Color bgDeepNavy = ink;
  static const Color bgCard = card;
  static const Color bgCardElevated = cardHover;
  static const Color borderGold = border;
  static const Color white = Color(0xFFFFFFFF);
  static const Color greyText = mutedFg;
  static const Color accentDefault = accent;
  static const Color accentGoldLight = accentHover;
  static const Color accentGoldDark = Color(0xFF153B6D);
  static const Color surfaceDark = card;
  static const Color surfaceFrosted = muted;
  static const Color gold = accent;

  /// Linear gradient used for large light surfaces only.
  static const LinearGradient skyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFF3F8FF), Color(0xFFE6F1FE)],
  );

  static const LinearGradient frostedGlass = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFEEF5FD)],
  );

  /// Light card wash tinted with a drink accent color.
  /// Neutral white/grey wash for product surfaces.
  /// Drink flavor colors are never used on UI surfaces; only the product
  /// photos keep their own colors.
  static LinearGradient flavorWash(Color flavor, {double strength = 0.18}) {
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFFFFF), Color(0xFFF6F9FC), Color(0xFFE8EFF6)],
      stops: [0.0, 0.55, 1.0],
    );
  }

  static TextTheme get _textTheme {
    final sans = GoogleFonts.bricolageGrotesqueTextTheme();
    final mono = GoogleFonts.ibmPlexMonoTextTheme();

    return sans.copyWith(
      displayLarge: sans.displayLarge?.copyWith(
        color: foreground,
        letterSpacing: -0.04 * 57,
        fontWeight: FontWeight.w800,
        height: 0.95,
      ),
      displayMedium: sans.displayMedium?.copyWith(
        color: foreground,
        letterSpacing: -0.04 * 45,
        fontWeight: FontWeight.w800,
        height: 0.95,
      ),
      displaySmall: sans.displaySmall?.copyWith(
        color: foreground,
        letterSpacing: -0.03 * 36,
        fontWeight: FontWeight.w800,
        height: 1.0,
      ),
      headlineLarge: sans.headlineLarge?.copyWith(
        color: foreground,
        letterSpacing: -0.03 * 32,
        fontWeight: FontWeight.w700,
        height: 1.05,
      ),
      headlineMedium: sans.headlineMedium?.copyWith(
        color: foreground,
        letterSpacing: -0.03 * 28,
        fontWeight: FontWeight.w700,
        height: 1.08,
      ),
      headlineSmall: sans.headlineSmall?.copyWith(
        color: foreground,
        letterSpacing: -0.02 * 24,
        fontWeight: FontWeight.w700,
        height: 1.1,
      ),
      titleLarge: sans.titleLarge?.copyWith(
        color: foreground,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.02 * 22,
      ),
      titleMedium: sans.titleMedium?.copyWith(
        color: foreground,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: sans.titleSmall?.copyWith(
        color: foreground,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: sans.bodyLarge?.copyWith(
        color: foreground,
        height: 1.55,
        fontSize: 16,
      ),
      bodyMedium: sans.bodyMedium?.copyWith(
        color: foreground,
        height: 1.5,
        fontSize: 14,
      ),
      bodySmall: sans.bodySmall?.copyWith(
        color: mutedFg,
        height: 1.45,
        fontSize: 12,
      ),
      labelLarge: sans.labelLarge?.copyWith(
        color: foreground,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        fontSize: 13,
      ),
      labelMedium: sans.labelMedium?.copyWith(
        color: mutedFg,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        fontSize: 11,
      ),
      labelSmall: mono.labelSmall?.copyWith(
        color: mutedFg,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.2,
        fontSize: 10,
      ),
    );
  }

  static ThemeData get lightTheme {
    final textTheme = _textTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      // Transparent so the shared EditorialBackdrop shows behind every page.
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: background,
      primaryColor: accent,
      textTheme: textTheme,
      colorScheme: const ColorScheme.light(
        primary: accent,
        onPrimary: Colors.white,
        secondary: accentHover,
        onSecondary: Colors.white,
        surface: card,
        onSurface: foreground,
        outline: border,
        error: danger,
      ),
      iconTheme: const IconThemeData(color: foreground),
      dividerTheme: const DividerThemeData(color: border, thickness: 1),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: foreground,
      ),
      // Primary pill: navy ink fill, paper text, no glow.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: foreground,
          foregroundColor: paper,
          disabledBackgroundColor: border,
          disabledForegroundColor: mutedFg,
          elevation: 0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          textStyle: AppFonts.button(fontSize: 15, color: paper),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: foreground,
          side: const BorderSide(color: border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: AppFonts.button(fontSize: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          textStyle: AppFonts.button(fontSize: 14, color: accent),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: accent, width: 1.5),
        ),
        labelStyle: AppFonts.label(fontSize: 13, color: mutedFg),
        floatingLabelStyle: AppFonts.label(fontSize: 12, color: accent),
        hintStyle: AppFonts.body(fontSize: 14, color: mutedFg),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: AppFonts.body(fontSize: 13, color: paper),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        behavior: SnackBarBehavior.floating,
      ),
      cardTheme: CardThemeData(
        color: card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: border),
        ),
        elevation: 0,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: accent),
    );
  }

  /// Kept as an alias so older code can still call `AppTheme.darkTheme`.
  static ThemeData get darkTheme => lightTheme;
}
