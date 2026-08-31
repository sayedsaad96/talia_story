import 'package:equatable/equatable.dart';

/// A small end-of-story activity/puzzle (`02_MVP_SCOPE.md` end-of-story §).
class StoryActivity extends Equatable {
  const StoryActivity({
    required this.type,
    required this.prompt,
    this.options = const [],
  });

  /// Free-form activity type key, e.g. `find_the_difference`, `true_false`.
  final String type;
  final String prompt;
  final List<String> options;

  factory StoryActivity.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String?;
    final prompt = json['prompt'] as String?;
    if (type == null || type.trim().isEmpty) {
      throw ArgumentError('StoryActivity.type must not be empty');
    }
    if (prompt == null || prompt.trim().isEmpty) {
      throw ArgumentError('StoryActivity.prompt must not be empty');
    }
    final options = (json['options'] as List?)?.cast<String>() ?? const [];
    return StoryActivity(type: type, prompt: prompt, options: options);
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    'prompt': prompt,
    'options': options,
  };

  @override
  List<Object?> get props => [type, prompt, options];
}
