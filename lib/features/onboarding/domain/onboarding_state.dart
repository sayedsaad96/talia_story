import 'package:equatable/equatable.dart';

import '../../../content/models/age_band.dart';
import '../../../user/models/language_preference.dart';

class OnboardingState extends Equatable {
  const OnboardingState({
    this.step = 0,
    this.ageBand = AgeBand.age6to7,
    this.languagePreference = LanguagePreference.both,
    this.isSaving = false,
  });

  static const totalSteps = 4;

  final int step;
  final AgeBand ageBand;
  final LanguagePreference languagePreference;
  final bool isSaving;

  OnboardingState copyWith({
    int? step,
    AgeBand? ageBand,
    LanguagePreference? languagePreference,
    bool? isSaving,
  }) {
    return OnboardingState(
      step: step ?? this.step,
      ageBand: ageBand ?? this.ageBand,
      languagePreference: languagePreference ?? this.languagePreference,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  List<Object?> get props => [step, ageBand, languagePreference, isSaving];
}
