import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens from Keseharian Design System (`keseharian_design_system.md`).
class OrdinaColors {
  OrdinaColors._();

  static const Color primary = Color(0xFF3525CD);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF4F46E5);
  static const Color onPrimaryContainer = Color(0xFFDAD7FF);
  static const Color primaryTint = Color(0xFFF2EFFF);

  static const Color secondary = Color(0xFF006A61);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFF86F2E4);
  static const Color onSecondaryContainer = Color(0xFF006F66);
  static const Color secondaryTint = Color(0xFFF2FFFC);

  static const Color tertiary = Color(0xFF703A00);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF934E00);
  static const Color onTertiaryContainer = Color(0xFFFFD2B1);
  static const Color tertiaryTint = Color(0xFFFFEDE3);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const Color surface = Color(0xFFF8F9FF);
  static const Color surfaceDim = Color(0xFFCBDBF5);
  static const Color surfaceBright = Color(0xFFF8F9FF);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFEFF4FF);
  static const Color surfaceContainer = Color(0xFFE5EEFF);
  static const Color surfaceContainerHigh = Color(0xFFDCE9FF);
  static const Color surfaceContainerHighest = Color(0xFFD3E4FE);

  static const Color onSurface = Color(0xFF0B1C30);
  static const Color surfaceVariant = Color(0xFFE3E0F4);
  static const Color onSurfaceVariant = Color(0xFF464555);
  static const Color outline = Color(0xFF777587);
  static const Color outlineVariant = Color(0xFFC7C4D8);
  static const Color inverseSurface = Color(0xFF213145);
  static const Color inverseOnSurface = Color(0xFFEAF1FF);
  static const Color inversePrimary = Color(0xFFC3C0FF);

  // Dark theme counterparts
  static const Color darkSurface = Color(0xFF0D1624);
  static const Color darkCard = Color(0xFF152235);
  static const Color darkContainerLow = Color(0xFF1D2D44);
  static const Color darkOnSurface = Color(0xFFEAF1FF);
  static const Color darkOnSurfaceVariant = Color(0xFFA9B7CE);
}

class OrdinaRadii {
  OrdinaRadii._();

  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double full = 9999;
}

class OrdinaSpacing {
  OrdinaSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double section = 32;
  static const double pageMargin = 20;
}

class OrdinaTypography {
  OrdinaTypography._();

  static TextStyle displayLg({Color? color}) => GoogleFonts.afacad(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        height: 42 / 36,
        letterSpacing: -0.5,
        color: color,
      );

  static TextStyle displayLgMobile({Color? color}) => GoogleFonts.afacad(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 34 / 28,
        letterSpacing: -0.25,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle headlineLg({Color? color}) => GoogleFonts.afacad(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 30 / 24,
        letterSpacing: -0.25,
        color: color,
      );

  static TextStyle headlineMd({Color? color}) => GoogleFonts.afacad(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 26 / 20,
        color: color,
      );

  static TextStyle titleLg({Color? color}) => GoogleFonts.instrumentSans(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
        color: color,
      );

  static TextStyle titleMd({Color? color}) => GoogleFonts.instrumentSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 20 / 15,
        color: color,
      );

  static TextStyle bodyLg({Color? color}) => GoogleFonts.instrumentSans(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 22 / 15,
        color: color,
      );

