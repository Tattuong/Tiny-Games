import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class HubThemePreset {
  final String id;
  final Color accent;
  final Color accentLight;

  const HubThemePreset({required this.id, required this.accent, required this.accentLight});

  static const defaults = HubThemePreset(
    id: 'theme_default',
    accent: TgColors.accent,
    accentLight: Color(0xFFA5B4FC),
  );

  static const ocean = HubThemePreset(
    id: 'theme_ocean',
    accent: Color(0xFF38BDF8),
    accentLight: Color(0xFF7DD3FC),
  );

  static const rose = HubThemePreset(
    id: 'theme_rose',
    accent: Color(0xFFF0ABFC),
    accentLight: Color(0xFFF5D0FE),
  );

  static const neon = HubThemePreset(
    id: 'theme_neon',
    accent: Color(0xFF6EE7B7),
    accentLight: Color(0xFFA7F3D0),
  );

  static HubThemePreset get(String? id) => switch (id) {
        'theme_ocean' => ocean,
        'theme_rose' => rose,
        'theme_neon' => neon,
        _ => defaults,
      };
}

class HubBackgroundPreset {
  final String id;
  final List<Color> gradientColors;

  const HubBackgroundPreset({required this.id, required this.gradientColors});

  LinearGradient get gradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: gradientColors,
      );

  static const defaults = HubBackgroundPreset(
    id: 'bg_default',
    gradientColors: [Color(0xFF080A0E), Color(0xFF0C0E12), Color(0xFF12151C)],
  );

  static const sky = HubBackgroundPreset(
    id: 'bg_sky',
    gradientColors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF0F172A)],
  );

  static const galaxy = HubBackgroundPreset(
    id: 'bg_galaxy',
    gradientColors: [Color(0xFF0F0A1A), Color(0xFF1A1030), Color(0xFF0F0A1A)],
  );

  static const sunset = HubBackgroundPreset(
    id: 'bg_sunset',
    gradientColors: [Color(0xFF1A0F0A), Color(0xFF2A1810), Color(0xFF1A0F0A)],
  );

  static HubBackgroundPreset get(String? id) => switch (id) {
        'bg_sky' => sky,
        'bg_galaxy' => galaxy,
        'bg_sunset' => sunset,
        _ => defaults,
      };
}

class HubSkinPreset {
  final String id;
  final double tileRadius;
  final double cardRadius;
  final double borderWidth;
  final Color? borderColor;

  const HubSkinPreset({
    required this.id,
    this.tileRadius = 16,
    this.cardRadius = 20,
    this.borderWidth = 0,
    this.borderColor,
  });

  static const defaults = HubSkinPreset(id: 'skin_default');

  static const soft = HubSkinPreset(id: 'skin_soft', tileRadius: 20, cardRadius: 24);

  static const bold = HubSkinPreset(
    id: 'skin_bold',
    tileRadius: 12,
    cardRadius: 16,
    borderWidth: 1.5,
    borderColor: TgColors.border,
  );

  static const neon = HubSkinPreset(
    id: 'skin_neon',
    tileRadius: 14,
    cardRadius: 18,
    borderWidth: 1,
    borderColor: TgColors.accent,
  );

  static HubSkinPreset get(String? id) => switch (id) {
        'skin_soft' => soft,
        'skin_bold' => bold,
        'skin_neon' => neon,
        _ => defaults,
      };
}
