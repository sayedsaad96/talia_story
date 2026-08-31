import 'package:equatable/equatable.dart';

/// A recurring story series/world (`04_BRAND_AND_STORY_UNIVERSE_BIBLE.md`).
class Series extends Equatable {
  const Series({
    required this.id,
    required this.title,
    required this.tagline,
    required this.description,
    required this.heroAsset,
    required this.accentColorHex,
    this.characterIds = const [],
  });

  final String id;
  final String title;
  final String tagline;
  final String description;
  final String heroAsset;

  /// Hex color string, e.g. `#F2994A`, used for the series' UI accent
  /// (`07_UX_UI_BRIEF.md` §13 "one accent family per series").
  final String accentColorHex;
  final List<String> characterIds;

  factory Series.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String?;
    final title = json['title'] as String?;
    if (id == null || id.trim().isEmpty) {
      throw ArgumentError('Series.id must not be empty');
    }
    if (title == null || title.trim().isEmpty) {
      throw ArgumentError('Series.title must not be empty ($id)');
    }
    return Series(
      id: id,
      title: title,
      tagline: (json['tagline'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      heroAsset: (json['hero_asset'] as String?) ?? 'series_hero_$id',
      accentColorHex: (json['accent_color'] as String?) ?? '#E8804B',
      characterIds: (json['characters'] as List?)?.cast<String>() ?? const [],
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    tagline,
    description,
    heroAsset,
    accentColorHex,
    characterIds,
  ];
}
