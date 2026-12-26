import 'package:flutter/material.dart';

/// EduNivora — AcademicOS v2 Visual Design System (5-Agent Merged Theme).
/// Enforces:
/// - Pure #FFFFFF light default + opt-in #0B1220 dark mode
/// - Brand Navy (#0F2958), Royal Blue (#1E3A8A), Warm Amber (#E5850A)
/// - STRICTLY ZERO GREEN semantic colors (WCAG 2.1 AA contrast verified)
class AppTheme {
  AppTheme._();

  // Brand Core
  static const Color primary = Color(0xFF0F2958); // 14.20:1 on #FFFFFF
  static const Color primaryStrong = Color(0xFF1E3A8A); // 10.36:1 on #FFFFFF
  static const Color primaryTint = Color(0xFFEFF6FF);
  static const Color primarySoft = Color(0xFFDBEAFE);
  static const Color accent = Color(0xFFE5850A); // Pair ONLY with #0F2958 (5.20:1)
  static const Color accentDeep = Color(0xFFD97706);
  static const Color accentTextLight = Color(0xFFB45309); // 5.02:1 on #FFFFFF
  static const Color amberBadgeBg = Color(0xFFFEF3C7);
  static const Color amberBadgeText = Color(0xFF92400E); // 6.37:1 on #FEF3C7

  // Semantic Status — STRICTLY ZERO GREEN
  static const Color success = Color(0xFF0284C7); // Sky Blue (Ready/Synced)
  static const Color infoBg = Color(0xFFE0F2FE);
  static const Color infoText = Color(0xFF0369A1); // 5.17:1 on #E0F2FE
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerBg = Color(0xFFFEE2E2);
  static const Color dangerText = Color(0xFFB91C1C); // 5.30:1 on #FEE2E2

