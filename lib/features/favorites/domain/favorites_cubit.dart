import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../content/repositories/content_repository.dart';
import '../../../core/logging/app_logger.dart';
import '../../../user/repositories/user_state_repository.dart';
import 'favorites_state.dart';

/// FR-06 Favorites persist locally; shown here as their own tab
/// (`07_UX_UI_BRIEF.md` §3).
class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit({
    required this._contentRepository,
    required this._userStateRepository,
  }) : super(const FavoritesLoading());

  final ContentRepository _contentRepository;
  final UserStateRepository _userStateRepository;

  Future<void> load() async {
    emit(const FavoritesLoading());
    try {
      final favoriteIds = _userStateRepository.getFavoriteIds();
      final allStories = await _contentRepository.getAllStories();
      final allSeries = await _contentRepository.getAllSeries();
      final favoriteStories = allStories
          .where((s) => favoriteIds.contains(s.id))
          .toList();
      emit(
        FavoritesLoaded(
          stories: favoriteStories,
          seriesById: {for (final s in allSeries) s.id: s},
        ),
      );
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to load favorites',
        error: e,
        stackTrace: stackTrace,
      );
      emit(const FavoritesError('حصل خطأ في تحميل المفضلة.'));
    }
  }

  Future<void> toggleFavorite(String storyId) async {
    await _userStateRepository.toggleFavorite(storyId);
    await load();
  }
}
