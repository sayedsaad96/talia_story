import 'package:equatable/equatable.dart';

/// Per-story reading progress, so a story can always resume from where a
/// family left off (FR-07, PRD §6 reliability).
class ReadingProgress extends Equatable {
  const ReadingProgress({
    required this.storyId,
    required this.lastPageIndex,
    required this.updatedAt,
  });

  final String storyId;
  final int lastPageIndex;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [storyId, lastPageIndex, updatedAt];
}
