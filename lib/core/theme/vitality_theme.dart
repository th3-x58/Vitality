import 'package:material_ui/material_ui.dart';

/// Calm Blue Wellness palette throughout the app, with Scarlet Red (#E03C31)
/// and Crystal Blue (#38BDF8) dedicated to human exercise anatomy illustrations.
class VitalityColors {
  VitalityColors._();

  static const Color primary = Color(0xFF6B9AC4); // Calm Cerulean Blue
  static const Color primaryDark = Color(0xFF2B547E); // Deep Sapphire Blue
  static const Color primaryTint = Color(0xFFDCE9F7); // Ice Blue pill surface
  static const Color secondary = Color(0xFFDCE9F7); // Pale Sky / Ice Blue
  static const Color secondarySoft = Color(0xFFEEF4FB); // Mist Blue
  static const Color accent = Color(0xFF38BDF8); // Crystal Blue accent
  static const Color accentSoft = Color(0xFFE6F6FE);
  static const Color background = Color(0xFFF6F8FC); // Cool Alabaster / Light Blue-Ivory
  static const Color surface = Color(0xFFFFFFFF); // Pure White cards
  static const Color surfaceElevated = Color(0xFFF0F4FA);
  static const Color textPrimary = Color(0xFF1B2838); // Deep Slate Blue
  static const Color textSecondary = Color(0xFF5D6D7E); // Cool Slate Grey
  static const Color textTertiary = Color(0xFF8C9BA8);
  static const Color border = Color(0xFFDFE7F0);
  static const Color success = Color(0xFF2E7BB4); // Rich Ocean Blue
  static const Color successSoft = Color(0xFFE3F0FA);
  static const Color warning = Color(0xFFC0483E);
  static const Color warningSoft = Color(0xFFFDECEB);
  static const Color danger = Color(0xFFD1342B);
  static const Color dangerSoft = Color(0xFFFCE8E6);

  // Dedicated anatomical illustration & animation colours
  static const Color anatomyScarlet = Color(0xFFE03C31); // Scarlet Red (Primary targeted)
  static const Color anatomyCrystalBlue = Color(0xFF38BDF8); // Crystal Blue (Secondary support)
  static const Color anatomyGrey = Color(0xFFC8D0D8); // Neutral Cool Grey
}

class VitalityTheme {
  VitalityTheme._();

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: VitalityColors.primaryDark,
        onPrimary: Colors.white,
        secondary: VitalityColors.secondary,
        onSecondary: VitalityColors.textPrimary,
        tertiary: VitalityColors.accent,
        surface: VitalityColors.surface,
        onSurface: VitalityColors.textPrimary,
        error: VitalityColors.danger,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: VitalityColors.background,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: VitalityColors.textPrimary,
        titleTextStyle: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: VitalityColors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: VitalityColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: VitalityColors.border, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: VitalityColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: VitalityColors.primaryDark,
          side: const BorderSide(color: VitalityColors.primary, width: 1.2),
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VitalityColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: VitalityColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: VitalityColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide:
              const BorderSide(color: VitalityColors.primaryDark, width: 1.6),
        ),
        labelStyle: const TextStyle(
          color: VitalityColors.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: VitalityColors.surface,
        selectedColor: VitalityColors.secondary,
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: VitalityColors.textPrimary,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: VitalityColors.primaryDark,
        ),
        shape: const StadiumBorder(
          side: BorderSide(color: VitalityColors.border),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      ),
      dividerTheme: const DividerThemeData(
        color: VitalityColors.border,
        thickness: 0.8,
        space: 1,
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
          color: VitalityColors.textPrimary,
          height: 1.14,
        ),
        headlineMedium: TextStyle(
          fontSize: 23,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          color: VitalityColors.textPrimary,
          height: 1.2,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.35,
          color: VitalityColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: VitalityColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w400,
          color: VitalityColors.textPrimary,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          color: VitalityColors.textSecondary,
          height: 1.45,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
          color: VitalityColors.textPrimary,
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
          color: VitalityColors.textSecondary,
        ),
      ),
    );
  }
}
