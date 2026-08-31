import 'package:equatable/equatable.dart';

/// Optional parent performance cue metadata, e.g. "بهمس".
///
/// Cues are editorial metadata, never part of story prose
/// (`05_CONTENT_AND_LANGUAGE_GUIDE.md` §5).
class ParentCue extends Equatable {
  const ParentCue({required this.text});

  final String text;

  factory ParentCue.fromJson(Map<String, dynamic> json) {
    final text = json['text'] as String?;
    if (text == null || text.trim().isEmpty) {
      throw ArgumentError('ParentCue.text must not be empty');
    }
    return ParentCue(text: text);
  }

  Map<String, dynamic> toJson() => {'text': text};

  @override
  List<Object?> get props => [text];
}
