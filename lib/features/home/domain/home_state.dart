import 'package:equatable/equatable.dart';

import '../../../content/models/series.dart';
import '../../../content/models/story.dart';

enum Daypart { morning, afternoon, evening, night }

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeError extends HomeState {
  const HomeError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class HomeLoaded extends HomeState {
  const HomeLoaded({
    required this.daypart,
    required this.storyOfTheDay,
    required this.continueReading,
    required this.featuredSeries,
    required this.shortBeforeBed,
    required this.newIssue,
    required this.favoriteIds,
    required this.seriesById,
  });

  final Daypart daypart;
  final Story? storyOfTheDay;
  final List<Story> continueReading;
  final List<Series> featuredSeries;
  final List<Story> shortBeforeBed;
  final List<Story> newIssue;
  final Set<String> favoriteIds;
  final Map<String, Series> seriesById;

  @override
  List<Object?> get props => [
    daypart,
    storyOfTheDay,
    continueReading,
    featuredSeries,
    shortBeforeBed,
    newIssue,
    favoriteIds,
    seriesById,
  ];
}
