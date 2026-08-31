import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../content/models/page_layout_type.dart';
import '../../../content/models/story_page.dart';
import '../../../core/utils/image_asset_resolver.dart';
import '../../../core/widgets/placeholder_art.dart';

/// Renders one of the page composition templates from
/// `07_UX_UI_BRIEF.md` §10 with real illustration support, scene indicators,
/// and interactive cue badges.
class StoryPageContent extends StatelessWidget {
  const StoryPageContent({
    super.key,
    required this.page,
    required this.accentColor,
    required this.textScale,
  });

  final StoryPage page;
  final Color accentColor;
  final double textScale;

  @override
  Widget build(BuildContext context) {
    switch (page.layout) {
      case PageLayoutType.fullIllustrationText:
        return _FullIllustrationText(page: page, accentColor: accentColor, textScale: textScale);
      case PageLayoutType.topIllustrationBottomText:
        return _TopIllustrationBottomText(
          page: page,
          accentColor: accentColor,
          textScale: textScale,
        );
      case PageLayoutType.textOverImage:
        return _TextOverImage(page: page, accentColor: accentColor, textScale: textScale);
      case PageLayoutType.comicTwoScene:
        return _ComicTwoScene(page: page, accentColor: accentColor, textScale: textScale);
    }
  }
}

class _SceneTitleBadge extends StatelessWidget {
  const _SceneTitleBadge({required this.title, this.light = false});

