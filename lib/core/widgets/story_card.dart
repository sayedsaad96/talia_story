import 'package:flutter/material.dart';

import '../../app/localization/app_localizations.dart';
import '../../app/theme/app_colors.dart';
import '../../content/models/series.dart';
import '../../content/models/story.dart';
import '../../content/models/story_language_badge_x.dart';
import '../utils/image_asset_resolver.dart';
import 'language_badge.dart';
import 'placeholder_art.dart';

/// The single story-card anatomy used across Home, Library, Series, and
/// Favorites (`07_UX_UI_BRIEF.md` §6).
class StoryCard extends StatelessWidget {
  const StoryCard({
    super.key,
    required this.story,
    required this.series,
    required this.isFavorite,
    required this.onTap,
    this.width = 200,
  });

  final Story story;
  final Series? series;
  final bool isFavorite;
  final VoidCallback onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accent = series != null
        ? AppColors.seriesAccent(series!.accentColorHex)
        : AppColors.terracotta;

    return SizedBox(
      width: width,
      child: Semantics(
        button: true,
        label: story.title,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  children: [
                    PlaceholderArt(
                      seedKey: story.coverAsset,
                      imagePath: ImageAssetResolver.resolve(story.coverAsset),
                      accentColor: accent,
                    ),
                    if (story.isPremium)
                      const Positioned(
                        top: 8,
                        left: 8,
                        child: _RoundBadge(icon: Icons.lock_rounded),
                      ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: _RoundBadge(
                        icon: isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFavorite ? AppColors.error : null,
                      ),
                    ),
                    if (story.isComingSoon)
                      Positioned(
                        bottom: 8,
                        right: 8,
                        left: 8,
                        child: _ComingSoonBanner(label: l10n.libraryComingSoon),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                story.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  LanguageBadgeChip(badge: story.languageBadge),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.schedule_rounded, size: 16, color: AppColors.softBrown),
                      const SizedBox(width: 2),
                      Text(
                        l10n.common_minutesShort(story.estimatedDuration.inMinutes),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundBadge extends StatelessWidget {
  const _RoundBadge({required this.icon, this.color});

  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 16, color: color ?? AppColors.inkBrown),
    );
  }
}

class _ComingSoonBanner extends StatelessWidget {
  const _ComingSoonBanner({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(30),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }
}
