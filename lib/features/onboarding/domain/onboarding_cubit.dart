import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../content/models/age_band.dart';
import '../../../user/models/language_preference.dart';
import '../../../user/models/user_preferences.dart';
import '../../../user/repositories/user_state_repository.dart';
import 'onboarding_state.dart';

/// FR-01 Onboarding: age band + language preference, no account,
/// completable in under 45 seconds.
class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._userStateRepository) : super(const OnboardingState());

  final UserStateRepository _userStateRepository;

  void selectAge(AgeBand ageBand) {
    emit(state.copyWith(ageBand: ageBand));
  }

  void selectLanguage(LanguagePreference preference) {
    emit(state.copyWith(languagePreference: preference));
  }

  void next() {
    if (state.step < OnboardingState.totalSteps - 1) {
      emit(state.copyWith(step: state.step + 1));
    }
  }

  void back() {
    if (state.step > 0) {
      emit(state.copyWith(step: state.step - 1));
    }
  }

  Future<void> complete() async {
    emit(state.copyWith(isSaving: true));
    await _userStateRepository.savePreferences(
      UserPreferences(
        onboardingComplete: true,
        ageBand: state.ageBand,
        languagePreference: state.languagePreference,
      ),
    );
    emit(state.copyWith(isSaving: false));
  }
}
