import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Warm neutrals and one accent. Roles used across the app:
/// `surface` page, `surfaceContainer` panels, `onSurface` text,
/// `onSurfaceVariant` quiet text, `outlineVariant` hairlines,
/// `outline` chart bars, `primary` accent.
class AppTheme {
  static final ThemeData darkTheme = _build(const ColorScheme.dark(
    surface: Color(0xFF191817),
    surfaceContainer: Color(0xFF26241F),
    onSurface: Color(0xFFF1EEE8),
    onSurfaceVariant: Color(0xFFB9B3A9),
    outline: Color(0xFF6F6A62),
    outlineVariant: Color(0xFF34312D),
    primary: Color(0xFFFF7A57),
    onPrimary: Color(0xFF191817),
  ));

  static final ThemeData lightTheme = _build(const ColorScheme.light(
    surface: Color(0xFFFAFAF9),
    surfaceContainer: Color(0xFFECEBE9),
    onSurface: Color(0xFF1C1B1A),
    onSurfaceVariant: Color(0xFF5E5A55),
    outline: Color(0xFFA9A49D),
    outlineVariant: Color(0xFFDCD9D5),
    primary: Color(0xFFBF3A17),
    onPrimary: Color(0xFFFFFFFF),
  ));

  static ThemeData _build(ColorScheme scheme) {
    TextStyle text(double size, double height,
            {bool medium = false, double spacing = 0, Color? color}) =>
        GoogleFonts.schibstedGrotesk(
          fontSize: size,
          height: height,
          fontWeight: medium ? FontWeight.w500 : FontWeight.w400,
          letterSpacing: spacing * size,
          color: color ?? scheme.onSurface,
        );
    final quiet = scheme.onSurfaceVariant;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      splashFactory: NoSplash.splashFactory,
      textTheme: TextTheme(
        displayLarge: text(104, 1, medium: true, spacing: -0.03),
        displayMedium: text(54, 1.1, medium: true, spacing: -0.03),
        displaySmall: text(38, 1.1, medium: true, spacing: -0.03),
        headlineLarge: text(32, 1.15, medium: true, spacing: -0.02),
        headlineMedium: text(28, 1.4, spacing: -0.01),
        headlineSmall: text(24, 1.25, medium: true, spacing: -0.01),
        titleLarge: text(20, 1.35, medium: true),
        titleMedium: text(20, 1.3),
        titleSmall: text(17, 1.5, medium: true),
        bodyLarge:
            text(19, 1.7, color: Color.lerp(scheme.onSurface, quiet, 0.45)),
        bodyMedium: text(17, 1.6),
        bodySmall: text(15, 1.5, color: quiet),
        labelLarge: text(17, 1.3, medium: true),
        labelMedium: text(15, 1.4, medium: true),
        labelSmall: GoogleFonts.firaCode(
            fontSize: 15, height: 1.65, color: scheme.onSurface),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.onSurface,
          foregroundColor: scheme.surface,
          textStyle: text(17, 1.3, medium: true),
          minimumSize: const Size(44, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainer),
          elevation: const WidgetStatePropertyAll(0),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: scheme.outlineVariant),
          )),
        ),
      ),
      menuButtonTheme: MenuButtonThemeData(
        style: MenuItemButton.styleFrom(
          foregroundColor: scheme.onSurface,
          textStyle: text(17, 1.3, medium: true),
          minimumSize: const Size(180, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
      ),
    );
  }
}