  static TextStyle bodyMd({Color? color}) => GoogleFonts.instrumentSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        color: color,
      );

  static TextStyle labelLg({Color? color}) => GoogleFonts.instrumentSans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 18 / 13,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle labelMd({Color? color}) => GoogleFonts.instrumentSans(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 16 / 12,
        letterSpacing: 0.15,
        color: color,
      );

  static TextStyle labelSm({Color? color}) => GoogleFonts.instrumentSans(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 14 / 11,
        letterSpacing: 0.2,
        color: color,
      );

  static TextStyle monoMd({Color? color}) => GoogleFonts.splineSansMono(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle monoSm({Color? color}) => GoogleFonts.splineSansMono(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 16 / 12,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}

class OrdinaTheme {
  OrdinaTheme._();

  static List<BoxShadow> get cardShadow => const [
        BoxShadow(
          color: Color(0x0D0B1C30),
          blurRadius: 20,
          offset: Offset(0, 4),
          spreadRadius: -2,
        ),
      ];

  static List<BoxShadow> get bottomBarShadow => const [
        BoxShadow(
          color: Color(0x0F0B1C30),
          blurRadius: 24,
          offset: Offset(0, -4),
        ),
      ];

  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: OrdinaColors.primary,
      onPrimary: OrdinaColors.onPrimary,
      primaryContainer: OrdinaColors.primaryContainer,
      onPrimaryContainer: OrdinaColors.onPrimaryContainer,
      secondary: OrdinaColors.secondary,
      onSecondary: OrdinaColors.onSecondary,
      secondaryContainer: OrdinaColors.secondaryContainer,
      onSecondaryContainer: OrdinaColors.onSecondaryContainer,
      tertiary: OrdinaColors.tertiary,
      onTertiary: OrdinaColors.onTertiary,
      tertiaryContainer: OrdinaColors.tertiaryContainer,
      onTertiaryContainer: OrdinaColors.onTertiaryContainer,
      error: OrdinaColors.error,
      onError: OrdinaColors.onError,
      errorContainer: OrdinaColors.errorContainer,
      onErrorContainer: OrdinaColors.onErrorContainer,
      surface: OrdinaColors.surface,
      onSurface: OrdinaColors.onSurface,
      surfaceContainerLowest: OrdinaColors.surfaceContainerLowest,
      surfaceContainerLow: OrdinaColors.surfaceContainerLow,
      surfaceContainer: OrdinaColors.surfaceContainer,
      surfaceContainerHigh: OrdinaColors.surfaceContainerHigh,
      surfaceContainerHighest: OrdinaColors.surfaceContainerHighest,
      onSurfaceVariant: OrdinaColors.onSurfaceVariant,
      outline: OrdinaColors.outline,
      outlineVariant: OrdinaColors.outlineVariant,
      inverseSurface: OrdinaColors.inverseSurface,
      onInverseSurface: OrdinaColors.inverseOnSurface,
      inversePrimary: OrdinaColors.inversePrimary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: OrdinaColors.surface,
      fontFamily: GoogleFonts.instrumentSans().fontFamily,
      appBarTheme: const AppBarTheme(
        backgroundColor: OrdinaColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerColor: OrdinaColors.outlineVariant.withValues(alpha: 0.35),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: OrdinaColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(OrdinaRadii.sm),
          borderSide: BorderSide(
            color: OrdinaColors.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(OrdinaRadii.sm),
          borderSide: BorderSide(
            color: OrdinaColors.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(OrdinaRadii.sm),
          borderSide: const BorderSide(color: OrdinaColors.primary, width: 1.5),
        ),
      ),
    );
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF8E87FF),
      onPrimary: Color(0xFF0E094F),
      primaryContainer: OrdinaColors.primaryContainer,
      onPrimaryContainer: OrdinaColors.onPrimaryContainer,
      secondary: Color(0xFF53D6C7),
      onSecondary: Color(0xFF003732),
      secondaryContainer: Color(0xFF005049),
      onSecondaryContainer: OrdinaColors.secondaryContainer,
      tertiary: Color(0xFFFFB784),
      onTertiary: Color(0xFF472200),
      tertiaryContainer: OrdinaColors.tertiaryContainer,
      onTertiaryContainer: OrdinaColors.onTertiaryContainer,
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF93000A),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: OrdinaColors.darkSurface,
      onSurface: OrdinaColors.darkOnSurface,
      surfaceContainerLowest: OrdinaColors.darkCard,
      surfaceContainerLow: OrdinaColors.darkContainerLow,
      surfaceContainer: Color(0xFF233650),
      surfaceContainerHigh: Color(0xFF2A405E),
      surfaceContainerHighest: Color(0xFF334B6D),
      onSurfaceVariant: OrdinaColors.darkOnSurfaceVariant,
      outline: Color(0xFF7D8DA6),
      outlineVariant: Color(0xFF31445E),
      inverseSurface: Color(0xFFEAF1FF),
      onInverseSurface: Color(0xFF0B1C30),
      inversePrimary: OrdinaColors.primary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: OrdinaColors.darkSurface,
      fontFamily: GoogleFonts.instrumentSans().fontFamily,
      appBarTheme: const AppBarTheme(
        backgroundColor: OrdinaColors.darkSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerColor: const Color(0xFF31445E).withValues(alpha: 0.6),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: OrdinaColors.darkContainerLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(OrdinaRadii.sm),
          borderSide: const BorderSide(color: Color(0xFF31445E)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(OrdinaRadii.sm),
          borderSide: const BorderSide(color: Color(0xFF31445E)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(OrdinaRadii.sm),
          borderSide: const BorderSide(color: Color(0xFF8E87FF), width: 1.5),
        ),
      ),
    );
  }
}
