import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../content/repositories/content_repository.dart';
import '../../../core/logging/app_logger.dart';
import '../../../user/repositories/user_state_repository.dart';
import 'reader_state.dart';

/// FR-05 Story reader: RTL page-by-page reading with resume and tap-to-reveal
/// controls (`07_UX_UI_BRIEF.md` §10).
class ReaderCubit extends Cubit<ReaderState> {
  ReaderCubit({
    required this._contentRepository,
    required this._userStateRepository,
  }) : super(const ReaderLoading());

  final ContentRepository _contentRepository;
  final UserStateRepository _userStateRepository;

  Future<void> load(String storyId) async {
    emit(const ReaderLoading());
    try {
      final story = await _contentRepository.getStoryById(storyId);
      if (story == null || story.pages.isEmpty) {
        emit(const ReaderError('الحكاية دي غير متاحة للقراءة دلوقتي.'));
        return;
      }
      final progress = _userStateRepository.getProgress(storyId);
      final startIndex = (progress?.lastPageIndex ?? 0).clamp(
        0,
        story.pages.length - 1,
      );
      emit(
        ReaderLoaded(
          story: story,
          pageIndex: startIndex,
          controlsVisible: false,
        ),
      );
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to load reader for $storyId',
        error: e,
        stackTrace: stackTrace,
      );
      emit(const ReaderError('حصل خطأ في تحميل الحكاية.'));
    }
  }

  void setPage(int index) {
    final current = state;
    if (current is! ReaderLoaded) return;
    emit(current.copyWith(pageIndex: index));
    _userStateRepository.saveProgress(current.story.id, index);
  }

  void toggleControls() {
    final current = state;
    if (current is! ReaderLoaded) return;
    emit(current.copyWith(controlsVisible: !current.controlsVisible));
  }

  void setTextScale(double scale) {
    final current = state;
    if (current is! ReaderLoaded) return;
    emit(current.copyWith(textScale: scale.clamp(0.85, 1.4)));
  }

  void saveExitProgress() {
    final current = state;
    if (current is! ReaderLoaded) return;
    _userStateRepository.saveProgress(current.story.id, current.pageIndex);
  }
}
