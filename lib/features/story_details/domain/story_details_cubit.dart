import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../content/repositories/content_repository.dart';
import '../../../core/logging/app_logger.dart';
import '../../../user/repositories/user_state_repository.dart';
import 'story_details_state.dart';

/// FR story details: cover, language, age band, duration, description,
/// characters, start/continue reading, favorite (`02_MVP_SCOPE.md` §4).
class StoryDetailsCubit extends Cubit<StoryDetailsState> {
  StoryDetailsCubit({
    required this._contentRepository,
    required this._userStateRepository,
  }) : super(const StoryDetailsLoading());

  final ContentRepository _contentRepository;
  final UserStateRepository _userStateRepository;

  Future<void> load(String storyId) async {
    emit(const StoryDetailsLoading());
    try {
      final story = await _contentRepository.getStoryById(storyId);
      if (story == null) {
        emit(const StoryDetailsError('الحكاية دي غير متوفرة.'));
        return;
      }
      final series = await _contentRepository.getSeriesById(story.seriesId);
      final characters = await _contentRepository.getCharactersByIds(
        story.characterIds,
      );
      final group = await _contentRepository.getGroupForStory(storyId);
      final otherEditionId = group == null
          ? null
          : (group.egyptianArabicStoryId == storyId
                ? group.msaStoryId
                : group.egyptianArabicStoryId);
      final progress = _userStateRepository.getProgress(storyId);

      emit(
        StoryDetailsLoaded(
          story: story,
          series: series,
          characters: characters,
          isFavorite: _userStateRepository.isFavorite(storyId),
          lastPageIndex: progress?.lastPageIndex,
          otherEditionStoryId: otherEditionId,
        ),
      );
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to load story $storyId',
        error: e,
        stackTrace: stackTrace,
      );
      emit(const StoryDetailsError('حصل خطأ في تحميل الحكاية.'));
    }
  }

  Future<void> toggleFavorite() async {
    final current = state;
    if (current is! StoryDetailsLoaded) return;
    await _userStateRepository.toggleFavorite(current.story.id);
    emit(current.copyWith(isFavorite: !current.isFavorite));
  }
}
