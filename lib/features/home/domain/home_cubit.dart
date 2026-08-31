import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../content/models/story.dart';
import '../../../content/models/story_language.dart';
import '../../../content/recommendation/recommendation_engine.dart';
import '../../../content/repositories/content_repository.dart';
import '../../../core/logging/app_logger.dart';
import '../../../user/models/language_preference.dart';
import '../../../user/repositories/user_state_repository.dart';
import 'home_state.dart';

/// FR-02 Home recommendation + Home screen module data
/// (`07_UX_UI_BRIEF.md` §5).
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required this._contentRepository,
    required this._userStateRepository,
    this._recommendationEngine = const RecommendationEngine(),
  }) : super(const HomeLoading());

  final ContentRepository _contentRepository;
  final UserStateRepository _userStateRepository;
  final RecommendationEngine _recommendationEngine;

  Future<void> load() async {
    emit(const HomeLoading());
    try {
      final stories = await _contentRepository.getAllStories();
      final allSeries = await _contentRepository.getAllSeries();
      final preferences = _userStateRepository.getPreferences();
      final favoriteIds = _userStateRepository.getFavoriteIds();
      final history = _userStateRepository.getAllHistory();
      final unfinishedIds = _userStateRepository.getRecentUnfinishedStoryIds();

      final eligible = stories
          .where((s) => !s.isComingSoon)
          .where((s) => s.ageBand == preferences.ageBand)
          .where((s) => _matchesLanguage(s, preferences.languagePreference))
          .toList();

      final storyOfTheDay = _recommendationEngine.recommend(
        stories: stories,
        ageBand: preferences.ageBand,
        languagePreference: preferences.languagePreference,
        recentUnfinishedStoryIds: unfinishedIds,
        favoriteIds: favoriteIds,
        history: history,
      );

      final continueReading = unfinishedIds
          .map((id) => stories.where((s) => s.id == id).firstOrNull)
          .whereType<Story>()
          .toList();

      final shortBeforeBed = eligible
          .where((s) => s.estimatedDuration.inMinutes <= 5)
          .where((s) => s.id != storyOfTheDay?.id)
          .toList();

      final newIssue = eligible.reversed
          .where((s) => s.id != storyOfTheDay?.id)
          .take(3)
          .toList();

      emit(
        HomeLoaded(
          daypart: _daypartNow(),
          storyOfTheDay: storyOfTheDay,
          continueReading: continueReading,
          featuredSeries: allSeries,
          shortBeforeBed: shortBeforeBed,
          newIssue: newIssue,
          favoriteIds: favoriteIds,
          seriesById: {for (final s in allSeries) s.id: s},
        ),
      );
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to load home screen',
        error: e,
        stackTrace: stackTrace,
      );
      emit(const HomeError('حصل خطأ في تحميل الحكايات.'));
    }
  }

  Future<void> toggleFavorite(String storyId) async {
    await _userStateRepository.toggleFavorite(storyId);
    await load();
  }

  bool _matchesLanguage(Story story, LanguagePreference preference) {
    switch (preference) {
      case LanguagePreference.both:
        return true;
      case LanguagePreference.egyptianArabic:
        return story.language == StoryLanguage.egyptianArabic;
      case LanguagePreference.msa:
        return story.language == StoryLanguage.msaSimplified;
    }
  }

  Daypart _daypartNow() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return Daypart.morning;
    if (hour >= 12 && hour < 17) return Daypart.afternoon;
    if (hour >= 17 && hour < 21) return Daypart.evening;
    return Daypart.night;
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
