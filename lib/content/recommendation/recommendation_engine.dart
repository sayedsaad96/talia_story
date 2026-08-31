import '../../user/models/language_preference.dart';
import '../../user/models/reading_history_entry.dart';
import '../models/age_band.dart';
import '../models/story.dart';
import '../models/story_language.dart';

/// Deterministic local "story of the day" recommendation logic. No ML in
/// MVP (PRD §9 "Recommendation logic v1").
class RecommendationEngine {
  const RecommendationEngine();

  /// Returns the best single story to feature on Home, or null if the
  /// catalog has nothing eligible yet.
  Story? recommend({
    required List<Story> stories,
    required AgeBand ageBand,
    required LanguagePreference languagePreference,
    required List<String> recentUnfinishedStoryIds,
    required Set<String> favoriteIds,
    required List<ReadingHistoryEntry> history,
  }) {
    final eligible = stories
        .where((s) => !s.isComingSoon)
        .where((s) => s.ageBand == ageBand)
        .where((s) => _matchesLanguage(s.language, languagePreference))
        .toList();
    if (eligible.isEmpty) return null;

    // 1. Prefer a recently unfinished story (continue-the-ritual).
    for (final id in recentUnfinishedStoryIds) {
      final match = eligible.where((s) => s.id == id).toList();
      if (match.isNotEmpty) return match.first;
    }

    final historyByStory = {for (final h in history) h.storyId: h};

    // 2. Prefer new/unread editorially featured content (catalog order is
    // editorial priority).
    final unread = eligible.where((s) => !historyByStory.containsKey(s.id));
    if (unread.isNotEmpty) return unread.first;

    // 3. Everything has been read: avoid repeating the same story too
    // often unless it's a favorite. Pick the least-recently-completed,
    // preferring favorites when scores tie.
    final sorted = [...eligible]..sort((a, b) {
      final ha = historyByStory[a.id]!;
      final hb = historyByStory[b.id]!;
      final favoriteCompare = favoriteIds.contains(b.id) ? 1 : 0;
      final favoriteCompareA = favoriteIds.contains(a.id) ? 1 : 0;
      final byFavorite = favoriteCompareA.compareTo(favoriteCompare);
      if (byFavorite != 0) return -byFavorite;
      return ha.lastCompletedAt.compareTo(hb.lastCompletedAt);
    });
    return sorted.first;
  }

  bool _matchesLanguage(StoryLanguage language, LanguagePreference preference) {
    switch (preference) {
      case LanguagePreference.egyptianArabic:
        return language == StoryLanguage.egyptianArabic;
      case LanguagePreference.msa:
        return language == StoryLanguage.msaSimplified;
      case LanguagePreference.both:
        return true;
    }
  }
}
