import 'package:flutter/material.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/theme/app_colors.dart';
import '../../content/models/story_language.dart';

/// Small, always-visible language badge (`07_UX_UI_BRIEF.md` §6):
/// "Language is always visible and never ambiguous."
class LanguageBadgeChip extends StatelessWidget {
  const LanguageBadgeChip({super.key, required this.badge});

  final LanguageBadge badge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, color) = switch (badge) {
      LanguageBadge.egyptianArabic => (l10n.languageEgyptian, AppColors.teal),
      LanguageBadge.msa => (l10n.languageMsa, AppColors.plum),
      LanguageBadge.dual => (l10n.languageDual, AppColors.goldenrod),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color),
      ),
    );
  }
}
