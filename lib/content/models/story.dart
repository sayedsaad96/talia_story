import 'package:equatable/equatable.dart';

import 'age_band.dart';
import 'story_activity.dart';
import 'story_language.dart';
import 'story_page.dart';

/// A single readable story edition (`08_TECHNICAL_ARCHITECTURE.md` §4, FR-04).
///
/// If [pages] is empty the story is catalog-only ("قريباً" / coming soon):
/// it is browsable in Library/Series but cannot be opened in the reader yet.
///
/// Each entry in [pages] is one illustrated *scene*: see `StoryPage` for the
/// scene-level fields (illustration prompt, alt text, mood hint) documented
/// in `STORY_EXPANSION_AND_ILLUSTRATION_PLAN.md`.
class Story extends Equatable {
  const Story({
    required this.id,
    required this.slug,
    required this.title,
    required this.language,
    required this.ageBand,
    required this.estimatedDuration,
    required this.seriesId,
    required this.coverAsset,
    required this.description,
    required this.characterIds,
    required this.pages,
    required this.endQuestion,
    this.activity,
    this.isPremium = false,
    this.version = 1,
    this.themes = const [],
    this.storyGroupId,
  });

  final String id;
  final String slug;
  final String title;
  final StoryLanguage language;
  final AgeBand ageBand;
  final Duration estimatedDuration;
  final String seriesId;
  final String coverAsset;
  final String description;
  final List<String> characterIds;
  final List<StoryPage> pages;
  final String endQuestion;
  final StoryActivity? activity;
  final bool isPremium;
  final int version;
  final List<String> themes;

  /// Set when this edition belongs to a dual-edition [StoryGroup].
  final String? storyGroupId;

  bool get isComingSoon => pages.isEmpty;

  factory Story.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String?;
    final slug = json['slug'] as String?;
    final title = json['title'] as String?;
    final languageId = json['language_mode'] as String?;
    final ageBandId = json['age_band'] as String?;
    final minutes = json['estimated_minutes'] as num?;
    final seriesId = json['series'] as String?;
    final endQuestion = json['end_question'] as String?;

    if (id == null || id.trim().isEmpty) {
      throw ArgumentError('Story.id must not be empty');
    }
    if (slug == null || slug.trim().isEmpty) {
      throw ArgumentError('Story.slug must not be empty ($id)');
    }
    if (title == null || title.trim().isEmpty) {
      throw ArgumentError('Story.title must not be empty ($id)');
    }
    if (languageId == null) {
      throw ArgumentError('Story.language_mode must be provided ($id)');
    }
    if (ageBandId == null) {
      throw ArgumentError('Story.age_band must be provided ($id)');
    }
    if (minutes == null || minutes <= 0) {
      throw ArgumentError('Story.estimated_minutes must be positive ($id)');
    }
    if (seriesId == null || seriesId.trim().isEmpty) {
      throw ArgumentError('Story.series must not be empty ($id)');
    }
    if (endQuestion == null || endQuestion.trim().isEmpty) {
      throw ArgumentError('Story.end_question must not be empty ($id)');
    }

    final pagesJson = json['pages'] as List?;
    final activityJson = json['activity'] as Map<String, dynamic>?;

    return Story(
      id: id,
      slug: slug,
      title: title,
      language: StoryLanguage.fromId(languageId),
      ageBand: AgeBand.fromId(ageBandId),
      estimatedDuration: Duration(minutes: minutes.round()),
      seriesId: seriesId,
      coverAsset: (json['cover_asset'] as String?) ?? 'cover_$id',
      description: (json['description'] as String?) ?? '',
      characterIds: (json['characters'] as List?)?.cast<String>() ?? const [],
      pages: pagesJson
              ?.cast<Map<String, dynamic>>()
              .map(StoryPage.fromJson)
              .toList() ??
          const [],
      endQuestion: endQuestion,
      activity: activityJson != null ? StoryActivity.fromJson(activityJson) : null,
      isPremium: (json['premium'] as bool?) ?? false,
      version: (json['version'] as num?)?.toInt() ?? 1,
      themes: (json['themes'] as List?)?.cast<String>() ?? const [],
      storyGroupId: json['story_group_id'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    id,
    slug,
    title,
    language,
    ageBand,
    estimatedDuration,
    seriesId,
    coverAsset,
    description,
    characterIds,
    pages,
    endQuestion,
    activity,
    isPremium,
    version,
    themes,
    storyGroupId,
  ];
}
