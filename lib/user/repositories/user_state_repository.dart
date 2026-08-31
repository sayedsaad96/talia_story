import 'package:hive/hive.dart';

import '../../content/models/age_band.dart';
import '../../core/storage/hive_boxes.dart';
import '../models/language_preference.dart';
import '../models/reading_history_entry.dart';
import '../models/reading_progress.dart';
import '../models/story_feedback.dart';
import '../models/user_preferences.dart';

/// Local-first repository for everything in
/// `08_TECHNICAL_ARCHITECTURE.md` §6 "Local user state": preferences,
/// favorites, reading progress, and reading history. Backed by Hive boxes
/// opened in [HiveBoxes.ensureInitialized].
class UserStateRepository {
  UserStateRepository({Box<dynamic>? settingsBox, Box<dynamic>? favoritesBox, Box<dynamic>? progressBox, Box<dynamic>? historyBox})
    : _settings = settingsBox ?? Hive.box<dynamic>(HiveBoxes.settings),
      _favorites = favoritesBox ?? Hive.box<dynamic>(HiveBoxes.favorites),
      _progress = progressBox ?? Hive.box<dynamic>(HiveBoxes.progress),
      _history = historyBox ?? Hive.box<dynamic>(HiveBoxes.history);

  final Box<dynamic> _settings;
  final Box<dynamic> _favorites;
  final Box<dynamic> _progress;
  final Box<dynamic> _history;

  // --- Preferences -----------------------------------------------------

  UserPreferences getPreferences() {
    return UserPreferences(
      onboardingComplete: _settings.get('onboarding_complete', defaultValue: false) as bool,
      ageBand: AgeBand.fromId(
        _settings.get('age_band', defaultValue: AgeBand.age6to7.id) as String,
      ),
      languagePreference: LanguagePreference.fromId(
        _settings.get('language_preference', defaultValue: LanguagePreference.both.id) as String?,
      ),
    );
  }

  Future<void> savePreferences(UserPreferences preferences) async {
    await _settings.put('onboarding_complete', preferences.onboardingComplete);
    await _settings.put('age_band', preferences.ageBand.id);
    await _settings.put('language_preference', preferences.languagePreference.id);
  }

  // --- Favorites ---------------------------------------------------------

  Set<String> getFavoriteIds() {
    return (_favorites.get('ids', defaultValue: <String>[]) as List)
        .cast<String>()
        .toSet();
  }

  bool isFavorite(String storyId) => getFavoriteIds().contains(storyId);

  Future<void> toggleFavorite(String storyId) async {
    final ids = getFavoriteIds();
    if (ids.contains(storyId)) {
      ids.remove(storyId);
    } else {
      ids.add(storyId);
    }
    await _favorites.put('ids', ids.toList());
  }

  // --- Progress ------------------------------------------------------------

  ReadingProgress? getProgress(String storyId) {
    final raw = _progress.get(storyId);
    if (raw == null) return null;
    final map = Map<String, dynamic>.from(raw as Map);
    return ReadingProgress(
      storyId: storyId,
      lastPageIndex: map['page_index'] as int,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    );
  }

  Future<void> saveProgress(String storyId, int pageIndex) async {
    await _progress.put(storyId, {
      'page_index': pageIndex,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> clearProgress(String storyId) async {
    await _progress.delete(storyId);
  }

  /// Story ids with saved-but-unfinished progress, most recent first
  /// (used by Home "continue reading", FR-07).
  List<String> getRecentUnfinishedStoryIds({int limit = 5}) {
    final entries = _progress.keys.cast<String>().map((id) {
      final progress = getProgress(id)!;
      return progress;
    }).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return entries.take(limit).map((e) => e.storyId).toList();
  }

  // --- History -------------------------------------------------------------

  ReadingHistoryEntry? getHistoryEntry(String storyId) {
    final raw = _history.get(storyId);
    if (raw == null) return null;
    final map = Map<String, dynamic>.from(raw as Map);
    return ReadingHistoryEntry(
      storyId: storyId,
      lastCompletedAt: DateTime.fromMillisecondsSinceEpoch(map['last_completed_at'] as int),
      completionCount: map['completion_count'] as int,
      feedback: StoryFeedback.fromId(map['feedback'] as String?),
    );
  }

  List<ReadingHistoryEntry> getAllHistory() {
    return _history.keys
        .cast<String>()
        .map((id) => getHistoryEntry(id)!)
        .toList();
  }

  Future<void> recordCompletion(String storyId, {StoryFeedback? feedback}) async {
    final existing = getHistoryEntry(storyId);
    await _history.put(storyId, {
      'last_completed_at': DateTime.now().millisecondsSinceEpoch,
      'completion_count': (existing?.completionCount ?? 0) + 1,
      'feedback': feedback?.id ?? existing?.feedback?.id,
    });
    // A completed story is no longer "in progress".
    await clearProgress(storyId);
  }

  /// Updates only the feedback of an existing history entry, without
  /// incrementing [ReadingHistoryEntry.completionCount].
  Future<void> setFeedback(String storyId, StoryFeedback feedback) async {
    final existing = getHistoryEntry(storyId);
    await _history.put(storyId, {
      'last_completed_at': existing?.lastCompletedAt.millisecondsSinceEpoch ??
          DateTime.now().millisecondsSinceEpoch,
      'completion_count': existing?.completionCount ?? 1,
      'feedback': feedback.id,
    });
  }
}