  final String title;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: light ? Colors.white.withValues(alpha: 0.25) : AppColors.terracotta.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: light ? Colors.white.withValues(alpha: 0.4) : AppColors.terracotta.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.bookmark_outline_rounded,
            size: 13,
            color: light ? Colors.white : AppColors.terracottaDark,
          ),
          const SizedBox(width: 5),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: light ? Colors.white : AppColors.terracottaDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _ParentCueChip extends StatelessWidget {
  const _ParentCueChip({required this.text, this.light = false});

  final String text;
  final bool light;

  IconData _iconForText(String text) {
    if (text.contains('🎭') || text.contains('صوت') || text.contains('قلها')) {
      return Icons.record_voice_over_rounded;
    }
    if (text.contains('❓') || text.contains('اسأل') || text.contains('سؤال')) {
      return Icons.help_outline_rounded;
    }
    if (text.contains('😄') || text.contains('مضحكة') || text.contains('اضحك')) {
      return Icons.sentiment_very_satisfied_rounded;
    }
    if (text.contains('🤔') || text.contains('تتوقع') || text.contains('توقع')) {
      return Icons.lightbulb_outline_rounded;
    }
    if (text.contains('✨') || text.contains('صف') || text.contains('تخيل')) {
      return Icons.auto_awesome_rounded;
    }
    return Icons.theater_comedy_rounded;
  }

  Color _accentColorForText(String text) {
    if (text.contains('❓') || text.contains('اسأل')) {
      return const Color(0xFF00796B); // Deep Teal
    }
    if (text.contains('🤔') || text.contains('تتوقع')) {
      return const Color(0xFF6A1B9A); // Plum
    }
    if (text.contains('😄') || text.contains('مضحكة')) {
      return const Color(0xFFD84315); // Deep Orange
    }
    return AppColors.terracottaDark;
  }

  @override
  Widget build(BuildContext context) {
    final icon = _iconForText(text);
    final iconColor = _accentColorForText(text);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: light
            ? Colors.white.withValues(alpha: 0.92)
            : AppColors.goldenrod.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(30),
        boxShadow: light
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: iconColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: light ? Colors.black87 : AppColors.terracottaDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FullIllustrationText extends StatelessWidget {
  const _FullIllustrationText({
    required this.page,
    required this.accentColor,
    required this.textScale,
  });

  final StoryPage page;
  final Color accentColor;
  final double textScale;

  @override
  Widget build(BuildContext context) {
    final resolvedPath = ImageAssetResolver.resolve(page.imageAsset);

    return Stack(
      fit: StackFit.expand,
      children: [
        PlaceholderArt(
          seedKey: page.imageAsset,
          imagePath: resolvedPath,
          accentColor: accentColor,
          borderRadius: 0,
          altText: page.altText,
        ),
        if (page.sceneTitle != null)
          Positioned(
            top: MediaQuery.of(context).padding.top + 60,
            right: 16,
            child: _SceneTitleBadge(title: page.sceneTitle!, light: true),
          ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.52,
            ),
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0),
                  Colors.black.withValues(alpha: 0.88),
                ],
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (page.parentCue != null) ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: _ParentCueChip(text: page.parentCue!.text, light: true),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Text(
                    page.text,
                    style: AppTextStyles.readerText(scale: textScale).copyWith(
                      color: Colors.white,
                      shadows: const [
                        Shadow(color: Colors.black45, blurRadius: 4, offset: Offset(0, 1)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TopIllustrationBottomText extends StatelessWidget {
  const _TopIllustrationBottomText({
    required this.page,
    required this.accentColor,
    required this.textScale,
  });

  final StoryPage page;
  final Color accentColor;
  final double textScale;

  @override
  Widget build(BuildContext context) {
    final resolvedPath = ImageAssetResolver.resolve(page.imageAsset);

    return Column(
      children: [
        Expanded(
          flex: 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PlaceholderArt(
                seedKey: page.imageAsset,
                imagePath: resolvedPath,
                accentColor: accentColor,
                borderRadius: 0,
                altText: page.altText,
              ),
              if (page.sceneTitle != null)
                Positioned(
                  top: MediaQuery.of(context).padding.top + 60,
                  right: 16,
                  child: _SceneTitleBadge(title: page.sceneTitle!, light: true),
                ),
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: Container(
            width: double.infinity,
            color: AppColors.paper,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (page.parentCue != null) ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: _ParentCueChip(text: page.parentCue!.text),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Text(page.text, style: AppTextStyles.readerText(scale: textScale)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TextOverImage extends StatelessWidget {
  const _TextOverImage({required this.page, required this.accentColor, required this.textScale});

  final StoryPage page;
  final Color accentColor;
  final double textScale;

  @override
  Widget build(BuildContext context) {
    final resolvedPath = ImageAssetResolver.resolve(page.imageAsset);

    return Stack(
      fit: StackFit.expand,
      children: [
        PlaceholderArt(
          seedKey: page.imageAsset,
          imagePath: resolvedPath,
          accentColor: accentColor,
          borderRadius: 0,
          altText: page.altText,
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            MediaQuery.of(context).padding.top + 56,
            20,
            20,
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.62,
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (page.sceneTitle != null) ...[
                        Align(
                          alignment: Alignment.centerRight,
                          child: _SceneTitleBadge(title: page.sceneTitle!),
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (page.parentCue != null) ...[
                        Align(
                          alignment: Alignment.centerRight,
                          child: _ParentCueChip(text: page.parentCue!.text),
                        ),
                        const SizedBox(height: 10),
                      ],
                      Text(page.text, style: AppTextStyles.readerText(scale: textScale)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ComicTwoScene extends StatelessWidget {
  const _ComicTwoScene({required this.page, required this.accentColor, required this.textScale});

  final StoryPage page;
  final Color accentColor;
  final double textScale;

  @override
  Widget build(BuildContext context) {
    final resolvedPathA = ImageAssetResolver.resolve('${page.imageAsset}_a');
    final resolvedPathB = ImageAssetResolver.resolve('${page.imageAsset}_b');

    return Column(
      children: [
        Expanded(
          flex: 3,
          child: Stack(
            children: [
              Row(
                children: [
                  Expanded(
                    child: PlaceholderArt(
                      seedKey: '${page.imageAsset}_a',
                      imagePath: resolvedPathA,
                      accentColor: accentColor,
                      borderRadius: 0,
                      altText: page.altText,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    child: PlaceholderArt(
                      seedKey: '${page.imageAsset}_b',
                      imagePath: resolvedPathB,
                      accentColor: accentColor.withValues(alpha: 0.8),
                      borderRadius: 0,
                      altText: page.altText,
                    ),
                  ),
                ],
              ),
              if (page.sceneTitle != null)
                Positioned(
                  top: MediaQuery.of(context).padding.top + 60,
                  right: 16,
                  child: _SceneTitleBadge(title: page.sceneTitle!, light: true),
                ),
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: Container(
            width: double.infinity,
            color: AppColors.paper,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (page.parentCue != null) ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: _ParentCueChip(text: page.parentCue!.text),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Text(page.text, style: AppTextStyles.readerText(scale: textScale)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
