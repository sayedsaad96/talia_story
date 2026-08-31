import 'story.dart';
import 'story_language.dart';

/// Derives the UI-facing [LanguageBadge] for a story, accounting for
/// dual-edition membership (`08_TECHNICAL_ARCHITECTURE.md` §5).
extension StoryLanguageBadgeX on Story {
  LanguageBadge get languageBadge {
    if (storyGroupId != null) return LanguageBadge.dual;
    return language == StoryLanguage.egyptianArabic
        ? LanguageBadge.egyptianArabic
        : LanguageBadge.msa;
  }
}
