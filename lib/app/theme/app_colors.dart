import 'package:flutter/material.dart';

/// Warm core brand palette (`07_UX_UI_BRIEF.md` §13). Each series may layer
/// one additional accent color on top (see [seriesAccent]).
class AppColors {
  const AppColors._();

  // Warm neutrals -- "magazine paper" feeling.
  static const cream = Color(0xFFFBF3E7);
  static const paper = Color(0xFFFFFDF8);
  static const inkBrown = Color(0xFF3A2E28);
  static const softBrown = Color(0xFF6F5B4F);
  static const divider = Color(0xFFE7D9C4);

  // Brand accents.
  static const terracotta = Color(0xFFE8804B);
  static const terracottaDark = Color(0xFFC3612F);
  static const teal = Color(0xFF2E7D74);
  static const plum = Color(0xFF7A4B6B);
  static const goldenrod = Color(0xFFE0A63A);

  static const success = Color(0xFF3F8F5F);
  static const warning = Color(0xFFCB6A2E);
  static const error = Color(0xFFB3452E);

  // Calm night reading mode (`07_UX_UI_BRIEF.md` §5 "calm night reading mode").
  static const nightBackground = Color(0xFF211A2E);
  static const nightSurface = Color(0xFF2C2438);
  static const nightText = Color(0xFFF3E9DA);

  static Color seriesAccent(String hex) {
    final normalized = hex.replaceAll('#', '');
    final value = int.parse('FF$normalized', radix: 16);
    return Color(value);
  }
}
