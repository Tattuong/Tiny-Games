import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Modern slate + indigo design system — restrained, not neon.
class TgColors {
  // Surfaces
  static const bg = Color(0xFF0C0E12);
  static const bgElevated = Color(0xFF141820);
  static const card = Color(0xFF1A1F2B);
  static const cardHover = Color(0xFF222836);
  static const surface = Color(0xFFFAFAFA);
  static const surfaceMuted = Color(0xFFF4F4F5);
  static const border = Color(0xFF2A3140);
  static const borderLight = Color(0xFFE4E4E7);

  // Brand
  static const accent = Color(0xFF818CF8);
  static const accentDeep = Color(0xFF6366F1);
  static const accentSoft = Color(0xFF312E81);

  // Text
  static const textPrimary = Color(0xFFFAFAFA);
  static const textSecondary = Color(0xFFA1A1AA);
  static const textMuted = Color(0xFF71717A);
  static const textDark = Color(0xFF18181B);
  static const textDarkMuted = Color(0xFF52525B);

  // Legacy aliases (keep compile-safe)
  static const hubBg = bg;
  static const hubBgDeep = Color(0xFF080A0E);
  static const cream = surface;
  static const creamDark = surfaceMuted;
  static const board = Color(0xFF3F3F46);
  static const brown = Color(0xFF52525B);
  static const brownDark = textDark;
  static const gold = Color(0xFFEAB308);
  static const textLight = textPrimary;

  // 2048 — softened classic palette
  static const tile2 = Color(0xFFFAFAFA);
  static const tile4 = Color(0xFFF4F4F5);
  static const tile8 = Color(0xFFE4E4E7);
  static const tile16 = Color(0xFFD4D4D8);
  static const tile32 = Color(0xFFA1A1AA);
  static const tile64 = Color(0xFF818CF8);
  static const tile128 = Color(0xFF6366F1);
  static const tile256 = Color(0xFF4F46E5);
  static const tile512 = Color(0xFF4338CA);
  static const tile1024 = Color(0xFF3730A3);
  static const tile2048 = Color(0xFF312E81);
}

class TgTheme {
  static final _font = GoogleFonts.plusJakartaSans();

  static TextStyle title({double size = 28, Color color = TgColors.textPrimary}) =>
      _font.copyWith(fontSize: size, fontWeight: FontWeight.w800, color: color, letterSpacing: -0.5);

  static TextStyle label({double size = 13, Color color = TgColors.textSecondary, FontWeight weight = FontWeight.w600}) =>
      _font.copyWith(fontSize: size, fontWeight: weight, color: color);

  static TextStyle score({double size = 22, Color color = TgColors.textDark}) =>
      _font.copyWith(fontSize: size, fontWeight: FontWeight.w800, color: color, letterSpacing: -0.3);

  static ThemeData material() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.dark(
        primary: TgColors.accent,
        surface: TgColors.bgElevated,
        onSurface: TgColors.textPrimary,
      ),
      scaffoldBackgroundColor: TgColors.bg,
      fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
    );
  }
}
