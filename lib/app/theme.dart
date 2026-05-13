import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Gilded Vault — charcoal tiers (no-line surface hierarchy)
  static const Color surface = Color(0xFF131313);
  static const Color surfaceContainerLowest = Color(0xFF0E0E0E);
  static const Color surfaceContainerLow = Color(0xFF1C1B1B);
  static const Color surfaceContainer = Color(0xFF201F1F);
  static const Color surfaceContainerHigh = Color(0xFF2A2A2A);
  static const Color surfaceContainerHighest = Color(0xFF353534);
  static const Color surfaceBright = Color(0xFF393939);

  // Gold
  static const Color gold = Color(0xFFF2CA50);
  static const Color goldDeep = Color(0xFFD4AF37);
  static const Color onGold = Color(0xFF3C2F00);

  // Text
  static const Color onSurface = Color(0xFFE5E2E1);
  static const Color onSurfaceVariant = Color(0xFFD0C5AF);
  static const Color onSurfaceMuted = Color(0xFF99907C);

  // Outline (ghost borders only)
  static const Color outlineVariant = Color(0xFF4D4635);
  static Color ghostBorder = outlineVariant.withValues(alpha: 0.15);

  // Status
  static const Color emerald = Color(0xFF34D399);
  static const Color amber = Color(0xFFFBBF24);
  static const Color ruby = Color(0xFFFF4D6D);

  static const LinearGradient goldGradient = LinearGradient(
    colors: [gold, goldDeep],
    begin: Alignment(-0.7, -1),
    end: Alignment(0.7, 1),
  );
}

ThemeData buildAppTheme() {
  final base = ThemeData.dark(useMaterial3: true);

  final body = GoogleFonts.interTextTheme(base.textTheme);

  final textTheme = body.copyWith(
    displayLarge: GoogleFonts.manrope(
      color: AppColors.onSurface,
      fontSize: 34,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.6,
      height: 1.1,
    ),
    displayMedium: GoogleFonts.manrope(
      color: AppColors.onSurface,
      fontSize: 28,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.4,
      height: 1.15,
    ),
    headlineMedium: GoogleFonts.manrope(
      color: AppColors.onSurface,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),
    titleLarge: GoogleFonts.manrope(
      color: AppColors.onSurface,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
    ),
    titleMedium: GoogleFonts.manrope(
      color: AppColors.onSurfaceVariant,
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
    ),
    bodyLarge: GoogleFonts.inter(color: AppColors.onSurface, fontSize: 15),
    bodyMedium: GoogleFonts.inter(color: AppColors.onSurface, fontSize: 14),
    bodySmall: GoogleFonts.inter(
      color: AppColors.onSurfaceVariant,
      fontSize: 12,
    ),
    labelLarge: GoogleFonts.inter(
      color: AppColors.onSurface,
      fontSize: 13,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.4,
    ),
    labelMedium: GoogleFonts.inter(
      color: AppColors.onSurfaceVariant,
      fontSize: 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 1.0,
    ),
  );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.surface,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        // iOS / macOS — нативный slide-from-right + swipe-back gesture.
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        // Android — современный Material 3 forward-fade (как в Pixel Launcher).
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
      },
    ),
    colorScheme: const ColorScheme.dark(
      surface: AppColors.surface,
      surfaceContainerLowest: AppColors.surfaceContainerLowest,
      surfaceContainerLow: AppColors.surfaceContainerLow,
      surfaceContainer: AppColors.surfaceContainer,
      surfaceContainerHigh: AppColors.surfaceContainerHigh,
      surfaceContainerHighest: AppColors.surfaceContainerHighest,
      primary: AppColors.gold,
      onPrimary: AppColors.onGold,
      secondary: AppColors.goldDeep,
      error: AppColors.ruby,
      outlineVariant: AppColors.outlineVariant,
    ),
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge,
      iconTheme: const IconThemeData(color: AppColors.onSurfaceVariant),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceContainerHighest,
      hintStyle: textTheme.bodyMedium?.copyWith(
        color: AppColors.onSurfaceMuted,
      ),
      labelStyle: textTheme.bodyMedium?.copyWith(
        color: AppColors.onSurfaceVariant,
      ),
      floatingLabelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.gold),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.gold, width: 1.2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.ruby, width: 1),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surfaceContainerHigh,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surfaceContainerHighest,
      contentTextStyle: textTheme.bodyMedium,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    dividerTheme: const DividerThemeData(color: Colors.transparent),
    splashFactory: InkSparkle.splashFactory,
  );
}
