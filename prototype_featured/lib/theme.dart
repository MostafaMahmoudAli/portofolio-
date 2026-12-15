import 'package:flutter/material.dart';

/// Palette copied from the real portfolio (lib/core/theme/app_colors.dart) so
/// the prototype shows the true brand colors, not an approximation.
class Proto {
  const Proto({
    required this.background,
    required this.surface,
    required this.surfaceBorder,
    required this.text,
    required this.mutedText,
    required this.accent,
    required this.accentInk,
    required this.onAccent,
    required this.brightness,
  });

  final Color background;
  final Color surface;
  final Color surfaceBorder;
  final Color text;
  final Color mutedText;
  final Color accent;
  final Color accentInk;
  final Color onAccent;
  final Brightness brightness;

  bool get isDark => brightness == Brightness.dark;

  static const light = Proto(
    background: Color(0xFFF3F4F1),
    surface: Color(0xE0FFFFFF),
    surfaceBorder: Color(0x2423272A),
    text: Color(0xFF23272A),
    mutedText: Color(0xFF5F6763),
    accent: Color(0xFF34D399),
    accentInk: Color(0xFF0B6E4A),
    onAccent: Color(0xFF15191A),
    brightness: Brightness.light,
  );

  static const dark = Proto(
    background: Color(0xFF15191A),
    surface: Color(0x0DFFFFFF),
    surfaceBorder: Color(0x1CFFFFFF),
    text: Color(0xFFDCE1DD),
    mutedText: Color(0xFF8E9691),
    accent: Color(0xFF34D399),
    accentInk: Color(0xFF34D399),
    onAccent: Color(0xFF15191A),
    brightness: Brightness.dark,
  );

  static Proto of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// Text styles copied from the real portfolio (app_text_styles.dart).
class ProtoText {
  static const heading = 'SpaceGrotesk';
  static const body = 'Inter';

  static TextTheme textTheme(Color text, Color muted) => TextTheme(
    displayLarge: TextStyle(
      fontFamily: heading,
      fontSize: 64,
      fontWeight: FontWeight.w700,
      height: 1.15,
      color: text,
    ),
    headlineLarge: TextStyle(
      fontFamily: heading,
      fontSize: 32,
      fontWeight: FontWeight.w700,
      height: 1.15,
      color: text,
    ),
    headlineMedium: TextStyle(
      fontFamily: heading,
      fontSize: 28,
      fontWeight: FontWeight.w700,
      height: 1.15,
      color: text,
    ),
    headlineSmall: TextStyle(
      fontFamily: heading,
      fontSize: 24,
      fontWeight: FontWeight.w700,
      height: 1.15,
      color: text,
    ),
    titleLarge: TextStyle(
      fontFamily: body,
      fontSize: 20,
      fontWeight: FontWeight.w600,
      height: 1.5,
      color: text,
    ),
    titleMedium: TextStyle(
      fontFamily: body,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.5,
      color: text,
    ),
    bodyLarge: TextStyle(
      fontFamily: body,
      fontSize: 18,
      height: 1.5,
      color: text,
    ),
    bodyMedium: TextStyle(
      fontFamily: body,
      fontSize: 16,
      height: 1.5,
      color: text,
    ),
    bodySmall: TextStyle(
      fontFamily: body,
      fontSize: 14,
      height: 1.5,
      color: muted,
    ),
    labelSmall: TextStyle(
      fontFamily: body,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.5,
      color: muted,
    ),
  );
}

ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? Proto.dark : Proto.light;
  return ThemeData(
    brightness: brightness,
    scaffoldBackgroundColor: p.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: p.accent,
      brightness: brightness,
    ).copyWith(
      primary: p.accent,
      onPrimary: p.onAccent,
      secondary: p.accent,
      onSecondary: p.onAccent,
      surface: p.background,
      onSurface: p.text,
      surfaceTint: Colors.transparent,
      outline: p.surfaceBorder,
    ),
    textTheme: ProtoText.textTheme(p.text, p.mutedText),
    iconTheme: IconThemeData(color: p.text),
    useMaterial3: true,
  );
}
