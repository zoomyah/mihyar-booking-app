import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for "Calm Light Material 3" — emerald seed, cream background,
/// coral secondary. See PRD section 4.1.
class AppColors {
  AppColors._();

  // Light
  static const Color lightBackground = Color(0xFFFAF9F6);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF1A1F1B);
  static const Color outline = Color(0xFF5F6B62);
  static const Color primary = Color(0xFF0F7B5A);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color secondary = Color(0xFFE07856);
  static const Color secondaryContainer = Color(0xFFFCE8E0);
  static const Color error = Color(0xFFBA1A1A);

  // Dark
  static const Color darkBackground = Color(0xFF1A1F1B);
  static const Color darkSurface = Color(0xFF232B25);
  static const Color darkOnSurface = Color(0xFFE3E2E0);
  static const Color darkSecondaryContainer = Color(0xFF5A3A2E);
}

const Radius kCardRadius = Radius.circular(16);
const Radius kPillRadius = Radius.circular(24);

ColorScheme _lightScheme() {
  const primary = AppColors.primary;
  return const ColorScheme.light(
    primary: primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: Color(0xFFB4EFD6),
    onPrimaryContainer: Color(0xFF002016),
    secondary: AppColors.secondary,
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: AppColors.secondaryContainer,
    onSecondaryContainer: Color(0xFF3A1B0E),
    tertiary: Color(0xFF4A6377),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFCDE7FF),
    onTertiaryContainer: Color(0xFF041E2F),
    error: AppColors.error,
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: AppColors.lightSurface,
    onSurface: AppColors.onSurface,
    surfaceContainerHighest: Color(0xFFEDECE8),
    onSurfaceVariant: AppColors.outline,
    outline: AppColors.outline,
    outlineVariant: Color(0xFFBFC9BF),
    surfaceContainerLow: Color(0xFFF2F2EC),
    surfaceContainer: Color(0xFFEDECE8),
  );
}

ColorScheme _darkScheme() {
  return const ColorScheme.dark(
    primary: Color(0xFF7CD6B0),
    onPrimary: Color(0xFF003828),
    primaryContainer: Color(0xFF00513B),
    onPrimaryContainer: Color(0xFFB4EFD6),
    secondary: Color(0xFFFFB59C),
    onSecondary: Color(0xFF561F0E),
    secondaryContainer: AppColors.darkSecondaryContainer,
    onSecondaryContainer: Color(0xFFFCE8E0),
    tertiary: Color(0xFFB3CCFF),
    onTertiary: Color(0xFF1B3449),
    tertiaryContainer: Color(0xFF324B61),
    onTertiaryContainer: Color(0xFFCDE7FF),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: AppColors.darkSurface,
    onSurface: AppColors.darkOnSurface,
    surfaceContainerHighest: Color(0xFF333C35),
    onSurfaceVariant: Color(0xFFBFC9BF),
    outline: Color(0xFF8A9388),
    outlineVariant: Color(0xFF3F4A40),
    surfaceContainerLow: Color(0xFF1F2722),
    surfaceContainer: Color(0xFF232B25),
  );
}

/// Default text theme built from fonts. Falls back to platform defaults when
/// the network font isn't available (e.g. offline web build).
TextTheme _buildTextTheme(Brightness brightness, bool isRtl) {
  final base = ThemeData(brightness: brightness).textTheme;
  try {
    final display = GoogleFonts.manropeTextTheme(base);
    return isRtl ? _applyArabic(display) : display;
  } on Exception {
    return base;
  }
}

TextTheme _applyArabic(TextTheme base) {
  try {
    return GoogleFonts.tajawalTextTheme(base);
  } on Exception {
    return base;
  }
}

ThemeData appTheme(Brightness brightness, {bool isRtl = false}) {
  final scheme = brightness == Brightness.dark ? _darkScheme() : _lightScheme();
  final textTheme = _buildTextTheme(brightness, isRtl);
  final isDark = brightness == Brightness.dark;

  final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
    canvasColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
    textTheme: textTheme,
    cardTheme: CardThemeData(
      color: cardColor,
      elevation: 0,
      shadowColor: isDark ? Colors.transparent : const Color(0x14000000),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(kCardRadius)),
      margin: EdgeInsets.zero,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        minimumSize: const Size.fromHeight(52),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(kCardRadius)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.primary,
        minimumSize: const Size.fromHeight(52),
        side: BorderSide(color: scheme.outline, width: 1.2),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(kCardRadius)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: scheme.primary,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(kCardRadius)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? const Color(0xFF2B342D) : const Color(0xFFF2F2EC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: const BorderRadius.all(kCardRadius),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(kCardRadius),
        borderSide: BorderSide(color: scheme.outlineVariant, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(kCardRadius),
        borderSide: BorderSide(color: scheme.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(kCardRadius),
        borderSide: BorderSide(color: scheme.error, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(kCardRadius),
        borderSide: BorderSide(color: scheme.error, width: 1.5),
      ),
      hintStyle: TextStyle(color: scheme.onSurfaceVariant),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: isDark ? const Color(0xFF2B342D) : const Color(0xFFEDECE8),
      selectedColor: scheme.secondaryContainer,
      labelStyle: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600),
      side: BorderSide.none,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(kPillRadius)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
      iconTheme: IconThemeData(color: scheme.onSurface),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      elevation: 0,
      height: 72,
      indicatorColor: scheme.secondaryContainer,
      labelTextStyle: WidgetStateProperty.all(
        TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: scheme.onSurfaceVariant),
      ),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? scheme.primary : scheme.onSurfaceVariant,
          size: 24,
        );
      }),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant,
      thickness: 1,
      space: 1,
    ),
  );
}
