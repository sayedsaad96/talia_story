/// Parent's chosen story language preference (`07_UX_UI_BRIEF.md` onboarding
/// screen 3).
enum LanguagePreference {
  egyptianArabic,
  msa,
  both;

  static LanguagePreference fromId(String? id) {
    switch (id) {
      case 'egyptian_arabic':
        return LanguagePreference.egyptianArabic;
      case 'msa':
        return LanguagePreference.msa;
      case 'both':
      default:
        return LanguagePreference.both;
    }
  }

  String get id {
    switch (this) {
      case LanguagePreference.egyptianArabic:
        return 'egyptian_arabic';
      case LanguagePreference.msa:
        return 'msa';
      case LanguagePreference.both:
        return 'both';
    }
  }
}
