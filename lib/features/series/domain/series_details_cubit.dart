import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../content/repositories/content_repository.dart';
import '../../../core/logging/app_logger.dart';
import '../../../user/repositories/user_state_repository.dart';
import 'series_state.dart';

/// Series page: hero + one-sentence promise + editorially ordered story list
/// (`07_UX_UI_BRIEF.md` §8).
class SeriesDetailsCubit extends Cubit<SeriesDetailsState> {
  SeriesDetailsCubit({
    required this._contentRepository,
    required this._userStateRepository,
  }) : super(const SeriesDetailsLoading());

  final ContentRepository _contentRepository;
  final UserStateRepository _userStateRepository;

  Future<void> load(String seriesId) async {
    emit(const SeriesDetailsLoading());
    try {
      final series = await _contentRepository.getSeriesById(seriesId);
      if (series == null) {
        emit(const SeriesDetailsError('السلسلة دي غير متوفرة.'));
        return;
      }
      final stories = await _contentRepository.getStoriesBySeries(seriesId);
      final characters = await _contentRepository.getCharactersByIds(
        series.characterIds,
      );
      emit(
        SeriesDetailsLoaded(
          series: series,
          stories: stories,
          characters: characters,
          favoriteIds: _userStateRepository.getFavoriteIds(),
        ),
      );
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to load series $seriesId',
        error: e,
        stackTrace: stackTrace,
      );
      emit(const SeriesDetailsError('حصل خطأ في تحميل السلسلة.'));
    }
  }
}
