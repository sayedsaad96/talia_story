import 'package:equatable/equatable.dart';

import '../../../content/models/character.dart';
import '../../../content/models/series.dart';
import '../../../content/models/story.dart';

abstract class SeriesDetailsState extends Equatable {
  const SeriesDetailsState();

  @override
  List<Object?> get props => [];
}

class SeriesDetailsLoading extends SeriesDetailsState {
  const SeriesDetailsLoading();
}

class SeriesDetailsError extends SeriesDetailsState {
  const SeriesDetailsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class SeriesDetailsLoaded extends SeriesDetailsState {
  const SeriesDetailsLoaded({
    required this.series,
    required this.stories,
    required this.characters,
    required this.favoriteIds,
  });

  final Series series;
  final List<Story> stories;
  final List<Character> characters;
  final Set<String> favoriteIds;

  @override
  List<Object?> get props => [series, stories, characters, favoriteIds];
}
