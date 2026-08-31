import 'package:equatable/equatable.dart';

import '../../content/models/age_band.dart';
import 'language_preference.dart';

/// Locally stored onboarding/settings state. No account required
/// (`02_MVP_SCOPE.md` §4 onboarding).
class UserPreferences extends Equatable {
  const UserPreferences({
    this.onboardingComplete = false,
    this.ageBand = AgeBand.age6to7,
    this.languagePreference = LanguagePreference.both,
  });

  final bool onboardingComplete;
  final AgeBand ageBand;
  final LanguagePreference languagePreference;

  UserPreferences copyWith({
    bool? onboardingComplete,
    AgeBand? ageBand,
    LanguagePreference? languagePreference,
  }) {
    return UserPreferences(
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      ageBand: ageBand ?? this.ageBand,
      languagePreference: languagePreference ?? this.languagePreference,
    );
  }

  @override
  List<Object?> get props => [onboardingComplete, ageBand, languagePreference];
}
