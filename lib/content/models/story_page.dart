import 'package:equatable/equatable.dart';

import 'page_layout_type.dart';
import 'parent_cue.dart';
import 'sound_cue.dart';

/// A single scene/page of a story (`08_TECHNICAL_ARCHITECTURE.md` §4).
///
/// "Scene" and "page" are used interchangeably in the docs: every
/// [StoryPage] is one illustrated beat of the story, with its own prose,
/// its own illustration prompt, and optional performance metadata.
class StoryPage extends Equatable {
  const StoryPage({
    required this.id,
    required this.imageAsset,
    required this.text,
    required this.layout,
    this.sceneTitle,
    this.imagePrompt,
    this.altText,
    this.moodHint,
    this.parentCue,
    this.soundCues = const [],
  });

  final String id;

  /// Semantic illustration key, also used as the filename stem for the
  /// resolved asset (`assets/images/stories/<slug>/<imageAsset>.webp`).
  /// Until real art is generated, the reader falls back to a deterministic
  /// placeholder rendered from this same key.
  final String imageAsset;
  final String text;
  final PageLayoutType layout;

  /// Short editorial label for this scene/beat (e.g. "المفاجأة تحت الشجرة").
  /// Used in QA, the illustration prompt library, and an optional
  /// scene-thumbnail rail in the reader. Not shown to children as body text.
  final String? sceneTitle;

  /// Ready-to-use image generation prompt for this scene's illustration.
  /// See `ILLUSTRATION_PROMPTS_LIBRARY.md` for the full, organized set and
  /// `CHARACTER_VISUAL_PROMPT_GUIDE.md` for the character-consistency
  /// language every prompt should reuse.
  final String? imagePrompt;

  /// Accessibility description of the illustration, independent of the
  /// story prose (`03_PRD.md` §6 "Narration-ready semantics").
  final String? altText;

  /// Short illustration mood/tone hint (e.g. "warm, curious, golden light"),
  /// distinct from [SoundCue] (audio) and [ParentCue] (spoken performance).
  final String? moodHint;

  final ParentCue? parentCue;
  final List<SoundCue> soundCues;

  factory StoryPage.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String?;
    final imageAsset = json['image_asset'] as String?;
    final text = json['text'] as String?;
    final layoutId = json['layout'] as String?;
    if (id == null || id.trim().isEmpty) {
      throw ArgumentError('StoryPage.id must not be empty');
    }
    if (imageAsset == null || imageAsset.trim().isEmpty) {
      throw ArgumentError('StoryPage.image_asset must not be empty ($id)');
    }
    if (text == null || text.trim().isEmpty) {
      throw ArgumentError('StoryPage.text must not be empty ($id)');
    }
    if (layoutId == null) {
      throw ArgumentError('StoryPage.layout must be provided ($id)');
    }
    final parentCueJson = json['parent_cue'] as Map<String, dynamic>?;
    final soundCuesJson = json['sound_cues'] as List?;
    return StoryPage(
      id: id,
      imageAsset: imageAsset,
      text: text,
      layout: PageLayoutType.fromId(layoutId),
      sceneTitle: json['scene_title'] as String?,
      imagePrompt: json['image_prompt'] as String?,
      altText: json['alt_text'] as String?,
      moodHint: json['mood_hint'] as String?,
      parentCue: parentCueJson != null ? ParentCue.fromJson(parentCueJson) : null,
      soundCues: soundCuesJson
              ?.cast<Map<String, dynamic>>()
              .map(SoundCue.fromJson)
              .toList() ??
          const [],
    );
  }

  @override
  List<Object?> get props => [
    id,
    imageAsset,
    text,
    layout,
    sceneTitle,
    imagePrompt,
    altText,
    moodHint,
    parentCue,
    soundCues,
  ];
}