  // Light Mode Surfaces & Neutrals
  static const Color canvasLight = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFF8FAFC);
  static const Color borderSubtleLight = Color(0xFFE2E8F0);
  static const Color borderControlLight = Color(0xFF64748B);
  static const Color textPrimaryLight = Color(0xFF0F172A); // 17.85:1
  static const Color textSecondaryLight = Color(0xFF475569); // 7.58:1
  static const Color textMutedLight = Color(0xFF64748B); // 4.76:1

  // Dark Mode Surfaces & Legacy Aliases (preserved for backward compatibility)
  static const Color canvasDark = Color(0xFF0B1220);
  static const Color surface = Color(0xFF131C31);
  static const Color surfaceElevatedDark = Color(0xFF1C2942);
  static const Color surfaceSoft = Color(0xFF0B1220);
  static const Color accentGlow = Color(0xFF93C5FD);
  static const Color primaryDark = Color(0xFF3B82F6);
  static const Color accentDark = Color(0xFFF59E0B);
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFFCBD5E1);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color border = Color(0xFF24324D);

  static const double radiusSm = 10.0;
  static const double radiusMd = 14.0;
  static const double radiusLg = 20.0;

  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;

  static ThemeData lightTheme() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: primaryStrong,
      onPrimary: Colors.white,
      primaryContainer: primaryTint,
      onPrimaryContainer: primary,
      secondary: accent,
      onSecondary: primary,
      secondaryContainer: amberBadgeBg,
      onSecondaryContainer: amberBadgeText,
      tertiary: success,
      onTertiary: Colors.white,
      tertiaryContainer: infoBg,
      onTertiaryContainer: infoText,
      error: danger,
      onError: Colors.white,
      errorContainer: dangerBg,
      onErrorContainer: dangerText,
      surface: canvasLight,
      onSurface: textPrimaryLight,
      surfaceContainerLowest: canvasLight,
      surfaceContainerLow: surfaceLight,
      surfaceContainer: surfaceLight,
      surfaceContainerHigh: Color(0xFFF1F5F9),
      surfaceContainerHighest: borderSubtleLight,
      onSurfaceVariant: textSecondaryLight,
      outline: borderControlLight,
      outlineVariant: borderSubtleLight,
      shadow: Color(0x140F2958),
      scrim: Color(0x880F172A),
      inverseSurface: primary,
      onInverseSurface: Colors.white,
      inversePrimary: primarySoft,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: canvasLight,
      colorScheme: colorScheme,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: canvasLight,
        foregroundColor: textPrimaryLight,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimaryLight,
          fontWeight: FontWeight.w800,
          fontSize: 18,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceLight,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: const BorderSide(color: borderSubtleLight, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryStrong,
          foregroundColor: Colors.white,
          minimumSize: const Size(44, 44),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryStrong,
          foregroundColor: Colors.white,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimaryLight,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          side: const BorderSide(color: borderControlLight),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryStrong,
          minimumSize: const Size(44, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: canvasLight,
        hintStyle: const TextStyle(color: textMutedLight),
        prefixIconColor: primaryStrong,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: borderSubtleLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: borderSubtleLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: primaryStrong, width: 1.8),
        ),
      ),
      chipTheme: ChipThemeData(
        side: const BorderSide(color: borderSubtleLight),
        selectedColor: primaryTint,
        backgroundColor: surfaceLight,
        labelStyle: const TextStyle(
          color: textPrimaryLight,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return primaryStrong;
            return surfaceLight;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return Colors.white;
            return textSecondaryLight;
          }),
          side: const WidgetStatePropertyAll(
            BorderSide(color: borderSubtleLight),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 64,
        backgroundColor: canvasLight,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primaryTint,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? primaryStrong : textMutedLight,
            size: 22,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? primaryStrong : textMutedLight,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: primary,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          color: textPrimaryLight,
          fontWeight: FontWeight.w800,
        ),
        titleLarge: TextStyle(
          color: textPrimaryLight,
          fontWeight: FontWeight.w800,
        ),
        titleMedium: TextStyle(
          color: textPrimaryLight,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: TextStyle(color: textPrimaryLight),
        bodyMedium: TextStyle(color: textSecondaryLight),
        bodySmall: TextStyle(color: textMutedLight),
      ),
    );
  }

  static ThemeData darkTheme() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: primaryDark,
      onPrimary: canvasDark,
      primaryContainer: Color(0xFF172554),
      onPrimaryContainer: Color(0xFFDBEAFE),
      secondary: accentDark,
      onSecondary: canvasDark,
      secondaryContainer: Color(0xFF451A03),
      onSecondaryContainer: Color(0xFFFDE68A),
      tertiary: Color(0xFF38BDF8),
      onTertiary: canvasDark,
      tertiaryContainer: Color(0xFF0C4A6E),
      onTertiaryContainer: Color(0xFFBAE6FD),
      error: Color(0xFFF87171),
      onError: canvasDark,
      errorContainer: Color(0xFF450A0A),
      onErrorContainer: Color(0xFFFECACA),
      surface: canvasDark,
      onSurface: textPrimary,
      surfaceContainerLowest: canvasDark,
      surfaceContainerLow: surface,
      surfaceContainer: surface,
      surfaceContainerHigh: surfaceElevatedDark,
      surfaceContainerHighest: border,
      onSurfaceVariant: textSecondary,
      outline: Color(0xFF64748B),
      outlineVariant: border,
      shadow: Colors.black,
      scrim: Colors.black87,
      inverseSurface: textPrimary,
      onInverseSurface: canvasDark,
      inversePrimary: primaryStrong,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: canvasDark,
      colorScheme: colorScheme,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: canvasDark,
        foregroundColor: textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w800,
          fontSize: 18,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: const BorderSide(color: border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryDark,
          foregroundColor: canvasDark,
          minimumSize: const Size(44, 44),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryDark,
          foregroundColor: canvasDark,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          side: const BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: const TextStyle(color: textMuted),
        prefixIconColor: primaryDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: primaryDark, width: 1.8),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return primaryDark;
            return surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return canvasDark;
            return textSecondary;
          }),
          side: const WidgetStatePropertyAll(BorderSide(color: border)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 64,
        backgroundColor: canvasDark,
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFF172554),
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? primaryDark : textMuted,
            size: 22,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? primaryDark : textMuted,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceElevatedDark,
        contentTextStyle: const TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: accentDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w800,
        ),
        titleLarge: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w800,
        ),
        titleMedium: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: TextStyle(color: textPrimary),
        bodyMedium: TextStyle(color: textSecondary),
        bodySmall: TextStyle(color: textMuted),
      ),
    );
  }
}
