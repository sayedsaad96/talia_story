import 'package:equatable/equatable.dart';

/// A recurring character (`04_BRAND_AND_STORY_UNIVERSE_BIBLE.md` §8).
class Character extends Equatable {
  const Character({
    required this.id,
    required this.name,
    required this.seriesId,
    required this.shortDescription,
    required this.portraitAsset,
    required this.accentColorHex,
  });

  final String id;
  final String name;
  final String seriesId;
  final String shortDescription;
  final String portraitAsset;
  final String accentColorHex;

  factory Character.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String?;
    final name = json['name'] as String?;
    final seriesId = json['series'] as String?;
    if (id == null || id.trim().isEmpty) {
      throw ArgumentError('Character.id must not be empty');
    }
    if (name == null || name.trim().isEmpty) {
      throw ArgumentError('Character.name must not be empty ($id)');
    }
    if (seriesId == null || seriesId.trim().isEmpty) {
      throw ArgumentError('Character.series must not be empty ($id)');
    }
    return Character(
      id: id,
      name: name,
      seriesId: seriesId,
      shortDescription: (json['short_description'] as String?) ?? '',
      portraitAsset: (json['portrait_asset'] as String?) ?? 'character_$id',
      accentColorHex: (json['accent_color'] as String?) ?? '#E8804B',
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    seriesId,
    shortDescription,
    portraitAsset,
    accentColorHex,
  ];
}
