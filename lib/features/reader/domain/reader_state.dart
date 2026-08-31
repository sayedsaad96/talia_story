import 'package:equatable/equatable.dart';

import '../../../content/models/story.dart';

abstract class ReaderState extends Equatable {
  const ReaderState();

  @override
  List<Object?> get props => [];
}

class ReaderLoading extends ReaderState {
  const ReaderLoading();
}

class ReaderError extends ReaderState {
  const ReaderError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ReaderLoaded extends ReaderState {
  const ReaderLoaded({
    required this.story,
    required this.pageIndex,
    required this.controlsVisible,
    this.textScale = 1.0,
  });

  final Story story;
  final int pageIndex;
  final bool controlsVisible;
  final double textScale;

  bool get isLastPage => pageIndex == story.pages.length - 1;

  ReaderLoaded copyWith({int? pageIndex, bool? controlsVisible, double? textScale}) {
    return ReaderLoaded(
      story: story,
      pageIndex: pageIndex ?? this.pageIndex,
      controlsVisible: controlsVisible ?? this.controlsVisible,
      textScale: textScale ?? this.textScale,
    );
  }

  @override
  List<Object?> get props => [story, pageIndex, controlsVisible, textScale];
}
