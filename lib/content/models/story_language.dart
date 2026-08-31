/// Language mode of a single story edition.
///
/// `dual_edition` is not a leaf language: it is represented by a
/// [StoryGroup] that links one [StoryLanguage.egyptianArabic] edition and
/// one [StoryLanguage.msaSimplified] edition (see `08_TECHNICAL_ARCHITECTURE.md`
/// section 5).
enum StoryLanguage {
  egyptianArabic,
  msaSimplified;

  static StoryLanguage fromId(String id) {
    switch (id) {
      case 'egyptian_arabic':
        return StoryLanguage.egyptianArabic;
      case 'msa_simplified':
        return StoryLanguage.msaSimplified;
      default:
        throw ArgumentError('Unknown language mode id: $id');
    }
  }

  String get id {
    switch (this) {
      case StoryLanguage.egyptianArabic:
        return 'egyptian_arabic';
      case StoryLanguage.msaSimplified:
        return 'msa_simplified';
    }
  }
}

/// UI-facing language filter/badge, which also covers the dual-edition case.
enum LanguageBadge { egyptianArabic, msa, dual }
