import 'package:equatable/equatable.dart';

/// Links the two editions of a dual-edition story
/// (`08_TECHNICAL_ARCHITECTURE.md` §5).
class StoryGroup extends Equatable {
  const StoryGroup({
    required this.id,
    required this.egyptianArabicStoryId,
    required this.msaStoryId,
  });

  final String id;
  final String egyptianArabicStoryId;
  final String msaStoryId;

  factory StoryGroup.fromJson(Map<String, dynamic> json) {
    final id = json['story_group_id'] as String?;
    final editions = json['editions'] as List?;
    if (id == null || id.trim().isEmpty) {
      throw ArgumentError('StoryGroup.story_group_id must not be empty');
    }
    if (editions == null || editions.length != 2) {
      throw ArgumentError('StoryGroup $id must declare exactly 2 editions');
    }
    String? egy;
    String? msa;
    for (final raw in editions) {
      final edition = raw as Map<String, dynamic>;
      final storyId = edition['story_id'] as String?;
      final language = edition['language'] as String?;
      if (storyId == null || language == null) {
        throw ArgumentError('StoryGroup $id has a malformed edition entry');
      }
      if (language == 'egyptian_arabic') {
        egy = storyId;
      } else if (language == 'msa_simplified') {
        msa = storyId;
      }
    }
    if (egy == null || msa == null) {
      throw ArgumentError(
        'StoryGroup $id must contain one egyptian_arabic and one msa_simplified edition',
      );
    }
    return StoryGroup(id: id, egyptianArabicStoryId: egy, msaStoryId: msa);
  }

  @override
  List<Object?> get props => [id, egyptianArabicStoryId, msaStoryId];
}
