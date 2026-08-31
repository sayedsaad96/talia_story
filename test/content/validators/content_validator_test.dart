import 'package:flutter_test/flutter_test.dart';
import 'package:talia_story/content/models/character.dart';
import 'package:talia_story/content/models/content_bundle.dart';
import 'package:talia_story/content/models/series.dart';
import 'package:talia_story/content/models/story_group.dart';
import 'package:talia_story/content/validators/content_validator.dart';

import '../../helpers/sample_content.dart';

void main() {
  const validator = ContentValidator();
  const series = Series(
    id: 'haret_al_hakayat',
    title: 'حكايات الحارة',
    tagline: '',
    description: '',
    heroAsset: 'hero',
    accentColorHex: '#E8804B',
  );
  const character = Character(
    id: 'laila',
    name: 'ليلى',
    seriesId: 'haret_al_hakayat',
    shortDescription: '',
    portraitAsset: 'portrait_laila',
    accentColorHex: '#E8804B',
  );

  test('valid bundle reports no issues', () {
    final bundle = ContentBundle(
      stories: [buildStory(id: 'story_001', characterIds: const ['laila'])],
      series: const [series],
      characters: const [character],
      storyGroups: const [],
    );

    final report = validator.validate(bundle);

    expect(report.isValid, isTrue);
    expect(report.issues, isEmpty);
  });

  test('flags duplicate story ids', () {
    final bundle = ContentBundle(
      stories: [buildStory(id: 'story_001'), buildStory(id: 'story_001')],
      series: const [series],
      characters: const [],
      storyGroups: const [],
    );

    final report = validator.validate(bundle);

    expect(report.isValid, isFalse);
    expect(report.issues, contains(contains('Duplicate story id')));
  });

  test('flags a story referencing an unknown series', () {
    final bundle = ContentBundle(
      stories: [buildStory(id: 'story_001', seriesId: 'unknown_series')],
      series: const [series],
      characters: const [],
      storyGroups: const [],
    );

    final report = validator.validate(bundle);

    expect(report.isValid, isFalse);
    expect(report.issues, contains(contains('unknown series')));
  });

  test('flags a story referencing an unknown character', () {
    final bundle = ContentBundle(
      stories: [buildStory(id: 'story_001', characterIds: const ['ghost'])],
      series: const [series],
      characters: const [character],
      storyGroups: const [],
    );

    final report = validator.validate(bundle);

    expect(report.isValid, isFalse);
    expect(report.issues, contains(contains('unknown character')));
  });

  test('flags a story group pointing at a missing edition', () {
    final bundle = ContentBundle(
      stories: [buildStory(id: 'story_001_egy')],
      series: const [series],
      characters: const [],
      storyGroups: const [
        StoryGroup(
          id: 'group_001',
          egyptianArabicStoryId: 'story_001_egy',
          msaStoryId: 'story_001_msa',
        ),
      ],
    );

    final report = validator.validate(bundle);

    expect(report.isValid, isFalse);
    expect(report.issues, contains(contains('story_001_msa')));
  });
}
