import 'package:equatable/equatable.dart';

import 'character.dart';
import 'series.dart';
import 'story.dart';
import 'story_group.dart';

/// The full parsed content catalog, ready for repositories/use-cases to
/// query. See `08_TECHNICAL_ARCHITECTURE.md` §4 and §7.
class ContentBundle extends Equatable {
  const ContentBundle({
    required this.stories,
    required this.series,
    required this.characters,
    required this.storyGroups,
  });

  static const empty = ContentBundle(
    stories: [],
    series: [],
    characters: [],
    storyGroups: [],
  );

  final List<Story> stories;
  final List<Series> series;
  final List<Character> characters;
  final List<StoryGroup> storyGroups;

  @override
  List<Object?> get props => [stories, series, characters, storyGroups];
}
