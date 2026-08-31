import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// A single highly-legible Arabic type family drives both UI and reading
/// text, per `07_UX_UI_BRIEF.md` §13: "Reading typography must win over
/// branding."
class AppTextStyles {
  const AppTextStyles._();

  static TextTheme textTheme(Color textColor) {
    final base = GoogleFonts.cairoTextTheme();
    return base
        .apply(bodyColor: textColor, displayColor: textColor)
        .copyWith(
          headlineLarge: GoogleFonts.cairo(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: textColor,
            height: 1.35,
          ),
          headlineMedium: GoogleFonts.cairo(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: textColor,
            height: 1.35,
          ),
          titleLarge: GoogleFonts.cairo(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
          bodyLarge: GoogleFonts.cairo(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: textColor,
            height: 1.6,
          ),
          bodyMedium: GoogleFonts.cairo(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: textColor,
            height: 1.6,
          ),
          labelLarge: GoogleFonts.cairo(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        );
  }

  /// Reading-mode text style used inside the story reader, independent of
  /// the app chrome theme so it can scale with parent text-size controls.
  static TextStyle readerText({double scale = 1.0, bool night = false}) {
    return GoogleFonts.cairo(
      fontSize: 20 * scale,
      height: 1.7,
      fontWeight: FontWeight.w500,
      color: night ? AppColors.nightText : AppColors.inkBrown,
    );
  }
}
