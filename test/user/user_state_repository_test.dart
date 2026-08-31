import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:talia_story/content/models/age_band.dart';
import 'package:talia_story/core/storage/hive_boxes.dart';
import 'package:talia_story/user/models/language_preference.dart';
import 'package:talia_story/user/models/story_feedback.dart';
import 'package:talia_story/user/models/user_preferences.dart';
import 'package:talia_story/user/repositories/user_state_repository.dart';

void main() {
  late Directory tempDir;
  late UserStateRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('talia_story_hive_test');
    Hive.init(tempDir.path);
    await Hive.openBox<dynamic>(HiveBoxes.settings);
    await Hive.openBox<dynamic>(HiveBoxes.favorites);
    await Hive.openBox<dynamic>(HiveBoxes.progress);
    await Hive.openBox<dynamic>(HiveBoxes.history);
    repository = UserStateRepository();
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  test('preferences default and round-trip', () async {
    expect(repository.getPreferences(), const UserPreferences());

    await repository.savePreferences(
      const UserPreferences(
        onboardingComplete: true,
        ageBand: AgeBand.age8plus,
        languagePreference: LanguagePreference.msa,
      ),
    );

    final saved = repository.getPreferences();
    expect(saved.onboardingComplete, isTrue);
    expect(saved.ageBand, AgeBand.age8plus);
    expect(saved.languagePreference, LanguagePreference.msa);
  });

  test('toggleFavorite adds then removes a story id', () async {
    expect(repository.isFavorite('story_001'), isFalse);

    await repository.toggleFavorite('story_001');
    expect(repository.isFavorite('story_001'), isTrue);

    await repository.toggleFavorite('story_001');
    expect(repository.isFavorite('story_001'), isFalse);
  });

  test('progress can be saved, read, and cleared', () async {
    expect(repository.getProgress('story_001'), isNull);

    await repository.saveProgress('story_001', 3);
    expect(repository.getProgress('story_001')?.lastPageIndex, 3);

    await repository.clearProgress('story_001');
    expect(repository.getProgress('story_001'), isNull);
  });

  test('recordCompletion increments count and clears progress', () async {
    await repository.saveProgress('story_001', 5);

    await repository.recordCompletion('story_001', feedback: StoryFeedback.loved);
    var entry = repository.getHistoryEntry('story_001');
    expect(entry?.completionCount, 1);
    expect(entry?.feedback, StoryFeedback.loved);
    expect(repository.getProgress('story_001'), isNull);

    await repository.recordCompletion('story_001');
    entry = repository.getHistoryEntry('story_001');
    expect(entry?.completionCount, 2);
    // Feedback from the previous completion is preserved.
    expect(entry?.feedback, StoryFeedback.loved);
  });

  test('setFeedback updates feedback without incrementing completion count', () async {
    await repository.recordCompletion('story_001');
    await repository.setFeedback('story_001', StoryFeedback.okay);

    final entry = repository.getHistoryEntry('story_001');
    expect(entry?.completionCount, 1);
    expect(entry?.feedback, StoryFeedback.okay);
  });

  test('getRecentUnfinishedStoryIds orders by most recently updated', () async {
    await repository.saveProgress('older', 1);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await repository.saveProgress('newer', 1);

    final ids = repository.getRecentUnfinishedStoryIds();
    expect(ids.first, 'newer');
    expect(ids, contains('older'));
  });
}
