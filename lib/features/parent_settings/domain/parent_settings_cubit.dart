import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../content/models/age_band.dart';
import '../../../user/models/language_preference.dart';
import '../../../user/models/user_preferences.dart';
import '../../../user/repositories/user_state_repository.dart';

class ParentSettingsState extends Equatable {
  const ParentSettingsState({required this.preferences});

  final UserPreferences preferences;

  @override
  List<Object?> get props => [preferences];
}

/// `07_UX_UI_BRIEF.md` §12 parent area: age preference, language
/// preference, plus static about/privacy content.
class ParentSettingsCubit extends Cubit<ParentSettingsState> {
  ParentSettingsCubit(this._userStateRepository)
    : super(ParentSettingsState(preferences: _userStateRepository.getPreferences()));

  final UserStateRepository _userStateRepository;

  Future<void> setAgeBand(AgeBand ageBand) async {
    final updated = state.preferences.copyWith(ageBand: ageBand);
    await _userStateRepository.savePreferences(updated);
    emit(ParentSettingsState(preferences: updated));
  }

  Future<void> setLanguagePreference(LanguagePreference preference) async {
    final updated = state.preferences.copyWith(languagePreference: preference);
    await _userStateRepository.savePreferences(updated);
    emit(ParentSettingsState(preferences: updated));
  }
}
