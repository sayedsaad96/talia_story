import 'package:equatable/equatable.dart';

import '../../../content/models/character.dart';
import '../../../content/models/series.dart';
import '../../../content/models/story.dart';

abstract class StoryDetailsState extends Equatable {
  const StoryDetailsState();

  @override
  List<Object?> get props => [];
}

class StoryDetailsLoading extends StoryDetailsState {
  const StoryDetailsLoading();
}

class StoryDetailsError extends StoryDetailsState {
  const StoryDetailsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class StoryDetailsLoaded extends StoryDetailsState {
  const StoryDetailsLoaded({
    required this.story,
    required this.series,
    required this.characters,
    required this.isFavorite,
    required this.lastPageIndex,
    this.otherEditionStoryId,
  });

  final Story story;
  final Series? series;
  final List<Character> characters;
  final bool isFavorite;

  /// Null when there is no saved progress yet.
  final int? lastPageIndex;

  /// Set when this story belongs to a dual-edition [StoryGroup].
  final String? otherEditionStoryId;

  bool get hasProgress => lastPageIndex != null && lastPageIndex! > 0;

  StoryDetailsLoaded copyWith({bool? isFavorite}) {
    return StoryDetailsLoaded(
      story: story,
      series: series,
      characters: characters,
      isFavorite: isFavorite ?? this.isFavorite,
      lastPageIndex: lastPageIndex,
      otherEditionStoryId: otherEditionStoryId,
    );
  }

  @override
  List<Object?> get props => [
    story,
    series,
    characters,
    isFavorite,
    lastPageIndex,
    otherEditionStoryId,
  ];
}
