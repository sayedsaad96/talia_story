import '../models/content_bundle.dart';

/// Cross-referential validation over an already-parsed [ContentBundle]
/// (`08_TECHNICAL_ARCHITECTURE.md` §7).
///
/// A broken story should fail tests/CI before release, but at runtime we
/// prefer to drop the offending story and keep the rest of the catalog
/// working (PRD §10 error states). [ContentValidator.validate] returns a
/// report; callers decide how strict to be.
class ContentValidator {
  const ContentValidator();

  ContentValidationReport validate(ContentBundle bundle) {
    final issues = <String>[];

    final storyIds = <String>{};
    for (final story in bundle.stories) {
      if (!storyIds.add(story.id)) {
        issues.add('Duplicate story id: ${story.id}');
      }
    }

    final seriesIds = bundle.series.map((s) => s.id).toSet();
    if (seriesIds.length != bundle.series.length) {
      issues.add('Duplicate series id detected');
    }

    final characterIds = bundle.characters.map((c) => c.id).toSet();
    if (characterIds.length != bundle.characters.length) {
      issues.add('Duplicate character id detected');
    }

    for (final story in bundle.stories) {
      if (!seriesIds.contains(story.seriesId)) {
        issues.add('Story ${story.id} references unknown series ${story.seriesId}');
      }
      for (final characterId in story.characterIds) {
        if (!characterIds.contains(characterId)) {
          issues.add(
            'Story ${story.id} references unknown character $characterId',
          );
        }
      }
      final pageIds = <String>{};
      for (final page in story.pages) {
        if (!pageIds.add(page.id)) {
          issues.add('Story ${story.id} has duplicate page id ${page.id}');
        }
      }
    }

    final groupIds = <String>{};
    for (final group in bundle.storyGroups) {
      if (!groupIds.add(group.id)) {
        issues.add('Duplicate story_group id: ${group.id}');
      }
      if (!storyIds.contains(group.egyptianArabicStoryId)) {
        issues.add(
          'StoryGroup ${group.id} references unknown story ${group.egyptianArabicStoryId}',
        );
      }
      if (!storyIds.contains(group.msaStoryId)) {
        issues.add(
          'StoryGroup ${group.id} references unknown story ${group.msaStoryId}',
        );
      }
    }

    return ContentValidationReport(issues: issues);
  }
}

class ContentValidationReport {
  const ContentValidationReport({required this.issues});

  final List<String> issues;

  bool get isValid => issues.isEmpty;
}
