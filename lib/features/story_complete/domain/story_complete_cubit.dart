import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../content/repositories/content_repository.dart';
import '../../../core/logging/app_logger.dart';
import '../../../user/models/story_feedback.dart';
import '../../../user/repositories/user_state_repository.dart';
import 'story_complete_state.dart';

/// End-of-story screen: discussion question, optional activity, favorite,
/// replay/related story, simple feedback (`02_MVP_SCOPE.md` §4 End-of-story).
class StoryCompleteCubit extends Cubit<StoryCompleteState> {
  StoryCompleteCubit({
    required this._contentRepository,
    required this._userStateRepository,
  }) : super(const StoryCompleteLoading());

  final ContentRepository _contentRepository;
  final UserStateRepository _userStateRepository;

  Future<void> load(String storyId) async {
    emit(const StoryCompleteLoading());
    try {
      final story = await _contentRepository.getStoryById(storyId);
      if (story == null) {
        emit(const StoryCompleteError('الحكاية دي غير متوفرة.'));
        return;
      }

      // Recording completion is the "job" of reaching this screen.
      await _userStateRepository.recordCompletion(storyId);

      final seriesStories = await _contentRepository.getStoriesBySeries(
        story.seriesId,
      );
      final related = seriesStories
          .where((s) => s.id != storyId && !s.isComingSoon)
          .toList();

      emit(
        StoryCompleteLoaded(
          story: story,
          relatedStory: related.isNotEmpty ? related.first : null,
          isFavorite: _userStateRepository.isFavorite(storyId),
        ),
      );
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to load story complete for $storyId',
        error: e,
        stackTrace: stackTrace,
      );
      emit(const StoryCompleteError('حصل خطأ غير متوقع.'));
    }
  }

  Future<void> toggleFavorite() async {
    final current = state;
    if (current is! StoryCompleteLoaded) return;
    await _userStateRepository.toggleFavorite(current.story.id);
    emit(current.copyWith(isFavorite: !current.isFavorite));
  }

  Future<void> setFeedback(StoryFeedback feedback) async {
    final current = state;
    if (current is! StoryCompleteLoaded) return;
    await _userStateRepository.setFeedback(current.story.id, feedback);
    emit(current.copyWith(feedback: feedback));
  }

  Future<void> replay() async {
    final current = state;
    if (current is! StoryCompleteLoaded) return;
    await _userStateRepository.saveProgress(current.story.id, 0);
  }
}
