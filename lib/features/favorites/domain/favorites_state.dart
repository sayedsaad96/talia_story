import 'package:equatable/equatable.dart';

import '../../../content/models/series.dart';
import '../../../content/models/story.dart';

abstract class FavoritesState extends Equatable {
  const FavoritesState();

  @override
  List<Object?> get props => [];
}

class FavoritesLoading extends FavoritesState {
  const FavoritesLoading();
}

class FavoritesError extends FavoritesState {
  const FavoritesError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class FavoritesLoaded extends FavoritesState {
  const FavoritesLoaded({required this.stories, required this.seriesById});

  final List<Story> stories;
  final Map<String, Series> seriesById;

  @override
  List<Object?> get props => [stories, seriesById];
}
