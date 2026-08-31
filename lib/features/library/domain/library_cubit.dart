import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../content/models/age_band.dart';
import '../../../content/models/story.dart';
import '../../../content/models/story_language.dart';
import '../../../content/repositories/content_repository.dart';
import '../../../core/logging/app_logger.dart';
import '../../../user/repositories/user_state_repository.dart';
import 'duration_bucket.dart';
import 'library_state.dart';

/// FR-03 Library filters: combinable, clearable, with a helpful no-result
/// state (`02_MVP_SCOPE.md` §3 Library).
class LibraryCubit extends Cubit<LibraryState> {
  LibraryCubit({
    required this._contentRepository,
    required this._userStateRepository,
  }) : super(const LibraryLoading());

  final ContentRepository _contentRepository;
  final UserStateRepository _userStateRepository;

  Future<void> load({String? initialSeriesId}) async {
    emit(const LibraryLoading());
    try {
      final stories = await _contentRepository.getAllStories();
      final series = await _contentRepository.getAllSeries();
      final filters = LibraryFilters(seriesId: initialSeriesId);
      emit(
        LibraryLoaded(
          allStories: stories,
          filteredStories: _applyFilters(stories, filters),
          allSeries: series,
          filters: filters,
          favoriteIds: _userStateRepository.getFavoriteIds(),
        ),
      );
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to load library',
        error: e,
        stackTrace: stackTrace,
      );
      emit(const LibraryError('حصل خطأ في تحميل الاستكشاف.'));
    }
  }

  void setLanguageFilter(StoryLanguage? language) => _updateFilters(
    (f) => f.copyWith(language: language, clearLanguage: language == null),
  );

  void setAgeFilter(AgeBand? ageBand) => _updateFilters(
    (f) => f.copyWith(ageBand: ageBand, clearAgeBand: ageBand == null),
  );

  void setDurationFilter(DurationBucket? bucket) => _updateFilters(
    (f) =>
        f.copyWith(durationBucket: bucket, clearDurationBucket: bucket == null),
  );

  void setSeriesFilter(String? seriesId) => _updateFilters(
    (f) => f.copyWith(seriesId: seriesId, clearSeriesId: seriesId == null),
  );

  void clearFilters() => _updateFilters((_) => const LibraryFilters());

  Future<void> toggleFavorite(String storyId) async {
    await _userStateRepository.toggleFavorite(storyId);
    final current = state;
    if (current is LibraryLoaded) {
      emit(
        LibraryLoaded(
          allStories: current.allStories,
          filteredStories: current.filteredStories,
          allSeries: current.allSeries,
          filters: current.filters,
          favoriteIds: _userStateRepository.getFavoriteIds(),
        ),
      );
    }
  }

  void _updateFilters(LibraryFilters Function(LibraryFilters) update) {
    final current = state;
    if (current is! LibraryLoaded) return;
    final newFilters = update(current.filters);
    emit(
      LibraryLoaded(
        allStories: current.allStories,
        filteredStories: _applyFilters(current.allStories, newFilters),
        allSeries: current.allSeries,
        filters: newFilters,
        favoriteIds: current.favoriteIds,
      ),
    );
  }

  List<Story> _applyFilters(List<Story> stories, LibraryFilters filters) {
    return stories.where((story) {
      if (filters.language != null && story.language != filters.language) {
        return false;
      }
      if (filters.ageBand != null && story.ageBand != filters.ageBand) {
        return false;
      }
      if (filters.durationBucket != null &&
          !filters.durationBucket!.matches(story.estimatedDuration)) {
        return false;
      }
      if (filters.seriesId != null && story.seriesId != filters.seriesId) {
        return false;
      }
      return true;
    }).toList();
  }
}
