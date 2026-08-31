import 'package:equatable/equatable.dart';

import 'story_feedback.dart';

/// Completion record for a story, used for reading history and to avoid
/// over-recommending an already-completed story (FR-08, PRD §9).
class ReadingHistoryEntry extends Equatable {
  const ReadingHistoryEntry({
    required this.storyId,
    required this.lastCompletedAt,
    required this.completionCount,
    this.feedback,
  });

  final String storyId;
  final DateTime lastCompletedAt;
  final int completionCount;
  final StoryFeedback? feedback;

  @override
  List<Object?> get props => [
    storyId,
    lastCompletedAt,
    completionCount,
    feedback,
  ];
}
