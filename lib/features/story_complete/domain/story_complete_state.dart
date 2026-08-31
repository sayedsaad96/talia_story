import 'package:equatable/equatable.dart';

import '../../../content/models/story.dart';
import '../../../user/models/story_feedback.dart';

abstract class StoryCompleteState extends Equatable {
  const StoryCompleteState();

  @override
  List<Object?> get props => [];
}

class StoryCompleteLoading extends StoryCompleteState {
  const StoryCompleteLoading();
}

class StoryCompleteError extends StoryCompleteState {
  const StoryCompleteError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class StoryCompleteLoaded extends StoryCompleteState {
  const StoryCompleteLoaded({
    required this.story,
    required this.relatedStory,
    required this.isFavorite,
    this.feedback,
  });

  final Story story;
  final Story? relatedStory;
  final bool isFavorite;
  final StoryFeedback? feedback;

  StoryCompleteLoaded copyWith({bool? isFavorite, StoryFeedback? feedback}) {
    return StoryCompleteLoaded(
      story: story,
      relatedStory: relatedStory,
      isFavorite: isFavorite ?? this.isFavorite,
      feedback: feedback ?? this.feedback,
    );
  }

  @override
  List<Object?> get props => [story, relatedStory, isFavorite, feedback];
}
