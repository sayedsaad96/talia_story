import 'package:flutter_test/flutter_test.dart';
import 'package:talia_story/content/models/age_band.dart';
import 'package:talia_story/content/models/story_language.dart';
import 'package:talia_story/content/recommendation/recommendation_engine.dart';
import 'package:talia_story/user/models/language_preference.dart';
import 'package:talia_story/user/models/reading_history_entry.dart';

import '../../helpers/sample_content.dart';

void main() {
  const engine = RecommendationEngine();

  test('returns null when nothing matches the age band', () {
    final stories = [buildStory(id: 'a', ageBand: AgeBand.age8plus)];

    final result = engine.recommend(
      stories: stories,
      ageBand: AgeBand.age4to5,
      languagePreference: LanguagePreference.both,
      recentUnfinishedStoryIds: const [],
      favoriteIds: const {},
      history: const [],
    );

    expect(result, isNull);
  });

  test('excludes coming-soon (pageless) stories', () {
    final stories = [buildStory(id: 'a', comingSoon: true)];

    final result = engine.recommend(
      stories: stories,
      ageBand: AgeBand.age6to7,
      languagePreference: LanguagePreference.both,
      recentUnfinishedStoryIds: const [],
      favoriteIds: const {},
      history: const [],
    );

    expect(result, isNull);
  });

  test('prefers a recently unfinished story over an unread one', () {
    final stories = [
      buildStory(id: 'unread'),
      buildStory(id: 'unfinished'),
    ];

    final result = engine.recommend(
      stories: stories,
      ageBand: AgeBand.age6to7,
      languagePreference: LanguagePreference.both,
      recentUnfinishedStoryIds: const ['unfinished'],
      favoriteIds: const {},
      history: const [],
    );

    expect(result?.id, 'unfinished');
  });

  test('prefers an unread story over one already completed', () {
    final stories = [
      buildStory(id: 'read'),
      buildStory(id: 'unread'),
    ];

    final result = engine.recommend(
      stories: stories,
      ageBand: AgeBand.age6to7,
      languagePreference: LanguagePreference.both,
      recentUnfinishedStoryIds: const [],
      favoriteIds: const {},
      history: [
        ReadingHistoryEntry(
          storyId: 'read',
          lastCompletedAt: DateTime(2026, 1, 1),
          completionCount: 1,
        ),
      ],
    );

    expect(result?.id, 'unread');
  });

  test('when everything is read, favorites are preferred', () {
    final stories = [
      buildStory(id: 'plain'),
      buildStory(id: 'favorite'),
    ];
    final history = [
      ReadingHistoryEntry(
        storyId: 'plain',
        lastCompletedAt: DateTime(2026, 1, 5),
        completionCount: 1,
      ),
      ReadingHistoryEntry(
        storyId: 'favorite',
        lastCompletedAt: DateTime(2026, 1, 1),
        completionCount: 3,
      ),
    ];

    final result = engine.recommend(
      stories: stories,
      ageBand: AgeBand.age6to7,
      languagePreference: LanguagePreference.both,
      recentUnfinishedStoryIds: const [],
      favoriteIds: const {'favorite'},
      history: history,
    );

    expect(result?.id, 'favorite');
  });

  test('respects an egyptian-arabic-only language preference', () {
    final stories = [
      buildStory(id: 'msa', language: StoryLanguage.msaSimplified),
      buildStory(id: 'egy', language: StoryLanguage.egyptianArabic),
    ];

    final result = engine.recommend(
      stories: stories,
      ageBand: AgeBand.age6to7,
      languagePreference: LanguagePreference.egyptianArabic,
      recentUnfinishedStoryIds: const [],
      favoriteIds: const {},
      history: const [],
    );

    expect(result?.id, 'egy');
  });
}
