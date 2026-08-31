import 'package:equatable/equatable.dart';

import '../../../content/models/age_band.dart';
import '../../../content/models/series.dart';
import '../../../content/models/story.dart';
import '../../../content/models/story_language.dart';
import 'duration_bucket.dart';

class LibraryFilters extends Equatable {
  const LibraryFilters({
    this.language,
    this.ageBand,
    this.durationBucket,
    this.seriesId,
  });

  final StoryLanguage? language;
  final AgeBand? ageBand;
  final DurationBucket? durationBucket;
  final String? seriesId;

  bool get isEmpty =>
      language == null && ageBand == null && durationBucket == null && seriesId == null;

  LibraryFilters copyWith({
    StoryLanguage? language,
    bool clearLanguage = false,
    AgeBand? ageBand,
    bool clearAgeBand = false,
    DurationBucket? durationBucket,
    bool clearDurationBucket = false,
    String? seriesId,
    bool clearSeriesId = false,
  }) {
    return LibraryFilters(
      language: clearLanguage ? null : (language ?? this.language),
      ageBand: clearAgeBand ? null : (ageBand ?? this.ageBand),
      durationBucket: clearDurationBucket ? null : (durationBucket ?? this.durationBucket),
      seriesId: clearSeriesId ? null : (seriesId ?? this.seriesId),
    );
  }

  @override
  List<Object?> get props => [language, ageBand, durationBucket, seriesId];
}

abstract class LibraryState extends Equatable {
  const LibraryState();

  @override
  List<Object?> get props => [];
}

class LibraryLoading extends LibraryState {
  const LibraryLoading();
}

class LibraryError extends LibraryState {
  const LibraryError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class LibraryLoaded extends LibraryState {
  const LibraryLoaded({
    required this.allStories,
    required this.filteredStories,
    required this.allSeries,
    required this.filters,
    required this.favoriteIds,
  });

  final List<Story> allStories;
  final List<Story> filteredStories;
  final List<Series> allSeries;
  final LibraryFilters filters;
  final Set<String> favoriteIds;

  Map<String, Series> get seriesById => {for (final s in allSeries) s.id: s};

  @override
  List<Object?> get props => [allStories, filteredStories, allSeries, filters, favoriteIds];
}
