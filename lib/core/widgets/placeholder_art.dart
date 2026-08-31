import 'package:flutter/material.dart';

/// Displays a story/scene illustration, with a tasteful stand-in when the
/// real generated artwork isn't available yet.
///
/// Pass [imagePath] once a real generated asset exists at that path (see
/// `ASSET_NAMING_GUIDE.md` for the naming convention and
/// `ImageAssetResolver` for how paths are computed). If [imagePath] is
/// null, or the asset fails to load (not generated yet), this renders a
/// deterministic, series-accent-colored placeholder derived from
/// [seedKey] instead of ever showing a broken image (PRD §10: "Story asset
/// missing → show friendly retry/fallback, never blank reader").
class PlaceholderArt extends StatelessWidget {
  const PlaceholderArt({
    super.key,
    required this.seedKey,
    required this.accentColor,
    this.imagePath,
    this.icon = Icons.auto_stories_rounded,
    this.borderRadius = 20,
    this.altText,
  });

  final String seedKey;
  final Color accentColor;
  final String? imagePath;
  final IconData icon;
  final double borderRadius;
  final String? altText;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Semantics(
        image: true,
        label: altText,
        child: imagePath == null
            ? _gradientPlaceholder()
            : Image.asset(
                imagePath!,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (context, error, stackTrace) => _gradientPlaceholder(),
              ),
      ),
    );
  }

  Widget _gradientPlaceholder() {
    final hash = seedKey.codeUnits.fold<int>(0, (a, b) => a + b);
    final tilt = (hash % 7) - 3; // subtle deterministic variety

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accentColor.withValues(alpha: 0.85), accentColor],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Transform.rotate(
              angle: tilt / 20,
              child: Icon(
                icon,
                size: 110,
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
          ),
          Icon(icon, size: 48, color: Colors.white.withValues(alpha: 0.95)),
        ],
      ),
    );
  }
}
